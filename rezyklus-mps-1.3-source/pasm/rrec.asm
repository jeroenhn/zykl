;******************************************************************************
; MPS Source Code.  				Copyright ZYKLUS Ltd 1987
;******************************************************************************
;
; Module: RREC
;
; This module has all routines associated with run-record (RR) mode and some
; which are used by SR mode.  The prefix r or rr is used to distinguish
; routines in this module where applicable.  The prefixes for the 3 sub-states
; of RR mode are r1, r2 & r3.
;
;******************************************************************************
; PRK  27/5/87.  Module started
;******************************************************************************


CURBNK	=	1


; extern	vram, mstabs, ivtab, intret, hldtab, oldtab, ontab
; extern	fltab, cytab, rngtab, roftab, qtab, nontab
; extern	lnbuf, olimbuf, nfbufs, inbuf, prfbuf
; extern	mobufs, evbufi, evbufg, evbufp, evbufr, evbufx, tnofbuf
; extern	strbuf, vars, modeno, mtabptr, ievlen, ievcnt, ibfre, ibadd
; extern	ibrem, icsf, iccnt, tc1, curtim, curtimb, moccnt, rqlev, rqcnt
; extern	btsiz, bsizcnt, mtocnt, flocnt, nbeats, btcnt
; extern	beepcnt, whsf, whcnt, whact, memima, ancoima, crsima
; extern	pbfre, pbadd, pbrem, nheld, grpno, ktrig, styp
; extern	cnfptr, varslen, stktop, dfocnt, dfofg, entfre

; extern	procno., pupfg., sqno., sqtyp., sospt., knote., rmode., dschn.
; extern	dsmst., velrat., plfg., state., uffg., nep., net., snep., snet.
; extern	ncp., tnote., nbmsb., nbfre., nbfrl., nbfen., nbprv., nbrem.
; extern	cptab., mutfg., pit., pot., sostim., sqdur.
; extern 	mobfre., tisfg., mobadd., mobrem., siod., sioc.

; extern	sflcnt, cupfg, kbnkno, lncnt, scnep, scnet, delta
; extern	tmpcp, msta, mstb, mstc, mstd, btfg, running, curtimq
; extern	olimcnt, noncnt, punfgs, scrafg, lep, let, nonadr
; extern	tmpdur, lngest, redyfg

; extern	cksrce, curtem, curtp, sixtab, ends

; extern	ixpst, scan_p, rr2sr, getibev, ungibev
; extern	putmobe, cledofl, cledon, setcled, dmpnb_m, dmpnb_p
; extern	nulcpt, rstnep, cur2net, net2st, cur2st, fkill_p, qntise
; extern	settem,	cwdis, clrdis, dischr, disstr, dismes, disdec, disdec2
; extern	gethdrp, fract96, ldiv, modulo, ctrans
; extern	cartnp, wtenter, tmpstop, getblkp, cledof, cursor_off
; extern	cmp24r, gtdur_p, setqtim, mrun_p, nbrun_p
; extern	rst_p, rstctrs, wrsglob, scan_m, zpram_m
; extern	setwhsf, ancout, rseqfre, scrafre
; extern	hev_b1j, hev_b1c, getsosa, getsopa, enaclk, disaclk
; extern	do12, do13, getqptr, ld3, sub24
; extern	cdismes, dwent, lbeep
; extern	tprst?, tpaln?, thru?

; Graham's variables & routines:
; extern	curtrk, curseq, sdu_free, open_lenp, sdulen, tmpend
; extern 	bt_res, num_bt, bar_len, frc_bt, scra_tim, scra_len, scra_end
; extern	tim_dsp, mem_dsp, open_seq, tim_calc_i,	src_prc_001c, re_mes
; extern	filz, filz3

; global	rr, rltp, setact, lng2st, rini_m
; global	znoncnt, movifuc, endrec
; global	chkrstn, rstn_p, rstn_m, calcfre, iniscra
; global	recnon, recnof, recshrt, reclng
; global	dfrecon, dfof, chkdfof, setctrs, btdis, chkbt
; global	disful


;***********************  RR MODE INITIALISATION  *****************************

;------------------------------------------------------------------------------
; RR mode re-entry point
;
; Entry: seq opened & curtrk set up
;------------------------------------------------------------------------------

rrrent	call	rini_m		; Init 12 procs/PSTs etc for RR mode: sospt,
				;   rmode, sqdur, Ckey LEDs, etc
;
	ld	a,(curtrk)
	call	ixpst
	call	tpaln?		; TP aln# set?
	jr	nz,rr10		; Jump if so
;
; TP aln# not set
	call	chkrstn		; aln# & rst# dependent restart - NO RQ
	jr	rr20
;
; TP aln# set
rr10	call	lng2st 		; Set RE sostim := sostim of longest active seq
	jr	rr20


;------------------------------------------------------------------------------
; RR mode entry point from SR
; Note that sostims are not changed here
;------------------------------------------------------------------------------

rr 	call	rini_m		; Init 12 procs/PSTs etc for RR mode: sospt,
				;   rmode, sqdur, Ckey LEDs, etc


; * Set up RR display & do time calculations

rr20	call	rrdiss		; Display RR mode static info
	call	mem_dsp		; Display memory % free
	call	rrdistm		; Display tempo (RR version)
	xor	a		; Flag to tim_calc_i that it's a seq
	call_bank	tim_calc_i,1	; Calculate static time variables
	ld	de,curtim
	call_bank	tim_dsp,1	; Display bar/beat/fract (Also calls tim_calc)


; * Set memory variables, process states, timing, etc
;   NB: the order of calling these routines is important

	call	scan_m		; Scan all active procs
	call	setctrs		; Set up all MC counters
;
	ld	a,1
	call	setwhsf


; * Init RE process

	ld	a,(curtrk)
	call	ixpst		; Point ix at RE PST
	call	setact		; RE seq to normal active state (default)
	call	rseqfre		; Is RE seq free?
	jr	nc,.nfre	; Jump if not
;
; Here if RE seq is free
	xor	a
	ld	(ix+state.),a	; RE seq free, so don't let it run
	ld	(scrafg),a
	ld	(punfgs),a	; Disable punch points on free seq
	jr	.L40
;
; Here if RE seq not free.  Set punfgs if punch pts are set (ie pit <> FFXXXXH)
.nfre	ld	a,1
	ld	(scrafg),a
	ld	a,3
	ld	(punfgs),a	; Default: punch points set & enabled
;
	ld	a,(ix+pit.+2)	; Top byte of pit
	cp	0FFH		; If <> FF, punch points are set
	jr	nz,.L40		; Jump if they are set
;
	xor	a
	ld	(punfgs),a	; Flag that punch points are not set


; * Start clock

.L40 	call	enaclk		; Enable clock
	jr	r1


;***************************  RR STATE 1  *************************************

r1:	ld	a,(curtrk)
	call	ixpst		; Point ix at RE PST


; * Check for & handle free seq case

	ld	a,(scrafg)
	or	a
	jr	nz,.L10		; Jump if not free seq
;
	call	tpaln?		; TP aln# set?
	call	z,cur2st	; If aln# not set, set sostim := curtim
	ei
	jr	.L20


; * Check for & handle punch-in

.L10	ld	a,(punfgs)
	bit	1,a		; Punch points enabled?
	jr	z,.L20		; Jump if not
;
	call	cmppun		; Compare curtim with pit & pot - between?
	jp	nc,r1_r2	; If so, link to r2 state


; * Event handling

.L20	call	getibev
	jr	c,.L40		; Jump if no events ready
;
	ex	de,hl		; Input event pointer to de
	ld	hl,r1tabj	; r1 state router table for jumps
	call	hev_b1j		; Handle event (bank 1 jumps)
;
	ld	hl,r1tabc	; r1 state router table for calls
	call	hev_b1c		; Handle event (bank 1 calls)
	ei			; Event recorders may disable ints


; * Run all active procs & handle beat transition display ("PUNCH" etc)

.L40	call	rrun_m
	call	chkbt		; If beat trans, update bar/beat & % memory
	call	nz,dfpunon	; If beat trans, display flash "PUNCH" on
	call	chkdfof		; Check for & handle display flash off
	jr	r1


;------------------------------------------------------------------------------
; Run Record state 1 event router tables
;------------------------------------------------------------------------------

; * Jumps

r1tabj	defb	.len+UNDTYP+NCKTYP	; Undescripted & no Ckey handlers
;
	defb	MI_NON		; Note-on  (Note: NOFs ignored in state 1)
	defw	r1xev		; r1 state external (MIDI/gate) event handler
;
	defb	MI_CM		; Controller/mode
	defw	r1xev
;
	defb	MI_PB		; Pitch-bend
	defw	r1xev
;
	defb	MI_PRG		; MIDI program change
	defw	r1xev
;
	defb	CF_ON		; Control footswitch on ...
	defw	r1xev
;
	defb	ENT_P		; Enter key press
	defw	r1entp
;
	defb	ENF_ON		; Enter footswitch on
	defw	r1entp
;
	defb	RS_P		; Run/Stop key press
	defw	rr2sr		; Basically: link to SR mode
;
	defb	RSF_ON		; Run/Stop footswitch
	defw	rr2sr		; Basically: link to SR mode
;
	defb	MI_STOP		; MIDI Stop command
	defw	rr2sr		; Basically: link to SR mode
;
	defb	RE_P		; Rec/Edit key press
	defw	r1_r3		; Link to r3 state
;
	defb	CARTNP		; Warning from int code that cart is selected
	defw	cartnp		;   but no cartridge is present
;
.len	equ	($-r1tabj-1)/3


; * Calls

r1tabc	defb	.len+UNDTYP	; Undescripted type table
;
	defw	r1ckp		; Ckey press
	defw	0000H		; Ignore Ckey releases
;
	defb	WHINC		; Wheel increment
	defw	rrwhinc
;
	defb	WHDEC		; Wheel decrement
	defw	rrwhdec
;
	defb	LTPSPE		; Low TP specifier
	defw	rltp
;
.len	equ	($-r1tabc-5)/3


;------------------------------------------------------------------------------
; r1 state Ckey press handler
;------------------------------------------------------------------------------

r1ckp	ld	a,(de)		; Get Ckey ID code
	sub	CKEY_P		; Convert to proc no 0 - 11
	call	ixpst
;
	ld	a,(curtrk)
	cp	(ix+procno.)	; Is this the RE proc Ckey?
	jr	nz,.L50		; Jump if not


; * Here if it's the RE Ckey

	call	chkrstn		; TP aln# & rst# dependent restart - NO RQ
	ld	a,(scrafg)
	or	a
	call	nz,setact	; If monitoring RE proc, set it active
	ret			; (Reqd in single-shot case)


; * Here if not the RE proc

.L50	call	toglmon		; Toggle monitoring
	ret


;------------------------------------------------------------------------------
; RR State 1 external event handler
;
; This is called in state r1 when certain MIDI or Control Footswich ( = gate )
; events are received.  If punch points are enabled, all such events are
; ignored.  If punch points not enabled, recording starts on receiving any of
; these events.  In this case the event is first put back ("ungot") into the
; input buffer so that it will be picked up in the normal manner in state r2.
; Control then jumps to the r1_r2 state link.
;------------------------------------------------------------------------------

r1xev	ld	a,(punfgs)
	or	a		; Punch points set?
	jp	nz,r1		; Ignore event if so - return to r1
;
	call	ungibev		; "Unget" event
	jr	r1_r2


;------------------------------------------------------------------------------
; RR state 1 ENTER Press event handler
;
; This is very similar to the external event handler - ie if punch points not
; enabled, start recording (goto r2 state).  The only difference is that the
; ENTER key event is not put back in the ib.
;------------------------------------------------------------------------------

r1entp	ld	a,(punfgs)
	or	a		; Punch points set?
	jp	nz,r1		; Ignore ENTER press if so - return to r1
;
; ... drops thru into r1_r2


;------------------------------------------------------------------------------
; RR state link: r1 to r2
;
; Control passes here from the r1 state if:
; 1. Punch points are enabled & we are between them ( ie >= pit and < pot )
; 2. Punch points are not enabled & a MIDI event (except NOF) or ENTER press
;    has been received.
;
; In:	ix pointing to base of RE PST
;------------------------------------------------------------------------------

r1_r2	call	dfof		; Switch off flashing "PUNCH"
	call	znoncnt		; Zero the notes-on count
;
	ld	a,(scrafg)
	or	a		; Free seq?
	jr	nz,.nfre


; * Here if free seq: init for recording direct to it

	call	chkrstn		; TP aln# & rst# dependent restart
	call	iniseq		; Init RE seq for recording
	jp	r2


; * Here if seq not free: use scratch seq

.nfre	ld	(ix+mutfg.),1	; Mute RE seq
	call	iniscra		; Init scratch seq for recording

; ... drops through into r2


;**********************  RR STATE 2  (RECORDING)  *****************************

r2	ld	a,(curtrk)
	call	ixpst		; Point ix at RE PST for cmppun


; * Check for & handle punch-out

	ld	a,(punfgs)
	or	a		; Punch points set or enabled?
	jr	z,.loop		; Jump if not
;
	call	cmppun		; Compare curtim with pit & pot - between?
	jp	c,r2_r1		; If not, punch-out reached, so check for
				;   replace & go back to r1.


; * Event handling.  NB: Loops round this till ib is empty so that event
;   handling takes priority over calling the runner

.loop	ld	a,(curtrk)
	call	ixpst		; Point ix at RE PST before event handling
	call	getibev
	jr	c,.L40		; Jump if no events ready
;
	ex	de,hl		; Input event pointer to de
	ld	hl,r2tabj	; r2 state router table for jumps
	call	hev_b1j		; Handle event (bank 1 jumps)
;
	ld	hl,r2tabc	; r2 state router table for calls
	call	hev_b1c		; Handle event (bank 1 calls)
	ei			; Event recorders may disable ints
	jr	.loop


; * Run all active procs & handle beat transition display ("REC" etc)

.L40	call	rrun_m
	call	chkbt		; If beat trans, update bar/beat & % memory
	call	nz,dfrecon	; If beat trans, display flash "REC" on
	call	chkdfof		; Check for & handle display flash off
	jr	r2


;------------------------------------------------------------------------------
; Run Record state 2 event router tables
;------------------------------------------------------------------------------

; * Jumps

r2tabj	defb	.len+UNDTYP+NCKTYP	; Undescripted & no Ckey handlers
;
	defb	ENT_P		; Enter key press
	defw	r2_r3
;
	defb	ENF_ON		; Enter footswitch on
	defw	r2_r3
;
	defb	RE_P		; Rec/Edit key press
	defw	r2_r3		; Link to r3 state
;
	defb	RS_P		; Run/Stop key press
	defw	r2stop		; Basically: link to SR mode
;
	defb	RSF_ON		; Run/Stop footswitch
	defw	r2stop		; Basically: link to SR mode
;
	defb	MI_STOP		; MIDI Stop command
	defw	r2stop		; Basically: link to SR mode
;
	defb	CARTNP		; Warning from int code that cart is selected
	defw	cartnp		;   but no cartridge is present
;
.len	equ	($-r2tabj-1)/3


; * Calls

r2tabc	defb	.len+UNDTYP	; Undescripted type table
;
	defw	r2ckp		; Ckey press
	defw	0000H		; Ignore Ckey releases
;
	defb	MI_NON		; Note-on
	defw	recnon
;
	defb	MI_NOF		; Note-off
	defw	recnof
;
	defb	MI_PPR		; Poly-pressure
	defw	recmi3		; 3-byte MIDI event
;
	defb	MI_CM		; Controller/mode
	defw	recmi3		; 3-byte MIDI
;
	defb	MI_PB		; Pitch-bend
	defw	recmi3		; 3-byte MIDI
;
	defb	MI_PRG		; MIDI program change
	defw	recmi2		; 2-byte MIDI event
;
	defb	MI_CPR		; MIDI channel pressure
	defw	recmi2		; 2-byte MIDI
;
	defb	CF_ON		; Control footswitch on ...
	defw	recgon		;   ... used to record Gate On event
;
	defb	CF_OF		; Control footswitch off ...
	defw	recgof		;   ... used to record Gate Off event
;
	defb	WHINC		; Wheel increment
	defw	rrwhinc
;
	defb	WHDEC		; Wheel decrement
	defw	rrwhdec
;
	defb	LTPSPE		; Low TP specifier
	defw	rltp
;
.len	equ	($-r2tabc-5)/3


;------------------------------------------------------------------------------
; r2 state Ckey press handler
;------------------------------------------------------------------------------

r2ckp	ld	a,(de)		; Get Ckey ID code
	sub	CKEY_P		; Convert to proc no 0 - 11
	call	ixpst
;
	ld	a,(curtrk)
	cp	(ix+procno.)	; Is this the RE proc Ckey?
	jr	nz,.L50		; Jump if not


; * Here when RE Ckey pressed: if recording direct to RE seq, allow re-try
; Note 17/10/87.  Calculates sdu_free in iniseq.

	ld	a,(scrafg)
	or	a
	ret	nz		; If using scratch seq, ignore event
;
	call	clnnofs		; Clean up NOFs in case notes held
 	call	disaclk		; Disable clock
	call	iniseq
	pop	af
	pop	af		; Clear ret'n addresses from stack
	jp	rrrent		; Go back to rr re-entry point for "re-try"


; * Here if not the RE proc

.L50	call	toglmon		; Toggle monitoring
	ret


;------------------------------------------------------------------------------
; r2 state - recording terminated by auto punch-out: link back to r1
;------------------------------------------------------------------------------

r2_r1	call	endrpl		; Fix EOS then handle replace (endrec + chkrpl)
 	call	enaclk		; Enable clock
	jp	r1


;------------------------------------------------------------------------------
; r2 state - recording terminated by ENTER: link back to rrrent
;------------------------------------------------------------------------------
;
; !!! 10/10/87  Enter now treated like RE
;
; r2rent call	endrec	  	; Fix/qua--------------------------------------------
;
; !!! 10/10/87  Enter now treated like RE
;
; r2rent call	endrec	  	; Fix/quantise EOS marker, etc
;	call	chkrpl		; Check/prompt for replace action
;	jp	rrrent
;
;
;------------------------------------------------------------------------------
; r2 state STOP key event handler: link to SR mode
;------------------------------------------------------------------------------

r2stop	call	endrpl		; Fix EOS then handle replace (endrec + chkrpl)
	jp	rr2sr


;------------------------------------------------------------------------------
; r1 & r2 states REC key event handler: links to r3 state
;------------------------------------------------------------------------------

r2_r3	call	endrpl		; Fix EOS then handle replace (endrec + chkrpl)
r1_r3	call_bank	re_mes,2	; Display main RE messsage (select seq)
	jr	r3		; Go to main r3 loop


;*************  RR STATE 3  (WAITING FOR RESELECT OF RE SEQ) ******************

;------------------------------------------------------------------------------
; RR state 3: main loop
;------------------------------------------------------------------------------

r3: 	call	enaclk		; Enable clock (see r3_rent below)
;
	ld	a,(curtrk)
	call	ixpst		; Point ix at RE PST before event handling
	call	getibev
	jr	c,.L40		; Jump if no events ready
;
	ex	de,hl		; Input event pointer to de
	ld	hl,r3tabj	; r3 state router table for jumps
	call	hev_b1j		; Handle event (bank 1 jumps)


; * Run all active procs.

.L40	call	rrun_m
	jr	r3


; * Compression subroutine

endrpl	call	endrec		; Fix/Quantise EOS marker
	call	chkrpl		; Check for/handle replace
	ret


;------------------------------------------------------------------------------
; r3 state event router table: jumps only
;------------------------------------------------------------------------------

r3tabj	defb	.len+UNDTYP	; Undescripted type table
;
	defw	r3_rent		; Ckey press: re-entry to RR with new RE seq
	defw	0000H		; Ckey release: ignore
;
	defb	RS_P		; Run/Stop key press
	defw	rr2sr		; Link to SR mode
;
	defb	RSF_ON		; Run/Stop footswitch
	defw	rr2sr		; Link to SR mode
;
	defb	MI_STOP		; MIDI Stop command
	defw	rr2sr		; Link to SR mode
;
	defb	CARTNP		; Warning from int code that cart is selected
	defw	cartnp		;   but no cartridge is present
;
.len	equ	($-r3tabj-5)/3


;------------------------------------------------------------------------------
; RR mode re-entry link
;
; Control passes here from r3 when a Ckey is pressed.  Basically this causes a
; new RE seq to be opened and re-enters RR mode as if from SR mode.  Note that
; errors cause control to return to r3 with no action.
;
; In:	evbufg holding Ckey ID code (pointed to by de)
;------------------------------------------------------------------------------

r3_rent	ld	a,(de)		; Get Ckey ID code
	sub	CKEY_P		; Convert to proc no 0 - 11
	call	ixpst
;
	call	thru?		; Is new seq Thru ?
	jr	z,r3		; Return to r3 if so - no action
;
	push	af
	call	tmpstop		; Switch off all notes & stop clock
				; IS THIS BEST?  BETTER TO LEAVE RUNNING?
	pop	af
	call_bank	open_seq,2	; Close current RE seq & open new
	jr	c,r3		; Return to r3 if protected - can't open
;
	ld	a,(ix+procno.)
	ld	(curtrk),a
	jp	rrrent		; Back to re-enter rr with new RE seq


;*********************** INITIALISATION SUBROUTINES ***************************

;------------------------------------------------------------------------------
; Record modes process/PST initialisation
;
; This does various init & set-up reqd for RR & SR modes.  For all 12 seqs it
; does the following:
; 1. Get SOS address from seq index tab & put in PST: (ix+sospt.)
; 2. Get rmode from config & put in PST
; 3. Update seq duration (ix+sqdur.)
; 4. Set state of all 12 Control key LEDs.
; 5. Set state of 3 TP LEDs: rq#, rst#, aln#
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

rini_m	ld	hl,rini_p
	call	do12		; Do rini_p for procs 0 - 11


; * Rest of rini_m: LED setting

.rest	ld	a,(curtrk)	;
	call	cledofl		; Ckey LED for RE proc always flashes
;
	ld	a,(curtp)
	and	00000111B	; Isolate rq#, rst# & aln#
	cpl			; Invert to get LED states
	ld	(ontab+2),a
	out	(ledbk2),a
	ret


;------------------------------------------------------------------------------
; RR mode init: 1 process.  Called from rini_m above (using do12).
;------------------------------------------------------------------------------

rini_p:

; * Get SOS pointer from Seq Index Table

	ld	e,(ix+sqno.)
	ld	d,0
	sla	e		; 2 x sqno
	sla	e		; 4 x sqno (May be > 255)
	rl	d
	ld	hl,sixtab
	add	hl,de		; hl now pointing to seq index table entry
;
	ld	a,(hl)
	ld	(ix+sospt.),a
	ld	(ix+nep.),a
	inc	hl
	ld	a,(hl)
	ld	(ix+sospt.+1),a
	ld	(ix+nep.+1),a


; * Get rmode from position data block in current config

	ld	a,(ix+procno.)
	call	getblkp		; Get pointer to position block (using cnfptr)
	inc	hl		; Move up to rmode byte
	ld	a,(hl)
	and	00000011B	; Isolate rmode bits
	ld	(ix+rmode.),a


; * Update seq duration

	call	gtdur_p


; * Set Ckey LED on or off

	bit	0,(ix+plfg.)
	jr	z,.off
;
	ld	a,(ix+procno.)
	call	cledon
	ret
;
.off	ld	a,(ix+procno.)
	call	cledof
	ret


;------------------------------------------------------------------------------
; Set current sostim := sostim of longest active seq
;
; This is called from various places if TP align is set in order to sync up a
; new seq with the longest currently "active" seq.  In this context "active"
; means the plfg is set - so it includes SS seqs which have run out.
; If no seqs apart from the current one are active it sets sostim := curtim
; (but I don't think this condition occurs - does it?)
;
; In:	ix pointing to PST for current seq (one to update)
;
; Out:	(ix+sostim.) := longest, and (ix+plfg.) set.
;
; Ints:	DI + EI (cur2st)
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

lng2st	push	ix


; * Initialisation

	call	cur2st		; Set sostim := curtim as default
	ei
;
	ld	hl,tmpdur
	call	filz3		; tmpdur := 000000H
;
	ld	(ix+plfg.),0	; Temporarily pretend current proc is off


; * Loop through processes searching for longest

	ld	a,0FFH		; lngest is proc number (0 - 11) of longest seq
	ld	(lngest),a	; Value FF means none active found
;
	ld	hl,fndlng
	call	do12


; * Check for/handle none active case

	ld	a,(lngest)
	cp	0FFH		; Any active seqs?
	jr	nz,.L60		; Jump if so
;
; None active, so leave sostim = curtim
	pop	ix		; Recover ix for current process
	ld	(ix+plfg.),1	; Set plfg again
	ret


; * Get sostim of longest seq (if this is current seq, leaves sostim = curtim)

.L60	call	ixpst		; Get ix for longest seq
	push	ix
	pop	hl
	ld	de,sostim.
	add	hl,de		; hl pointing to sostim of longest
	ex	de,hl
;
	pop	ix		; Recover ix for current seq
	push	ix
	pop	hl
	ld	bc,sostim.
	add	hl,bc
	ex	de,hl		; de now pointing to sostim of current seq
	call	ld3		; Transfer sostim
;
	ld	(ix+plfg.),1	; Set plfg for current proc
	ret


;------------------------------------------------------------------------------
; Find longest of currently active seqs
;
; This is the code for a single process.  It is executed for procs 0 - 11
; using do12 called from lng2st above.
;------------------------------------------------------------------------------

fndlng	bit	0,(ix+plfg.)
	ret	z
;
	ld	a,(lngest)
	cp	0FFH		; Any active seqs detected already?
	jr	z,.keep		; If not, keep data on this one


; * Here to compare duration of this seq with other active

.cmp	ld	d,(ix+sqdur.)
	ld	c,(ix+sqdur.+1)
	ld	b,(ix+sqdur.+2)
	ld	hl,tmpdur+2
	call	cmp24r		; tmpdur - sqdur
	ret	nc		; If this seq is shorter or equal, ignore


; * This seq is longer so keep data on it

.keep	ld	a,(ix+procno.)	; Keep number of this process
	ld	(lngest),a
	call	.gtdur		; Get seq duration to tmpdur
	ret


;-------------- LOCAL SUBROUTINE -------------------
; Get seq duration in tmpdur.  In: ix pointing to PST

.gtdur	ld	a,(ix+sqdur.)
  	ld	(tmpdur),a
	ld	a,(ix+sqdur.+1)
  	ld	(tmpdur+1),a
	ld	a,(ix+sqdur.+2)
  	ld	(tmpdur+2),a
	ret


;------------------------------------------------------------------------------
; Display RR mode static info
;
; This displays the display field headings plus seq no, qlevel & beat size.
;
; /af, b, hl/
;------------------------------------------------------------------------------

rrdiss	call	cursor_off

; * Display headings

	ld	hl,rrh1@	; RR mode headings: line 1
	call	cdismes		; Clear & display
	ld	hl,rrh2@	; RR mode headings: line 2
	call	dismes


; * Seq No

	ld	a,DLIN1+3	; Cursor pos'n
	call	cwdis
;
	ld	a,(curseq)
	inc	a
	call	disdec		; Display in decimal


; * Qlevel

	ld	a,DLIN2+10	; Cursor pos'n
	call	cwdis
;
	ld	a,(curseq)
	call	gethdrp		; Get pointer to seq header
	ld	de,5
	add	hl,de
	ld	a,(hl)		; Get qlevel in clock pulses
	call	fract96		; Convert to fraction
	call	disdec2


; * Beat size ( = TS denominator = metronome unit )

	ld	a,(bt_res)	; Current beat size in clock pulses
	ld	hl,.ttab
	call	ctrans		; Translate to H/Q/E form
	jr	nc,.L80
	ld	a," "		; If invalid value, display a space
;
.L80	ld	c,a
	ld	a,DLIN1+31	; Cursor pos'n
	call	dischr
	ret


; * Time sig transl'n table (translates btsiz to displayable "2", "4" or "8")

.ttab	defb	.len
;
	defb	192
	defb	"2"
;
	defb	96
	defb	"4"
;
	defb	48
	defb	"8"
;
.len	equ	($-.ttab-1)/2


; * Display heading messages

rrh1@	defb	DLIN1		; Cursor pos'n: line 1
	defb	.len
	defb	"Seq    |Qnt |Bar      |Bt size  |"
.len	equ	$ - rrh1@ - 2


rrh2@	defb	DLIN2		; Cursor pos'n: line 2
	defb	.len
	defb	"Mem   %|1/  |Bt   : 01|Tempo    |"
.len	equ	$ - rrh2@ - 2


;------------------------------------------------------------------------------
; Set Master Clock counters
;
; This uses variables of Graham's to set up the Master Clock counters.  It
; handles static values and current state as follows:
; 1.  STATIC:	btsiz := bt_res
; 2.  STATIC:	nbeats := bar_len / btsiz
; 3.  CURRENT:	btcnt := nbeats - num_bt
; 4.  CURRENT:  bsizcnt := btsiz - frc_bt  ???
; 5.  CURRENT:  moccnt := [(bsizcnt - 1) MOD 4] + 1
; 6.  CURRENT:  rqcnt := [(bsizcnt - 1) MOD rqlev] + 1
; 7.  CURRENT:  Call setq_m: Set 12 x qtab counters
;
; The static variables are derived from Graham's routine tim_calc_i.  Most of
; the current values are relative to sostim on the RE seq.  The basic values
; are derived from routine tim_calc (within tim_dsp).  See setq_m below for
; details of qcnt calculation.
;
; /af, bc, de, hl, ix/
;------------------------------------------------------------------------------

setctrs:

; * Set up beat size & beats in bar from SR variables

	ld	a,(bt_res)
	ld	(btsiz),a	; Beat size in clock pulses (48/96/192)
;
	ld	c,a
	ld	b,0		; 15-bit divisor in bc
	ld	de,(bar_len)	; Bar length in clock pulses
	ld	l,0		; Make it 24-bit dividend in lde
	call	ldiv		; Bar len / bt size.
	ld	a,e		; Get result (quotient) of divide
	ld	(nbeats),a	; No of beats in bar


; * Set up beat of bar downcounter (btcnt) from SR beat number value

	ld	a,(nbeats)
	inc	a
	ld	hl,num_bt	; Current beat of bar: 0 - 31
	sub	(hl)
	ld	(btcnt),a	; Beat cowncounter: 32 - 1


; * Set bsizcnt for current fraction of beat

	ld	a,(btsiz)
	ld	hl,frc_bt
	sub	(hl)
	ld	(bsizcnt),a	; bsizcnt := btsiz - frc_bt


; * Align moccnt with fraction of beat

	dec	a
	ld	b,a		; Keep bsizcnt - 1
;
	and	00000011B	; (bsizcnt - 1) mod 4
	inc	a		; a = [(bsizcnt - 1) mod 4] + 1
	ld	(moccnt),a


; * Align rqcnt with fraction of beat

	ld	a,(rqlev)
	ld	d,a
	ld	a,b		; bsizcnt - 1
	call	modulo		; Get (bsizcnt - 1) mod rqlev
	inc	e
	ld	a,e		; a = [(bsizcnt - 1) mod rqlev] + 1
	ld	(rqcnt),a


; * Set up qtab counters based on curtim - sostim for all procs

	call	setq_m
	ret


;------------------------------------------------------------------------------
; Set up qtab counters: all 12 processes
;
; This calls setq_p for procs 0 - 11.
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

setq_m	ld	hl,setq_p
	jp	do12


;------------------------------------------------------------------------------
; Set up qtab counters: single process
;
; The qtab counter for the current process is set as:
;
;	qcnt  :=  qlev - [(curtim-sostim-1) MOD qlev]
;
; This also resets the qflag.
;
; In:	ix pointing to PST
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

setq_p:

; * Get (curtim - sostim - 1) and first do a MOD 192 division

	ld	hl,(curtim)
	ld	e,(ix+sostim.)
	ld	d,(ix+sostim.+1)
	scf			; -1
	sbc	hl,de
	ex	de,hl		; Lower 16 bits of difference in de
;
	ld	a,(curtim+2)
	ld	l,(ix+sostim.+2)
	sbc	a,l
	jr	nc,.L20		; Jump unless negative (curtim = sostim case)
;
; Handle curtim = sostim case.  Use 191 to simulate -1
	ld	l,191		; -1 + 192
	jr	.L40
;
; Normal case
.L20	ld	l,a		; 24-bit difference now in lde (curtim-sost-1)
	ld	bc,192
	call	ldiv		; Get modulo (ret'd in l)


; * Get	MOD qlev, inc it and keep as qcnt

.L40	ld	a,l		; MOD 192 to a
	call	getqptr		; Get qtab pointer for this proc
	inc	l
	inc	l		; Up to qflag
	ld	(hl),0		; qflag := 0
	dec	l		; Back down to qlev
	ld	d,(hl)		; qlev now in d
	call	 modulo		; MOD qlev (ret'd in e)
;
	ld	a,(hl)		; Get qlev again
	sub	e		; qlev - [(curtim-sostim-1) MOD qlev]
	dec	l
	ld	(hl),a		; This is qcnt
	ret


;------------------------------------------------------------------------------
; Set notes-on count := 0
;
; /af/
;------------------------------------------------------------------------------

znoncnt	xor	a
	ld	(noncnt),a	; In case notes held in re-entrant case
	ret


;------------------------------------------------------------------------------
; Init RE seq for recording
;
; This is called when the RE seq is free & has to be initialised for recording.
; It does the followuing:
; 1. Set lep := sospt
; 2. Create null seq at lep (Should be null in any case, but just to be sure!)
; 3. Point tmpend at end of EOS event
; 4. Init seq length := 2 SDUs
; 5. Calculate sdu_free from tmpend, etc
; 6. Set let := sostim
;
; In:	ix pointing to base of PST for RE seq
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

iniseq	ld	l,(ix+sospt.)
	ld	h,(ix+sospt.+1)
	ld	(lep),hl	; Point lep at start of seq
;
	call	nulseq		; Create null seq (SOS + EOS), ret'ning end ptr
	ld	(tmpend),hl	; Keep end ptr
;
	ld	hl,(open_lenp)
	ld	(hl),2
	inc	hl
	ld	(hl),0
;
	call	calcfre		; Calculate NVRAM freespace (sdu_free)


; * Set let := sostim

	ld	hl,let
;
	ld	a,(ix+sostim.)
	ld	(hl),a
	inc	l
;
	ld	a,(ix+sostim.+1)
	ld	(hl),a
	inc	l
;
	ld	a,(ix+sostim.+2)
	ld	(hl),a
	ret


;------------------------------------------------------------------------------
; Init scratch seq for recording
;
; This is called when the scratch seq has to be initialised for recording.
; It does the following:
; 1. Pick up tmpend (end of RE seq) - scratch seq starts at next location
; 2. Set lep to this location
; 3. Create null seq (SOS + EOS) at lep
; 4. Point scra_end at end of EOS event
; 5. Init scra_len := 2
; 6. Calculate sdu_free and subtract 2 to allow for scratch events
; 7. Set let := scra_tim := curtim
;
; In:	ix pointing to base of PST for RE seq
;
; Ints:	DI + EI
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

iniscra:

; * Stages 1 - 6: pointers/counts/etc

	ld	hl,(tmpend)	; End of RE seq
	inc	hl		; Scratch seq to start in next location
	ld	(lep),hl	; Point lep at this addr
;
	call	nulseq		; Create null seq (SOS + EOS), ret'ning end ptr
	ld	(scra_end),hl	; Keep end ptr
;
	ld	hl,2
	ld	(scra_len),hl	; Ini length of scratch seq := 2
;
	call	calcfre		; Calculate NVRAM freespace (sdu_free)
	ld	hl,(sdu_free)
	dec	hl
	dec	hl		; Real freespace is 2 less due to scratch evts
	ld	(sdu_free),hl


; * Stage 7: Time values

	di
	ld	hl,curtim
	ld	de,let
	call	ld3		; let := curtim
;
	ld	hl,curtim
	ld	de,scra_tim
	call	ld3		; First stage: scra_tim := curtim
;
	push	ix
	pop	hl
	ld	de,sostim.
	add	hl,de
	ex	de,hl		; de now pointing to RE sostim
	ld	hl,scra_tim
	call	sub24		; scra_tim := curtim - RE sostim
	ei
	ret


;------------------------------------------------------------------------------
; Create null seq (SOS + EOS) at specified address
;
; In:	hl pointing to seq start address
;
; Out:	hl pointing to end of EOS event
;
; /a, hl/
;------------------------------------------------------------------------------

nulseq	ld	(hl),SOS
	call	filz		; Put zeroes in 2 IET bytes, moving hl
	call	movifuc
;
.L40	ld	(hl),EOS
	ld	a,1
	call	movptr		; Move pointer forward by 1 SDU
	dec	hl
	ret

;------------------------------------------------------------------------------
; Calculate sdu_free
;
; This gets the start address of the data which has been pushed up to the top
; of NVRAM.  It then subtracts tmpend+1 and divides by sdulen to get the
; freespace in SDUs.
; To get the start address of the high RAM data, it is necessary to pick up
; the address from sixtab for pixtab.  Note that perfs come before seqs in the
; main NVRAM data area.
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

calcfre	ld	a,(modeno)
	bit	2,a		; Perf mode?
	jr	nz,.prf		; Jump if so


; * Get start addr of data at top of NVRAM
; Here if recording to seq
	ld	hl,ends		; Default addr: top of seq data area
	ld	a,(curseq)
	inc	a		; We want addr of NEXT seq
	cp	99
	call	c,getsosa	; If next seq no <= 98, get its start addr.
	jr	.calc
;
; Here if recording to perf
.prf	ld	hl,(sixtab)	; Default addr: start of first seq
	ld	a,(curseq)	; Perf number
	inc	a		; Start of NEXT perf
	cp	12
	call	c,getsopa	; If next perf no <= 11, get its start addr.


; * Do calculation

.calc	ex	de,hl		; Start of high addr seq/perf to hl
	ld	de,(tmpend)
	scf			; Effectively add 1 to tmpend
	sbc	hl,de
	ex	de,hl
	ld	l,0		; lde now holds freespace in bytes
;
	ld	a,(sdulen)
	ld	c,a
	ld	b,0		; bc holds sdulen
	call	ldiv
	ld	(sdu_free),de
	ret


;*************************** RUNNING ROUTINES  ********************************

;------------------------------------------------------------------------------
; RR mode runner
;
; This is similar to the main runner (run_m) used in RP etc, but it does not
; call the silent runner, even when TP aln# is set.
;
; Ints:	DI + EI (at lower level)
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

rrun_m	ld	hl,rrun_p
	jp	do12


rrun_p	call	getqptr		; Get pointer to qtab entry
	inc	l
	inc	l		; Move up to qflag
	bit	0,(hl)		; Is it set
	jr	z,.nrun		; If not, skip calls to runner & silent runner


; * Here when qflag is set: main process runner

	ld	(hl),0		; Reset qflag
	call	setqtim		; Set quant-advanced curtim (curtimq)
	bit	0,(ix+state.)	; Process running ?
	call	nz,mrun_p	; If so, call main runner for this process


; * NB runner (not quantised)

.nrun	bit	0,(ix+state.)	; Check again whether process running
				;   (because run_p may have killed it)
	call	nz,nbrun_p	; If running, call NB runner
	ret


;------------------------------------------------------------------------------
; Beat transition display routines
;
; Routine chkbt is called from r1 and r2 states plus PRR mode; it checks
; whether the btfg has been set by interrupt code, indicating that a beat
; transition has occured.  If it has, routine btdis is called to update the
; display of % free memory and the bar/beat count.
; Routine chkbt also returns an NZ condition if beat has occured.
;
; NB: 	19/10/87.  Graham's rtns mem_dsp & tim_dsp should display at different
;  	locations in PRR mode.
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

; * Check for & handle beat transition

chkbt	ld	hl,btfg		; btfg is set on each beat by interrupt code
	bit	0,(hl)
	ret	z		; Return if not set
;
	ld	(hl),0		; Reset btfg
	call	btdis		; Update % free mem & bar/beat display
	or	0FFH		; NZ return
	ret

; * Do beat transition display

btdis	call	mem_dsp		; Display % free memory
	ld	de,curtim
	call	tim_dsp		; Update bar/beat display
;
; !!!	ld	a,(modeno)
;	cp	PRR		; Currently in PRR mode?
;	call	z,prrdist	; If so, display PRR top line
	ret


;------------------------------------------------------------------------------
; Routines to flash "REC" & "PUNCH" on display
;------------------------------------------------------------------------------

; * Display flash "REC" on

dfrecon	ld	hl,.rec
	call	dismes
	ret

.rec	defb	DLIN1+35	; Cursor pos'n
	defb	3		; 3 chars
	defb	"REC"


; * Display flash "PUNCH" on

dfpunon	ld	a,(punfgs)
	or	a
	ret	z		; Only active if punch flag set
;
	ld	hl,.punch
	call	dismes
	ret

.punch	defb	DLIN1+34	; Cursor pos'n
	defb	5		; 5 chars
	defb	"PUNCH"


; * Display flash area off

dfof	ld	hl,.off
	call	dismes
	ret

.off	defb	DLIN1+34	; Cursor pos'n
	defb	5		; 5 chars
	defb	"     "


; * Check for & handle display flash off

chkdfof	ld	hl,dfofg	; Display flash off flag
	bit	0,(hl)
	ret	z
;
	ld	(hl),0		; Reset dfofg
	call	dfof		; Display flash area off
	ret


;******************  EVENT RECORDERS & RELATED SUBROUTINES  *******************

;------------------------------------------------------------------------------
; NON event recorder
;
; This is called when getibev picks up a NON event while real-time recording.
; It does the following:
;
; 1. Check NVRAM freespace (sdu_free) >= MINFRE SDUs.  If not, display full
;    message, wait for ENTER to be pressed and exit.
; 2. Check that cur note-on count (noncnt) <= RRMAXN.  If not, ignore event.
; 3. Send event to process destination using putmobe.
; 4. Set IET of previous event := curtim - last event time (let).  This uses
;    routine setiet which handles IET extenders, etc.
; 5. On exit from setiet, hl is in all cases pointing to next SDU after this
;    event.  Point last event ptr (lep) at this location.
; 6. Insert NON event in seq at new lep.  Form is:
;	note-no, 0 (IET), 0 (NLT), vel (if uncompacted).
; 7. Put EOS in next SDU (lep + 3 or 4)
; 8. Update NVRAM status vars using upnvar (seq length, end ptr & sdu_free)
; 9. Set let := curtim
; 10. Put note-no (1 byte), lep (2 bytes) and curtim (3 bytes) in nontab &
;     inc noncnt.
; 11. Switch on Ckey LED for RE proc.
;
; In:	ix pointing to PST for RE proc
;	evbufg holding event
;
; Ints:	DI only
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

recnon:

; * Stages 1 - 3

	call	chkful		; NVRAM full check.  Re-boots if full
;
	ld	a,(noncnt)	; Number of notes on (held)
	cp	RRMAXN + 1	; > max allowed ?
	ret	nc		; Return if so
;
	ld	hl,evbufg
	ld	b,3		; Byte count
	call	putmobe


; * Stages 4 & 5: Calc & set IET of last event, updating lep

	di			; DI during curtim handling to keep in sync
	call	rrx1


; * Stage 6: Put new note event there

	ld	a,(evbufg+1)	; Note No
	ld	(hl),a
	call	filz		; Set IET & NLT := 0, moving hl
;
	ld	a,(evbufg+2)
	ld	(hl),a		; Put velocity in seq
	call	movifuc		; If seq uncompacted, move forward 1 more byte
				; (If compacted, vel gets written over)

; * Stages 7 to 9

.L40	call	rrx2


; * Stage 10: nontab handling

	ld	hl,noncnt
	ld	a,(hl)
	inc	(hl)		; Update noncnt
;
	add	a,a		; noncnt x 2
	ld	b,a
	add	a,a		; x 4
	add	a,b		; x 6
	ld	de,nontab
	add	a,e
	ld	e,a		; de now pointing to nontab entry addr
;
	ld	a,(evbufg+1)	; Note No to nontab
	ld	(de),a
;
	ld	hl,lep
	inc	de
	ldi
	ldi			; lep to nontab
;
	ld	hl,curtim
	call	ld3		; curtim to nontab


; * Stage 11: LED handling

	ld	a,(ix+procno.)
	call	cledon		; LED on
	ret


;------------------------------------------------------------------------------
; NOF event recorder
;
; This is called when getibev picks up a NOF event while real-time recording.
; It does the following:
;
; 1. Send event to process destination using putmobe.
; 2. Find note in nontab.  If not found, ignore event.
; 3. Get addr of corresponding NON event in seq from nontab.  Keep as nonadr.
; 4. delta := curtim - NON time.  This will become NLT.
; 5. Move down all higher entries in nontab deleting this one & dec noncnt.
; 6. LED handling: If noncnt = 0, put Ckey LED for RE proc to flashing.
; 7. If delta is > 16 bit, set := FFFFH.  If delta is 8-bit, insert
;    NLT ( = delta ) in seq note event.  If delta > 8 bit, move up all
;    following events in seq and insert an NLT extender.
;
; In:	ix pointing to PST for RE proc
;	evbufg holding event
;
; Ints:	DI only
;
; /af, bc, de, hl,iy/
;------------------------------------------------------------------------------

recnof:

; * Stage 1: Send event

	ld	hl,evbufg
	ld	b,3		; Byte count
	call	putmobe


; * Stage 2: Find event in nontab

	ld	hl,nontab	; Start address for search
	ld	a,(noncnt)
	or	a
	ret	z		; Ignore event if no entries in nontab
;
	ld	b,a		; Search count
	ld	de,6		; Entry length
	ld	a,(evbufg+1)	; Note no to search for
;
.loop	cp	(hl)
	jr	z,.fnd
	add	hl,de
	djnz	.loop
;
	ret			; Ignore event if not found in nontab


; * Stages 3 & 4: Get data from nontab entry

.fnd	push	bc		; Keep residue of loop count
	push	hl		; Keep nontab addr
;
	inc	hl
	ld	de,nonadr
	ldi
	ldi			; Addr of NON event in seq to nonadr
;
	di			; DI during all time handling to keep in sync
	call	getdel		; delta := curtim - NON time
	call	c,maxdel	; If > FFFFH, set = FFFFH
;
	inc	hl		; Addr of next nontab entry now in hl
	pop	de		; Addr of current nontab entry in de
	pop	bc		; Residue count of nontab entries in bc


; * Stages 5 & 6: Remove nontab entry & handle Ckey LED

	ld	a,b		; Get residue count of nontab entries - 1 ...
	dec	a		; ... it is no of entries in nontab above cur.
	or	a		; Were there any?
	jr	z,.L40		; Jump if not
;
; Here if there are events above one removed: move them down
	add	a,a		; residue x 2
	ld	b,a
	add	a,a		; x 4
	add	a,b		; x 6
	ld	c,a
	ld	b,0		; Byte count now in bc
	ldir			; Move down all following entries in nontab
;
.L40	ld	hl,noncnt
	dec	(hl)		; Update nontab entry count
;
	ld	a,(ix+procno.)
	call	z,cledofl	; Ckey LED to flash state if noncnt now 0


; * Stage 7: NLT ( = delta ) handling

	ld	hl,(nonadr)	; Seq address note event was originally put at
	ld	a,(evbufg+1)	; Get note number
	call	fndnote		; Find note (it may have have moved up due to
				;   NLT extenders for other notes)
	ret	c		; Return if not found
;
	ld	a,(delta+1)
	or	a
	jr	nz,.L16bit
;
; 8-bit NLT
; ---------
	inc	hl
	inc	hl		; hl now pointing to NLT byte
	ld	a,(delta)
	ld	(hl),a		; NLT := delta
	ret

; 16-bit NLT
; ----------
.L16bit	call	chkful		; NVRAM full check.  Re-boots if full
;
	ld	a,1
	call	movptr		; Move hl forward 1 SDU
	call	inssdu		; insert SDU
;
	push	hl
	ld	(hl),NLTEXN	; NLT extender
	inc	hl
	ex	de,hl
	ld	hl,delta
	ldi
	ldi			; NLT := delta
	pop	hl


; * If NLT extender inserted before lep, must move lep up by 1 SDU

	ld	de,(lep)
	scf
	sbc	hl,de		; NLT exn addr - lep - 1
	ret 	nc		; If NLT exn AFTER lep, no action
;
	ex	de,hl		; lep to hl
	ld	a,1
	call	movptr
	ld	(lep),hl
	ret


;------------------------------------------------------------------------------
; "Long" seq event recorders
;
; These are called in RR mode when a non-note MIDI event is picked up and are
; also used for long events such as specifiers during performance recording.
; There are 3 entry points for:
; 1. 2-byte MIDI events  (Transmitted via mob if NOT perf)
; 2. 3-byte MIDI events  (Ditto)
; 3. Performance events  (Not transmitted)
;
; In:	ix pointing to PST for RE proc
;	evbufg holding event
;
; Ints:	DI only
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

; 1. 2-byte MIDI event

recmi2:	ld	b,2		; Byte count
	jr	lcom1


; 2. 3-byte MIDI event

recmi3:	ld	b,3		; Byte count
;
lcom1	call	chkful		; NVRAM full check.  Re-boots if full
;
	ld	hl,evbufg	; Note: byte count in b
	call	putmobe		; Note: not sent if RE proc is 12 (ie perf)
	jr	lcom2


; 3. Perf long event entry point

reclng	call	chkful		; NVRAM full check.  Re-boots if full


; * Common code: record long event

lcom2	di			; DI during curtim handling to keep in sync
	call	rrx1		; See below
;
; Transfer event from evbufg to seq
	ex	de,hl		; Seq (lep) pointer to de
	ld	hl,evbufg
	ldi			; Note: 3 bytes always transferred.  Last byte
	ldi			;   ignored if 2-byte type.
	ldi
	ex	de,hl		; Seq pointer back to hl
;
	call	movifuc		; If seq uncompacted, move forward 1 more byte
	call	rrx2		; See below
	ret


;------------------------------------------------------------------------------
; "Short" seq event recorders
;
; These are called in RR mode for gate events and during perf recording for
; short events such as key & footswitch events.
;
; There are 3 entry points for:
; 1. Gate on events (Seq only - sent using ancout)
; 2. Gate off events (ditto)
; 3. Performance events  (Not transmitted)
;
; In:	ix pointing to PST for RE proc
;	evbufg holding event (entry 3 only)
;
; Ints:	DI only
;
; /??? af, bc, de, hl, iy/
;------------------------------------------------------------------------------

; 1. Gate On event

recgon	call	chkful		; NVRAM full check.  Re-boots if full
;
	ld	a,(ancoima)	; Ancillary output image
	set	gat#,a		; Gate bit on
	call	ancout
;
	ld	a,GAT_ON
	ld	(evbufg),a
	jr	scom


; 2. Gate off event

recgof	call	chkful		; NVRAM full check.  Re-boots if full
;
	ld	a,(ancoima)	; Ancillary output image
	res	gat#,a		; Gate bit off
	call	ancout
;
	ld	a,GAT_OF
	ld	(evbufg),a
	jr	scom


; 3. Perf short event entry point

recshrt	call	chkful		; NVRAM full check.  Re-boots if full


; * Common code: record short event

scom	di			; DI during curtim handling to keep in sync
	call	rrx1		; See below
;
	ld	a,(evbufg)	; Get event
	ld	(hl),a		; Put in seq
	call	filz		; Insert 0 IET in next 2 bytes, moving hl
	call	movifuc		; If seq uncompacted, move forward 1 more byte
	call	rrx2		; See below
	ret


;------------------------------------------------------------------------------
; Misc subroutines used by event recorders, etc
;------------------------------------------------------------------------------

; * Calc & set IET of last event, updating lep
; --------------------------------------------

rrx1	ld	hl,let
	call	getdel		; Get delta time since let (ie curtim - let)
	call	c,maxdel	; If > FFFFH, set = FFFFH
;
	ld	hl,(lep)	; Last event pointer
	ld	de,(delta)	; Get delta time
	call	setiet
	ld	(lep),hl	; lep := start of next SDU
	ret


; * Insert EOS, update NVRAM status variables and set let := curtim
; -----------------------------------------------------------------

rrx2	ld	(hl),EOS	; Put EOS in next SDU
	ld	a,1		; 1 SDU added
	call	upnvar
;
	ld	hl,curtim
	ld	de,let
	call	ld3		; let := curtim
	ret


;------------------------------------------------------------------------------
; Find note event in seq data
;
; This is used when setting NLTs to find a seq note event which has been
; moved forward from its original position due to the insertion of NLT
; extenders for other earlier notes.  It searches forward by SDUs from the
; given address until it finds the note event matching the supplied note
; number.
;
; In:	hl pointing to address to start from
;	a holding note number
;	sdulen holding SDU length (3 or 4)
;
; Out:	C condition if not found, else:
;	hl pointing at note event
;
;/af, bc, hl/
;------------------------------------------------------------------------------

fndnote	cp	(hl)
	ret	z		; NC return if note found
;
	ld	b,RRMAXN+2	; Max poss loop count
;
.loop	push	af
	ld	a,1		; Move forward by 1 SDU
	push	bc
	call	movptr
	pop	bc
	pop	af
	cp	(hl)		; Match?
	jr	z,.fnd		; Jump if so
	djnz	.loop


; * Exit points

	scf
	ret			; C return if not found
;
.fnd	or	a
	ret			; NC return if found


;------------------------------------------------------------------------------
; Get delta time: curtim - supplied time value
;
; Added 5/11/87: Support for ready state in PRR mode: if redyfg set, return
; delta := 000000H.
;
; In:	hl pointing to 24-bit time to subtract from curtim
;
; Out:	hl moved up 2 bytes
;	delta holding lower 16 bits of delta time
;	a holding top 8 bits of delta time
;	a := delta := 0 if supplied time is > curtim
;	C return if curtim - supplied time is > 16 bit
;
; NB: Ints must be disabled on entry
;
; /af, hl/
;------------------------------------------------------------------------------

getdel	ld	a,(redyfg)
	or	a		; Ready state (PRR mode)?
	jr	nz,.L60		; Jump if so


; * Should always come here in RR mode & generally in PRR mode

	ld	a,(curtim)
	sub	(hl)
	ld	(delta),a
;
	ld	a,(curtim+1)
	inc	hl
	sbc	a,(hl)
	ld	(delta+1),a
;
	ld	a,(curtim+2)
	inc	hl
	sbc	a,(hl)
	jr	c,.L60		; Jump if supplied time > delta
;
	or	a		; a is MSB of delta - normally 0
	ret	z		; NC return if OK


; * Here if time difference > 16 bit

	scf			; C return
	ret


; * Here if supplied time > curtim or redyfg is set

.L60	xor	a		; a := 0
	ld	(delta),a
	ld	(delta+1),a	; Delta := 0
	ret			; NC return


;------------------------------------------------------------------------------
; Set delta to max (FFFFH)
; /de/
;------------------------------------------------------------------------------

maxdel	ld	de,0FFFFH
	ld	(delta),de
	ret


;------------------------------------------------------------------------------
; Set IET
;
; This is used to set an event IET to a supplied value.
;
; In:	de	IET value
; 	hl	pointer to start of event
;
; Out:	hl pointing to start of next event: ie moved forward by 1, 2 or 3 SDUs
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

setiet	push	hl		; Keep event pointer
	call	gettyp		; Get type code for that event
	pop	hl
;
	or	a
	jr	z,.typ0
	dec	a
	jr	z,.typ1
	dec	a
	jr	z,.typ2
	dec	a
	jr	z,.typ3
	ret			; Return - invalid type code


; * Type 1: Long event (IET extender in next SDU)

.typ1	ld	a,1
	call	movptr		; Move forward by 1 SDU
;
	ld	a,e
	or	d		; Supplied IET = 0?
	ret	z		; Return if so - don't insert IET extender
;
	ld	a,(hl)
	cp	IETEXN
	jr	z,.typ0		; If IET exn there already, put in 16-bit time
;
	call	inssdu		; Make space for another SDU
	ld	(hl),IETEXN	; Insert IET exn ID byte
	jr	.typ0		; Insert 16-bit IET


; * Type 2: Note event with no NLT extender

.typ2	ld	a,d
	or	a		; Is IET > 8 bit ?
	jr	nz,.typ1	; If so, an IET extender is needed - treat
				;   like type 1 case
;
	inc	hl
	ld	(hl),e		; Put 8-bit IET in note SDU
	inc	hl
	jr	.mov		; Move hl forward to next SDU


; * Type 3: Note event with NLT extender

.typ3	ld	a,d
	or	a		; Is IET > 8 bit ?
	jr	nz,.L3e		; If so, an IET extender is needed - must
				;   insert it after NLT extender
;
	inc	hl
	ld	(hl),e		; Put 8-bit IET in note SDU
	dec	hl		; Back to start of event
	ld	a,2
	call	movptr		; Move forward by 2 SDUs (past NLT exn)
	ret


; * Here if NLT and IET extenders

.L3e	ld	a,1
	call	movptr		; Move forward by 1 SDU & treat like type 1
	jr	.typ1


; * Type 0: Short event (IET included in SDU)
; * Put 16-bit IET in SDU, move to next SDU & return

.typ0	inc	hl
	ld	(hl),e
	inc	hl
	ld	(hl),d
;
; Move hl forward to next SDU
.mov	inc	hl
	call	movifuc		; If seq uncompacted, move forward 1 more byte
	ret


;------------------------------------------------------------------------------
; Get event type
;
; This returns a type code for a seq event pointed to.  The type code is used
; to determine the nature of IET reqd by the event, etc.   Code 0 is used as
; a default to keep the translation table short, so any unrecognised event
; will also be returned as a type 0 (with no error status).
;
; In:	hl	pointer to event
;
; Out:	a 	type code:	0 = Short event (includes 16-bit IET)
;				1 = Long event (normally followed by IET exn.)
;				2 = note event with no NLT extender
;				3 = note event followed by NLT extender
;
; /af, bc, hl/
;------------------------------------------------------------------------------

gettyp:

; * Note events require special handling

	ld	a,(hl)
	cp	NOTE
	jr	nc,.L20		; Jump if not note
;
	ld	a,1
	call	movptr		; Move forward by 1 SDU
	ld	a,(hl)
	cp	NLTEXN		; Is it an NLT extender?
	ld	a,2
	ret	nz		; Return code 2 if not
;
	ld	a,3
	ret			; If it is IET exn, return code 3


; * Use code translation table

.L20	ld	hl,.ltab	; Table of long event types
	ld	bc,.len
	cpir			; Search table to see if it's long type
	ld	a,1		; Code for long type
	ret	z		; Return if found
;
	xor	a		; Else ret'n type 0
	ret


; * Table of long event types

.ltab	defb	MI_PPR		; Poly-pressure
	defb	MI_PRG		; MIDI program change
	defb	MI_CPR		; MIDI channel pressure
	defb	MI_CM		; Controller/mode
	defb	MI_PB		; Pitch-bend
;
	defb	TEMSPE		; Tempo specifier
	defb	CNFSPE		; Config specifier
	defb	LTPSPE		; Low TP specifier
	defb	HTPSPE		; High TP specifier
;
.len	equ	$-.ltab


;------------------------------------------------------------------------------
; Insert SDU at current address
;
; In:	hl pointing to address to insert at
;	scrafg = 1 if using scratch seq
;	Either tmpend or scra_end pointing to end of seq
;
; Out:	All following seq events shifted up & relevant NVRAM status variables
;	altered
;
; /af, bc/
;------------------------------------------------------------------------------

inssdu	push	de
	push	hl
	ex	de,hl		; Insert address to de
	ld	hl,(tmpend)	; Default end pointer
;
	ld	a,(scrafg)
	or	a		; Recording to scratch seq?
	jr	z,.L20		; Jump if not
;
	ld	hl,(scra_end)	; Recording to scratch, so this is end
				;   pointer


; * Calculate byte count and destination address then do shift

.L20	push	hl		; Keep EOS ptr
	or	a
	sbc	hl,de		; EOS - insert addr
	ld	b,h
	ld	c,l
	inc	bc		; bc now has byte count for shift
;
	pop	de		; EOS ptr
	ld	a,(sdulen)
	ld	l,a
	ld	h,0
	add	hl,de
	ex	de,hl		; hl now pointing to end of EOS SDU
				; de pointing to end of next SDU after EOS
	lddr			; Do shift


; * Update NVRAM status variables, pop & return

	ld	a,1
	call	upnvar
;
	pop	hl
	pop	de
	ret


;------------------------------------------------------------------------------
; Update NVRAM status variables
;
; This routine is used by the event recorder to update status variables reqd
; by RR & SR modes when SDUs are added.  Which set of variables get updated
; depends on whether recording is taking place directly onto the current RE
; seq or onto the scratch seq.  The 2 cases are:
;
; 1. Recording direct to RE seq.
;    Updates:  	sdu_free
;		seq length in header table (pointed to by open_lenp)
;		tmpend
;
; 2. Recording to scratch seq.
;    Updates:	sdu_free
;    		scra_len
;		scra_end
;
; In:	a holding number of SDUs added
;	scrafg = 1 if using scratch seq
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

upnvar:

; * Subtract added SDU count from sdu_free

	ld	e,a
	ld	d,0		; Added SDU count to de
	ld	hl,(sdu_free)
	or	a
	sbc	hl,de
	ld	(sdu_free),hl


; * Branch according to scrafg

	ld	a,(scrafg)
	or	a
	jr	nz,.scr


; * Here if SDUs added direct to RE: update len & end

	ld	hl,(open_lenp)	; Pointer to seq length in header table
	ld	a,(hl)
	add	a,e		; Add SDU count
	ld	(hl),a
	jr	nc,.L30
;
	inc	hl		; Handle carry
	inc	(hl)
;
.L30	ld	hl,(tmpend)
	ld	a,e
	call	movptr		; Move pointer by SDU count x SDU length
	ld	(tmpend),hl
	ret


; * Here if SDUs added to scratch seq: update len & end

.scr	ld	hl,(scra_len)
	add	hl,de
	ld	(scra_len),hl
;
	ld	hl,(scra_end)
	ld	a,e
	call	movptr		; Move pointer by SDU count x SDU length
	ld	(scra_end),hl
	ret


;------------------------------------------------------------------------------
; Move a seq pointer forward by a specified number of SDUs
;
; Converts SDU count to byte count ( < 256 ) using sdulen variable and adds it
; to pointer.
;
; In:	a 	number of SDUs
;	hl 	pointer to move
;	sdulen is SDU length (3 or 4)
;
; /af, bc, hl/
;------------------------------------------------------------------------------

movptr	ld	b,a
	ld	a,(sdulen)
	ld	c,a
	xor	a
;
.loop	add	a,c
	djnz	.loop
;
	ld	c,a
	ld	b,0
	add	hl,bc
	ret


;------------------------------------------------------------------------------
; Move a seq pointer if seq is uncompacted
;
; In:	hl 	pointer to move
;	sdulen is SDU length (3 or 4)
;
; /af, hl/
;------------------------------------------------------------------------------

movifuc	ld	a,(sdulen)
	cp	3
	ret	z		; If compacted don't move
;
	inc	hl
	ret


;***************  MISC EVENT HANDLERS & RELATED SUBROUTINES  ******************

;------------------------------------------------------------------------------
; Toggle monitoring
;
; This is called in states r1 & r2 when a Ckey other than the one for the RE
; proc is pressed.
;
; In:	ix pointing to base of PST
;------------------------------------------------------------------------------

toglmon	bit	0,(ix+plfg.)	; pl flag set?
	jr	z,.on		; If not, toggle on


; * Here to toggle monitoring off

	call	fkill_p
	ret


; * Here to toggle monitoring on

.on	call	thru?		; Ignore Ckey press if embedded seq is Thru
	ret	z
;
	call	setact		; Set to active, unmuted, null Cpitch
	call	setcled		; LED on
;
	call	tpaln?		; TP aln# set?
	jr	nz,.L60
	call	tprst?		; TP reset set?
	jr	nz,.L40
;
; Toggle monitoring on: rst'.aln'
	call	rst_p		; aln# not set, so do restart - WITH RQ
	ei
	ret
;
; Toggle monitoring on: rst.aln'  Restart all counters & procs
.L40	call	rstctrs
	call	rstn_m
	ret
;
; Toggle monitoring on: TP aln set
.L60	call	lng2st		; Set sostim to same as longest seq
	call	scan_p		; Do a scan to get current image
	call	setq_p		; Set up qcounter for this process
	ret


;------------------------------------------------------------------------------
; RR mode wheel-inc & wheel-dec event handlers
;
; In RR mode these are applied only to tempo and only have any effect if the
; clock source is internal.  They inc/dec the cur tempo, updating the CTC Ch 1
; time constant.
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

; * Wheel inc event

rrwhinc	ld	d,1		; d is wheel direction (1 = ckwise)
	jr	rrwhdec.com		; Jump to inc/dec common code


; * Wheel dec event

rrwhdec	ld	d,-1		; d is wheel direction (-1 = antickwise)
	jr	.com		; Jump to inc/dec common code


; * Inc/dec common code

.com	ld	a,(cksrce)
	or	a
	ret	nz		; No action if ext clock
;
	ld	a,(curtem)
	add	a,d		; Inc or dec a
	call	settem		; Invoke new tempo (see TC module)
	call	rrdistm		; Display new tempo (RR version)
	ret


;------------------------------------------------------------------------------
; Display tempo (RR version)
;
; This is used to display current tempo when using internal clock.  If the
; clock is external, it writes "EXT" to the tempo field.
;
; /af, bc, hl/
;------------------------------------------------------------------------------

rrdistm	ld	a,DLIN2+29
	call	cwdis		; Cursor to tempo field
;
	ld	a,(cksrce)
	or	a
	jr	nz,.ext		; Jump if ext clock


; * Here if internal clock

	ld	a,(curtem)
	call	disdec
	ret


; * Here if external clock

.ext	ld	hl,ext@_rrec		; "EXT"
	ld	b,3
	xor	a		; Cursor pos'n as set above
	call	disstr
	ret

ext@_rrec	defb	"EXT"


;------------------------------------------------------------------------------
; Handler for low TP specifier in RR and SR modes
;
; The only TP keys used in record modes are rst#, aln# and rq#.  The other
; keys have their LEDs switched off and cannot be toggled in record modes.
;
; In:	ix pointing to PST for RE proc
;	evbufg holding event (& de pointing to it)
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

rltp	inc	de
	ld	a,(de)		; New TP value
	and	00000111B	; Isolate rq#, rst# & aln#
	ld	b,a
;
	ld	hl,curtp
	ld	a,(hl)
	and	11111000B	; Isolate other bits from current TP
	or	b		; Merge old & new
	call	wrsglob		; Write to semi-global area
;
	ld	a,b		; Get the 3 new bits again
	cpl			; Invert to get LED states
	ld	(ontab+2),a
	out	(ledbk2),a
	ret


;------------------------------------------------------------------------------
; End recording & tidy up
;
; This is called on all exits from state r2 (ie on ENTER, STOP or RE press).
; It switches off the flashing "REC" message, fixes the EOS marker (quantising
; if reqd) & restores a normal run status on the RE proc.
;
; Ints:	DI + EI
;
; /af, bc, de, hl, ix/
;------------------------------------------------------------------------------

endrec	ld	a,(curtrk)
	call	ixpst		; Point ix at RE PST
	call	clnnofs		; Dump nontab in case any notes held
	call	dfof		; Switch off flashing "REC"
;
	ld	a,(scrafg)
	or	a		; Using scratch seq?
	jr	nz,.L40		; Jump if so


; * Branch 1: Here if recording took place direct to RE seq
;   -------------------------------------------------------

	call	rseqfre		; Is RE seq still free?
	jr	c,.L60		; Jump if so


; * Get IET reqd to quantise EOS to nearest bt (= curtim - let +/- bq offset)

	di			; WARNING: DI to EI period close to max
	ld	hl,let
	call	getdel		; delta := curtim - let  (This is unq'd IET)
	jr	c,.L60		; Jump if out of range
;
	call	bqlen		; Get IET reqd to quantise seq len to
				;   integral no of beats


; * Valid IET for last event now in hl, so insert it in last event

	ex	de,hl		; IET value to de
	ld	hl,(lep)	; Last event pointer
	call	setiet		; Set as IET of last event


; * Set net := sostim := curtim and quantise them to nearest beat

	call	cur2net		; net := curtim
	call	bqnet		; Quantise net to nearest beat
	call	net2st		; sostim := (quantised) net


; * Reset seq pointer to start of seq & set it active

	call	rstnep		; nep := sospt
	ld	(ix+state.),1
	jr	.L60


; * Branch 2: Here if recording took place to the scratch seq
;   ---------------------------------------------------------

.L40	di
	ld	hl,let
	call	getdel		; delta := curtim - let  (This is unq'd IET)
	jr	c,.L60		; Jump if out of range
;
	ld	hl,(lep)	; Last event pointer
	ld	de,(delta)	; Get delta time
	call	setiet		; Set IET of event before EOS (no quantisation)


; * Common code (free or scratch seq)
;   ---------------------------------

.L60	ei			; WARNING: DI to EI period close to max in
				;   branch 1 above
				;
	ld	(ix+mutfg.),0	; Seq unmuted in all cases
	ld	a,(curtrk)
	call	cledofl		; Put Ckey LED to flash on RE proc
	ret


;------------------------------------------------------------------------------
; Clean up NOF data
;
; This is called from endrec, etc.  If nontab has any entries, notes are
; currently held, so it sets the NLTs of the seq notes so that they terminate
; at current time, and sends MIDI NOF commands for each note.  It does this by
; simulating received NOF commands - ie by calling recnof for each note.
;
; In:	ix pointing to RE PST
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

clnnofs	ld	a,(noncnt)
	or	a
	ret	z
	ld	b,a
;
	ld	a,MI_NOF
	ld	(evbufg),a
	ld	a,DEFVEL
	ld	(evbufg+2),a	; Build event in evbufg
;
.loop	ld	a,(nontab)
	ld	(evbufg+1),a
	push	bc
	call	recnof		; Simulate received NOF event.  Also shifts
	pop	bc		;   next nontab event down to base of nontab.
	djnz	.loop
;
	ei
	ret


;------------------------------------------------------------------------------
; Beat-quantise seq length
;
; This is called when the EOS marker is being fixed on ending record on a free
; seq.  It is used to adjust the final IET (the one before the EOS marker) so
; that the seq length is an integral number of beats long.  It does this by
; calculating (seq length) modulo (beat size), then using the remainder to
; quantise the IET up or down.  If quantising it down (moving EOS backward), it
; first checks that this would not create a -ve IET.  If it would, it forces
; a quantise up (EOS forward).
;
; In:	delta holding unquantised IET to be adjusted
;	curtim holding current time
;	(ix+sostim.) holding seq start time
;	btsiz holding beat size in clock pulses
;
; Out: 	hl := IET value (beat-quantised delta)
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

bqlen:

; * Get seq duration := curtim - sostim

	ld	a,(curtim)
	sub	(ix+sostim.)
	ld	e,a
;
	ld	a,(curtim+1)
	sbc	a,(ix+sostim.+1)
	ld	d,a
;
	ld	a,(curtim+2)
	sbc	a,(ix+sostim.+2)
	ld	l,a		; 24-bit seq duration now in lde


; * Divide by beat length & get remainder

	ld	a,(btsiz)
	ld	c,a
	ld	b,0
	call	ldiv		; 24/15 bit divide.  Remainder in hl (actually
				;   8-bit value 0 - 191 in l only)


; * Calculate IET := delta - rem

	ex	de,hl		; rem to de
	ld	hl,(delta)
	or	a
	sbc	hl,de		; delta - rem
	jr	c,.for		; If that would create -ve IET, force EOS
				;   forward regardless of next test


; * Compare rem with btsiz/2 to decide if we move EOS forward or backward

	ld	a,(btsiz)
	srl	a		; btsiz/2
	cp	e		; btsiz/2 - rem
	ret	nc		; If rem <= btsiz/2, return reduced IET


; * Here to move EOS forward

.for	ld	a,(btsiz)
	ld	e,a
	ld	d,0
	add	hl,de		; Move forward by 1 beat from -ve value
	ret


;------------------------------------------------------------------------------
; Beat-quantise next event time
;
; This adjusts the net so that it is quantised to the nearest beat.
;
; In:	ix pointing to base of PST
;
; /af, bc, hl/
;------------------------------------------------------------------------------

bqnet	push	ix
	pop	hl
	ld	bc,net.
	add	hl,bc		; hl now pointing to net
;
	ld	a,(bsizcnt)
	ld	b,a
	ld	a,(btsiz)
	ld	c,a
	call	qntise		; Do quantisation
	ret


;------------------------------------------------------------------------------
; Process restart routines - NO RQ VERSION
;
; These routines are equivalent to the restart routines in ACT but do not
; apply RQ.  They get used for seq activations in SR and for activation of the
; RE seq in RR.
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

; * TP dependent restart.
;   --------------------
; NB: This is only called for the RE seq inn RR mode as it restarts counters

chkrstn	call	tpaln?		; TP aln# set?
	ret	nz		; Return if so
;
	call	rstctrs		; Reset beat & RQ counters, etc
	call	tprst?		; TP rst# set?
	call	nz,rstn_m
	call	rstn_p
	ei
	ret


; * Restart procs 0 - 11
; ----------------------

rstn_m	di
	ld	hl,rstn_p
	call	do12
	ei
	ret


; * Restart one proc
; ------------------

rstn_p	call	dmpnb_p
	call	rstnep		; nep := sospt
	call	cur2net
	call	net2st		; sostim := net := curtim
	call	getqptr		; Get pointer to qtab count for this proc
	ld	(hl),1		; Set to 1: syncs on next clock pulse
	ret


;**************************  RR MODE MISC ROUTINES ****************************

;------------------------------------------------------------------------------
; Compare curtim with pit & pot
;
; This is used to establish whether the RE proc should be punched-in at the
; current time - ie are we between the pit & pot?  It actually searches for
; points 2 clock pulses earlier than the punch points in order to allow for
; the asynchronous relationship between interrupt & background code, etc.
; (The value of 2 was found by trial & error to give optimal results!)
;
; In:	ix pointing to PST
;
; Out:	C condition if curtim < (pit-2) or >= (pot-2)
;
; Ints:	DI + EI
;
; /af, de, hl/
;------------------------------------------------------------------------------

cmppun:

; Compare curtim with pit

	ld	d,(ix+pit.)
	ld	c,(ix+pit.+1)
	ld	b,(ix+pit.+2)	; pit now in bcd
;
	call	.sub2		; Subtract 2, inhibiting wrap past 0
	call	.adsos		; Add sostim
;
	di
	ld	hl,curtim+2
	call	cmp24r		; CT - (pit-2)
	ei
	ret	c		; C return if CT < (pit-2)


; Compare curtim with pot

	ld	d,(ix+pot.)
	ld	c,(ix+pot.+1)
	ld	b,(ix+pot.+2)	; pot now in bcd
;
	call	.sub2		; Subtract 2, inhibiting wrap past 0
	call	.adsos		; Add sostim
;
	di
	ld	hl,curtim+2
	call	cmp24r		; CT - (pot-2)
	ccf			; C return if CT >= (pot-2)
	ei
	ret


; --------- LOCAL SUBROUTINE -------------
; Add sostim to bcd, leaving result in bcd

.adsos	ld	a,(ix+sostim.)
	add	a,d
	ld	d,a
;
	ld	a,(ix+sostim.+1)
	adc	a,c
	ld	c,a
;
	ld	a,(ix+sostim.+2)
	adc	a,b
	ld	b,a
	ret


; --------------------- LOCAL SUBROUTINE ------------------------
; Subract 2 from 24-bit value in bcd, inhibiting wrap past 000000

.sub2	ld	a,d
	sub	2
	ld	d,a
	ret	nc
;
	ld	a,b
	or	c		; bc = 0 ?
	dec	bc
	ret	nz		; If bc was > 0 before dec
;
	ld	d,00
	ld	bc,0000		; If wrapped past 0, set = 0
	ret


;------------------------------------------------------------------------------
; Check for & handle replace of existing section by scratch seq
;
; /af, bc, de, hl, ix, iy/
;------------------------------------------------------------------------------

chkrpl	ld	a,(scrafg)
	or	a		; Recorded to scratch seq?
	ret	z		; If not, no replace reqd
;
	call	scrafre		; Also return if nothing recorded
	ret	c


; * Here if new material has been recorded to scratch seq

	call	tmpstop		; All notes off & stop clock
				;
	call_bank	src_prc_001c,2 	; Graham's routine: ask user if he wants to
				;   do a replace, and if so do it.
	call	rrdiss		; Redisplay normal static info
;
	ld	a,(punfgs)
	res	1,a		; Reset punch-points enabled flag (bit 1)
	ld	(punfgs),a
;
	ld	a,(curtrk)
	call	ixpst
	call	scan_p		; Get RE seq pointers up to date after replace
	ret


;------------------------------------------------------------------------------
; Check for & handle NVRAM full situation
;
; This routine checks whether the NVRAM freespace (sdu_free) is >= MINFRE SDUs.
; If not, it halts the clock, displays an NVRAM full message, waits for the
; user to press ENTER, then re-boots the system.
; Note that MINFRE allows a few spare bytes as working space for a replace
; operation if selected by the user on return from this routine.
;
; This is called only from my code.  Note that it causes a re-boot if memory
; is full.
;
; /af, bc, de, hl, iy/   ... but only /f, de/ if not full
;------------------------------------------------------------------------------

chkful	push	hl
	ld	hl,(sdu_free)
	ld	de,MINFRE
	or	a		; Reset carry
	sbc	hl,de
	pop	hl
	ret	nc		; OK exit
;
	call	tmpstop		; Ensure NBs are dumped & clock is stopped
	call	lbeep
	ld	hl,disful.mes1	; Memory full message (line 1 below)
	call	cdismes		; Clear & display message
	jp	dwent		; Display & wait for ENTER then re-boot


;------------------------------------------------------------------------------
; Display "memory full" message & wait for ENTER press
;
; This is used by Graham's code & has to return.
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

disful	call	tmpstop		; Ensure NBs are dumped & clock is stopped
;
	ld	hl,.mes1	; Memory full message (line 1)
	call	cdismes		; Clear & display message
	ld	hl,.mes2	; "Press ENTER ... " message (line 2)
	call	dismes
;
	call	wtenter		; Sound buzzer & wait for ENTER key press
	call	clrdis		; Clear display again
	ret


; * Message line 1

.mes1	defb	DLIN1		; Cursor pos'n - line 1
	defb	.len1
	defb	"Recording stopped - memory full"
.len1	equ	$ - .mes1 - 2


; * Message line 2

.mes2	defb	DLIN2		; Cursor pos'n - line 2
	defb	.len2
	defb	"Press ENTER to continue"
.len2	equ	$ - .mes2 - 2


;------------------------------------------------------------------------------
; Set process to live, unmuted, null Cpitch state
;
; In:	ix pointing to PST
;
; /N/
;------------------------------------------------------------------------------

setact	call	nulcpt		; Default Cpitch
	ld	(ix+plfg.),1
	ld	(ix+state.),1
	ld	(ix+mutfg.),0
	ret
