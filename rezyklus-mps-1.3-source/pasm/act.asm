;******************************************************************************
; MPS Source Code.  				Copyright ZYKLUS Ltd 1987
;******************************************************************************
;
; Module: ACT
;
; This module has all the activator routines.  These are basically
; event-handler routines related to activating/killing/pending/stepping/etc
; of sequences, including thru seq handling.
;
; All MAIN entry-level routines in this module have names starting with A_ .
; On return they drop back to the MAIN mode loop.
;
;******************************************************************************
; PRK  10/6/87.  Module properly started
;******************************************************************************


; extern	vram, pstabs, mstabs, ivtab, intret, hldtab, oldtab, ontab
; extern	fltab, cytab, rngtab, roftab, lnbuf, nfbufs, inbuf, prfbuf
; extern	mobufs, evbufi, evbufg, evbufp, evbufr, evbufx, tnofbuf
; extern	strbuf, vars, modeno, mtabptr, ievlen, ievcnt, ibfre, ibadd
; extern	ibrem, icsf, iccnt, tc1, curtim, curtimb, moccnt, rqlev, rqcnt
; extern	btsiz, bsizcnt, mtocnt, flocnt, nbeats, btcnt
; extern	beepcnt, whsf, whcnt, whact, memima, ancoima, crsima
; extern	pbfre, pbadd, pbrem, nheld, grpno, ktrig, styp, realnfg
; extern	cnfptr, varslen, stktop
; extern	procno., pupfg., sqno., sqtyp., sospt., knote., rmode., dschn.
; extern	dsmst., velrat., plfg., state., uffg., nep., net., snep., snet.
; extern	ncp., tnote., nbmsb., nbfre., nbfrl., nbfen., nbprv., nbrem.
; extern	cptab., sostim., sstim.
; extern	mobfre., tisfg., mobadd., mobrem., siod., sioc.
; extern	sflcnt, tmpcp, qtab, actid

; extern	nvram, globlk, membnk, cksrce, icppqn, ocppqn, mocctl, dfmsk
; extern	ancpmsk, mtctl, perlen, globlen, verif, wrpkey, curtem
; extern	nxtem, curcnf, nxcnf, curprf, curtp, sixtab, pixtab, sqhdrs
; extern	pfhdrs, cnfigs, seqs
; extern	Ctp., Ctem., Crq., Crng., Cnam.

; extern	ixpst, dmpnb_p, setcled, cledof, tpleds, chkup, putmobe, mrun_p
; extern	cpof, cpon, cpsof, cpson, wrsglob, rstcyp, cledon, cledofl
; extern	getblkp, cur2qt, modulo
; extern	dmpnb_m, xseqfre, do12, getqptr
; extern	upproc

; global	A_ckyp, A_ckyr, A_non, A_nof, A_cfon, A_cfof
; global	A_ppr, A_smidi, A_lmidi, A_ltp, A_htp, ckyon, ckyof
; global	kill_p, fkill_p, fkill_m, nulcpt, rstnep, rstsnep
; global	qntise, cur2st, cur2net, chkrst, rst_p, rst_m, srst_m
; global	addhld, net2st, snet2sst
; global	tprst?, tpaln?, thru?


;***************** PART 1: CONTROL KEY & RELATED ROUTINES *********************

;------------------------------------------------------------------------------
; Control Key Press event handler
;
; This first translates the Ckey Press event into a Ckey On or Off event, then
; handles it accordingly.
;
; In:	de pointing to event in evbufg
;
; /af, bc, de, hl, ix, iy/
;------------------------------------------------------------------------------

A_ckyp	ld	a,(de)		; Get ID byte of input event
	sub	CKEY_P		; Turn into process no 0 - 11
	call	ixpst		; Set up ix pointing at PST


; * Check for override/held-notes case

	call	tpovr?		; TP override set ?
	jr	z,.L20		; Jump if not
	call	anyhld?		; Are any notes held ?
	jr	nz,ckyon	; If so, it's an On event


; * Not a held notes case.  Branch according to TP step etc

.L20	call	tpstp?
	jr	z,.L60		; Jump if TP step not set
	call	tpext?
	jr	nz,.L60		; Jump if TP ext set
;
	bit	1,(ix+state.)	; Stepping already ?
	jr	nz,ckyon	; If so, it's an On event


; * Event type (On or Off) depends on plfg

.L60	bit	0,(ix+plfg.)
	jr	z,ckyon		; If plfg not set, it's an On event
	jr	ckyof		; If not, it's an Off event


;------------------------------------------------------------------------------
; Control Key Release event handler
;
; In:	de pointing to event in evbufg
;
; /af, bc, de, hl, ix, iy/
;------------------------------------------------------------------------------

A_ckyr	call	tpext?
	ret	nz		; Ignore Ckey releases if TP ext set
;
	call	tpmom?		; TP momentary set?
	ret	z		; Also ignore if TP mom not set


; * Here if Ckey release must be handled ***

	ld	a,(de)		; Get ID byte of input event
	sub	CKEY_R		; Turn into process no 0 - 11
	call	ixpst		; Set up ix pointing to base of PST

; ... drop through to ckyof


;------------------------------------------------------------------------------
; Control Key Off event handler
;
; A Ckey Off event normally kills the process, but if it's stepping it only
; dumps the NB.  Note that stepping case only gets here from A_ckyr above.
;
; Sets actid := 2 for PRR support.
;
; In:	ix pointing to base of PST
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

ckyof	ld	a,2
	ld	(actid),a
	call	dmpnb_p		; Dump NB in all cases
;
	bit	1,(ix+state.)	; Is process stepping ?
	jp	z,fkill_p	; If not, kill it
	call	tpstp?		; Is TP step still set?
	jp	z,fkill_p	; If not, kill process
	ret			; If stepping AND TP step set, don't kill


;------------------------------------------------------------------------------
; Control Key On event handler
;
; This is jumped into from A_ckyp above or is called when a Ckey On startup
; state is invoked during a config change.  It will carry out one of the
; following actions on the process:
;
;	Run-activate using held table (TP override case)
;	Normal run-activate
;	Pend
;	Step or step-activate using held table (TP override case)
;	Normal step or step-activate
;
; It also sets actid := 1 for PRR support.
;
; In:	ix pointing to base of PST
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

ckyon	ld	a,1
	ld	(actid),a
	ld	(ix+plfg.),a	; On event always sets the plfg


; * Establish group, etc

	ld	a,(ix+procno.)	; Get process no
	call	grpr
	ld	a,e
	ld	(grpno),a	; Set up grpno (0 to 3)


; * Thru seq handling

	call	thrup		; Thru proc update handling
	call	thru?		; Thru proc?
	jr	z,.thru		; Jump if so


; * Branch according to TP step

.L10	call	tpstp?
	jr	nz,.step	; Jump if TP step is set


; * First main branch: here if TP step is NOT set
;   ---------------------------------------------

	call	tpovr?		; TP override set ?
	jr	z,.L20		; Jump if not
	call	anyhld?		; Are any notes held ?
	jr	z,.L20		; Jump if not


; * TP override is set & notes are held so run-activate using held table

	call	hld2cp		; Transfer held notes
	call	ractiv
	ret


; * Branch according to TP ext

.L20	call	tpext?
	jr	nz,.pend	; Jump if TP ext set


; * Normal run-activate

	call	nulcpt		; Put null Cpitch & velocity in Cpitch table
	call	ractiv
	ret


; * Second main branch: here if TP step IS set
;   ------------------------------------------

.step	call	tpovr?		; TP override set ?
	jr	z,.L70		; Jump if not
	call	anyhld?		; Are any notes held ?
	jr	z,.L70		; Jump if not


; * TP override is set & notes are held so step or step-activate using
;     held table.

	ld	a,"C"		; Step type is Control Key
	ld	(styp),a
	call	stepr
	ret


; * Branch according to TP ext

.L70	call	tpext?
	jr	nz,.pend	; Jump if TP ext set


; * TP ext not set.  Now branch according to state of process

	ld	a,(ix+state.)
	bit	1,a		; Stepping already ?
	call	z,nulcpt	; If not, put null Cpitch in Cpitch table


; * Step or step-activate

	ld	a,"C"		; Step type is Control Key
	ld	(styp),a
	call	stepr
	ret


; * Pend process

.pend	call	upproc		; Ensure process is updated to current config
	call	thrufre		; If seq is free/illegal but not Thru, kill it
	ret	c		;   and don't proceed
;
.thru	call	frz_g		; Adjust update flags for active procs
	call	setcled		; Set Ckey led to flashing
	ret


;------------------------------------------------------------------------------
; Set Group No := CKey No / 3
;
; In:	a	Process no, 0 - 11
;
; Out:	e	Group no, 0 - 3
;
; /af, e/
;------------------------------------------------------------------------------

grpr	ld	e,0
	cp	6
	jr	c,.L50
	set	1,e
	sub	6
;
.L50	cp	3
	ret	c
	set	0,e
	ret


;------------------------------------------------------------------------------
; Freeze active & Thru processes in group
;
; This is called when a new proc is pended by pressing its Ckey.  It unfreezes
; the current process & adjusts the freeze state (uffg) of all active procs in
; the group (or all 12 if TP group off) depending on TP momentary, cycle &
; exclusive.  Freezing of active procs occurs as follows:
;
;	   Freeze if:   cyc'.(exl + mom')
;
; This also handles freezing of Thru procs.  Thru procs are not frozen if:
;
;			   cyc'.exl
;
; In:	ix pointing to base of PST
;	If TP group is set, grpno holding current group number
;
; /af, bc, de/
;------------------------------------------------------------------------------

frz_g	ld	(ix+uffg.),1	; Set current process to unfrozen
;
	call	tpcyc?
	ret	nz		; No freezing if TP cycle on


; * Here to freeze active and/or Thru processes

.frz	push	ix		; Preserve ix
	call	setlop		; Pnt ix at low proc in grp & get cnt (3 or 12)
	ld	de,PSTLEN


; * Freeze loop

.loop	call	tpexl?		; TP exclusive set?
	jr	nz,.fz		; If so, always freeze proc
;
	call	thru?		; Thru proc?
	jr	z,.nx		; Jump if so - exl is only reason to freeze
;
	call	activ?		; Process active?
	jr	z,.nx		; If not, don't freeze
;
	call	tpmom?		; TP momentary set?
	jr	nz,.nx		; If not, don't freeze
;
.fz	ld	(ix+uffg.),0	; Reset 'unfrozen' flag
;
.nx	add	ix,de		; Go up to next process
	djnz	.loop


; * Restore ix, unfreeze current proc & return

	pop	ix
	ld	(ix+uffg.),1	; Ensure current proc is always unfrozen
	ret


;------------------------------------------------------------------------------
; Null a CP Table
;
; This puts a single, zero-offset Cpitch plus default velocity in the CP table
; and sets the Cpitch count (ncp) to 1.
;
; In:	ix pointing to base of PST
;
; /N/
;------------------------------------------------------------------------------

nulcpt	ld	(ix+cptab.),0
	ld	(ix+cptab.+8),DEFVEL
	ld	(ix+ncp.),1
	ret


;**************** PART 2: MIDI INPUT & RELATED ROUTINES ***********************

;------------------------------------------------------------------------------
; MIDI note-on event handler
;
; In:	evbufg holding event (& de pointing to it)
;
; /af, bc, de, hl, ix, iy/
;------------------------------------------------------------------------------

A_non:

; * Add note to held table & establish whether this is a ktrig event

	call	addhld		; Add note to held table
;
	ld	hl,ktrig
	ld	(hl),1		; Default: set ktrig
;
	ld	a,(nheld)
	cp	1		; Is this the first NON event of a note packet?
	jr	z,.L20		; If so
;
	call	tpnpt?		; New pitch trig set?
	jr	nz,.L20		; Jump if so
;
	call	tpgrp?		; !!! TEMP !!!  If TP grp is set, treat all
	jr	nz,.L20		;   NON events as ktrig events - allows triging
				;   in one range while note(s) held in another.
;
	ld	(hl),0		; None of the above conditions, so reset ktrig


; * Event ranging (including roa) & thru seq handling

.L20	call	ranger		; Ranging/grouping.
	jr	c,.exit		; Return if note no rejected


; * Check for & handle transpose case  (Transpose only occurs on ktrig events)

	call	tptano?		; TP trn AND NOT ovr?
	jr	z,.L30		; Jump if not true
;
	call	ktrig?		; If this is a ktrig event, transpose all
	call	nz,trn_g	;   procs in group.  If not, ignore it.


; * Branch depending on whether this is a ktrig event

.L30	call	ktrig?
	jr	nz,.ktg		; Jump if ktrig event


; * NOT-ktrig event handling
;   ------------------------

	call	tpcyc?		; TP cycle set?
	jr	z,.norm		; If not, jump to norm ext trig handling
;
; Act on CURRENT cycle process - don't move cycle pointers
	call	getcyp		; Pick up pointer to current cycle process
	call	non_p
	jr	.exit


; * ktrig event handling: first branch on TP ext & cycle states
;   -----------------------------------------------------------

.ktg	call	tpcyc?		; TP cycle set?
	jr	z,.norm		; Jump if not


; * TP cycle handling

	call	tpmom?		; TP momentary set?
	jr	z,.cyc		; If not, cycle on all ktrig events
;
	ld	a,(nheld)
	cp	1
	jr	z,.cyc		; Also cycle if this is first note of a packet
;
; Act on CURRENT cycle process - don't move cycle pointers
	call	getcyp		; Pick up pointer to current cycle process
	call	non_p
	jr	.exit
;
; Move cycle pointers & act on new cycle process
.cyc	call	cycler		; Move cycle pointer & get ix pointing to PST
	call	nc,non_p	; If OK, apply NON event to new cycle process
	jr	.exit


; * Normal ext trig NON handling - apply NON event to all unfrozen processes

.norm	call	setlop		; Point ix at lowest proc in grp & get count
;
.loop	bit	0,(ix+uffg.)	; Is process unfrozen?
	push	bc
	call	nz,non_p	; If so, apply NON event
	pop	bc
;
	ld	de,PSTLEN
	add	ix,de		; Move up to next process
	djnz	.loop		; Loop for 3 or 12 processes


; * Common exit point - ensure ktrig is always reset after NON event

.exit	xor	a
	ld	(ktrig),a
	ret


;------------------------------------------------------------------------------
; MIDI note-off event handler
;
; In:	evbufg holding event (& de pointing to it)
;
; /af, bc, de, hl, ix, iy/
;------------------------------------------------------------------------------

A_nof:

; * Update held-table, do event ranging (including roa) & handle thru procs

	call	fndhld		; Find note in held table
	call	z,remhld	; If found, remove it
;
	call	ranger		; Ranging/grouping
	ret	c		; Return if note no rejected
;
	ld	b,3		; Event length
	call	xthr_m		; Check for & handle thru seqs


; * Check whether further action is reqd
;   (NOF events only importamt if TP ext . ovr' . mom

	call	tpeano?		; TP ext AND NOT ovr
	ret	z		; Return if not true
;
; !!! Change 29/9/87
; !!!	bit	trn#,a		; TP trn set?
; !!!	ret	nz		; Return if so
;
	call	tpmom?		; TP momentary set?
	ret	z		; Return if not


; * Check for & handle TP cycle case

	call	tpcyc?		; Is TP cycle set?
	jr	z,.norm		; Jump if not
;
	call	getcyp		; Pick up pointer to current cycle process
	call	nof_p
	ret


; * Normal ext trig NOF handling - apply NOF event to all unfrozen processes

.norm	call	setlop		; Point ix at lowest proc in grp & get count
;
.loop	bit	0,(ix+uffg.)	; Is process unfrozen?
	push	bc
	call	nz,nof_p	; If so, apply NOF event
	pop	bc
;
	ld	de,PSTLEN
	add	ix,de		; Move up to next process
	djnz	.loop		; Loop for 3 or 12 processes
;
	ret


;------------------------------------------------------------------------------
; Other MIDI event handling
;
; MIDI events other than NON or NOF are significant to the thru seq handler;
; they have no other effect.
;
; Poly-pressure events are ranged before being passed by thru seqs.  All others
; are passed unaltered.  If TP group is on they are treated as belonging to
; the group defined by variable grpno; this will be as set by the last Ckey
; press or pitched MIDI event (ie NON, NOF or poly-pressure).  This arrangement
; is not ideal in every case, but is probably better than any other solution.
;
; In:	evbufg holding event (& de pointing to it)
;
; /af, bc, de, hl, ix, iy/
;------------------------------------------------------------------------------

; * Poly-pressure event

A_ppr	call	ranger		; Ranging/grouping
	ret	c		; Return if note no rejected
;
	ld	b,3		; Event length
	call	xthr_m		; Check for & handle thru seqs
	ret			; No other action reqd


; * Short MIDI event (2 bytes)

A_smidi	ld	b,2		; Event length
	call	xthr_m		; Check for & handle thru seqs
	ret			; No other action reqd


; * Long MIDI event (3 bytes)

A_lmidi	ld	b,3		; Event length
	call	xthr_m		; Check for & handle thru seqs
	ret			; No other action reqd


;------------------------------------------------------------------------------
; Range an event
;
; This subroutine is called for all pitch-dependent MIDI events (NON, NOF and
; poly-pressure).
;
; If TP group is off, it checks that the event is within the valid range (ie
; between bottom note of range 0 & top note of range 3) but takes no further
; action.
;
; If TP group is on, it establishes which range the event lies in, and does
; the range offset adjustment (roa) using the user defined offsets (-5 to +5
; octaves).  If the note number is invalid ( > 127 ) after the roa, it returns
; a reject state.
;
; In:	(evbufg + 1) holding MIDI note-no
;	rngtab holding bottom notes of ranges 0 - 3 and top note of range 3
;	roftab holding 4 range offsets
;
; Out:	C condition if event should be rejected, else NC and:
;	(grpno) holding range/group no (0 - 3)		|  (if TP group
;	(evbufg + 1) holding MIDI note-no after roa.	|           is on)
;
; /af, e, hl/
;------------------------------------------------------------------------------

ranger:

; * First establish that note is between lowest & highest

	ld	a,(evbufg+1)	; Get note-no
	ld	hl,rngtab	; Pointer to lowest note of range 0
;
	cp	(hl)		; Lower than range 0 ?
	jr	c,.rejex	; If so, do reject exit
;
	ld	hl,rngtab+4	; Pointer to top note of range 3
	cp	(hl)
	jr	z,.L10		; Accept event if <= top note ...
	jr	nc,.rejex	; ... else reject it


; * Check that TP group is set

.L10	ld	hl,curtp+1
	bit	grp#,(hl)	; Is TP group set ?
	jr	z,.okex		; If not, no more action - do OK exit


; * Establish range

	ld	hl,rngtab+1	; Bottom note of range 1
	cp	(hl)		; In range 0?
	jr	c,.L0		; Jump if so
;
	inc	hl
	cp	(hl)		; In range 1?
	jr	c,.L1		; Jump if so
;
	inc	hl
	cp	(hl)		; In range 2?
	jr	c,.L2		; Jump if so
;
	jr	.L3		; Must be in range 3


; * Do range offset adjustments

.L0	ld	hl,roftab
	add	a,(hl)		; Do roa
	jp	m,.rejex	; If > 128, reject event
	ld	e,0		; Range 0
	jr	.fin
;
.L1	ld	hl,roftab+1	; Ditto for range 1
	add	a,(hl)
	jp	m,.rejex	; If > 128, reject event
	ld	e,1
	jr	.fin
;
.L2	ld	hl,roftab+2	; Ditto for range 2
	add	a,(hl)
	jp	m,.rejex	; If > 128, reject event
	ld	e,2
	jr	.fin
;
.L3	ld	hl,roftab+3	; Ditto for range 3
	add	a,(hl)
	jp	m,.rejex	; If > 128, reject event
	ld	e,3


; * Ranging finished: put results in memory

.fin	ld	(evbufg+1),a	; Put adjusted note no back in buffer
	ld	a,e
	ld	(grpno),a	; Group no := range no


; * Exit points

.okex	or	a		; OK exit: NC condition
	ret
;
.rejex	scf			; Reject exit: C condition
	ret


;------------------------------------------------------------------------------
; Set up pointer & count for lowest process in current group.
;
; This routine returns ix pointing either at PST 0 (if TP group is off) or
; at the lowest PST in the group.  It also returns a corresponding count
; of 12 or 3.
;
; In:	If TP group is set, grpno holding current group number
;
; Out:	ix pointing to PST 0 or lowest PST in group
;	b  Count (12 or 3)
;
; /af, bc, ix/
;------------------------------------------------------------------------------

setlop	ld	ix,pstabs
	ld	b,0CH		; Default count
	call	tpgrp?		; TP group set?
	ret	z		; Return if not
;
	ld	a,(grpno)	; Group no (0 to 3)
	ld	b,a
	sla	a
	add	a,b		; a := 3 x grpno
	call	ixpst		; Set up ix pointing to lowest PST in group
	ld	b,3
	ret


;------------------------------------------------------------------------------
; Do transposition for all processes in group
;
; This routine is called when a NON event is received and TP transpose is set.
; For all active processes in group (or all 12 if TP group off), it calls
; trn_p: see below for more details.
;
; In:	If TP group is set, grpno holding current group number
;
; /af, bc, de, hl, ix, iy/
;------------------------------------------------------------------------------

trn_g	call	setlop		; Set up ix & group count (3 or 12)
;
.L1pro	push 	bc
	call	activ?		; Process active?
	call	nz,trn_p	; If so, transpose it
;
	pop	bc
	ld	de,PSTLEN
	add	ix,de		; Move up to next process
	djnz	.L1pro
;
	ret


;------------------------------------------------------------------------------
; Do transposition for one process
;
; This is called from trn_g.  It carries out the following tasks:
;
; 1. Restart sequence if process is running, TP restart is set & TP align isn't
; 2. Switch off current set of Cpitches.
; 3. Do transpose offset adjustment - ie relative to last transposition
; 4. Transpose all Cpitches in table.  Currently no change in Cpitch
;    velocities (but commmented-out code below is for averaging old & new)
;    If a Cpitch is out of range after transposition ( > 127 ) it is removed
;    from the Cpitch table.
; 5. Switch on new Cpitches.
;
; In:	ix pointing to PST
;	evbufg holding input event
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

trn_p	ld	a,(ix+ncp.)
	or	a		; Are there any Cpitches for this process?
	ret	z


; * Establish whether sequence should be restarted

	ld	a,(ix+state.)
	and	00000101B	; Is proc running or holding?
	jr	z,.L30		; (Don't restart if stepping)
;
	call	tpaln?
	jr	nz,.L30		; If TP aln set, don't restart
;
	call	tprst?
	call	nz,rst_p	; If TP rst set, do a process restart (RQed)


; * Do transpose offset adjustment (toa), etc
;   21/1/88: Altered so that repeat of same keynote does nothing more

.L30	ld	a,(evbufg+1)	; Get new note no
	ld	b,a
	sub	(ix+tnote.)	; Do toa
	ret	z		; Finished if no change
;
	ld	(ix+tnote.),b	; Set transpose note := new input note
	ld	c,a		; c now has the Cpitch offset
	push	bc
	call	cpsof		; Switch off current set of Cpitches
	pop	bc
;
	push	ix
	pop	hl
	ld	de,cptab.
	add	hl,de		; hl now pointing to Cpitch table
	ld	b,(ix+ncp.)	; Loop count is no of Cpitches


; * Loop: transpose all Cpitches in CP table
; !! NOTE 27/7/87: Out of range checking removed

.loop	ld	a,c		; Get offset value
	add	a,(hl)		; Add to Cpitch
	ld	(hl),a		; Update CP table entry
	inc	l		; Move up to next CP table entry
	djnz	.loop		; Loop for all Cpitches


; * Here after CP table transposed.  Switch on all new Cpitches
;
; $fin	call	cpson		; Removed  21/1/88
	ret


;------------------------------------------------------------------------------
; Update cycle pointer
;
; This routine moves a cycle pointer, either within the group (if TP group is
; on) or for all 12 procs (if TP group is off).  The cycle pointer is moved to
; the next unfrozen process in the group, and this routine returns ix pointing
; to the base of the PST for this process.
;
; In:	cytab holding sensible process numbers (1 general + 4 group)
;	grpno holding range/group no for current event (if TP group is on)
;
; Out:	C condition if no unfrozen procs found, else NC and:
;	ix pointing to base of PST for new cycle process
;	Appropriate cytab pointer updated
;
; /af, b, de, hl/
;------------------------------------------------------------------------------

cycler	call	tpgrp?		; TP group set?
	jr	nz,.grp		; Jump if so


; * Here if TP Group is off

	ld	de,cytab	; Get general cycle pointer
	ld	l,0		; Low proc no (to loop back to)
	ld	h,0CH		; High proc no (to loop back from)
	ld	b,0CH		; Loop count
	jr	.loop


; * Here if TP Group is on

.grp	ld	de,cytab+1	; Cycle pointer for group 0
	ld	a,(grpno)	; Range/group no for current event
	ld	l,a		; Keep in l
	add	a,e
	ld	e,a		; de pointing to cycle ptr for current group
;
	ld	a,l		; Get group no
	sla	a		; *2
	add	a,l		; *3
	ld	l,a		; This is low proc no (to loop back to)
;
	add	a,3
	ld	h,a		; High proc no (to loop back from)
	ld	b,3		; Loop count


; * Loop till new cycle process found

.loop	ld	a,(de)		; Get current cycle proc no
	inc	a
	cp	h		; Has it reached high proc no ?
	jr	nz,.L50		; Jump if not
	ld	a,l		; Reload low proc no
;
.L50	ld	(de),a		; Update cycle pointer
	push	bc
	call	ixpst		; Point ix at corresponding PST
	pop	bc
;
	bit	0,(ix+uffg.)	; Is this proces unfrozen?
	jr	nz,.okex	; If so, this becomes the new cycle process
;
	djnz	.loop		; Keep looping till unfrozen process is found


; * Error exit: no unfrozen procs found

	scf
	ret


; * OK exit: ix pointing at new cycle process

.okex	or	a		; NC return
	ret


;------------------------------------------------------------------------------
; Get current cycle pointer
;
; This routine picks up the current cycle pointer from cytab & returns ix
; pointing to this process.
;
; In:	cytab holding current cycle process numbers (1 general + 4 group)
;	grpno holding range/group no for current event (if TP group is on)
;
; Out:	ix pointing to base of PST for new cycle process
;
; /af, b, de, hl/
;------------------------------------------------------------------------------

getcyp	call	tpgrp?		; TP group set?
	jr	nz,.grp		; Jump if so


; * Here if TP group is off

	ld	a,(cytab)	; Get general cycle pointer
	call	ixpst
	ret


; * Here if TP group is on

.grp	ld	de,cytab+1	; Cycle pointer for group 0
	ld	a,(grpno)	; Range/group no for current event
	add	a,e
	ld	e,a		; de pointing to cycle ptr for current group
	ld	a,(de)		; Get the cycle proc no
	call	ixpst
	ret


;------------------------------------------------------------------------------
; NON action for 1 process
;
; In:	ix pointing to base of PST
;	evbufg holding NON event
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

non_p:

; * Thru seq handling
;   -----------------

	call	ktrig?		; Is this a ktrig event?
	call	nz,thrup	; If so, do proc update checking for Thru procs
;
	call	thru?		; Thru proc?
	jr	nz,.norm


; * Thru proc exclusive handling

	call	tpexl?
	jr	z,.L20		; Jump if exclusive off
;
	call	ktrig?		; Is this a ktrig event?
	call	nz,exlkill	; If so, do an exl kill of all other procs


; * Thru proc - send event, set LEDs, etc

.L20	ld	(ix+state.),0	; Ensure state is off for Thru procs
;
	ld	hl,evbufg	; hl pointing to event
	ld	b,3		; Event length
	call	putmobe		; Send event to process destination
;
	ld	a,(ix+procno.)	; Process no reqd by Ckey LED routines
	call	cledon		; Switch LED on
	ret


; * Handling for non Thru procs
;   ---------------------------

.norm	call	tpeano?		; TP ext AND NOT ovr
	ret	z		; Return if not true
;
; Change: 29/9/87
; !!!	bit	trn#,a		; TP transpose set?
; !!!	ret	nz		; Return if so


; * Do keynote offset adjustment then branch according to ktrig state

	ld	a,(evbufg+1)	; Get new note no
	sub	(ix+knote.)	; Do koa
	ld	(tmpcp),a	; This is new Cpitch - keep in temp store
;
	ld	a,(evbufg+2)	; Get new note velocity
	ld	(tmpcp+1),a	; Keep with temp Cpitch
;
	call	ktrig?		; Is this a ktrig event?
	jr	nz,.ktg		; Jump if so


; * Here if not a ktrig event

	call	toglcp		; Toggle Cpitch in CP table
	ret	nz		; Return if >= 1 Cpitch still in CP table
;
	bit	1,(ix+state.)	; Process stepping?
	call	z,kill_p	; If not, kill process
	ret


; * Here if this is a ktrig event
;   Branch according to current state or TP step setting

.ktg	ld	a,(ix+state.)
	and	00000101B	; Process running or holding?
	jr	nz,.run		; Jump if so
;
	bit	1,(ix+state.)	; Process stepping?
	jr	nz,.stp
;
	call	tpstp?		; TP step set?
	jr	nz,.stp		; Jump if so


; * Here if process is already running, or to run-activate
;   Branch according to TP build

.run	call	tpbld?		; TP build set?
	jr	nz,.bld		; Jump if so
;
; TP build off
	call	cpsof		; Switch off all current Cpitches
	ld	(ix+ncp.),0
;
	call	addcp		; Add new Cpitch
	call	ractiv		; Run-activate process
	ret


; * Here if TP build set

.bld	ld	b,(ix+ncp.)
	push	bc
	call	toglcp		; Toggle Cpitch in CP table
	pop	bc
	jr	z,.kil		; Kill proc if CP table now empty
;
	ld	a,b		; Previous CPitch count
	cp	(ix+ncp.)	; Previous - new count
	call	c,ractiv	; Run-activate if Cpitch added
	ret
;
.kil	call	kill_p
	ret


; * Here if process is stepping, or to step-activate

.stp	ld	a,"M"		; Step type := MIDI
	ld	(styp),a
	call	stepr
	ret


;------------------------------------------------------------------------------
; NOF action for 1 process
;
; In:	ix pointing to base of PST
;	evbufg holding NOF event
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

nof_p:

; * Do keynote offset adjustment

	ld	a,(evbufg+1)	; Get new note no
	sub	(ix+knote.)	; Do koa
	ld	(tmpcp),a	; This is new Cpitch - keep in temp store
;
	ld	a,(evbufg+2)	; Get new note velocity
	ld	(tmpcp+1),a	; Keep with temp Cpitch


; * Find/remove Cpitch

	call	fndcp
	ret	nz		; Return if not found
;
	call	remcp		; Was found so remove it
	ret	nz		; Return if >= 1 Cpitch still in CP table
;
	bit	1,(ix+state.)	; Process stepping?
	call	z,kill_p	; If not, kill process
	ret


;------------------------------------------------------------------------------
; Thru proc handling for non-NON events
;
; This routine looks for processes which have the Ckey post-latch flag
; (ix+plfg.) set and have (ix+seqno.) = FFH (ie thru).  The number of procs
; checked is 1 (TP cycle case), 3 (TP group case) or 12.  For each enabled
; Thru process this passes the current MIDI event (in evbufg) to the process
; destination.
; Note that this is called after the ranger, so pitch-dependent events
; (NOF & poly-pressure) will be range-offset adjusted.
;
; NB: THIS ROUTINE CHANNEL-STAMPS EVENTS, SO SHOULD ONLY BE CALLED FOR MIDI
;     CHANNEL EVENTS, NOT EXCLUSIVE/COMMON/REAL-TIME.  NO CHECK IS DONE HERE!
;
; Ints:	DI + EI
;
; In:	ix pointing to PST
;	evbufg holding event
;	b holding event length (2 or 3 bytes)
;	If TP group set, grpno holding current group number
;	ktrig set if this is a ktrig NON event
;
; /af, bc, de, hl, ix, iy/
;------------------------------------------------------------------------------

xthr_m	di
	push	bc		; Keep event length
;
	call	tpcyc?		; TP cycle set?
	jr	nz,.L10		; Jump if so


; * Here if TP cycle not set

	call	setlop		; Set up ix & group count in b (12 or 3)
	ld	e,b
	pop	bc
	ld	c,e		; Loop count to c
	jr	.loop


; * Here if TP cycle is set

.L10	call	getcyp
	pop	bc
	ld	c,1		; Loop count


; * Loop for 12 or 3 procs.  Loop count in c, event length in b
;   -----------------------------------------------------------

.loop	push	bc
	bit	0,(ix+plfg.)	; Post-latch flag set?
	jp	z,.nx		; If not, jump to next process
;
	call	thru?		; Thru proc?
	jr	nz,.nx		; If not, jump to next process


; * Send event (channel-stamped with process destination)

	ld	hl,evbufg	; hl pointing to event
	pop	bc		; Get event length ...
	push	bc		; ... and keep it
	call	putmobe		; Send event to process destination


; * Thru proc LED handling

	call	anyhld?		; Any notes held?
	ld	a,(ix+procno.)	; Process no reqd by Ckey LED routines
	jr	z,.fl		; Jump to switch LED back to flash state
;
	call	cledon		; Switch LED on
	jr	.nx
;
.fl	call	cledofl		; LED to flash state


; * Move up to next process

.nx	pop	bc		; Get loop count (c)
	ld	de,PSTLEN
	add	ix,de		; Move up to next PST
	dec	c
	jp	nz,.loop	; Loop for all procs in group
;
	ei
	ret


;------------------------------------------------------------------------------
; Process update request handling for Thru procs
;
; This is called from non_p on all ktrig NON events.  It covers process
; updates to & from Thru procs.  Unlike normal process updates, these cannot
; wait and be handled in ractiv & stepr.
;
; In:	ix pointing to PST
;
; /af, bc, de, hl, ix, iy/
;------------------------------------------------------------------------------

thrup	bit	0,(ix+pupfg.)	; Is a process update pending?
	ret	z


; * Check 1: If currently Thru, carry out update and return

	call	thru?		; Thru proc?
	jr	nz,.L20		; Jump if not
	call	chkup		; If so, do proc update
	ret


; * Check 2: Not currently Thru but look at seq assignment in new config in
;            case it is Thru.

.L20	ld	a,(ix+procno.)
	call	getblkp		; Get pointer to position block
	ld	a,(hl)		; Get new seq assignment
	cp	0FFH		; Is it thru?
	call	z,chkup		; If ass'd seq in new config IS thru, do update
	ret


;------------------------------------------------------------------------------
; Add note to held-table
;
; This routine inserts a new pitch & its associated velocity into the
; held-table, updating nheld.  If the held-table is already full, it moves
; down the top 7 notes of the table overwriting the lowest entry, then inserts
; the new pitch at the top.
;
; In:	New note-no in evbufg+1
;	New note velocity in evbufg+2
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

addhld	ld	a,(nheld)
	cp	8		; Already 8 notes held ?
	jr	z,.ful		; Jump if so


; * Here if held-table not yet full

	ld	hl,hldtab
	ld	e,a
	ld	d,0
	add	hl,de		; hl now pointing at next slot in held table
;
	ld	a,(evbufg+1)	; Get note-no
	ld	(hl),a		; Put at top of table
;
	set	3,l		; Move up to velocity table
	ld	a,(evbufg+2)
	ld	(hl),a		; Put note velocity in table
;
	ld	hl,nheld
	inc	(hl)		; Update held-note count
	ret


; * Here if held-table full

.ful	ld	de,hldtab
	ld	hl,hldtab+1
	ld	bc,7
	ldir			; Shift down top 7 notes overwriting lowest
;
	ld	a,(evbufg+1)	; Get note-no
	ld	(de),a		; Put at top of table
;
	ld	de,hldtab+8
	ld	hl,hldtab+9
	ld	bc,7
	ldir			; Same shift as above on velocity table
;
	ld	a,(evbufg+2)
	ld	(de),a		; Put velocity at top of table
	ret


;------------------------------------------------------------------------------
; Find note in held-table
;
; In:	Note-no in evbufg+1
;
; Out: 	Z condition if note was found in held-table, and:
;	hl pointing to location ABOVE the found pitch
;	bc holding count of table entries above the found pitch
;
; /af, bc, hl/
;------------------------------------------------------------------------------

fndhld	call	anyhld?		; Are any notes held ?
	jr	nz,.L10		; If so, do a search
;
	or	0FFH		; Table empty, so return an NZ condition
	ret
;
.L10	ld	hl,hldtab	; Start at base of held-table
	ld	c,a		; No of held notes to c
	ld	b,0		; Search count
	ld	a,(evbufg+1)	; Note-no to search for
	cpir			; Do search
	ret			; Return hl, bc & Z flag


;------------------------------------------------------------------------------
; Remove note from Held-table
;
; Note: This is designed to be called straight after fndhld.
;
; In:	hl pointing to location ABOVE the pitch to be removed
;	bc holding count of table entries above the pitch to be removed
;
; Out:  nheld updated & Z condition if now = 0
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

remhld	ld	a,c
	or	a		; Are there any entries above pitch to remove?
	jr	z,.L80		; Jump if not
;
	ld	e,l
	ld	d,h
	dec	e		; ldir destination starts ON pitch to remove


; * Shift down held-pitches

	push	bc		; Keep variables for velocity table
	push	de
	push	hl
	ldir


; * Shift down held-velocities

	pop	hl		; Recover pointers, etc
	pop	de
	pop	bc
;
	set	3,e		; Move up to velocity section of table
	set	3,l
	ldir


; * Update held-note count & return

.L80	ld	hl,nheld
	dec	(hl)
	ret			; Note: returns Z set if nheld now = 0


;------------------------------------------------------------------------------
; Transfer Held-table to Cpitch table
;
; If TP build is off, this clears the CP table, converts the held notes into
; Cpitches (ie relative to keynote), puts them in the CP table and switches
; them all on.
;
; If TP build is on, it does the following for each held note:
;
; 1. Converts it to a Cpitch (ie relative to keynote)
; 2. Searches to see if it is in CP table already
; 3. If not, adds it to CP table
;
; In:	ix pointing to base of PST
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

hld2cp	call	tpbld?		; TP build set?
	jr	nz,.bld		; Jump if so


; * Here if TP build is off
;   -----------------------
	call	cpsof		; Switch off all existing Cpitches
;
	push	ix
	pop	hl
	ld	de,cptab.
	add	hl,de
	ex	de,hl		; Base of CP table in de ...
	push	de		; ... and on stack


; * Transfer held table + velocities to CP table

	ld	hl,hldtab
	ld	bc,10H
	ldir			; Do transfer
;
	ld	a,(nheld)
	ld	(ix+ncp.),a	; Update Cpitch count


; * Convert to true Cpitches (relative to keynote)

	ld	b,a		; Loop count
	pop	hl		; Get base of CP table
	ld	c,(ix+knote.)
;
.loop1	ld	a,(hl)		; Get CP table entry
	sub	c		; Subtract keynote
	ld	(hl),a		; Put back in table
	inc	l
	djnz	.loop1
;
	call	cpson		; Switch on all new Cpitches
	ret


; * Here if TP Build is set
;   -----------------------

.bld	ld	hl,hldtab
	ld	a,(nheld)
	ld	b,a		; Loop count


; * Loop for each held note

.loop2	push	bc
	push	hl
;
	ld	a,(hl)		; Get held-pitch
	sub	(ix+knote.)	; Subtract keynote
	ld	(tmpcp),a	; Keep in temp Cpitch store for fndcp & addcp
;
	set	3,l
	ld	a,(hl)		; Get held-pitch velocity
	ld	(tmpcp+1),a	; Keep in temp store for addcp
;
	call	fndcp		; Is pitch already in CP table?
	call	nz,addcp	; If not, add it
;
	pop	hl
	inc	l		; Move up to next held pitch
	pop	bc
	djnz	.loop2		; Loop for all held pitches
;
	ret


;------------------------------------------------------------------------------
; Add Cpitch to Cpitch table
;
; This routine inserts a new Cpitch and its associated velocity into the Cpitch
; table for the current process, updating ncp.  If the Cpitch table is already
; full, it moves down the top 7 Cpitches in the table overwriting the lowest
; entry, then inserts the new Cpitch at the top.
;
; The routine also handles switching on and off of Cpitches as reqd.
;
; In:	ix pointing at base of PST
;	New Cpitch in tmpcp
;	New Cpitch velocity in tmpcp+1
;
; Out: 	NZ condition (ncp is > 0)
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

addcp	push	ix
	pop	hl
	ld	de,cptab.
	add	hl,de		; hl now pointing at Cpitch table
;
	ld	a,(ix+ncp.)
	cp	8		; Already 8 Cpitches in CP table?
	jr	z,.ful


; * Here if CP table not yet full

	ld	e,a
	ld	d,0
	add	hl,de		; hl now pointing at next slot in held table
;
	ld	a,(tmpcp)	; Get new Cpitch
	ld	c,a		; Keep for cpon call
	ld	(hl),a		; Put at top of table
;
	set	3,l		; Move up to velocity table
	ld	a,(tmpcp+1)	; Get velocity
	ld	b,a		; Keep for cpon call
	ld	(hl),a		; Put velocity in table
;
	call	cpon		; Switch on new Cpitch
	inc	(ix+ncp.)	; Update no of Cpitches
	ret


; * Here if CP table full

.ful	ld	c,(hl)		; Get lowest Cpitch in table
	push	hl
	call	cpof		; Switch it off
	pop	hl
;
	ld	e,l
	ld	d,h
	inc	l
	ld	bc,7
	ldir			; Shift down top 7 Cpitches overwriting lowest
;
	ld	a,(tmpcp)	; Get new Cpitch
	ld	(de),a		; Put at top of table
;
	inc	e		; Move up to base of Cpitch velocity table
	inc	l
	ld	bc,7
	ldir			; Shift down top 7 vels overwriting lowest
;
	ld	a,(tmpcp+1)	; Get new velocity
	ld	(de),a		; Put at top of table
;
	ld	b,a		; Load new velocity for cpon
	ld	a,(tmpcp)
	ld	c,a		; Load new Cpitch for cpon
	call	cpon		; Switch on Cpitch
;
	or	1		; Return NZ condition
	ret


;------------------------------------------------------------------------------
; Find Cpitch in Cpitch-table
;
; In:	ix pointing to base of PST
;	tmpcp holding Cpitch to find
;
; Out: 	Z condition if Cpitch was found in CP table, and:
;	hl pointing to location ABOVE the found Cpitch
;	bc holding count of table entries above the found Cpitch
;
; /af, bc, hl/
;------------------------------------------------------------------------------

fndcp	ld	a,(ix+ncp.)
	or	a		; Any entries in held-table?
	jr	nz,.L10		; If so, do a search
;
	or	0FFH		; Table empty, so return an NZ condition
	ret
;
.L10	push	ix
	pop	hl
	ld	bc,cptab.
	add	hl,bc		; hl now pointing to Cpitch table
;
	ld	c,a
	ld	b,0		; Search count
	ld	a,(tmpcp)	; Cpitch to search for
	cpir			; Do search
	ret			; Return hl, bc & Z flag


;------------------------------------------------------------------------------
; Remove Cpitch from CP table & switch it off
;
; Note: This is designed to be called straight after fndcp.
;
; In:	hl pointing to location ABOVE the Cpitch to be removed
;	bc holding count of table entries above the Cpitch to be removed
;	ix pointing to base of PST
;
; Out:  ncp updated & Z condition if now = 0
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

remcp	ld	a,c
	or	a		; Are there any entries above pitch to remove?
	jr	nz,.L10		; Jump if so
;
	dec	l
	ld	c,(hl)		; Pick up pitch to remove
	jr	.L80


; * Set up variables for down-shift

.L10	ld	e,l
	ld	d,h
	dec	e		; ldir destination starts ON pitch to remove
	ld	a,(de)		; Keep the pitch which will be removed


; * Shift down Cpitches

	push	bc		; Keep variables for velocity table
	push	de
	push	hl
	ldir


; * Shift down held-velocities

	pop	hl		; Recover pointers, etc
	pop	de
	pop	bc
;
	set	3,e		; Move up to velocity section of table
	set	3,l
	ldir
;
	ld	c,a		; Recover Cpitch which has been removed


; * Switch off removed Cpitch, update ncp & return

.L80	call	cpof
	dec	(ix+ncp.)	; Note: returns Z set if nheld now = 0
	ret


;------------------------------------------------------------------------------
; Toggle Cpitch in Cpitch table
;
; In:	ix pointing to base of PST
;	New Cpitch in tmpcp
;	New Cpitch velocity in tmpcp+1
;
; Out:  ncp updated & Z condition if now = 0
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

toglcp	call	fndcp
	jr	nz,.nf		; Jump if not found
;
	call	remcp		; Remove new Cpitch
	ret
;
.nf	call	addcp		; New Cpitch is not in table, so add it
	ret			; Note: Returns NZ condition


;**************** PART 3: ANCILLARY INPUT & RELATED ROUTINES ******************

;------------------------------------------------------------------------------
; Control footswitch On event (CFON) handler
;
; Note: Trigger events are also routed here
;
; /af, bc, de, hl, ix, iy/
;------------------------------------------------------------------------------

A_cfon	call	tpeano?		; TP ext AND NOT ovr
	ret	z		; Return if not true
;
	call	tpcyc?		; TP cycle set?
	jr	z,.norm		; Jump to normal handling if not


; * Here if TP cycle set

	call	cycler		; Move cycle pointer & get ix pointing to PST
	call	nc,cfon_p	; If OK, apply CFON event to new cycle process
	ret


; * Normal CFON handling - apply CFON to all unfrozen processes

.norm	call	setlop		; Point ix at lowest proc in grp & get count
;
.loop	bit	0,(ix+uffg.)	; Is process unfrozen?
	push	bc
	call	nz,cfon_p	; If so, apply CFON event
	pop	bc
;
	ld	de,PSTLEN
	add	ix,de		; Move up to next process
	djnz	.loop		; Loop for 3 or 12 processes
;
	ret


;------------------------------------------------------------------------------
; Control footswitch Off event (CFOF) handler
;
; /af, bc, de, hl, ix, iy/
;------------------------------------------------------------------------------

A_cfof	call	tpeano?		; TP ext AND NOT ovr
	ret	z		; Return if not true
;
	call	tpmom?		; TP momentary set?
	ret	z		; Return if not


; * Apply CFOF to all unfrozen processes

.norm	call	setlop		; Point ix at lowest proc in grp & get count
;
.loop	bit	0,(ix+uffg.)	; Is process unfrozen?
	push	bc
	call	nz,cfof_p	; If so, apply CFOF event
	pop	bc
;
	ld	de,PSTLEN
	add	ix,de		; Move up to next process
	djnz	.loop		; Loop for 3 or 12 processes
;
	ret


;------------------------------------------------------------------------------
; CFON action for 1 process
;
; In	ix pointing to base of PST
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

cfon_p	call	thru?		; Thru proc?
	ret	z		; If so, no action
;
	call	activ?		; Process active?
	jr	z,.pnd		; Jump if not
;
	bit	1,a		; Process stepping?
	jr	nz,.stp		; Jump if so
;
	call	kill_p		; Process is running or holding, so kill it
	ret


; * Process is pending.  Set null Cpitch & branch according to TP step

.pnd	call	z,nulcpt	; Set single null CPitch & default velocity
;
	call	tpstp?		; TP step set?
	jr	nz,.stp		; Jump if so
;
	call	ractiv		; Run-activate process
	ret


; * Here to step or step-activate

.stp	ld	a,"A"		; Step type is 'Ancillary'
	ld	(styp),a
	call	stepr
	ret


;------------------------------------------------------------------------------
; CFOF action for 1 process
;
; In	ix pointing to base of PST
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

cfof_p	call	thru?		; Thru proc?
	ret	z		; If so, no action
;
	call	activ?		; Process active?
	ret	z		; Return if not
;
	bit	1,a		; Process stepping?
	jr	nz,.stp		; Jump if so
;
	call	kill_p		; Process is running or holding, so kill it
	ret
;
.stp	call	dmpnb_p		; Process is stepping, so dump NB
	ret


;******************* PART 4: ACTIVATE/KILL/STEP ROUTINES **********************

;------------------------------------------------------------------------------
; Run-activate
;
; This is called in order to run-activate a process - ie put it in a running
; state.  It may also be called when a process is already running; in this case
; it handles restart, RQ, etc in an orderly fashion.
;
; The Cpitch table should be set up before calling this routine.
;
; In:	ix pointing to base of PST
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

ractiv	bit	0,(ix+plfg.)	; Check that post-latch flag is set
	jr	nz,.L10		; Jump if so (all OK)
;
	call	fkill_p		; plfg not set so do orderly full kill
	ret


; * Branch according to current state

.L10	bit	0,(ix+state.)	; Running?
	jr	nz,.L40		; Jump if so


; * Here if process is not running already

	call	activ?		; Process active?
	call	nz,dmpnb_p
;
	call	chkup		; Check for & handle cnf/proc update requests
				; Also resets redyfg
	call	thrufre		; If seq is free/illegal, kill it
	ret	c		;   and don't proceed
	ret	z		; Also don't proceed if Thru
;
	call	tpexl?		; TP exclusive set?
	call	nz,exlkill	; If so, do special exl kill of all seqs in grp
;
	ld	(ix+plfg.),1	; Set Ckey post-latch flag
	ld	(ix+state.),1	; Set running state
	ld	(ix+uffg.),1	; Set unfrozen flag
;
	ld	a,(ix+knote.)
	ld	(ix+tnote.),a	; Set transpose note := keynote
;
	call	setcled		; Update Ckey LEDs


; * TP align handling

	call	tpaln?		; TP align set?
	jr	z,.L40		; Jump if not
;
	ld	a,(realnfg)
	or	a		; Re-align requested?
	call	nz,srst_m	; If so, restart silent ptrs for all procs
	xor	a
	ld	(realnfg),a	; Flag that alignment has now been done
;
	call	aln_p		; Align process (nep := snep, net := snet)
	ret			; No more to do in align case


; * TP restart handling

.L40	call	chkrst		; aln & rst dependent restart handling
	ret


;------------------------------------------------------------------------------
; Step-activate & step
;
; This is called in order to step-activate a process or do a step if the proc
; is already in a stepping state.
; A step can be initiated from a Control Key, a MIDI NON event, or an
; ancillary CFON/TRIG event.  These require slight differences in step action,
; so a step type variable (styp) is loaded with "C", "M" or "A" before calling
; this routine.
;
; In:	ix pointing to base of PST
;	styp set up with step type
;	tmpcp holding new Cpitch if this is an "M" step
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

stepr	bit	0,(ix+plfg.)	; Check that post-latch flag is set
	jr	nz,.L10		; Jump if so (all OK)
;
	call	fkill_p		; plfg not set so do orderly full kill
	ret


; * Branch according to current state

.L10	call	dmpnb_p		; NB gets dump in both cases
;
	bit	1,(ix+state.)	; Stepping already?
	jr	nz,.L50		; Jump if so


; * Part 1: Step-activate (Here if process not stepping already)
;   ------------------------------------------------------------

	call	activ?		; Process active?
	call	nz,dmpnb_p	; If so, switch off all notes
;
	call	chkup		; Check for & handle cnf/proc update requests
				; Also resets redyfg
	call	thrufre		; If seq is free/illegal, kill it
	ret	c		;   and don't proceed
	ret	z		; Also don't proceed if Thru
;
	call	tpexl?		; TP exclusive set?
	call	nz,exlkill	; If so, do special exl kill of all seqs in grp
;
	ld	(ix+plfg.),1	; Set Ckey post-latch flag
	ld	(ix+state.),2	; Set stepping state
	ld	(ix+uffg.),1	; Set unfrozen flag
;
	ld	a,(ix+knote.)
	ld	(ix+tnote.),a	; Set transpose note := keynote
;
	call	setcled		; Update Ckey LEDs
;
	call	chkrst

; !!!	ld	a,(curtp)
; 	bit	rst#,a		; TP restart set?
;	call	nz,rstnep	; If so, restart process (nep := sospnt)


; * Part 2: Establish step type & prepare for step accordingly
;   ----------------------------------------------------------

.L50	ld	a,(styp)
	cp	"C"		; Step type = Control Key?
	jr	z,.L55		; Jump if so
;
	cp	"M"		; Step type = MIDI?
	jr	z,.L60
;
	jr	.L80		; Step type must be Ancillary


; * Here if step type = Ckey

.L55	call	tpovr?		; TP override set ?
	jr	z,.L80		; Jump if not
	call	anyhld?		; Are any notes held ?
	jr	z,.L80		; Jump if not
;
	call	hld2cp		; Held table to Cpitch table
	jr	.L80


; * Here if step type = MIDI

.L60	call	tpbld?		; TP build set?
	jr	nz,.L70		; Jump if so
;
	call	cpsof		; Switch off all Cpitches
	ld	(ix+ncp.),0
	call	addcp		; Add Cpitch in tmpcp to CP table
	jr .L80


; * Here if step type = MIDI and TP build is set

.L70	call	fndcp		; Is this Cpitch in table?
	call	nz,addcp	; If not, add it


; * Part 3: Do step using the main single process runner (mrun_p)
;   -----------------------------------------------------------

.L80	call	cur2net		; net := curtim (not RQed)
; !!!	call	cur2st		; Also set sostim := curtim  This is just to
	ei			;   ensure SOME sensible value for sostim
;
; +++ Later: better to sound all events in next 1/2 qtime ???
	call	cur2qt		; Set curtimq := curtim for mrun_p
	call	mrun_p		; Output all simultaneous seq events
	ei
	ret


;------------------------------------------------------------------------------
; Kill current process
;
; This puts a process state back to dead or pending, depending on whether
; TP ext is set.  It is used when the CPitch table empties, or when a single-
; shot seq ends, etc.
;
; Actions:
; 1. If state <> 0, dump the NB to switch all notes off
; 2. Set state & ncp := 0
; 3. If TP ext is off, set plfg & uffg := 0.
;    (If TP ext is on, this only moves process back to pending)
; 4. Update Ckey LED status to off or flashing
;
; Notes: This can be called when process is dead already.
;
; In:	ix pointing to base of PST
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

kill_p	call	dmpnb_p		; Dump NB to switch off all notes
;
	ld	(ix+state.),0
	ld	(ix+ncp.),0
;
	call	tpext?		; TP ext set?
	jr	nz,.L80		; Jump if true


; * Here if TP ext not set - put state to COMPLETELY dead!

	ld	(ix+plfg.),0	; plfg & uffg get reset only if TP ext is off
	ld	(ix+uffg.),0


; * Update Ckey LED status

.L80	call	setcled
	ret


;------------------------------------------------------------------------------
; Full kill of current process
;
; This always puts the process state back to completely dead.  It is used when
; a process is killed from a Ckey, etc
;
; Actions:
; 1. If state <> 0, dump the NB to switch all notes off
; 2. Set state, ncp, plfg & uffg := 0
; 3. Switch off Ckey LED
;
; Notes: This can be called when process is dead already.
;
; In:	ix pointing to base of PST
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

fkill_p	call	dmpnb_p		; Dump NB to switch off all notes
;
	ld	(ix+state.),0
	ld	(ix+ncp.),0
	ld	(ix+plfg.),0
	ld	(ix+uffg.),0
;
	ld	a,(ix+procno.)	; a : = process no
	call	cledof		; Switch off LED
	ret


;------------------------------------------------------------------------------
; Full kill of all 12 procs
;
; This calls fkill_p for procs 0 - 11.
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

fkill_m	ld	hl,fkill_p
	jp	do12


;------------------------------------------------------------------------------
; Exclusive kill
;
; This is a dedicated routine called by the run & step activators when
; TP exclusive is set.  Basically it kills all processes except the current
; proc (either all other procs in the group or all 12 procs if TP group is
; off).
; The only complication is concerned with TP cycle.  If cycle is off, a full
; kill is done to force the states right back to completely dead (state, ncp,
; plfg & uffg reset), so that when TP ext is on, a single Ckey press can
; re-pend one of these procs.  If cycle is on, a normal kill is done, so that
; in the TP ext case all active procs drop back to pending allowing the next
; NON or CFON event to cause a cycle to the next unfrozen pending process.  To
; ensure that procs are never frozen in a pending state, the uffgs are also set
; in this case.
;
; In: ix pointing to base of PST
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

exlkill	push	ix		; Preserve ix through this routine
	ld	e,(ix+procno.)	; (e is unaltered by setlop)
	call	setlop		; Point ix at low proc in group &
				;   set count := 3 or 12
	ld	c,e		; Current proc number now in c


; * Loop for 12 procs or 3 in group

.loop	push	bc
	ld	a,(ix+procno.)
	cp	c		; Is this the current proc?
	jr	z,.nx		; If so, no action
;
	call	tpcyc?		; TP cycle set?
	jr	nz,.L30		; Jump if so
;
	call	fkill_p		; TP cycle not set, ao do full kill
	jr	.nx
;
; Here if TP cycle set
.L30	bit	0,(ix+plfg.)	; Process active or pending?
	jr	z,.nx		; Jump if totally dead
	ld	(ix+uffg.),1	; (Ensures that procs are never frzen & pnding)
	call	kill_p		; Do normal kill (back to pending if TP ext)
;
.nx	pop	bc
	ld	de,PSTLEN
	add	ix,de		; Move up to next process
	djnz	.loop


; * Restore ix & return

	pop	ix
	ret


;------------------------------------------------------------------------------
; Thru & free proc checker
;
; This checks whether current proc is Thru or free/illegal, returning
; condition codes to signal if so.  It also does a full kill of the process if
; free/illegal but not Thru.
;
; In:	ix pointing to PST
;
; Out:	C condition if free or illegal
;	Z (& NC) condition if Thru
;	NB: Calling code should check for C condition before Z condition
;
; /?/
;------------------------------------------------------------------------------

thrufre	call	thru?
	ret	z		; Z return
;
	call	xseqfre		; Is seq free?
	jr	c,.kil
;
	or	0FFH		; NZ/NC return
	ret
;
.kil	call	fkill_p
	scf			; C return
	ret


;***************  PART 5: POINTER & TIME ALIGNMENT ROUTINES *******************

;------------------------------------------------------------------------------
; Check for & handle process restart
;
; This gets called from during seq activation, etc.  It takes one of 3 actions:
; 1. If TP aln is set, it does nothing.
; 2. If TP aln and rst are both reset, it restarts the current process only
;    by calling rst_p.
; 3. If TP aln is reset, but rst is set, it restarts all processes by calling
;    rst_m.
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

chkrst	call	tpaln?
	ret	nz
;
	call	tprst?
	call	nz,rst_m
	call	rst_p
	ret


;------------------------------------------------------------------------------
; Restart procs 0 - 11.
;
; Ints:	DI + EI at lower level
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

rst_m	ld	hl,rst_p
	jp	do12


;------------------------------------------------------------------------------
; Restart one process
;
; This is called from rst_m above and in other places where a sequence restart
; is required.  Note that rel quant will be applied if active.
;
; In:	ix pointing to PST
;
; Ints:	DI + EI at lower level
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

rst_p	call	thru?		; !!! Added 13/1/88:  Ignore if Thru proc
	ret	z
;
	call	dmpnb_p
	call	rstnep		; nep := sospt
	call	set_st		; net & sostim  :=  RQed curtim
	ret


;------------------------------------------------------------------------------
; Set seq start times
;
; Set net & sostim  :=  RQed curtim
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

set_st	di
	call	cur2net		; net := curtim
;
	call	getqptr		; Get pointer to qtab entry for current proc
	ld	(hl),1		; Default qtab count is 1 (altered if RQ on)
;
	call	tprq?		; TP rel-quant set?
	call	nz,rqnet	; Rel-quant the net
;
	call	net2st 		; Set sostim := net
	ei
	ret


;------------------------------------------------------------------------------
; Set seq silent start times
;
; Set snet & sstim  :=  RQed curtim
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

set_sst	di
	call	cur2snet	; snet := curtim
;
	call	getqptr		; Get pointer to qtab entry for current proc
	ld	(hl),1		; Default qtab count is 1 (altered if RQ on)
;
	call	tprq?		; TP rel-quant set?
	call	nz,rqsnet	; Rel-quant the snet
;
	call	snet2sst	; Set sstim := snet
	ei
	ret


;------------------------------------------------------------------------------
; 2 routines: 	rqnet: 	rel-quantise net
; 		rqsnet:	rel-quantise snet
;
; In:	ix pointing to base of PST
;	net or snet set to unquantised time (normally Current Time)
;	rqcnt holding current rq time offset
;	rqlev holding rq level
;
; Out: 	rqnet:	  net  :=  net - rqcnt
;	rqsnet:   snet := snet - rqcnt
;
; /af, bc, hl/
;------------------------------------------------------------------------------

; * Rel-quantise net

rqnet	push	ix
	pop	hl
	ld	bc,net.
	add	hl,bc		; hl now pointing to net
	jr	rqcom


; * Rel-quantise snet

rqsnet	push	ix
	pop	hl
	ld	bc,snet.
	add	hl,bc		; hl now pointing to snet


; * Common code: rqnet & rqsnet.

rqcom	ld	a,(rqlev)
	ld	c,a
	ld	a,(rqcnt)
	ld	b,a
	call	qntise		; Carry out quantisation
	ret


;------------------------------------------------------------------------------
; Rel-quantise a time value (seq start time)
;
; Used in relative quantisation and beat quantisation (in RR mode).
;
; This also syncs up the relevant quant counter in qtab (12/9/87).  The
; algorithm is basically:
; 1) If quantising forward, set qtab count := rqcnt & reset qtab flag.
; 2) If quantising backward, set qtab count := [(rqcnt-1) MOD qtab level] + 1
;    & set qtab flag.  (The -1 & +1 in the above equation is to eliminate a
;    zero result.)
;
; In:	ix pointing to PST
;	hl pointing to 24-bit time to quantise
;	b holding current value of rq down-counter (rqcnt or bsizcnt)
;	c holding rq level (rqlev or btsiz)
;
; /af, bc, hl/
;------------------------------------------------------------------------------

qntise	push	de
	push	hl
	call	getqptr
	ex	de,hl
	pop	hl		; de now pointing to qtab entry, hl to time
;
	ld	a,c
	cp	2
	jr	nc,.L10		; Jump if rq level > 2


; * Here if rq level < 2

	ld	a,1
	ld	(de),a		; qtab counter := 1
	jr	.exit		; Exit without altering 24-bit time


; * rq level >= 2, so determine whether to quantise forward or backward

.L10	ld	a,c
	srl	a		; rqlev/2
	cp	b		; rqlev/2 - rqcnt
	jr	c,.bak		; If rqcnt > qlev/2, quantise backward


; * Here if rqcnt <= rqlev/2.  Quantise forward
;   -------------------------------------------
;
	ld	a,b
	ld	(de),a		; qtab count := rqcnt
	inc	e
	inc	e
	xor	a
	ld	(de),a		; Reset qtab flag
;
; Time offset := + (rqcnt-1).   Note that rqcnt is always >= 1.
	dec	b		; !!! 12/12/87
	ld	a,(hl)		; LSB of time
	add	a,b		; Add cnt
	ld	(hl),a
	jr	nc,.exit
;
	inc	hl
	inc	(hl)		; Mid-byte of time value
	jr	nz,.exit
;
	inc	hl
	inc	(hl)		; MSB of time value
	jr	.exit


; * Here if cnt > lev/2.  Quantise backward
;   ---------------------------------------

; qtab count := [(rqcnt-1) MOD qtab level] + 1
.bak	push	bc
	push	de
	inc	de
	ld	a,(de)		; Get qtab level
	ld	d,a		; d := qtab lev
	ld	a,b
	dec	a		; a := rqcnt - 1
	call	modulo
	ld	a,e
	inc	a		; Modulo val + 1 (ensures it's never 0)
	pop	de
	ld	(de),a		; Set qtab count
	inc	de
	inc	de
	ld	a,1
	ld	(de),a		; Set qtab flag
	pop	bc
;
; Time offset is - (rqlev - rqcnt + 1).

	ld	a,c
	sub	b		; rqlev - rqcnt
	inc	a		; !!! 12/12/87
	ld	b,a		; b = (rqlev - rqcnt + 1)
;
	ld	a,(hl)		; LSB of time
	sub	b		; Subtract offset
	ld	(hl),a		; Update time
	jr	nc,.exit
;
	inc	hl
	ld	a,(hl)		; Mid byte of time value
	sub	1		; Not decrement - must affect carry!
	ld	(hl),a
	jr	nc,.exit
;
	inc	hl
	dec	(hl)		; MSB of time value


; * Common exit point

.exit	pop	de
	ret


;------------------------------------------------------------------------------
; Restart next event pointer (nep := sospt)
;
; In:	ix pointing to base of PST
;
; /a/
;------------------------------------------------------------------------------

rstnep	ld	a,(ix+sospt.)
	ld	(ix+nep.),a
	ld	a,(ix+sospt.+1)
	ld	(ix+nep.+1),a
	ret


;------------------------------------------------------------------------------
; Restart silent next event pointer (snep := sospt)
;
; In:	ix pointing to base of PST
;
; /a/
;------------------------------------------------------------------------------

rstsnep	ld	a,(ix+sospt.)
	ld	(ix+snep.),a
	ld	a,(ix+sospt.+1)
	ld	(ix+snep.+1),a
	ret


;------------------------------------------------------------------------------
; Set SOS time := Current Time
;
; In: ix pointing to base of PST
;
; /a/
;------------------------------------------------------------------------------

cur2st	di
	ld	a,(curtim)
	ld	(ix+sostim.),a
	ld	a,(curtim+1)
	ld	(ix+sostim.+1),a
	ld	a,(curtim+2)
	ld	(ix+sostim.+2),a
	ret


;------------------------------------------------------------------------------
; Set next event time := Current Time
;
; In: ix pointing to base of PST
;
; /a/
;------------------------------------------------------------------------------

cur2net	di
	ld	a,(curtim)
	ld	(ix+net.),a
	ld	a,(curtim+1)
	ld	(ix+net.+1),a
	ld	a,(curtim+2)
	ld	(ix+net.+2),a
	ret


;------------------------------------------------------------------------------
; Set silent next event time := Current Time
;
; In: ix pointing to base of PST
;
; /a/
;------------------------------------------------------------------------------

cur2snet
	di
	ld	a,(curtim)
	ld	(ix+snet.),a
	ld	a,(curtim+1)
	ld	(ix+snet.+1),a
	ld	a,(curtim+2)
	ld	(ix+snet.+2),a
	ret


;------------------------------------------------------------------------------
; Set sostim := net
;
; /a/
;------------------------------------------------------------------------------

net2st	ld	a,(ix+net.)	; Set sostim := net
	ld	(ix+sostim.),a
	ld	a,(ix+net.+1)
	ld	(ix+sostim.+1),a
	ld	a,(ix+net.+2)
	ld	(ix+sostim.+2),a
	ret


;------------------------------------------------------------------------------
; Set sstim := snet
;
; /a/
;------------------------------------------------------------------------------

snet2sst:
	ld	a,(ix+snet.)
	ld	(ix+sstim.),a
	ld	a,(ix+snet.+1)
	ld	(ix+sstim.+1),a
	ld	a,(ix+snet.+2)
	ld	(ix+sstim.+2),a
	ret


;------------------------------------------------------------------------------
; Align current process
;
; Actions:	nep := snep
;		net := snet
;
; In:	ix pointing to base of PST
;
; /a/
;------------------------------------------------------------------------------

aln_p	ld	a,(ix+snep.)
	ld	(ix+nep.),a
	ld	a,(ix+snep.+1)
	ld	(ix+nep.+1),a
;
	ld	a,(ix+snet.)
	ld	(ix+net.),a
	ld	a,(ix+snet.+1)
	ld	(ix+net.+1),a
	ld	a,(ix+snet.+2)
	ld	(ix+net.+2),a
	ret


;------------------------------------------------------------------------------
; Re-align procs 0 - 11
;
; This gets called from ractiv when it detects that TP align is set and a
; re-align has been requested (realnfg = 1).  This routine restarts the silent
; runner for processes 0 - 11.  This is also called from ur.
;
; NB: This will cause immediate PST/Config updates if any are pending (see
;     srst_p below)
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

srst_m	ld	hl,srst_p
	jp	do12


;------------------------------------------------------------------------------
; Re-align single process
;
; This restarts the silent runner for a single process.  It should only be
; called from srst_m above, never on its own (as the whole point is to keep
; all seqs in alignment!)
;
; Actions:
; 1. If config/proc update request is pending, do it.  This is to ensure that
;    the silent pointers are always pointing to the 12 assigned seqs of the
;    CURRENT config, never at seqs from a previous config.
; 2. Set snep  :=  sospt
; 3. Call set_sst to set snet & sstim  :=  RQed curtim
;
; /a, bc, de, hl, iy/
;------------------------------------------------------------------------------

srst_p	call	chkup		; Check for & handle cnf/proc update requests
	call	rstsnep		; snep := sospnt
	call	set_sst
	ret


;****************** PART 6: TRIGGER PROFILE CHANGE ROUTINES *******************

;------------------------------------------------------------------------------
; Trigger Profile action routines
;
; This is called when a TP specifier is picked up from the ib/pb and when a
; TP change is invoked during a config change.
;
; Any actions which have to occur immediately on receipt of the TP specifier
; are in these routines.  These are:
;
; 1. Init the cycle pointers (ltp)
; 2. Init grpno := 0 (htp)
;
; Routine A_ltp also sets realnfg when a TP aln ON transition occurs.  This
; gets detected in ractiv on the next run-activation and causes a call to
; srst_m - ie a restart of all 12 silent align pointers.)
;
; In:	de pointing to TP specifier  (New TP byte in next location)
;
; Out: 	de moved up one byte
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

; * Low TP specifier
;   ----------------

A_ltp	inc	de		; Move up to new TP byte
	ld	a,(de)
	ld	b,a		; New TP value to b
	ld	hl,curtp
	xor	(hl)		; Fresh changes to a
	ld	c,a		; ... and to c
;
	ld	a,b		; Get new TP
	call	wrsglob		; Update curtp in semi-global block
;
	and	c		; Only interested in fresh TP bit ON transitns
	ld	c,a		; Keep in c
;
	call	tpleds		; Update LEDs to reflect curtp


; * Check for TP aln ON transition.  If so, set re-align flag

	bit	aln#,c		; Has TP aln just been switched on?
	jr	z,.L20		; Jump if not
;
	ld	a,1
	ld	(realnfg),a	; Request a re-alignment


; * Check for TP cycle On transition.  If so, init the cycle pointer table

.L20	bit	cyc#,c		; TP cycle On transition?
	call	nz,rstcyp	; If so, reset cycle pointers
	ret


; * High TP specifier
;   -----------------

A_htp	inc	de
	ld	a,(de)
	and	00011111B	; Only lower 5 bits are TP
	ld	b,a		; New TP value to b
	ld	hl,curtp+1
	xor	(hl)		; Fresh changes to a
	ld	c,a		; ... and to c
;
	ld	a,b		; Get new TP
	call	wrsglob		; Update curtp+1 in semi-global block
;
	and	c		; Only interested in fresh TP bit ON transitns
	ld	c,a		; Keep in c
;
	call	tpleds		; Update LEDs to reflect curtp


; * Check for TP group On transition.  If so, init group no

	bit	grp#,c
	jr	z,.L20
;
	xor	a
	ld	(grpno),a	; grpno := 0


; * Check for TP mom On transition.  If so, freeze all active processes

.L20	bit	mom#,c
	call	nz,frz_m
	ret


;------------------------------------------------------------------------------
; Freeze active processes
;
; Unless TP cycle is on, this resets the unfrozen flags for all of procs
; 0 - 11 (in all groups) which have state > 0.  It is called from A_ltp when a
; TP mom On transition occurs.
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

frz_m	call	tpcyc?
	ret	nz		; No freezing if TP cycle on
;
	ld	hl,.rtn
	jp	do12		; Do $rtn for procs 0 - 11
;
; Routine to execute for each process
.rtn	call	activ?		; Process active?
	ret	z
;
	ld	(ix+uffg.),0	; Reset 'unfrozen' flag
	ret


;------------------------------------------------------------------------------
; Compression subroutines: TP bit checkers / ktrig checker / etc
;
; /af/
;------------------------------------------------------------------------------

; * Lower TP

tprst?	ld	a,(curtp)
	bit	rst#,a
	ret

tpaln?	ld	a,(curtp)
	bit	aln#,a
	ret

tprq?	ld	a,(curtp)
	bit	rq#,a
	ret

tpext?	ld	a,(curtp)
	bit	ext#,a
	ret

tpstp?	ld	a,(curtp)
	bit	stp#,a
	ret

tpnpt?	ld	a,(curtp)
	bit	npt#,a
	ret

tpcyc?	ld	a,(curtp)
	bit	cyc#,a
	ret

tptrn?	ld	a,(curtp)
	bit	trn#,a
	ret


; * Upper TP

tpovr?	ld	a,(curtp+1)
	bit	ovr#,a
	ret

tpbld?	ld	a,(curtp+1)
	bit	bld#,a
	ret

tpgrp?	ld	a,(curtp+1)
	bit	grp#,a
	ret

tpexl?	ld	a,(curtp+1)
	bit	exl#,a
	ret

tpmom?	ld	a,(curtp+1)
	bit	mom#,a
	ret


; * Mixed TP bit check
; Out:	NZ condition if ext AND NOT ovr
; /af/

tpeano?	call	tpext?
	ret	z		; Z return if TP ext not set
;
	jr	tptano?.com		; Jump to code below


; * Mixed TP bit check
; Out:	NZ condition if trn AND NOT ovr
; /af/

tptano?	call	tptrn?
	ret	z		; Z return if TP trn not set
;
.com	ld	a,(curtp+1)
	cpl			; Invert bits
	bit	ovr#,a		; Z return if TP ovr IS set
	ret


; * Mixed TP bit check
; Out:	NZ condition if rst AND NOT aln.
; /af/
;
;tprana?	call	tprst?
;	ret	z		; Z return if TP rst not set
;
;	cpl			; Invert bits
;	bit	aln#,a		; Z return if TP aln IS set
;	ret


; * Check state of ktrig

ktrig?	ld	a,(ktrig)
	or	a
	ret


; * Check if nheld = 0

anyhld?	ld	a,(nheld)
	or	a
	ret


; * Check if process is active - ie (ix+state.) <> 0

activ?	ld	a,(ix+state.)
	or	a
	ret


; * Check if process is a "Thru" proc (ie thru seq embedded)

thru?	ld	a,(ix+sqno.)
	cp	0FFH
	ret
