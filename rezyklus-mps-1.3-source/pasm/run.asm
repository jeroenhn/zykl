;******************************************************************************
; MPS Source Code.  				Copyright ZYKLUS Ltd 1987
;******************************************************************************
;
; Module: RUN
;
; Runner module.  This contains the routines which get called on detection of
; a significant clock tick in run modes.  They are concerned with running and
; monitoring of seqs.
;
;******************************************************************************
; PRK  27/5/87.  Module started
;******************************************************************************


; extern	vram, mstabs, ivtab, intret, hldtab, oldtab, ontab
; extern	fltab, cytab, rngtab, roftab, lnbuf, nfbufs, inbuf, prfbuf
; extern	mobufs, evbufi, evbufg, evbufp, evbufr, evbufx, tnofbuf
; extern	strbuf, vars, modeno, mtabptr, ievlen, ievcnt, ibfre, ibadd
; extern	ibrem, icsf, iccnt, tc1, curtim, curtimq, moccnt, rqlev, rqcnt
; extern	btsiz, bsizcnt, mtocnt, flocnt, nbeats, btcnt
; extern	beepcnt, whsf, whcnt, whact, memima, ancoima, crsima
; extern	pbfre, pbadd, pbrem, nheld, grpno, ktrig, styp, realnfg
; extern	cnfptr, varslen, stktop
; extern	procno., pupfg., sqno., sqtyp., sospt., knote., rmode., dschn.
; extern	dsmst., velrat., plfg., state., uffg., nep., net., snep., snet.
; extern	ncp., tnote., nbmsb., nbfre., nbfrl., nbfen., nbprv., nbrem.
; extern	cptab., mobfre., tisfg., mobadd., mobrem., siod., sioc.
; extern	qtab, mutfg., cpdis., sostim., sstim.

; extern	nvram, globlk, membnk, cksrce, icppqn, ocppqn, mocctl, dfmsk
; extern	ancpmsk, mtctl, perlen, globlen, verif, wrpkey, curtem
; extern	nxtem, curcnf, nxcnf, curprf, curtp, sixtab, pixtab, sqhdrs
; extern	pfhdrs, cnfigs, seqs
; extern	Ctp., Ctem., Crq., Crng., Cnam.

; extern	sflcnt, cupfg, curtrk

; extern	nbrun_p, putnb, denslim, moblim, fkill_p, kill_p
; extern	putmobe, kikmob, ancout, cledof, dmpnb_p, rstnep, rstsnep
; extern	net2st, snet2sst, putpb, putpb1, hev_b1j, ld3, do12, getqptr

; global	run_m, mrun_p, mulout, mrgvel, setqtim, cur2qt, modpit, prf?
; global	setqt


;------------------------------------------------------------------------------
; Run multiple processes
;
; For each of processes 0 - 11 the following calls are made as reqd:
;
;	Main process runner (if quant flag set & process is in a running state)
; 	Silent runner (if quant flag is set, TP align bit is set & the procs
;			have been aligned)
;	NB runner
;
; Ints:	DI + EI (at lower level)
;
; /af, bc, de, hl, ix, iy/
;------------------------------------------------------------------------------

run_m	ld	hl,run_p
	jp	do12


run_p	call	getqptr		; Get pointer to qtab entry
	inc	hl
	inc	hl		; Move up to qflag
;
	bit	0,(hl)		; Quant flag for this process set?
	jr	z,.nrun		; If not, skip calls to runner & silent runner


; * Here when qflag is set

	ld	(hl),0		; Reset qflag
	call	setqtim		; Set quant-advanced curtim (curtimq)
;
; Main process runner
	bit	0,(ix+state.)	; Process running ?
	call	nz,mrun_p	; If so, call main runner for this process
;
; Silent (align) runner
	ld	a,(curtp)
	bit	aln#,a		; TP align set ?
	jr	z,.nrun		; Jump if not
;
	ld	a,(realnfg)
	or	a		; Have processes been aligned?
	call	z,srun_p	; If so, call silent runner


; * NB runner (not quantised)

.nrun	bit	0,(ix+state.)	; Check again whether process running
				;   (because mrun_p may have killed it)
	call	nz,nbrun_p	; If running, call NB runner
	ret


;------------------------------------------------------------------------------
; Set quant-advanced curtim
;
; This is called from run_m when the qflag for a process has been set and
; mrun_p is about to be called.  It sets curtimq according to the following
; formula:
;
;  	If qcnt > qlev/2, set	curtimq  :=  curtim + qcnt - qlev/2 - 1
;		      else set	curtimq	 :=  curtim
;
; ie it creates a new curtim for mrun_p which is advanced by up to half the
; qlevel for this process.  In the normal case (activation offset due to RQ not
; present and no bottlenecking occuring), the advance is exactly (qlev/2-1);
; this causes all events in the next half qtime to be advanced and sounded
; immediately.
;
; In:	hl pointing to qflag in qtab entry (order is count/level/flag)
;
; /af, hl/
;------------------------------------------------------------------------------

setqtim	dec	l
	ld	b,(hl)
	srl	b		; qlev/2
;
	dec	l
	ld	a,(hl)		; Get qcnt
	scf
	sbc	a,b		; qcnt - qlev/2 - 1 	!!! 12/12/87
	jr	nc,setqt


; * This entry point used by stepr to set curtimq := curtim + 0

cur2qt	xor	a		; Zero offset


; * Set curtimq := curtim + a

setqt	di
	ld	hl,curtim
	add	a,(hl)		; Add offset
	ld	(curtimq),a
;
	ld	hl,(curtim+1)
	ld	de,0000H
	adc	hl,de
	ld	(curtimq+1),hl	; Top 16 bits of curtimq := curtim + carry
	ei
	ret


;------------------------------------------------------------------------------
; Main runner (single process)
;
; 9/10/87:  This now handles performance running by checking for (ix+procno.)
; 	    equal to 12 and if so re-directing output events to the pb.
;
; In:	ix pointing to base of PST
;
; Ints:	DI + EI (at lower level)
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

mrun_p:

; * Find out if next event is ready for picking up from sequence

	ld	hl,(curtimq+1)	; hl = top word of CT
	ld	e,(ix+net.+1)
	ld	d,(ix+net.+2)	; de = top word of NET
	or	a		; reset carry
	sbc	hl,de		; CT - NET  (top word)
	ret	c		; Nothing to do if CT < NET
;
	jr	nz,.L10		; Jump if CT > NET
	ld	a,(curtimq)	; Top words equal so get LSB
	cp	(ix+net.)	; CT - NET  (LSB)
	ret	c		; Nothing to do if CT < NET


; * Next event routing

.L10	ld	e,(ix+nep.)
	ld	d,(ix+nep.+1)	; de now pointing to current event
;
	ld	a,(de)		; Get ID byte of current event
	cp	NOTE		; < 80H ?
	jp	c,notev		; Note event handler
;
	ld	hl,.evtab	; Sequence event router table
	call	hev_b1j		; Handle event (bank 1 jumps)
	jp	skipev		; If it gets here event is invalid, so skip it


; * Sequence event router table (in order of importance/frequency)

.evtab	defb	.len+UNDTYP	; Undescripted type table
;
	defw	sprfev		; Ckey press: Short perf event (1 byte)
	defw	sprfev		; Ckey release: ditto
;
	defb	IETEXN		; IET extender
	defw	ietexn
;
	defb	SOS		; Start of seq
	defw	sosev
	defb	EOS		; End of seq
	defw	eosev
;
	defb	MI_PRG		; MIDI program change
	defw	smidiev		; Short MIDI event (2 bytes)
	defb	MI_CPR		; Channel pressure
	defw	smidiev		; Short MIDI event (2 bytes)
;
	defb	MI_PB		; Pitch-bend
	defw	lmidiev		; Long MIDI event (3 bytes)
	defb	MI_CM		; Controller/Mode
	defw	lmidiev		; Long MIDI event (3 bytes)
;
	defb	MI_PPR		; Poly-pressure
	defw	pprev		; Pitch-dependant, so requires special routine
;
	defb	GAT_ON		; Gate on
	defw	gatonev
	defb	GAT_OF		; Gate off
	defw	gatofev
;
	defb	CF_ON		; Control footswitsh on event
	defw	sprfev		; Short perf event (1 byte)
	defb	CF_OF		; Control footswitch off event
	defw	sprfev		; Short perf event (1 byte)
;
	defb	TEMINC		; Tempo incrementor
	defw	sprfev		; Short perf event (1 byte)
	defb	TEMDEC		; Tempo decrementor
	defw	sprfev		; Short perf event (1 byte)
;
	defb	CNFSPE		; Config specifier
	defw	lprfev		; Long perf event (2 bytes)
	defb	TEMSPE		; Tempo specifier
	defw	lprfev		; Long perf event (2 bytes)
	defb	LTPSPE		; Low TP specifier
	defw	lprfev		; Long perf event (2 bytes)
	defb	HTPSPE		; High TP specifier
	defw	lprfev		; Long perf event (2 bytes)
;
.len	equ	($-.evtab-5)/3


;------------------------------------------------------------------------------
; Runner: note event handler
;
; This handles a sequence note event plus NLT extender (if any).  The main
; stages are:
;
; 1. Do output limiting checks & skip note if any limits reached.
; 2. Set up NON event in evbufr, keeping IET/NLT.
; 3. Call mulout to send NON events for all Cpitches.
; 4. Get NLT extender if there is one.
; 5. Update next event pointer (nep)
; 6. Calculate NOF time. ( = curtim + NLT or NLText ).  Note use of curtim
;    here, not net or curtimq (20/8/87).
; 7. Set up rest of NOF event & put in NB.
; 8. Fast chord handling - checks for > 1 simultaneous notes.
; 9. Update next event time (net := net + IET)
;
; In:	a	ID byte of current event
;	de	Pointer to current event
;	ix	Base of PST
;
; Ints:	DI + EI (at lower level)
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

notev	ld	(evbufr+1),a	; Note no into temp buffer
	ex	de,hl		; Current event pointer to hl
;
	bit	0,(ix+mutfg.)	; Process muted?
	jp	nz,.skipn	; If so, skip note


; * Output limiting

.lim	call	prf?		; Is current proc a performance?
	jr	z,.L20		; If so, skip output limiting
;
	call	denslim		; Note-density limiter
	jp	c,.skipn	; If density limit reached, skip note
;
	ld	a,MOBWARN	; MOB warning level
	call	moblim		; Check MOB freespace against it
	jp	c,.skipn	; If MOB warning level reached, skip note


; * Build NON event

.L20	ld	a,MI_NON	; NON status byte
	or	(ix+dschn.)	; Channel-stamp it
	ld	(evbufr),a	; Put in temp buffer
;
	inc	hl
	ld	e,(hl)		; IET to e
	inc	hl
	ld	d,(hl)		; NLT to d
	inc	hl


; * Velocity byte handling

	ld	a,DEFVEL	; Default used if compacted seq
	bit	0,(ix+sqtyp.)	; Is seq compacted ?
	jr	nz,.putv	; Jump if so
	ld	a,(hl)		; Not compacted so pick up from seq
	inc	hl
.putv	ld	(evbufr+2),a	; Keep vel byte


; * Multiply & output NON events

	push	de		; Keep NLT (d) & IET (e)
	push	hl		; Keep nep
	call	mulout		; Multiply NON event by Cpitch table & O/P it
	pop	hl		; Get nep


; * Check for & handle NLT extender

	pop	de		; Get NLT (d)
	push	de		; Keep IET (e)
;
	ld	c,d
	ld	b,0		; Normal NLT now in bc
	ld	a,(hl)		; ID byte of next SDU
	cp	NLTEXN		; Is it an NLT extender ?
	call	z,upnep		; If so update nep, getting 16-bit NLT in bc


; * Update next event pointer

	ld	(ix+nep.),l	; Update nep in PST
	ld	(ix+nep.+1),h
	push	hl		; Keep pointer to next event


; * Calculate NOF time ( = curtim + NLT or NLText )

	di
	ld	hl,(curtim)
	add	hl,bc		; Lower word add:  curtim + NLT
	ld	(tnofbuf),hl	; Temp NOF buffer
;
	ld	a,(curtim+2)
	adc	a,0
	ld	(tnofbuf+2),a	; 24-bit NOF time now set up in tnofbuf
	ei


; * Set up rest of NOF event in tnofbuf & transfer to NB.

.putn	ld	hl,evbufr
	res	4,(hl)		; Turn NON into NOF (channel-tagged)
;
	ld	de,tnofbuf+3 	; Put in top half of tnofbuf
	call	ld3
	ld	hl,tnofbuf	; Pointer back to base of buffer
	call	putnb		; Put NOF event in NB


; * Fast chord handling: check for next event = note and IET = 0

	pop	hl		; Recover pointer to next event
	pop	de		;   ... and IET (in e)
	ld	a,(hl)		; Get ID byte
	cp 	NOTE		; < 80H ?
	jr	nc,.adiet
;
	ld	(evbufr+1),a	; Keep new note no in temp buffer
	ld	a,e		; Get IET
	or	a		; IET = 0?
	jr	z,.lim		; If so, loop back to limit check on new note


; * Add IET to next event time

.adiet	ld	a,(ix+net.)
	add	a,e		; Add 8-bit IET
	ld	(ix+net.),a	; LS byte
	jp	nc,haechk	; Jump for hold at end check
;
	inc	(ix+net.+1)	; Mid byte
	jp	nz,haechk	; Jump for hold at end check
;
	inc	(ix+net.+2)	; MS byte
	jp	haechk		; Jump for hold at end check


; * Here to skip NON event, updating net
;   ------------------------------------

.skipn	call	upnep
	ld	b,0		; (Note event IET is only 8 bit)
	call	upnet
	jp	haechk		; Check for rmode = hae & next event = EOS


;------------------------------------------------------------------------------
; Runner: non-note event handlers
;
; After event handling most of these check for a hold-at-end case.
; The only exceptions are SOS & EOS and performance-only events
;
; In:	de	Pointer to current event
;	ix	Base of PST
;
; Ints:	DI + EI where putmob or putmobe called
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

;------------------------------------------------------------------------------
; Start of seq event

sosev	ex	de,hl		; Current event pointer to hl
	call	upnep		; Update nep getting data in bc
;
	ld	a,(hl)		; ID byte of next event
	cp	EOS		; Is this a free seq (SOS + EOS) ?
	jr	z,.fre		; Jump if so
;
	call	net2st		; sostim := net
	call	upnet		; Update next event time (net := net + bc)
	jp	mrun_p		; Loop back for more events


; * Here if free seq (SOS + EOS)

.fre	ld	a,(modeno)
	bit	1,a		; Currently in a record mode?
	jr	nz,.rec		; Jump if in a record mode


; * Free seq handling in play modes

	call	fkill_p		; Full kill of this process
	ret			; Exit to run_m


; * Free seq handling in record modes

.rec	ld	a,(curtrk)
	cp	(ix+procno.)	; Is this the RE seq?
	ret	z		; If so, no further action - exit to run_m
;
; Not RE seq, so switch completely off
	ld	(ix+state.),0
	ld	(ix+plfg.),0
	ld	a,(ix+procno.)
	call	cledof
	ret			; Exit to run_m


;------------------------------------------------------------------------------
; End of seq event
; Note - should never get here in play modes if rmode = hae

eosev	call	rstnep		; nep := SOS
	call	prf?		; Is CURRENT PROC a perf?
	jr	z,.prf		; Jump if so


; * Here for non-perf procs

 	ld	a,(ix+rmode.)
	or	a		; Is rmode repeat ?
	jr	nz,.ss		; Jump if single-shot
;
; rmode = repeat.  4/12/87: Added zero dur'n seq check.
	call	cmpsn		; Zero duration (sostim = net) ?
	jp	nz,mrun_p	; If not it's OK, so loop back to SOS
	ret	z		; Else it's zero dur'n, so exit to run_m
;
; rmode = single-shot
.ss	ld	a,(modeno)
	cp	RR		; Currently in RR mode?
	jr	z,.rr		; Jump if so
;
; rmode = ss in all modes except RR
	call	kill_p		; Kill process & exit to run_m
	ret
;
; rmode = ss in RR mode
.rr	call	dmpnb_p		; Switch all notes off
	ld	(ix+state.),0
	ret			; Exit to run_m


; * Here if CURRENT PROC is a Perf

.prf	ld	(ix+state.),0	; Stop perf running, but don't dump NBs.
	ld	a,(ontab+3)
	or	00100000B	; Perf LED off
	ld	(ontab+3),a
	out	(ledbk3),a
	ret


; !!! OLD VERSION - Replaced 28/11/87
;eosev	ld	a,(modeno)
;	bit	1,a		; Currently in a record mode?
;	jr	nz,$rec		; Jump if in a record mode
;
;
; * EOS handling in play modes
;
;	call	rstnep		; nep := SOS  (for all rmodes)
;	call	prf?		; Is current proc a perf?
;	jr	nz,$10		; Jump if not
;
; Here if perf
;	ld	(ix+state.),0	; Stop perf running, but don't dump NBs.
;	ld	a,(ontab+3)
;	or	00100000B	; Perf LED off
;	ld	(ontab+3),a
;	out	(ledbk3),a
;	ret
;
; Here for seqs
;$10 	ld	a,(ix+rmode.)
;	or	a		; Is rmode repeat ?
;	jr	nz,$kil		; Jump if not: kill process
;
; Here if rmode = repeat.  Restart from SOS
;	call	net2st		; sostim := net
;	jp	mrun_p		; Loop back to SOS
;
; Here if rmode = ss
;$kil	call	kill_p		; Single shot, so kill process & exit to run_m
;	ret
;
;
; *  EOS handling in record modes
;
;$rec	ld	a,(ix+rmode.)
;	or	a		; Is it repeat?
;	jr	nz,$stop	; Jump if not
;
; Here if rmode = repeat.  Restart from SOS
;	call	rstnep
;	call	net2st		; sostim := net
;	jp	mrun_p		; Loop back to SOS
;
; Here if rmode = ss or hae.  Stop seq, resetting state but not plfg
;$stop	call	dmpnb_p		; Switch all notes off
;	ld	(ix+state.),0
;	ret			; Exit to run_m


;------------------------------------------------------------------------------
; IET extender

ietexn	ex	de,hl		; Current event pointer to hl
	call	upnep		; Update nep getting data in bc
	call	upnet		; Update next event time (net := net + bc)
	jp	haechk		; Check for rmode = hae & next event = EOS


;------------------------------------------------------------------------------
; Short (2-byte) MIDI event

smidiev	ld	b,2		; Byte transfer count
	jr	lmidiev.com

;------------------------------------------------------------------------------
; Long (3-byte) MIDI event

lmidiev	ld	b,3		; Byte transfer count
;
.com	ex	de,hl		; Seq event pointer to hl
	push	hl
	call	postev
	pop	hl		; Restore pointer to current event
	call	upnep		; Move it & nep to next event
	jp	haechk		; Check for rmode = hae & next event = EOS


;------------------------------------------------------------------------------
; Poly-pressure event
; This is pitch-dependent, so it requires a special routine (using mulout)

pprev	ex	de,hl		; Seq event pointer to hl
	ld	de,evbufr	; Point de at temp buffer
	push	hl
;
	ld	a,MI_PPR	; Poly-pressure status byte
	or	(ix+dschn.)	; Channel-stamp it
	ld	(de),a
;
	inc	hl
	inc	de
	ldi
	ldi			; Transfer 2 data bytes to evbufr
;
	bit	0,(ix+mutfg.)	; Process muted?
	call	z,mulout	; If not muted, multiply by Cpitches & output
;
	pop	hl		; Restore pointer to current event
	call	upnep		; Move it & nep to next event
	jp	haechk		; Check for rmode = hae & next event = EOS


;------------------------------------------------------------------------------
; Gate on & off events

gatonev	ld	a,(ancoima)	; Ancillary output image
	set	gat#,a		; Gate bit on
	jr	gatcom

gatofev	ld	a,(ancoima)	; Ancillary output image
	res	gat#,a		; Gate bit off


; * Gate on/off common code

gatcom	ld	c,a		; New output image to c
	call	prf?		; Is current proc a performance?
	jr	z,.L40		; Jump if so: gate events invalid
;
	ld	a,c		; Get new output image
	bit	0,(ix+mutfg.)	; Process muted?
	call	z,ancout	; If not muted, output event
;
.L40	ex	de,hl		; Current event pointer to hl
	call	upnep		; Update nep getting data in bc
	call	upnet		; Update next event time (net := net + bc)
	jr	haechk		; Check for rmode = hae & next event = EOS


;------------------------------------------------------------------------------
; Short perf event: pass 1 byte to pb and update nep & net.

sprfev	ex	de,hl		; Seq event pointer to hl
	call	prf?		; Is current process a performance?
	jr	nz,.L40		; Jump if not
;
	push	hl
	ld	a,(hl)
	call	putpb1
	pop	hl
;
.L40	call	upnep		; Update nep getting data in bc
	call	upnet		; Update next event time (net := net + bc)
	jp	mrun_p


;------------------------------------------------------------------------------
; Long perf event: pass 2 bytes to pb.  No nep/net update.

lprfev 	ex	de,hl		; Seq event pointer to hl
	call	prf?		; Is current process a performance?
	jr	nz,.L40		; Jump if not
;
; Note: Pass to pb using temp buffer as putpb may do a temp shift
	push	hl
	ld	de,evbufr	; Point de at temp buffer.
	ldi
	ldi			; Transfer 2 bytes to evbufr
;
	ld	hl,evbufr	; Pointer to base of temp buffer
	ld	b,3		; Byte transfer count
	call	putpb
	pop	hl		; Restore pointer to current event
;
.L40	call	upnep		; Move it & nep to next event
	jp	mrun_p


;------------------------------------------------------------------------------
; Here to skip an invalid event

skipev	ex	de,hl		; Current event pointer to hl
	call	upnep		; Update nep past this event
	jr	haechk		; Check for rmode = hae & next event = EOS


;------------------------------------------------------------------------------
; Here after most events.  Check for & handle hold-at-end (hae) case.

haechk	ld	a,(hl)		; ID byte of next event
	cp	EOS		; Is it EOS ?
	jp	nz,mrun_p	; If not, back to check for next event
;
	ld	a,(ix+rmode.)
	cp	2		; Is rmode hae ?
	jp	nz,mrun_p	; If not, back to check for next event
;
	ld	a,(modeno)
	bit	1,a		; Currently in a record mode?
	jp	nz,mrun_p	; If so, no special hae handling
;
	bit	0,(ix+state.)	; Is sequence running?
	jp	z,mrun_p		; If not, back to check for next event
;
; It is a hae case, so restart seq & put process to holding state
;
	call	rstnep		; nep := SOS  (for all rmodes)
	ld	(ix+state.),4	; Holding state is bit 2 set, others reset
	ret			; Exit to run_m


;------------------------------------------------------------------------------
; Check whether current process is a performance (proc 12)
;
; In: 	ix pointing to PST
;
; Out:	Z condition if perf, else NZ
;
; /a/
;------------------------------------------------------------------------------

prf?	ld	a,(ix+procno.)
	cp	12
	ret


;------------------------------------------------------------------------------
; "Post" event either to pb or to mob
;
; This is called for 2 & 3 byte MIDI events.  If the current proc number is 12
; (ie perf) it passes the event to the pb, otherwise it checks whether the
; process is muted and if not sends the event to tha attached mob.
;
; In:	hl pointing to start of event
;	b  byte count
;	ix pointing to PST
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

postev:	call	prf?		; Is current proc a performance?
	jr	nz,.np		; Jump if not
;
; Here if perf
	call	putpb
	ret
;
; Here if not perf
.np	bit	0,(ix+mutfg.)	; Process muted?
	call	z,putmobe	; If not muted, pass event to MOB
	ei
	ret


;------------------------------------------------------------------------------
; Multiply a seq event by the Cpitch table & put resulting events in MOB.
;
; 9/10/87: If current process is perf (proc 12), re-route event to pb.
;
; This can be used for NON, NOF & Poly-pressure events.  It uses MIDI running
; status to cut down the data density (added 8/8/87).
;
; WARNING: This routine uses alternate registers af'.  For this and other
; reasons, interrupts are disabled throughout this routine.  They get
; re-enabled at the end.
;
; Note: Before this is called, a MOB freespace check must be done.  There
;  	should always be at least (2 x No of Cpitches + 1) available.
;
; In:	evbufr+0   Channel-stamped status byte
; 	evbufr+1   Seq note no
;	evbufr+2   1) NON case: seq vel  (Gets merged with seq velocity)
;		   2) NOF case: DEFVEL
;		   3) Poly-press case: value
;	ix pointing to base of PST
;
; Ints:	DI + EI.  WARNING: This routine uses alternate registers af'.  Be very
;			   careful if re-enabling ints within it!
;
; /af, bc, de, hl, iy, af'/
;------------------------------------------------------------------------------

mulout:

; * If perf (proc 12), re-route event to pb

	call	prf?		; Is current proc a performance?
	jr	nz,.L20		; Jump if not
;
	ld	hl,evbufr
	ld	b,3
	call	putpb		; (Note that perf channel must be 0)
	ret


; * Set up pointers for destination MOB

.L20	di
	ld	e,(ix+dsmst.)	; LS byte of destination MST address
	ld	d,high (mstabs)	; MS byte of all MSTs
	push	de
	pop	iy		; iy now pointing to base of MST
;
	ld	e,(iy+mobadd.)
	ld	d,(iy+mobadd.+1)	; de is mobadd


; * Set up various regs for main loop

	push	ix
	pop	hl
	ld	bc,cptab.
	add	hl,bc		; hl now pointing to Cpitch table
;
	ld	c,0		; c used for counting valid events in loop
	ld	b,1		; If Cpitch control disabled, pretend
	bit	0,(ix+cpdis.)	;   there is only one Cpitch
	jr	nz,.L30		; Jump if disabled
;
	ld	a,(ix+ncp.)
	or	a		; Any Cpitches?
	jr	z,.exit		; Exit if not
	ld	b,a		; There are Cpitches, so keep as loop count


; * Put status byte in MOB and establish event type (NON or not NON).
;   (Result used in main loop)

.L30	ld	a,(evbufr)	; Get status byte
	ld	(de),a		; Put in MOB
	inc	e		; Inc mobadd (100H auto-wrap)
;
	and	0F0H		; Mask out channel nybble
	cp	MI_NON
	ex	af,af'		; Keep Z/NZ condition in f'


; * Main loop: load events to MOB using MIDI running status
;   Seq event in evbufr, hl points to cptab, de = mobadd, b is ncp, c = nvalid

.byt2	push	bc
;
	ld	a,(evbufr+1)	; Get seq note no
	ld	b,(hl)		; Get Cpitch
	call	modpit		; Pitch modifier (Cpitch dis. & pmask handler)
	jr	c,.oor		; Jump if output pitch out of range or masked
;
	ld	(de),a		; Put result pitch in MOB
	inc	e		; Inc mobadd (100H auto-wrap)
;
; NON event needs different vel. handling - branch if reqd
	ex	af,af'		; Recover result of NON test
	jr	z,.byt3n	; Jump if it's a NON event


; * Here for 3rd byte of NOF or Poly-press event

.byt3 	ex	af,af'		; Keep f'
	ld	a,(evbufr+2)	; Get 3rd byte
	ld	(de),a		; Put in MOB
;
	inc	e		; Inc mobadd (100H auto-wrap)
	inc	l		; Move up Cpitch pointer
;
	pop	bc
	inc	c		; Inc valid event count
	djnz	.byt2
;
	jr	.fin		; Transfer finished - tidy up


; * Here for 3rd byte of NON event

.byt3n 	ex	af,af'		; Keep f'
	ld	a,(evbufr+2)	; Seq velocity
	set	3,l		; Point hl at Cpitch velocity
	call	mrgvel		; Merge seq & Cpitch velocities
	ld	(de),a		; Put velocity byte in MOB
	res	3,l		; Point hl at Cpitch table again
;
	inc	e		; Inc mobadd (100H auto-wrap)
	inc	l		; Move up Cpitch pointer
;
	pop	bc
	inc	c		; Inc valid event count
	djnz	.byt2
;
	jr	.fin		; Transfer finished - tidy up


; * Here if a note is out of range ( > 7FH ) after Cpitch offset

.oor	inc	l		; Move up to next Cpitch
	pop	bc
	djnz	.byt2


; * Here when all events put in MOB

.fin	ld	a,c		; Get valid event count
	or	a		; Were there any?
	jr	z,.exit		; Exit if not
;
	sla	a		; valid x 2
	inc	a		; Add 1 for status byte (running status)
	sub	(iy+mobfre.)
	neg
	ld	(iy+mobfre.),a	; mobfre := mobfre - added byte count
	ld	(iy+mobadd.),e	; Update MOB Add pointer
	call	kikmob		; Kick off Tx ints if reqd
;
.exit	ei
	ret


;------------------------------------------------------------------------------
; Pitch modifier
;
; This handles Cpitch disable and pitch masking.
;
; In:	ix pointing to PST
;	a  Sequence pitch
;	b  Cpitch
;
; Out:	C condition if resultant pitch out of range or pitch masked
;	  else NC and:
;	a holding output pitch
;
; /af, bc/
;------------------------------------------------------------------------------

; +++ LATER: PUT PITCH MASKER IN THIS ROUTINE +++

modpit	bit	0,(ix+cpdis.)
	jr	nz,.okex	; If Cpitch ctrl disabled, pass back seq pitch
;
	add	a,b		; Add Cpitch
	jp	m,.mskex	; Jump if out of range ( > 7FH)


; * Exit points

.okex	or	a
	ret

.mskex	scf
	ret


;------------------------------------------------------------------------------
; Merge internal (seq) & external (Cpitch) velocities using velocity ratio
;
; In:	a	Internal velocity
;	(hl)	External velocity
;	ix	Base of PST
;
; Out:	a	Merged velocity
;
; /af/
;------------------------------------------------------------------------------

mrgvel	push	bc
	ld	c,a		; Keep internal vel in c
	ld	a,(ix+velrat.)	; Velocity ratio for this process

; * Jump according to velrat.  (Explicit checks done for speed)

	or	a		; Totally ext ?
	jr	z,.ext
;
	cp	1		; Int/Ext = 25/75 ?
	jr	z,.L25
;
	cp	2		; Int/Ext = 50/50 ?
	jr	z,.L50
;
	cp	3		; Int/Ext = 75/25 ?
	jr	z,.L75


; * Here for totally internal ( velrat >=4 )

	ld	a,c		; Restore internal vel
	pop	bc
	ret


; * Here for totally external

.ext	ld	a,(hl)
	pop	bc
	ret


; * Int/Ext = 25/75.  Note: this loses a bit of precision

.L25	srl	c		; 0.5 x Int
;
	ld	a,(hl)		; Get ext vel
	srl	a		; 0.5 x Ext
	add	a,(hl)		; 1.5 x Ext  (max = 0BEH)
	jr	.mrg		; Merge 0.5 I + 1.5 E


; * Int/Ext = 50/50

.L50	ld	a,(hl)		; Get Ext
	jr	.mrg		; Merge with equal weighting


; * Int/Ext = 75/25.  Note: this loses a bit of precision

.L75	ld	a,c		; Get Int vel
	srl	a		; 0.5 x Int
	add	a,c		; 1.5 x Int
;
	ld	c,(hl)		; Get Ext
	srl	c		; 0.5 x Ext
				; Drop thru to merge 1.5 I + 0.5 E


; * Velocities have been weighted.  Now merge them & return

.mrg	add	a,c		; Int + Ext
	srl	a		; /2 : merged vel now in a (max = 7EH)
	pop	bc
	ret


;------------------------------------------------------------------------------
; Update next event pointer picking up 2 data bytes.
;
; In:	hl	Pointer to start of seq event
;	ix	Base of PST
;
; Out:	c	Second byte of event
;	b	Third byte of event
;	hl      Pointing to start of next event in seq
;	nep	Ditto
;
; /bc, hl/
;------------------------------------------------------------------------------

upnep	inc	hl
	ld	c,(hl)
	inc	hl
	ld	b,(hl)
	inc	hl
;
	bit	0,(ix+sqtyp.)	; Is seq compacted ?
	jr	nz,.L80		; Jump if so
	inc	hl		; If uncompacted skip next byte
;
.L80	ld	(ix+nep.),l	; Update nep in PST
	ld	(ix+nep.+1),h
	ret


;------------------------------------------------------------------------------
; Update next event time ( net := net + bc )
;
; /a/
;------------------------------------------------------------------------------

upnet	ld	a,(ix+net.)
	add	a,c
	ld	(ix+net.),a
;
	ld	a,(ix+net.+1)
	adc	a,b
	ld	(ix+net.+1),a
	ret	nc
;
	inc	(ix+net.+2)
	ret


;-----------------------------------------------------------------------------
; Silent runner (single process)
;
; This is called when the TP align bit is set and the procs have been aligned
; (ie realnfg is reset).  This routine maintains a set of silent event pointers
; (sneps) & event times (snets).   Only events which affect the IET are
; relevant - all others (except EOS) are ignored.  It is only used in running
; seqs, so perf events are also ignored.
;
; In:	ix pointing to base of PST
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

srun_p:

; * Find out if next event is ready for picking up from sequence

	ld	hl,(curtimq+1)	; hl = top word of CT
	ld	e,(ix+snet.+1)
	ld	d,(ix+snet.+2)	; de = top word of SNET
	or	a		; reset carry
	sbc	hl,de		; CT - SNET  (top word)
	ret	c		; Nothing to do if CT < SNET
;
	jr	nz,.L10		; Jump if CT > SNET
	ld	a,(curtimq)	; Top words equal so get LSB
	cp	(ix+snet.)	; CT - SNET  (LSB)
	ret	c		; Nothing to do if CT < SNET


; * Next event IS ready so route it

.L10	ld	e,(ix+snep.)
	ld	d,(ix+snep.+1)	; de now pointing to current event
;
	ld	a,(de)		; Get ID byte of current event
	cp	NOTE		; < 80H ?
	jp	c,.note		; Jump if so (note event)
;
	ld	hl,.evtab	; Sequence event router table
	call	hev_b1j		; Handle event (bank 1 jumps)
	jp	.skip		; If it gets here event is invalid, so skip it


; * Here to skip an event

.skip	ex	de,hl		; Current event pointer to hl
	call	upsnep		; Update snep past this event
	jp	srun_p		; Back to check next event


; * Silent runner: sequence event router table
;   Note that explicit MIDI events are ignored - they don't affect the snet

.evtab	defb	.len+UNDTYP+NCKTYP	; Undescripted table & no Ckey handlers
;
	defb	IETEXN		; IET extender
	defw	.L16bit		; Add 16-bit time to IET
;
	defb	SOS		; Start of seq
	defw	.sos
	defb	EOS		; End of seq
	defw	.eos
;
	defb	GAT_ON		; Gate on
	defw	.L16bit		; Add 16-bit time to IET
	defb	GAT_OF		; Gate off
	defw	.L16bit		; Add 16-bit time to IET
;
.len	equ	($-.evtab-1)/3


;------------------------------------------------------------------------------
; Silent runner: event handlers
;
; Normally these go to srun_p on returning, but in some cases they can return
; directly to run_m
;
; In:	a	ID byte of current event
;	de	Pointer to current event
;	ix	Base of PST
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

; * Note event handling

.note	ex	de,hl		; Current silent event pointer to hl
.L20	call	upsnep		; Update snep getting data in bc
;
; Fast chord handling: check for next event = note and IET = 0
	ld	a,(hl)		; Get ID byte
	cp 	NOTE		; < 80H ?
	jr	nc,.adiet
;
	ld	a,c		; Get IET
	or	a		; IET = 0?
	jr	z,.L20		; If so, loop back to handle new note
;
; Add IET to snet
.adiet	ld	b,0		; 8-bit IET in c only
	call	upsnet		; Update snet := snet + bc
	jp	srun_p		; Back to check next event


; * IET extender or gate event: get 16-bit IET

.L16bit	ex	de,hl		; Current silent event pointer to hl
	call	upsnep		; Update snep getting data in bc
	call	upsnet		; Update snet := snet + bc
	jp	srun_p		; Back to check next event


; * Start of seq.  Special handling if null seq

.sos	ex	de,hl		; Current silent event pointer to hl
	call	upsnep		; Update snep getting data in bc
;
	ld	a,(hl)		; ID byte of next event
	cp	EOS		; Is this a free seq (SOS + EOS)
	jr	z,.fre		; Jump if so
;
	call	snet2sst	; sstim := snet
	call	upsnet		; Update snet := snet + bc
	jp	srun_p		; Back to check next event
;
; Here if free seq.  Killing seq won't stop silent runner, but ...
; ... we can minimise its interference by setting snet := infinity
;
.fre	ld	(ix+snet.+2),0FEH	; FEXXXXH is infinity!
	ret				; Return to run_m


; * End of Seq.  Restart snep.  4/12/87: Added zero dur'n seq check.

.eos	call	rstsnep		; snep := start of seq
	call	cmpssn		; Zero dur'n (sstim = snet) ?
	jp	nz,srun_p	; If not it's OK, so loop back to SOS
	jr	.fre		; Else it's zero dur'n, so treat like free seq


;------------------------------------------------------------------------------
; Update silent next event pointer picking up 2 data bytes.
;
; In:	hl	Pointer to start of seq event
;	ix	Base of PST
;
; Out:	c	Second byte of event
;	b	Third byte of event
;	hl      Pointing to start of next event in seq
;	snep	Ditto
;
; /f, bc, hl/
;------------------------------------------------------------------------------

upsnep	inc	hl
	ld	c,(hl)
	inc	hl
	ld	b,(hl)
	inc	hl
;
	bit	0,(ix+sqtyp.)	; Is seq compacted ?
	jr	nz,.L80		; Jump if so
	inc	hl		; If uncompacted skip next byte
;
.L80	ld	(ix+snep.),l	; Update snep in PST
	ld	(ix+snep.+1),h
	ret


;------------------------------------------------------------------------------
; Update silent next event time ( snet := snet + bc )
;
; /af/
;------------------------------------------------------------------------------

upsnet	ld	a,(ix+snet.)
	add	a,c
	ld	(ix+snet.),a
;
	ld	a,(ix+snet.+1)
	adc	a,b
	ld	(ix+snet.+1),a
	ret	nc
;
	inc	(ix+snet.+2)
	ret


;------------------------------------------------------------------------------
; Zero duration check subroutines
;
; NB: THESE ASSUME THAT IN THE PST DATA, THE START TIMES (sostim/sstim) ARE
;     AFTER THE NEXT EVENT TIMES (net/snet): ie 3 BYTES HIGHER ADDRESS.
;
; In:	ix pointing at PST
;
; Out:	Z if zero duration seq, else NZ
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

; * Main runner: sostim = net?

cmpsn	ld	de,net.
	jr	cmpssn.com


; * Silent runner: sstim = snet?

cmpssn	ld	de,snet.
;
.com	push	ix
	pop	hl
	add	hl,de
	ld	e,l
	ld	d,h		; de pointing at net/snet
	ld	bc,0003H
	add	hl,bc		; hl pointing at sostim/sstim (SEE NOTE ABOVE)
;
	ld	b,3
.loop	ld	a,(de)
	cp	(hl)		; Compare 1 byte
	ret	nz		; NZ return if not equal
	inc	l
	inc	e
	djnz	.loop
;
	xor	a
	ret			; Z return if equal


;////////////////////////////// End of RUN ////////////////////////////////////
