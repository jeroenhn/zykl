;******************************************************************************
; MPS Source Code.  				Copyright ZYKLUS Ltd 1987
;******************************************************************************
;
; Module: NB
;
; This has all routines associated with the Note Buffers including the scanner
; & related routines.  The NBs are linked-list structures, one for each
; process.  They are basically used to store time-stamped note-off events in
; the run modes.  However, the NOF events in an NB indicate which notes have
; previously been switched on - so the NBs are also used when CPitch tables get
; altered and when tracking/modifying the aural image in the stopped-record
; modes.
;
; Note that the events in an NB are PRE CPitch multiplication.  (ie they get
; multiplied by the CPitch table at the point they are removed from the NB.)
;
;
; An NB entry is 8 bytes long, structured as follows:
;
;	P  Tls  Tmid  Tms  MS  MN  MV  X
;
; where:  P is a pointer to the next entry (only 1 byte reqd as an NB is only
;								256 bytes long)
;	  Tls + Tmid + Tms is a 24-bit time stamp
;	  MS is a channel-tagged NOF status byte
;	  MN is a note no
;	  MV is a velocity byte (only used when generating NON events
;						 	using NB - see cpon)
;	  X is a wasted byte
;
;
; The last entry in each NB is a dummy, with the 24-bit time stamp set to
; FFFFFFH.  This is the last entry in the 256-byte block and is always at the
; end of the linked list.  Using this to mark the end allows the time-sorting
; loop to be very efficient.
;
; The usable length of each NB is 30 bytes ( = 1EH = NBIFRE ).
;
;******************************************************************************
; PRK  27/5/87.  Module started
;******************************************************************************


; extern	vram, mstabs, ivtab, intret, hldtab, oldtab, ontab
; extern	fltab, cytab, rngtab, roftab, lnbuf, nfbufs, inbuf, prfbuf
; extern	mobufs, evbufi, evbufg, evbufp, evbufr, evbufx, tnofbuf
; extern	strbuf, vars, modeno, mtabptr, ievlen, ievcnt, ibfre, ibadd
; extern	ibrem, icsf, iccnt, tc1, curtim, moccnt, rqlev, rqcnt
; extern	btsiz, bsizcnt, mtocnt, flocnt, nbeats, btcnt
; extern	beepcnt, whsf, whcnt, whact, memima, ancoima, crsima
; extern	pbfre, pbadd, pbrem, nheld, grpno, ktrig, styp
; extern	cnfptr, varslen, stktop
; extern	procno., pupfg., sqno., sqtyp., sospt., knote., rmode., dschn.
; extern	dsmst., velrat., plfg., state., uffg., nep., net., snep., snet.
; extern	ncp., tnote., nbmsb., nbfre., nbfrl., nbfen., nbprv., nbrem.
; extern	cptab., sostim., sqdur., cpdis., mutfg.
; extern	mobfre., tisfg., mobadd., mobrem., siod., sioc.
; extern	olimbuf, olimcnt, reeosfg, curprg, tmpprg

; extern	nvram, globlk, membnk, cksrce, icppqn, ocppqn, mocctl, dfmsk
; extern	ancpmsk, mtctl, perlen, globlen, verif, wrpkey, curtem
; extern	nxtem, curcnf, nxcnf, curprf, curtp, sixtab, pixtab, sqhdrs
; extern	pfhdrs, cnfigs, seqs
; extern	Ctp., Ctem., Crq., Crng., Cnam.

; extern	sflcnt, cupfg, curtrk, lncnt, scnep, scnet, delta

; extern	cmp24r, sub24, moblim, kikmob, mulout, mrgvel
; extern	ininb_p, cledof, putmobe, cur2st, xseqfre, hev_b1j, do12, prf?
; extern	wrsglob, tpleds, sendmp

; global	denslim, putnb, nbrun_p, dmpnb_m, dmpnb_p
; global	cpof, cpon, cpsof, cpson, scan_m, scan_p
; global	gtdur_p, doscan, rngst,	hldof_p
; global	cmpsost, cmpeost


;------------------------------------------------------------------------------
; Note density limiting routine
;
; For the current process this multiplies the number of notes in the NB by the
; number of control pitches.  If the result is > MAXDENS, it returns a C
; condition - this is a warning not to switch on more notes.  This also returns
; a C condition if the NB is full.
;
; In:	ix	Pointing to PST
;
; Out: 	C condition to say "Don't switch on more notes"
;
; /af, bc/
;------------------------------------------------------------------------------

denslim	ld	a,(ix+nbfre.)
	or	a		; NB full?
	jr	z,.lim		; If so, apply limiting (C return)
;
	sub	NBIFRE
	ret	z		; NC return if NB is empty
;
	neg
	ld	c,a		; NB note count now in c
;
	ld	a,(ix+ncp.)	; No of Cpitches ( <= 8 )
	or	a
	ret	z		; NC return if no Cpitches
;
	ld	b,a
	xor	a		; Keep multiplication total in a
;
.loop	add	a,c
	cp	MAXDENS+1	; Total > MAXDENS ?
	jr	nc,.lim		; If so, apply limiting
	djnz	.loop
;
	or	a		; NC return - no limiting
	ret
;
.lim	scf			; Flag that limiting should be applied
	ret


;------------------------------------------------------------------------------
; Put event in NB
;
; This routine puts an event into an NB sorting it in time order using the
; 24-bit time stamp.  The sort is done rapidly using the linked-list structure.
;
; In:	hl pointing to 6-byte time-stamped, channel-tagged NOF event:
;   	   Tls  Tmid  Tms  MS  MN  MV
;
;	ix pointing to base of PST
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

putnb	ld	a,(ix+nbfre.)	; NB full check.  (This SHOULD be
	or	a		;  superfluous as seq notes-on limit is 20)
	ret	z
;
	ld	d,(ix+nbmsb.)
	ld	e,(ix+nbfrl.)
	ld	a,(de)
	ld	(ix+nbfrl.),a
;
	push	de
	inc	e
	push	de
	ld	bc,6		; Transfer 6 bytes to NB
	ldir
;
	pop	hl
	ld	d,(hl)
	inc	l
	ld	c,(hl)
	inc	l
	ld	b,(hl)
;
	ld	a,(ix+nbprv.)
	add	a,3
	ld	l,a
;
	call	cmp24r
	jr	c,.L25
	jr	z,.L25
;
	ld	a,(ix+nbrem.)
	add	a,3
	ld	l,a
	call	cmp24r
	jr	c,.L20
	jr	z,.L20
;
; Alpha (see flowchart)
	pop	hl
	ld	a,(ix+nbrem.)
	ld	(hl),a
	ld	(ix+nbrem.),l
;
	ld	a,l
	ld	l,(ix+nbfen.)
	ld	(hl),a
	ld	(ix+nbprv.),a
;
	dec	(ix+nbfre.)
	ret
;
; Beta
.L20	ld	l,(ix+nbrem.)
	jr	.L30
;
; Gamma
.L25	ld	l,(ix+nbprv.)
;
; Delta
.L30	ld	e,l
	ld	a,(hl)
	add	a,3
	ld	l,a
;
	ld	a,(hl)
	dec	l
	cp	b
	jr	nz,.L35
	ld	a,(hl)
	dec	l
	cp	c
	jr	nz,.L37
	ld	a,(hl)
	dec	l
	cp	d
	jr	c,.L30
	jr	.L40
;
.L35	dec	l
.L37	dec	l
	jr	c,.L30
;
.L40	ld	d,h
	pop	bc
	ld	a,c
	ld	(de),a
	ld	(ix+nbprv.),a
	ld	b,h
	ld	a,l
	ld	(bc),a
;
	dec	(ix+nbfre.)
	ret


;------------------------------------------------------------------------------
; NB runner (single process)
;
; This is called by run_m if the process is running
;
; In:	ix pointing to base of PST
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

nbrun_p	ld	a,(ix+nbfre.)
	cp	NBIFRE		; Buffer empty?
	ret	z		; If so, nothing to do
;
.L10	ld	h,(ix+nbmsb.)
	ld	l,(ix+nbrem.)	; Pointer to next event to remove
	inc	l
	ld	d,(hl)
	inc	l
	ld	c,(hl)
	inc	l
	ld	b,(hl)
	push	hl
	ld	hl,curtim+2
	di
	call	cmp24r		; Is next event ready?
	ei
	pop	hl
	ret	c		; Return if not


; * Next event IS ready.  Check there is space in MOB unless proc is a perf

	call	prf?		; Is current proc a perf?
	jr	z,.L60		; If so, no output limiting
;
	ld	a,MOBCRIT	; MOB critical level
	call	moblim		; Is MOB freespace > MOBCRIT ?
	ret	c		; Return if MOB freespace is at critical level


; * Get event from NB & loop back for more

.L60	inc	l		; Move up to MIDI status byte of event
	call	getnbev		; Handle single event
;
	inc	(ix+nbfre.)	; Update free count
	jr	.L10		; Back to check if next event ready


;------------------------------------------------------------------------------
; Get an event from Note Buffer, multiply it by the CPitch table, put the
; resulting NOF events in MOB, and update links.
;
; In:	hl pointing to the MIDI status byte (NOF) of an NB entry:  M1  M2
; 	ix pointing to base of PST
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

getnbev	ld	a,(hl)
	ld	(evbufr),a		; NOF status byte to evbufr
;
	inc	l
	ld	a,(hl)
	ld	(evbufr+1),a		; NOf note no to evbufr
;
	ld	a,DEFVEL		; Set 3rd byte of evbufr to default vel
	ld	(evbufr+2),a
;
	call	mulout			; Multiply by CPitches and output


; * Update links

	ld	h,(ix+nbmsb.)
	ld	l,(ix+nbrem.)
	ld	(ix+nbfen.),l
;
	ld	a,(hl)
	ld	(ix+nbrem.),a
;
	ld	a,(ix+nbprv.)
	cp	l
	ret	nz
;
	ld	a,(hl)
	ld	(ix+nbprv.),a
	ret


;------------------------------------------------------------------------------
; Dump NBs for procs 0 - 11 immediately
;------------------------------------------------------------------------------

dmpnb_m	ld	hl,dmpnb_p
	jp	do12


;------------------------------------------------------------------------------
; Dump NB immediately (single process)
;
; Note: If the MOB freespace has reached the critical level, it will wait in
;	this routine (with ints enabled) until the MOB Tx routine has cleared
;	space.
;
; Added 26/7/87: If thru seq attached to process (sqno = FF), this sends a
;		 NOF event for all notes in the held table.
;
; In: 	ix pointing to base of PST
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

dmpnb_p	ld	a,(ix+sqno.)
	cp	0FFH		; Thru seq?
	jr	z,hldof_p	; Jump if so


; * Check whether there are any events in NB

	ld	a,(ix+nbfre.)
	cp	NBIFRE		; Is NB empty ?
	ret	z		; If so, nothing to do


; * There are NOF events to dump.  Check there is space in MOB (unless perf)

.L10	call	prf?		; Is current proc a perf?
	jr	z,.dmpev	; If so, no output limiting
;
	ld	a,MOBCRIT	; MOB critical level
	call	moblim		; Is MOB freespace > MOBCRIT ?
	jr	c,.L10		; If no space in MOB, loop till there is


; * Dump a NOF event

.dmpev	ld	h,(ix+nbmsb.)
	ld	a,(ix+nbrem.)
	add	a,4		; Start of NOF event is 4 bytes into NB entry
	ld	l,a
	call	getnbev		; Get event from NB, mult by CPitches & send it


; * If NB isn't empty, keep checking for more events

	inc	(ix+nbfre.)
	ld	a,(ix+nbfre.)
	cp	NBIFRE		; NB empty ?
	jr	nz,.L10		; If not, back to top
	ret			; NB empty, so exit


; * Thru seq handling: send NOF events for all notes in held table
;   This is used as a separate entry point by Tune logic

hldof_p	ld	a,(nheld)
	or	a		; Any notes held?
	ret	z		; Exit if not
;
	ld	b,a		; Keep nheld as loop count
	ld	de,hldtab
;
	ld	hl,evbufx	; Build events in evbufx
	ld	(hl),MI_NOF
	ld	a,DEFVEL
	ld	(evbufx+2),a
;
.loop	ld	a,(de)		; Get held note no
	ld	(evbufx+1),a
;
	push	bc
	push	de
	push	hl
	ld	b,3		; Event length
	call	putmobe
	ei
	pop	hl
	pop	de
	pop	bc
;
	inc	de		; Move up to next held note
	djnz	.loop
;
	ret

; NOTE: Commented out 18/11/87.  Not right in multiple-Thru case or Tune
; * Reset held-notes count
; !!!	xor	a
; 	ld	(nheld),a
; 	ret


;-----------------------------------------------------------------------------
; Switch off all CPitches in CP table (x NB)
;
; This routine multiplies each CPitch by the notes in the NB and sends NOF
; events for all resulting pitches.
;
; It does not alter the NB or the CPitch table in any way.
;
; In:	ix	Base of PST
;
; Ints:	DI + EI (in cpof)
;
; /af, bc, de, hl, iy/
;-----------------------------------------------------------------------------

cpsof	bit	0,(ix+cpdis.)	; Cpitch control disabled?
	ret	nz		; Return if so
;
	ld	a,(ix+ncp.)
	or	a		; Is CPitch table empty?
	ret	z		; Return if so
;
	ld	b,a		; No of CPitches becomes loop count
	ld	a,(ix+nbfre.)
	cp	NBIFRE		; Is NB empty ?
	ret	z		; If so, nothing to do
;
	push	ix
	pop	hl
	ld	de,cptab.
	add	hl,de		; hl now pointing to base of CPitch table


; * Loop for each CPitch

.loop	ld	c,(hl)		; Get CPitch
;
	push	bc
	push	hl
	call	cpof
	pop	hl
	pop	bc
;
	inc	l		; Move up to next CP table entry
	djnz	.loop
	ret


;-----------------------------------------------------------------------------
; Switch off single CPitch (x NB)
;
; This routine takes as input a single CPitch.  It offsets all notes in the NB
; by this CPitch and sends NOF events for all resulting pitches.
;
; This does not alter the NB or the CPitch table in any way.
;
; In:	c	CPitch
;	ix	Base of PST
;
; Ints:	DI + EI
;
; /af, bc, de, hl, iy/
;-----------------------------------------------------------------------------

cpof	bit	0,(ix+cpdis.)	; Cpitch control disabled?
	ret	nz		; Return if so
;
	ld	a,NBIFRE
	sub	(ix+nbfre.)
	ret	z		; Nothing to do if NB is empty


; * MOB overflow checking

	ld	b,a		; NB entry count to b
	sla	a		; x 2
	add	a,b		; x 3 ( = max no of MIDI bytes generated )
;
.chk	call	moblim		; Is MOB space >= 3 x NB count ?
	jr	c,.chk		; If not, keep looping till it is


; * Set up CPitch event in evbufr

	ld	hl,evbufr
;
	ld	a,MI_NOF
	or	(ix+dschn.)	; Channel stamp NOF status byte
	ld	(hl),a
;
	inc	l
	ld	(hl),c		; CPitch to evbufr


; * Set up pointers for destination MOB

	di
	ld	e,(ix+dsmst.)	; LS byte of destination MST address
	ld	d,high (mstabs)	; MS byte of all MSTs
	push	de
	pop	iy		; iy now pointing to base of MST
;
	ld	e,(iy+mobadd.)
	ld	d,(iy+mobadd.+1)	; de is mobadd


; * Init NB pointers etc

	ld	h,(ix+nbmsb.)
	ld	l,(ix+nbrem.)	; hl pointing to 1st byte (link) of 1st entry
	ld	c,0		; c used for counting VALID events


; * Main loop for each NB entries
;   Cpitch event in evbufr, hl is NB ptr, de = mobadd, b = NB count, c = nvalid

.byt1	ld	a,(evbufr)	; Get status byte from temp buffer
	ld	(de),a		; Put in MOB
	inc	e		; Inc mobadd (100H auto-wrap)
;
.byt2	push	hl		; Keep pointer to NB link
	ld	a,l
	add	a,5		; Offset into NB entry for note-no
	ld	l,a		; Point to it
;
	ld	a,(evbufr+1)	; Get CPitch
	add	a,(hl)		; Add NB note no
	jp	m,.oor		; Jump if out of range ( > 7FH )
	ld	(de),a		; Put in MOB
	inc	e		; Inc mobadd (100H auto-wrap)
;
.byt3	ld	a,DEFVEL
	ld	(de),a		; Put in MOB
;
	inc	e		; Inc mobadd (100H auto-wrap)
	pop	hl		; Recover pointer to NB link
	ld	l,(hl)		; Go to next entry
	inc	c		; Inc valid event count
	djnz	.byt1
;
	jr	.fin		; Transfer finished - tidy up


; * Here if a note is out of range ( > 7FH ) after CPitch offset

.oor	dec	e		; Move back one in MOB (100H auto-wrap)
	pop	hl		; Recover pointer to NB link
	ld	l,(hl)		; Go to next entry
	djnz	.byt1


; * Here when all events put in MOB

.fin	ld	(iy+mobadd.),e	; Update MOB Add pointer
;
	ld	a,c		; Get valid event count
	sla	a		; x 2
	add	a,c		; x 3 = added byte count
	sub	(iy+mobfre.)
	neg
	ld	(iy+mobfre.),a	; mobfre := mobfre - added byte count
;
	call	kikmob		; Kick off Tx ints if reqd
	ei
	ret


;-----------------------------------------------------------------------------
; Switch on all CPitches in CP table (x NB)
;
; This routine multiplies each CPitch by the notes in the NB and sends NON
; events for all resulting pitches.
;
; It does not alter the NB or the CPitch table in any way.
;
; In:	ix	Base of PST
;
; Ints:	DI + EI (in cpon)
;
; /af, bc, de, hl, iy/
;-----------------------------------------------------------------------------

cpson	bit	0,(ix+cpdis.)	; Cpitch control disabled?
	ret	nz		; Return if so
;
	ld	a,(ix+ncp.)
	or	a		; Is CPitch table empty?
	ret	z		; If so, nothing to do
;
	ld	b,a		; No of CPitches becomes loop count
;
	ld	a,(ix+nbfre.)
	cp	NBIFRE		; Is NB empty ?
	ret	z		; If so, nothing to do
;
	push	ix
	pop	hl
	ld	de,cptab.
	add	hl,de		; hl now pointing to base of CPitch table


; * Loop for each CPitch

.loop	ld	c,(hl)		; Get CPitch
;
	push	bc
	push	hl
	set	3,l		; Move up to CP velocity table
	ld	b,(hl)		; Get Cpitch velocity
	call	cpon
	pop	hl
	pop	bc
;
	inc	l		; Move up to next CP table entry
	djnz	.loop
	ret


;-----------------------------------------------------------------------------
; Switch on single CPitch (x NB)
;
; This routine takes as input a single CPitch and an associated velocity.  It
; offsets all notes in the NB by the CPitch, merges the Cpitch & NB velocities
; and sends NON events for all resulting pitches.
;
; This does not alter the NB or the CPitch table in any way.
;
; In:	c	CPitch
;	b	Cpitch velocity
;	ix	Base of PST
;
; Ints:	DI + EI
;
; /af, bc, de, hl, iy/
;-----------------------------------------------------------------------------

cpon	bit	0,(ix+cpdis.)	; Cpitch control disabled?
	ret	nz		; Return if so
;
	ld	a,NBIFRE
	sub	(ix+nbfre.)
	ret	z		; Nothing to do if NB is empty
;
	push	af		; Keep NB entry count


; * Set up Cpitch event in evbufr

	ld	hl,evbufr
;
	ld	a,MI_NON
	or	(ix+dschn.)	; Channel stamp NON status byte
	ld	(hl),a
;
	inc	l
	ld	(hl),c		; CPitch to evbufr
;
	inc	l
	ld	(hl),b		; Velocity to evbufr


; * Output overflow checking

	call	denslim		; Note-density limiter
	pop	bc		; Recover NB count to b & CLEAR STACK  21/1/88
	ret	c		; Ignore CPitch-on request if max dens reached
;
	ld	a,MOBWARN	; MOB warning level
	call	moblim		; Check MOB freespace against it.  /f/
	ret	c		; Ignore CPitch-on request if not enough space


; * Set up pointers for destination MOB

	di
	ld	e,(ix+dsmst.)	; LS byte of destination MST address
	ld	d,high (mstabs)	; MS byte of all MSTs
	push	de
	pop	iy		; iy now pointing to base of MST
;
	ld	e,(iy+mobadd.)
	ld	d,(iy+mobadd.+1)	; de is mobadd


; * Init NB pointers etc

	ld	h,(ix+nbmsb.)
	ld	l,(ix+nbrem.)	; hl pointing to 1st byte (link) of 1st entry
	ld	c,0		; c used for counting VALID events
				; (Note that NB count is in b)

; * Main loop for each NB entries
;   Cpitch event in evbufr, hl is NB ptr, de = mobadd, b = NB count, c = nvalid

.byt1	ld	a,(evbufr)	; Get status byte from temp buffer
	ld	(de),a		; Put in MOB
	inc	e		; Inc mobadd (100H auto-wrap)
;
.byt2	push	hl		; Keep pointer to NB link
	ld	a,l
	add	a,5		; Offset into NB entry for note-no
	ld	l,a		; Point to it
;
	ld	a,(evbufr+1)	; Get CPitch
	add	a,(hl)		; Add NB note no
	jp	m,.oor		; Jump if out of range ( > 7FH )
	ld	(de),a		; Put in MOB
	inc	e		; Inc mobadd (100H auto-wrap)
;
.byt3	inc	l		; Move up to NB velocity byte
	ld	a,(hl)		; Get 'internal' velocity
	ld	hl,evbufr+2	; Point hl at CPitch ('external') velocity
	call	mrgvel		; Merge int & ext velocities
	ld	(de),a		; Put in MOB
;
	inc	e		; Inc mobadd (100H auto-wrap)
	pop	hl		; Recover pointer to NB link
	ld	l,(hl)		; Go to next entry
	inc	c		; Inc valid event count
	djnz	.byt1
;
	jr	.fin		; Transfer finished - tidy up


; * Here if a note is out of range ( > 7FH ) after CPitch offset

.oor	dec	e		; Move back one in MOB (100H auto-wrap)
	pop	hl		; Recover pointer to NB link
	ld	l,(hl)		; Go to next entry
	djnz	.byt1


; * Here when all events put in MOB

.fin	ld	(iy+mobadd.),e	; Update MOB Add pointer
;
	ld	a,c		; Get valid event count
	sla	a		; x 2
	add	a,c		; x 3 = added byte count
	sub	(iy+mobfre.)
	neg
	ld	(iy+mobfre.),a	; mobfre := mobfre - added byte count
;
	call	kikmob		; Kick off Tx ints if reqd
	ei
	ret


;------------------------------------------------------------------------------
; Scanner: multiple processes
;
; This calls scan_p for procs 0 - 11
;
; /af, bc, de, hl, ix, iy, af'/
;------------------------------------------------------------------------------

scan_m	ld	hl,scan_p
	jp	do12


;------------------------------------------------------------------------------
; Scanner: single process
;
; This has the following main stages:
;
; 0. Only scan if plfg is set.
; 1. Call to getolim to get current NB note list in olimbuf.
; 2. Call to ininb_p to clear NB without dumping it.
; 3. If this is the RE process, init lnbuf by setting lncnt := 0.  (lnbuf used
;    for new RE process image.)
; 4. If this is not the RE proc and rmode = repeat, range sostim so that
;    sostim <= curtim <= EOS time.
; 5. Reset scan pointers:  	scnep := sospt
;				scnet := sostim
; 6. Call doscan to carry out the actual scan.  Returns NB loaded with aural
;    image for current time (curtim) and updated nep & net.  For RE process,
;    lnbuf also gets updated.
; 7. Call the cross-imager (ximager) to update the aural image by comparing
;    the contents of olimbuf (old image) with the contents of NB (new image)
;    and sending NOF/NON commands as reqd.
;
; In:	ix pointing to base of PST
;	curtrk holding RE track number
;
; /af, bc, de, hl, iy, af'/
;------------------------------------------------------------------------------

scan_p	bit	0,(ix+plfg.)
	ret	z		; Only scan if plfg is set
;
	call	getolim		; Get list of current NB note-nos.  Sets up
				;   olimbuf & olimcnt.
	call	ininb_p		; Re-init NB
;
	xor	a
	ld	(reeosfg),a	; Always reset RE proc EOS flag before scan
	ld	(ix+state.),1	; Always set state before scan
;
	call	re?		; Is this the RE proc?
	jr	nz,.L10		; Jump if not


; * Here for RE process
	xor	a
	ld	(lncnt),a	; Clear lnbuf
	jr	.L20


; * Here if not RE process
;   If rmode = repeat, range sostim so that sostim <= curtim <= eostim.

.L10	ld	a,(ix+rmode.)
	or	a		; rmode = repeat?
	call	z,rngst		; If so, range sostim


; * Reset scan pointer & time, do scan and keep updated pointers

.L20	ld	l,(ix+sospt.)
	ld	h,(ix+sospt.+1)
	ld	(scnep),hl	; scnep := sospt
;
	ld	l,(ix+sostim.)
	ld	h,(ix+sostim.+1)
	ld	(scnet),hl
	ld	a,(ix+sostim.+2)
	ld	(scnet+2),a	; scnet := sostim
;
	call	doscan
;
	ld	hl,(scnep)
	ld	(ix+nep.),l
	ld	(ix+nep.+1),h	; nep := scnep (next event after curtim)
;
	ld	hl,(scnet)
	ld	(ix+net.),l
	ld	(ix+net.+1),h
	ld	a,(scnet+2)
	ld	(ix+net.+2),a	; net := scnet (time of nxt evt after curtim)


; * Unless process is muted, update MIDI prog & TP LEDS and do cross-imaging

	bit	0,(ix+mutfg.)
	ret	nz		; Nothing more if muted
;
	call	upprog		; Send MIDI prog event if changed
	call	prf?		; Is current proc a Perf?
	call	z,tpleds	; If so, update LED states
	call	ximager
	ret


;------------------------------------------------------------------------------
; Do scan
;
; This is the core of the scanner.  It carries out the actual scan, moving the
; scan pointer & scan time (scnep & snet) through the seq and inserting NOF
; events in the NB for all notes which are on at the current time (ie where
; snet + NLT > curtim).  If this is the RE process it also enters the note-nos
; of these NOF events into lnbuf, returning a count in lncnt - ie on normal
; exit the NB (and lnbuf if RE proc) hold the aural image for the current time
; (curtim) and scnep/scnet have the next event pointer/time.
;
; In:	ix pointing to base of PST
;	curtim set to current time
;	If this is the RE process, lnbuf cleared (ie lncnt = 0)
;	scnep pointing to first event in seq
;	scnet holding time of first event in seq
;	tnofbuf providing 6 bytes of temp storage for NOF events
;
; Out:	current image in NB and in lnbuf/lncnt if RE process
;	scnep pointing to next event after curtim
;	scnet holding time of next event after curtim
;
; Ints: DI + EI
;
; /af, bc, de, hl, iy, af'/
;------------------------------------------------------------------------------

doscan:

; * Calculate delta := curtim - scnet

	di
	ld	hl,(curtim)
	ld	de,(scnet)
	or	a		; Reset carry
	sbc	hl,de		; CT - net (lower 16 bits)
	ld	(delta),hl	; Keep lower 16 bits of delta
;
	ld	a,(curtim+2)
	ld	hl,scnet+2
	sbc	a,(hl)		; CT - net (MSB)
	ei
	ret	c		; Finished when CT < net
				; (This is the normal ret'n point)
	ld	b,a		; Keep MSB of delta


; * Branch according to next event type

	ld	hl,(scnep)
	ld	a,(hl)
	cp	NOTE		; ID byte < 80H ?
	jr	nc,.other	; Jump if not
;
	ld	a,b		; Get MSB of delta
	or	a		; = 0?
	jr	nz,.fast	; If > 0, goto fast note handling (can ignore
				;   NLT as this is never > 16 bit)


;------------------------------------------------------------------------------
; * Note event: SLOW handler.  Checks for NLT >= delta & if so inserts NOF
;   event in NB.

.slo	ld	a,(hl)
	ld	(tnofbuf+4),a	; Keep note-no in temp buffer in case needed
	inc	hl
	ld	e,(hl)		; Get IET
	inc	hl
	ld	c,(hl)		; Get NLT
	inc	hl
;
	bit	0,(ix+sqtyp.)	; Compacted seq?
	jr	nz,.L20		; Jump if so
;
	ld	a,(hl)
	ld	(tnofbuf+5),a	; Keep velocity in temp buffer in case needed
	inc	hl


; * Check for & handle NLT extender

.L20	ld	b,0		; bc now holds normal NLT extender
	ld	a,(hl)		; Next ID byte
	cp	NLTEXN		; Is it an NLT extender?
	jr	nz,.L30		; Jump if not
;
	inc	hl
	ld	c,(hl)
	inc	hl
	ld	b,(hl)		; 16 bit NLT now in bc
	inc	hl
;
	bit	0,(ix+sqtyp.)	; Compacted seq?
	jr	nz,.L30		; Jump if so
	inc	hl


; * Check whether note is on at curtim (NLT >= delta)

.L30	ld	(scnep),hl	; Update next event ptr
;
	ld	hl,(delta)
	scf
	sbc	hl,bc		; Delta - (NLT + 1)
	call	c,putnote	; If NLT >= delta, put note in NB etc


; * Add IET (in e) to next event time

.L40	ld	hl,(scnet)
	ld	d,0
	add	hl,de
	ld	(scnet),hl	; Bottom 16 bits of scnet
	jp	nc,doscan	; If no 16-bit carry, loop back for next event
;
	ld	hl,scnet+2
	inc	(hl)
	jp	doscan		; Loop back for next event


;------------------------------------------------------------------------------
; * Note event: FAST handler.  Only updates scnep & scnet, ignoring NLTs and
;   NLT extenders.

.fast	inc	hl
	ld	e,(hl)		; IET
	inc	hl
	inc	hl		; Skip NLT
;
	bit	0,(ix+sqtyp.)	; Compacted seq?
	jr	nz,.L45		; Jump if so
	inc	hl
;
.L45	ld	(scnep),hl
	jr	.L40		; Go & add IET to scnet (common code with SLOW)


;------------------------------------------------------------------------------
; * Branching code for 'other' (ie non-note) events

.other	ex	de,hl		; Keep current scnep in de
	ld	hl,.evtab
	call	hev_b1j		; Handle event: bank 1 jumps
				; If not found, drop through to skip event

; * Here to move on to next event without adding time (to scnet)

.next	ex	de,hl		; Recover current scnep to hl
	call	upscnep		; Update scnep
	jp	doscan		; Loop back for next event


; * Event router table
;   Note that long events are ignored - they don't affect the snet

.evtab	defb	.len+UNDTYP	; Undescripted type table (all bank 1 jumps)
;
	defw	.L16bit		; Ckey press event
	defw	.L16bit		; Ckey release event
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
	defb	CF_ON		; Control footswitch on
	defw	.L16bit		; Add 16-bit time to IET
	defb	CF_OF		; Control footswitch off
	defw	.L16bit		; Add 16-bit time to IET
;
	defb	TEMINC		; Tempo incrementor
	defw	.L16bit		; Add 16-bit time to IET
	defb	TEMDEC		; Tempo decrementor
	defw	.L16bit		; Add 16-bit time to IET
;
; Long events requiring special handling
	defb	MI_PRG		; MIDI program change
	defw	.prg
	defb	LTPSPE
	defw	.ltp
	defb	HTPSPE
	defw	.htp
;
.len	equ	($-.evtab-5)/3


;------------------------------------------------------------------------------
; * IET extender or gate event: add 16-bit IET

.L16bit	ex	de,hl		; Recover current scnep to hl
	call	upscnep		; Update scnep getting data in bc
	call	upscnet		; Update scnet := scnet + bc
	jp	doscan


;------------------------------------------------------------------------------
; * MIDI program change.  If seq (not perf), these get transmitted.

.prg	inc	de		; Move up to Prog number byte
	ld	a,(de)
	ld	(tmpprg),a	; Keep temp value of prog number during scan
	dec	de
	jr	.next		; Move on to next event


;------------------------------------------------------------------------------
; TP specifiers.  If perf, update curtp & LEDs

.ltp	ld	hl,curtp	; NVRAM value to update
	jr	.com

.htp	ld	hl,curtp+1
;
.com	call	prf?		; Performance?
	jr	nz,.next	; If not, skip event
;
	inc	de
	ld	a,(de)		; Get new TP value from perf
	call	wrsglob		; Update curtp in NVRAM
	dec	de		; Back to start of event
	jr	.next		; Move on to next event


;------------------------------------------------------------------------------
; * Start of seq.  Special handling if null seq

.sos	ex	de,hl		; Recover current scnep to hl
	call	upscnep		; Update scnep getting data in bc
	call	upscnet		; Update scnet := scnet + bc
;
	ld	a,(hl)		; ID byte of next event
	cp	EOS		; Is this a free seq (SOS + EOS)?
	jp	nz,doscan	; If not, loop back for next event


; * Free seq handling

.fre	call	re?		; Is this the RE seq?
	jp	z,doscan	; If so, don't switch off even though it's free
;
; Not RE seq, so switch completely off
	ld	(ix+state.),0
	ld	(ix+plfg.),0
	ld	a,(ix+procno.)
	call	cledof		;
	ret			; doscan finished


;-----------------------------------------------------------------------------
; End of sequence: Note that this terminates scan in all cases.

.eos	call	ininb_p		; Ensure ximager will switch all notes off
	call	re?		; Is this the RE proc?
	jr	z,.re


; * Here if not the RE process.  Reset state (but not plfg) if SS or HAE

	ld	a,(ix+rmode.)
	or	a		; Is rmode repeat?
	ret	z		; Finished if so
;
	ld	(ix+state.),0
	ret


; * Here for RE process.  Flag that RE EOS has been reached (curtim >= eostim)

.re	ld	a,1
	ld	(reeosfg),a	; Flag to Graham's code that EOS reached
	ret


;-----------------------------------------------------------------------------
; Put note in NB and in lnbuf if RE process
;
; This is a dedicated s/r called by the SLOW note event handler (in doscan
; above).  It builds up a 6-byte NOF event in tnofbuf & calls putnb to transfer
; it to the NB.  If this is the RE process, it also puts the note no in lnbuf,
; incing lncnt.
;
; In: 	bc holding NLT
;	ix pointing to base of PST
;	(tnofbuf+4) holding note no
;	(tnofbuf+5) holding note velocity
;
; /af, bc, hl/
;-----------------------------------------------------------------------------

putnote	push	de		; de must be preserved
;
	ld	hl,(scnet)
	add	hl,bc		; scnet + NLT
	ld	(tnofbuf),hl	; LS 16 bits of NOF time to temp buffer
;
	ld	hl,tnofbuf+2
	ld	a,(scnet+2)
	adc	a,0
	ld	(hl),a		; MS 16 bits of NOF time to temp buffer
;
	inc	hl
	ld	a,MI_NOF	; MIDI NOF event status byte
	or	(ix+dschn.)	; Channel-stamp it
	ld	(hl),a		; Into tnofbuf
;
	bit	0,(ix+sqtyp.)	; Compacted seq?
	jr	z,.L40		; Jump if UNCOMPACTED - vel already inserted
				;   in doscan before call
	ld	a,DEFVEL	; If compacted, use default velocity
	ld	(tnofbuf+5),a
;
.L40	ld	hl,tnofbuf	; Pointer back to base of buffer
	call	putnb		; Transfer event to NB


; * If this is the RE process, put note-no in lnbuf

	call	re?		; Is this RE proc?
	jr	nz,.exit	; If not, just exit
;
	ld	hl,lncnt
	ld	a,(hl)		; Get current lncnt
	inc	(hl)		; Inc it for next time
;
	ld	hl,lnbuf
	add	a,l
	ld	l,a		; hl now pointing to insert point in lnbuf
;
	ld	a,(tnofbuf+4)	; Get note no
	ld	(hl),a
;
.exit	pop	de
	ret


;------------------------------------------------------------------------------
; Update scanner next event pointer picking up 2 data bytes.
;
; In:	hl	Pointer to start of seq event
;	ix	Base of PST
;
; Out:	c	Second byte of event
;	b	Third byte of event
;	hl      Pointing to start of next event in seq
;	scnep	Ditto
;
; /f, bc, hl/
;------------------------------------------------------------------------------

upscnep	inc	hl
	ld	c,(hl)
	inc	hl
	ld	b,(hl)
	inc	hl
;
	bit	0,(ix+sqtyp.)	; Is seq compacted ?
	jr	nz,.L80		; Jump if so
	inc	hl		; If uncompacted skip next byte
;
.L80	ld	(scnep),hl
	ret


;------------------------------------------------------------------------------
; Update scanner next event time ( scnet := scnet + bc )
;
; /af/
;------------------------------------------------------------------------------

upscnet	ld	hl,(scnet)
	add	hl,bc
	ld	(scnet),hl
	ret	nc
;
	ld	hl,scnet+2
	inc	(hl)
	ret


;------------------------------------------------------------------------------
; Update MIDI prog number
;
; This is called after the scan (ie doscan).  During the scan, tmpprg gets
; updated on all prog events, ending on final prog number.  This checks
; whether tmpprg is different from curprg and if so updates curprg and sends
; a prog change event.  Note that tmpprg & curprg both get init'd to FFH, so
; that even a single prog event in a seq will get sent.
;
; In:	ix pointing to PST
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

upprog	ld	a,(tmpprg)
	ld	hl,curprg
	cp	(hl)
	ret	z		; Noting to do if equal
;
	ld	(hl),a		; curprg := tmpprg
	call	sendmp		; Send MIDI prog event
	ret


;------------------------------------------------------------------------------
; Cross-imager
;
; This is called from scan_p after the actual scan itself has been done by
; doscan.  This updates the current aural image by comparing the contents of
; olimbuf (old image) with the contents of the NB (new image) and sending
; NOF/NON commands as reqd.
;
; In:	ix pointing to base of PST
;	evbufr providing 3 bytes of temp storage
;
; /af, bc, de, hl, iy, af'/
;------------------------------------------------------------------------------

ximager	ld	a,MI_NOF	; Status byte of MIDI NOF event
	or	(ix+dschn.)	; Channel-stamp it
	ld	(evbufr),a
;
	ld	a,DEFVEL
	ld	(evbufr+2),a	; Insert default velocity for NOF events
;
	ld	a,(olimcnt)
	or	a		; Any notes on in old image
	jr	z,.L50		; If not, skip the NOF section


; * Part 1: Send NOF events for all notes in old image but not new
; ----------------------------------------------------------------

	ld	b,a		; olimbuf byte count
	ld	hl,olimbuf


; * NOF loop

.floop	ld	a,(hl)		; Get note-no
	ld	(evbufr+1),a	; Insert in evbufr: NOF event now complete
	ld	e,a
;
	push	bc
	push	hl
	call	fndnb		; Is note in NB?
	call	nz,mulout	; If not, multiply NOF by Cpitches & output
	pop	hl
	pop	bc
;
	inc	hl
	djnz	.floop


; * Part 2: Send NON events for all notes in new image but not old
;   --------------------------------------------------------------

.L50	ld	b,(ix+nbfre.)
	ld	a,NBIFRE
	sub	b		; Any events in NB?
	ret	z		; Return if not
;
	ld	b,a		; Keep NB event count
	ld	hl,evbufr
	set	4,(hl)		; Convert NOF status byte to NON
;
	ld	h,(ix+nbmsb.)
	ld	l,(ix+nbrem.)	; hl now pointing to first event in NB


; * NON loop

.nloop	ld	c,(hl)		; Keep link
	ld	a,l
	add	a,5		; Offset to note-no in NB event
	ld	l,a
;
	ld	a,(hl)		; Get note-no
	ld	e,a
	ld	(evbufr+1),a
	inc	hl
	ld	a,(hl)		; Get velocity
	ld	(evbufr+2),a
;
	push	bc
	push	hl
	call	fndolim		; Is note in olimbuf?
	call	nz,mulout	; If not, multiply NON by Cpitches & output
	pop	hl
	pop	bc
;
	ld	l,c		; Pick up link to next event
	djnz	.nloop
;
	ret


;------------------------------------------------------------------------------
; Find note in NB
;
; This searches the current NB for a given note
;
; In:	e 	Note to find
;	ix 	Base of PST
;
; Out:	Z  condition if found, else NZ
;
; /af, bc, hl/
;------------------------------------------------------------------------------

fndnb	ld	b,(ix+nbfre.)
	ld	a,NBIFRE
	sub	b		; Any notes in NB?
	jr	z,.nf		; If not, jump to 'not found' exit
;
	ld	b,a		; Keep NB event count
	ld	h,(ix+nbmsb.)
	ld	l,(ix+nbrem.)	; hl now pointing to first event in NB


; * Search loop

.loop	ld	c,(hl)		; Keep link
	ld	a,l
	add	a,5		; Offset to note-no in NB event
	ld	l,a
;
	ld	a,(hl)		; Get note-no
	cp	e		; Compare with given note
	ret	z		; If it's the same, return with 'found' state
;
	ld	l,c		; Pick up link to next event
	djnz	.loop


; * Here if note not found

.nf	or	0FFH		; NZ is 'not found' state
	ret


;------------------------------------------------------------------------------
; Find note in olimbuf
;
; This searches the old-image buffer (olimbuf) for a given note
;
; In:	e 	Note to find
;
; Out:	Z condition if found, else NZ
;
; /af, bc, hl/
;------------------------------------------------------------------------------

fndolim	ld	a,(olimcnt)
	or	a		; Any notes in olimbuf?
	jr	nz,.L20


; * olimbuf is empty, so do a 'not found' return

	or	0FFH		; NZ is 'not found' state
	ret


; * Search for note

.L20	ld	c,a
	ld	b,0		; bc := byte count
	ld	hl,olimbuf
	ld	a,e		; Note to find
	cpir			; Do search - state set automatically
	ret


;------------------------------------------------------------------------------
; Get current aural image from NB
;
; This subroutine is called at the start of a scan.  It produces a list of all
; note-nos in the NB.  The list is returned in olimbuf.  The NB remains
; unaltered - ie count/links/etc unchanged.
;
; In:	ix pointing to base of PST
;
; Out:	olimbuf holding list of note nos
;	olimcnt holding count of bytes in olimbuf
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

getolim	ld	b,(ix+nbfre.)
	ld	a,NBIFRE
	sub	b
	ld	(olimcnt),a
	ret	z		; Return if NB empty
;
	ld	h,(ix+nbmsb.)
	ld	l,(ix+nbrem.)	; hl now pointing to first event in list
	ld	de,olimbuf
;
.loop	ld	c,(hl)		; Keep link
	ld	a,l
	add	a,5		; Offset to note-no in NB event
	ld	l,a
	ld	a,(hl)		; Get note-no
	ld	(de),a		; Put in olimbuf
;
	inc	de
	ld	l,c		; Pick up link to next event
	djnz	.loop
;
	ld	hl,olimbuf	; hl back to base of olimbuf
	ret


;------------------------------------------------------------------------------
; Is current process the RE process?
;
; Out:	Z if so
;
; /af/
;------------------------------------------------------------------------------

re?	ld	a,(curtrk)
	cp	(ix+procno.)
	ret


;------------------------------------------------------------------------------
; Range SOS time for scanner
;
; This loops sostim back or forward by units of the sequence duration so that
; sostim <= curtim <= eostim.  If any errors occur, it returns sostim :=
; curtim.
;
; In:	ix pointing to base of PST
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

rngst:

; * Check for & handle zero-length seq case

	ld	a,(ix+sqdur.)
	or	(ix+sqdur.+1)
	or	(ix+sqdur.+2)
	jr	z,.L80		; Jump if zero length


; * Subtract seq duration from sostim & loop round

.L20	call	cmpsost
	jr	nc,.L50		; Jump if curtim >= sostim
;
	push	ix
	pop	hl
	push	hl
	ld	de,sostim.
	add	hl,de		; hl now pointing to sostim
	ex	de,hl
;
	pop	hl
	ld	bc,sqdur.
	add	hl,bc
	ex	de,hl		; de now pointing to sqdur, hl to sostim
;
	call	sub24		; sostim := sostim - sqdur
	jr	nc,.L20		; Loop back in normal case
	jr	.L80		; If result < 0, replace with sostim := curtim


; * Compare with EOS time

.L50	call	cmpeost		; (Returns EOS time + 1 in bcd)
	ret	nc		; Finished if curtim <= EOS time
;
	ld	a,d
	sub	1		; Subtract 1 to get EOS (NOT DEC!)
	ld	(ix+sostim.),a	; Update sostim := EOS time
	jr	nc,.L60
	dec	bc
;
.L60	ld	(ix+sostim.+1),c
	ld	(ix+sostim.+2),b
	jr	.L50


; * Set sostim := curtim

.L80	call	cur2st
	ei			; (cur2st does DI)
	ret


;------------------------------------------------------------------------------
; Compare current time with start of seq time
;
; In:	ix pointing to base of PST
;	curtim set to current time
;
; Out:	C condition if curtim < sostim
;	Z condition if curtim = sostim
;
; /af, bc, d, hl/
;------------------------------------------------------------------------------

cmpsost	di
	ld	d,(ix+sostim.)
	ld	c,(ix+sostim.+1)
	ld	b,(ix+sostim.+2)
	ld	hl,curtim+2
	call	cmp24r		; curtim - sostim
	ei
	ret


;------------------------------------------------------------------------------
; Compare current time with end of seq time
;
; In:	ix pointing to base of PST (uses sostim & sqdur)
;	curtim set to current time
;
; Out:	C condition if curtim > EOS time (sostim + sqdur)
;	EOS time + 1 in bcd
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

cmpeost	di
	ld	a,(ix+sostim.)
	scf			; Add 1 to time EOS
	adc	a,(ix+sqdur.)
	ld	d,a
;
	ld	a,(ix+sostim.+1)
	adc	a,(ix+sqdur.+1)
	ld	c,a
;
	ld	a,(ix+sostim.+2)
	adc	a,(ix+sqdur.+2)
	ld	b,a
;
	ld	hl,curtim+2
	call	cmp24r		; curtim - (EOS time + 1)
	ccf
	ei
	ret


;------------------------------------------------------------------------------
; Get duration of one sequence
;
; This routine adds up all the IETs in a sequence to get the total sequence
; duration, putting the result in (ix+sqdur.)
;
; In:	ix pointing to PST
;
; Out:	C condition and sqdur = 0 if seq is Thru or free or illegal
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

gtdur_p	ld	(ix+sqdur.),0
	ld	(ix+sqdur.+1),0
	ld	(ix+sqdur.+2),0	; Init duration to 000000
;
	ld	e,(ix+sospt.)
	ld	d,(ix+sospt.+1)	; de used as event ptr throughout
;
	call	xseqfre		; Check for free/illegal seq
	ret	c		; Return C cond. & sqdur = 0 if free/illegal
;
	ld	a,(ix+sqno.)
	cp	0FFH		; Thru seq?
	jr	nz,.loop	; Jump if not
	scf
	ret			; Return C condition & sqdur = 0 if Thru


; * Main loop

.loop 	ld	a,(de)
	cp	NOTE
	jp	c,.note
;
	ld	hl,.evtab
	call	hev_b1j		; Handle event: bank 1 jumps
				; If not found, drop thru to skip


; * Here to skip unrecognised event

.skip	call	upptr
	jr	.loop


; * Event router table
;   Note that long events are ignored - they don't affect the dur'n
;   Performance events are also ignored

.evtab	defb	.len+UNDTYP+NCKTYP	; Undescripted table & no Ckey handlers
;
	defb	IETEXN		; IET extender
	defw	.L16bit		; Add 16-bit time to IET
;
	defb	SOS		; Start of seq
	defw	.L16bit		; Add 16-bit time to IET
	defb	EOS		; End of seq
	defw	.eos
;
	defb	GAT_ON		; Gate on
	defw	.L16bit		; Add 16-bit time to IET
	defb	GAT_OF		; Gate off
	defw	.L16bit		; Add 16-bit time to IET
;
.len	equ	($-.evtab-1)/3


; * Note event handling

.note	call	upptr
	ld	b,0		; 8-bit IET only
	call	updur
	jr	.loop


; * Add 16-bit IET

.L16bit	call	upptr
	call	updur
	jr	.loop


; * EOS handling: Seq duration now ready in (ix+sqdur.), so return

.eos	or	a		; NC return
	ret


;------------------------------------------------------------------------------
; Update event pointer (de) picking up 2 data bytes in bc.
;
; Routine used by gtdur_p above.
;
; In:	de	Pointer to start of seq event
;	ix	Base of PST
;
; Out:	c	Second byte of event
;	b	Third byte of event
;	de	Pointing to start of next event in seq
;
; /f, bc, de/
;------------------------------------------------------------------------------

upptr	ex	de,hl
	inc	hl
	ld	c,(hl)
	inc	hl
	ld	b,(hl)
	inc	hl
	ex	de,hl
;
	bit	0,(ix+sqtyp.)	; Is seq compacted ?
	ret	nz		; Return if so
;
	inc	de		; If uncompacted skip next byte
	ret


;------------------------------------------------------------------------------
; Update sequence duration ( sqdur := sqdur + bc )
;
; /af/
;------------------------------------------------------------------------------

updur	ld	a,(ix+sqdur.)
	add	a,c
	ld	(ix+sqdur.),a
;
	ld	a,(ix+sqdur.+1)
	adc	a,b
	ld	(ix+sqdur.+1),a
	ret	nc
;
	inc	(ix+sqdur.+2)
	ret


;////////////////////////////// End of NB /////////////////////////////////////
