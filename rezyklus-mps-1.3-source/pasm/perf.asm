;******************************************************************************
; MPS Source Code.  				Copyright ZYKLUS Ltd 1987
;******************************************************************************
;
; Module: PERF	 Performance code.
;
; For version 1 release the following are not supported:
;
; 1. Punch points.  (v1 punch-ins are manual only)
; 2. Compacted perfs
;
;******************************************************************************
; PRK  8/10/87.  Module started.
;******************************************************************************


CURBNK	=	1


; extern	vram, mstabs, ivtab, intret, hldtab, oldtab, ontab
; extern	fltab, cytab, rngtab, roftab, lnbuf, nfbufs, inbuf, prfbuf
; extern	mobufs, evbufi, evbufg, evbufp, evbufr, evbufx, tnofbuf
; extern	strbuf, vars, modeno, mtabptr, ievlen, ievcnt, ibfre, ibadd
; extern	ibrem, icsf, iccnt, tc1, curtim, curtimb, curtimc, moccnt
; extern	rqlev, rqcnt, btsiz, bsizcnt, mtocnt, flocnt, nbeats, btcnt
; extern	beepcnt, whsf, whcnt, whact, memima, ancoima, crsima
; extern	pbfre, pbadd, pbrem, nheld, grpno, ktrig, styp
; extern	cnfptr, varslen, stktop
; extern	procno., pupfg., sqno., sqtyp., sospt., knote., rmode., dschn.
; extern	dsmst., velrat., plfg., state., uffg., nep., net., snep., snet.
; extern	ncp., tnote., nbmsb., nbfre., nbfrl., nbfen., nbprv., nbrem.
; extern	cptab., mobfre., tisfg., mobadd., mobrem., siod., sioc.
; extern	sflcnt, kbnkno, msta, mstb, mstc, mstd, btfg, running, qtab
; extern	dfocnt, dfofg, actid, locatfg, scrafg, lep, let, mutfg.
; extern	prfpst, redyfg, realnfg

; extern	nvram, globlk, membnk, cksrce, icppqn, ocppqn, mocctl, dfmsk
; extern	ancpmsk, mtctl, perlen, globlen, verif, wrpkey, curtem
; extern	nxtem, curcnf, nxcnf, curprf, curtp, sixtab, pixtab, sqhdrs
; extern	pfhdrs, cnfigs, seqs
; extern	Ctp., Ctem., Crq., Crng., Cnam.

; extern	getibev, ungibev, inipb, rstcyp, incct, runcnts, mtswit
; extern	ixpst, dmpnb_p, dmpnb_m, mrun_p, run_m, nbrun_p, fkill_m
; extern	wrsglob, rsttim, wrsglob, getsopa
; extern	cur2st, setqt, cur2net, setact, xseqfre
; extern	setctrs, setwhsf, disaclk, enaclk, cmp24r
; extern	znoncnt, btdis, chkbt, dfrecon, dfof, chkdfof, calcfre
; extern	T_whinc, T_whdec, T_enter, cursor_off, dismes
; extern	iniscra, endrec, recnon, recnof, recshrt, reclng, movifuc
; extern	prr2psr, deftab, hevdef, hev_b1j, hev_b1c, ld3, filz, filz3
; extern	do12, clrdis, tmpstop, scrafre, urp
; extern	ckyon, ckyof, defdis, locdis

; Graham's variables & routines:
; extern	open_lenp, tmpend
; extern	fp_dis, tim_calc_i, mem_dsp, selperf, src_prc_001c

; global	iniprf, prr, locmsp, getpbev, prun, putpb, putpb1, calcmsp
; global	rstprf, prrdist, prfcky, stub?, inistub


;!!!!!!!!!!!!!!!!!!!!!! PSR stub for testing !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!

;	extern	open_perf, psr2prr, psr2psp
;	global	psr
;
;psr	xor	a
;	call@	open_perf,2
;	call	urp
;	call	clrdis
;
;$loop	call	getibev
;	jr	c,$loop		; Loop if no events ready
;
;	ld	a,(hl)
;	cp	RS_P		; Run/Stop press?
;	jp	z,psr2prr
;	cp	PLY_P		; Play key press?
;	jp	z,psr2psp
;	jr	$loop


;!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!


;***********  PERFORMANCE INITIALISATION  (ENTRY TO PSP MODE)  ****************

;------------------------------------------------------------------------------
; Select & initialise performance.
;
; This is called from the mode link code on entry to PSP from a normal mode.
; It allows the user to select a performance number then initialises all the
; relevant data structures.
;
; Out: 	C condition if cancelled or error
;
; /af, bc, de, hl, ix, iy/
;------------------------------------------------------------------------------

iniprf	call_bank	selperf,2	; Graham's performance select code
				; Returns new performance number in a
	ret	c		; C return if cancelled or error
;
	ld	hl,curprf
	call	wrsglob		; Update perf number
	call	rstprf		; Restart performance
	call	defdis		; Ensure there is a default display even if
				;   perf is free

; * If performance is not free, pick up the initial specifiers

	call	xseqfre		; Is perf free?
	call	nc,prun		; If not. get all perf events at time 0 ...
				; ... and transfer them to pb
				;
	or	a		; NC return means proceed to PSP mode
	ret


;------------------------------------------------------------------------------
; Restart Perf
;
; Note: assumes curtim is 0 on entry
;------------------------------------------------------------------------------

rstprf	ld	ix,prfpst	; Perf PST
	call	dmpnb_p		; Dump performance NB
	call	inipb		; Init PB


; * Init perf PST

	ld	a,(curprf)
	ld	(ix+sqno.),a	; (Perf no)
;
	call	getsopa		; Get start of perf address from sixtab (in de)
	ld	(ix+sospt.),e
	ld	(ix+nep.),e
	ld	(ix+sospt.+1),d
	ld	(ix+nep.+1),d
;
	call	cur2st		; sostim := 0
	call	cur2net		; net := 0
;
	ld	(ix+dschn.),0
	ld	a,1
	ld	(ix+rmode.),a	; rmode := single-shot
	call	setact		; Set plfg, state, etc
	ret


;**********************  PRR MODE INITIALISATION  *****************************

;------------------------------------------------------------------------------
; PRR entry point
;------------------------------------------------------------------------------

prr	call	fkill_m		; Ensure procs 0 - 11 are dead
	ld	a,1		; Flag to tim_calc_i that it's a perf
	call_bank	tim_calc_i,1	; Calculate static time variables
	call	setctrs		; Set static counter values from this
				; (current values ignored)
	call	prrdis		; PRR mode display
;
	ld	a,1
	call	setwhsf
	call	znoncnt		; Zero the notes-on count


; * Branch according to state of perf

	call	stub?		; Is perf a stub or less ( < 7 events ) ?
	jr	nc,.nstub	; Jump if not a stub


; * Here if stub perf: will record direct to perf

	xor	a
	ld	(scrafg),a	; NOT recording to scratch perf
	inc	a
	ld	(redyfg),a	; Force restart on first process activation
	ld	(realnfg),a	; Also re-align
	call	rsttim
	call	btdis		; Display bar/beat (curtim = 0) & % free memory
	call	enaclk		; Enable master clock
	jr	pr0		; Go to PRR state 0


; * Here if perf is not a stub: use scratch perf

.nstub	xor	a
	ld	(redyfg),a	; Ensure no restart on first run activation
	ld	(realnfg),a	; Also no re-align
	inc	a
	ld	(scrafg),a	; Flag that we will use scratch perf
;
	call	btdis		; Display bar/beat & % free memory
	call	loccur		; Locate to current time
	call	prrdis		; Restore normal display
	call	enaclk		; Enable master clock
	jr	pr1		; Go to PRR state 1 (monitoring)


;**************  PRR MODE STATE 0 - WAITING FOR CKEY PRESS  *******************

;------------------------------------------------------------------------------
; PRR state 0
;
; This is a ready state which it enters if perf is a stub or less than a stub!
; It waits for the first Ckey press, moving to state pr2 when found.  All other
; events are passed using deftab so that config, tempo and TP can be updated.
; On passing from this mode to pr2 the final values of config, tempo and TP
; are put in the perf stub.  Note that the clock runs but the displayed time
; is not updated - this is because time gets reset on moving to pr2.
;------------------------------------------------------------------------------

pr0	ld	ix,prfpst	; Perf PST
	call	getibev
	jr	c,pr0		; Loop if no events ready
;
	ex	de,hl		; Input event pointer to de
	ld	hl,pr0tabj	; pr0 router table for jumps
	call	hev_b1j		; Handle event (bank 1 jumps)
;
	ld	hl,deftab	; Use default table for other events
	call	hev_b1c		; Handle event (bank 1 calls)
	jr	pr0


; * pr0 event router table (jumps)

pr0tabj	defb	.len+UNDTYP	; Undescripted with Ckey handlers
;
	defw	pr0_pr2		; Ckey press: start recording
	defw	0000H		; Ignore Ckey releases
;
	defb	RS_P		; Run/Stop key press
	defw	prr2psr		; Link to PSR mode
;
	defb	RSF_ON		; Run/Stop footswitch
	defw	prr2psr		; Link to PSR mode
;
	defb	MI_STOP		; MIDI Stop command
	defw	prr2psr		; Link to PSR mode
;
.len	equ	($-pr0tabj-5)/3


;------------------------------------------------------------------------------
; Transition: pr0 to pr2.  Caused by first Ckey press event.
;------------------------------------------------------------------------------

pr0_pr2	call	ungibev		; "Unget" the Ckey press event
	call	rsttim		; Restart from curtim 0
	call	inistub		; Init perf stub: SOS + 4 specifiers + EOS
				; Also inits length/tmpend/lep/let/sdu_free
	jr	pr2


;**********************  PRR MODE STATE 1 - MONITORING  ***********************

;------------------------------------------------------------------------------
; PRR State 1.
;
; Only comes here if perf > stub.  Monitors existing perf, waiting for an
; event to start recording on scratch perf.
;------------------------------------------------------------------------------

; * Handle live events (eg start/stop)

pr1	ld	ix,prfpst	; Perf PST
	call	getibev		; Get input event if any
	jr	c,.L20		; Jump if no events
;
	ex	de,hl		; Input event pointer to de
	ld	hl,pr1tabj	; pr1 router table for jumps
	call	hev_b1j		; Handle event (bank 1 jumps)
;
	call	srecev?		; Should event cause recording to start?
	jr	z,pr1_pr2	; Jump if so


; * Handle performance events

.L20	call	prun		; Performance runner
	call	getpbev		; Get perf buffer event if any
	jr	c,.L40		; Jump if none
;
	call	prfcky		; Perf Ckey event handler (On/Off)
	call	nz,hevdef	; If not Ckey event, use default event handler


; * Run all active procs + perf & handle bar/beat display

.L40	call	run_m		; Call runner
	call	chkbt		; If beat trans, update bar/beat & % memory
	jr	pr1


; * pr1 event router table (jumps)

pr1tabj	defb	.len+UNDTYP	; Undescripted with Ckey handlers
;
	defw	pr1_pr2		; Ckey press: start recording
	defw	0000H		; Ignore Ckey releases
;
	defb	RS_P		; Run/Stop key press
	defw	prr2psr		; Link to PSR mode
;
	defb	RSF_ON		; Run/Stop footswitch
	defw	prr2psr		; Link to PSR mode
;
	defb	MI_STOP		; MIDI Stop command
	defw	prr2psr		; Link to PSR mode
;
	defb	MI_SNGP		; MIDI Song Pointer
	defw	pr1msp		; NB: This is effectively a call (rets to pr1)
;
.len	equ	($-pr1tabj-5)/3


;------------------------------------------------------------------------------
; Check for events which start recording (transition to pr2)
;
; Note: Ckey events also start recording but are handled separately.
;
; In: 	de pointing to event ID byte
;
; Out:	Z condition if event should cause transition to pr2
;
; /af, bc, hl/
;------------------------------------------------------------------------------

srecev?	ld	hl,.xtab	; Search table
	ld	bc,.len
	ld	a,(de)		; ID byte to search for
	cpir			; Do search
	ret


; * Table of events which cause exit from pr1

.xtab	defb	MI_NON
	defb	MI_CM
	defb	MI_PB
	defb	MI_PRG
	defb	CF_ON
	defb	TRIG
	defb	ENT_P
	defb	ENF_ON
	defb	LTPSPE
	defb	HTPSPE
	defb	WHINC
	defb	WHDEC
.len	equ	$-.xtab


;------------------------------------------------------------------------------
; pr1 MIDI Song Pointer support
;------------------------------------------------------------------------------

pr1msp	call	locmsp		; Do MSP locate
	call	prrdis		; Restore normal PRR display
	jr	pr1


;------------------------------------------------------------------------------
; Link: pr1 to pr2.  Start recording on scratch seq
;------------------------------------------------------------------------------

pr1_pr2	call	ungibev		; "Unget" event
	call	iniscra		; Init the scratch seq
;
	xor	a
	ld	(nheld),a	; Ensure next kbd event causes ktrig action

; ... drops through to pr2

;**********************  PRR MODE STATE 2 - RECORDING  ************************

;------------------------------------------------------------------------------
; PR State 2 main loop.  Recording.
;------------------------------------------------------------------------------

; * Event handling.  NB: Loops round this till ib is empty so that event
;   handling takes priority over calling the runner

pr2	ld	ix,prfpst	; Perf PST
	call	getibev
	jr	c,.L40		; Jump if no events ready
;
; First router: JUMPS
	ex	de,hl		; Input event pointer to de
	ld	hl,pr2tabj	; pr2 router table for jumps
	call	hev_b1j		; Handle event (bank 1 jumps)
;
; Second router: CALLs to ACTion routines using deftab
	ld	a,(evbufg+1)	; Preserve note-number for event recorder
	push	af		;   (Can get altered by ranger)
	push	de		; Also keep event pointer
;
	xor	a
	ld	(actid),a	; Action ID: Init to 0. Some events set 1 or 2.
	ld	hl,deftab
	call	hev_b1c		; Handle event (bank 1 calls)
;
; Third router: CALLs to event recorders
; Note: Events actioned above are ALSO routed here to record them
	pop	de		; Recover event pointer
	pop	af		; And original note number
	ld	(evbufg+1),a
;
	ld	hl,pr2tabc	; pr2 router table for calls
	ld	ix,prfpst	; Perf PST
	call	hev_b1c		; Handle event (bank 1 calls)
	ei			; Event recorders may disable ints
	jr	pr2		; Loop back so that ev. handling takes priority


; * If still in ready state (redyfg set), reset time & don't run

.L40	ld	a,(redyfg)
	or	a
	jr	z,.L60
;
	di
	ld	hl,curtim
	call	filz3		; curtim := 000000H.  Note: the counters run,
	ei			;   but get zeroed when ready state ended.
	jr	pr2


; * Run all active procs & handle beat transition display ("REC" etc)

.L60	call	run_m
	call	chkbt		; If beat trans, update bar/beat & % memory
	call	nz,dfrecon	; If beat trans, display flash "REC" on
	call	chkdfof		; Check for & handle display flash off
	jr	pr2


;------------------------------------------------------------------------------
; Performance Run Record state 2 event router tables
;------------------------------------------------------------------------------

; * Jumps

pr2tabj	defb	.len+UNDTYP+NCKTYP	; Undescripted & no Ckey handlers
;
	defb	RS_P		; Run/Stop key press
	defw	pr2stop		; Basically: link to PSR mode
;
	defb	RSF_ON		; Run/Stop footswitch
	defw	pr2stop		; Basically: link to PSR mode
;
	defb	MI_STOP		; MIDI Stop command
	defw	pr2stop		; Basically: link to PSR mode
;
.len	equ	($-pr2tabj-1)/3


; * Calls to event recorders

pr2tabc	defb	.len+UNDTYP	; Undescripted type table (all bank 1 calls)
;
	defw	pr2cky		; Ckey press: Special pr2 handling to translate
	defw	pr2cky		; Ckey release: Ditto
;
	defb	MI_NON		; Note-on
	defw	recnon
;
	defb	MI_NOF		; Note-off
	defw	recnof
;
	defb	MI_PPR		; Poly-pressure
	defw	reclng		; Record as long event
;
	defb	MI_CM		; Controller/mode
	defw	reclng		; Record as long event
;
	defb	MI_PB		; Pitch-bend
	defw	reclng		; Record as long event
;
	defb	MI_PRG		; MIDI program change
	defw	reclng		; Record as long event
;
	defb	MI_CPR		; MIDI channel pressure
	defw	reclng		; Record as long event
;
	defb	CF_ON		; Control footswitch on
	defw	recshrt		; Record as short event
;
	defb	CF_OF		; Control footswitch off
	defw	recshrt		; Record as short event
;
	defb	TRIG		; Trigger event
	defw	pr2trig		; Requires special pr2 handling to translate
;
	defb	LTPSPE		; Low TP specifier
	defw	reclng		; Record as long event
;
	defb	HTPSPE		; High TP specifier
	defw	reclng		; Record as long event
;
	defb	WHINC		; Wheel increment
	defw	pr2whi		; Requires special pr2 handling to translate
;
	defb	WHDEC		; Wheel decrement
	defw	pr2whd		; Requires special pr2 handling to translate
;
	defb	ENT_P		; Enter press
	defw	pr2entp		; Requires special pr2 handling to translate
;
	defb	ENF_ON		; Enter footswitch on
	defw	pr2entp		; Requires special pr2 handling to translate
;
	defb	PRF_P		; Perf key press
	defw	retry		; Re-try
;
.len	equ	($-pr2tabc-5)/3


;------------------------------------------------------------------------------
; Re-try
;
; Comes here if PERF key is pressed while recording.  If recording direct to
; the performance (not scratch perf), it allows a re-try by scrapping the
; performance and looping back to the PRR entry point
;------------------------------------------------------------------------------

retry	ld	a,(scrafg)
	or	a
	ret	nz		; If using scratch perf, ignore event
;
 	call	disaclk		; Disable clock
	call	inistub
	pop	af		; Clear ret'n address from stack
	jp	prr		; Go back to PRR entry point for re-try


;------------------------------------------------------------------------------
; Stop recording (pr2 to PSR transition)
;------------------------------------------------------------------------------

pr2stop	call	dfof		; Display flash area off
	call	endrec		; Fix/Quantise EOS marker etc
	call	pchkrpl		; Check for & handle replace (Perf version)
	jp	prr2psr


;------------------------------------------------------------------------------
; PRR mode 2: special event recorder routines
;
; The following routines handle events which get translated by the ACTion
; routines.  In all cases, actid has a code indicating what the ACTion
; routine did, and hence what translation is reqd.
;------------------------------------------------------------------------------

; * Trigger event: translate to control footswitch on event

pr2trig	ld	a,CF_ON
	ld	(evbufg),a	; Overwrite trig event with CF_ON
	jp	recshrt		; Record as short event


; * Wheel inc/dec events: translate to tempo inc/dec or ignore

pr2whi	ld	a,TEMINC
	jr	pr2whd.com

pr2whd	ld	a,TEMDEC
;
; Inc/Dec common code
.com	ld	(evbufg),a	; Overwrite wheel event with tempo event
	ld	a,(actid)
	or	a		; Did event cause a tempo change?
	call	nz,recshrt	; If so record TEMINC/TEMDEC as short event
	ret


; * ENTER press event: translate to tempo/config specifier or ignore.

pr2entp	ld	hl,evbufg	; Get ready for load
	ld	a,(actid)
	sub	1		; Decode 0/1/2 value
	ret	c		; If actid = 0, ignore event
	jr	nz,.cnf		; If actid = 2, record config specifier
;
; actid = 1, so record a tempo specifier
	ld	(hl),TEMSPE
	inc	l
	ld	a,(curtem)
	ld	(hl),a
	call	reclng
	ret
;
; actid = 2, so record a config specifier
.cnf	ld	(hl),CNFSPE
	inc	l
	ld	a,(curcnf)
	ld	(hl),a
	call	reclng
; !!! 7/12/87: prrdist called in T_enter
; !!!	call	prrdist		; Re-display PRR mode top line
	ret

; * Ckey Press & Release events: translate to On/Off or ignore.

pr2cky	ld	hl,evbufg	; Ready for load
;
	ld	a,(actid)
	sub	1		; Decode 0/1/2 value
	ret	c		; If actid = 0, ignore event
	jr	nz,.off		; If actid = 2, record Off event
;
; Record On event
	res	4,(hl)		; Ensure it's an On event
	jr	.rec
;
; Record Off event
.off	set	4,(hl)		; Ensure it's an Off event
.rec	call	recshrt		; Record as short event
	ret


;*************************  MISC PRR ROUTINES  ********************************

;------------------------------------------------------------------------------
; PRR mode display
;
; This builds a complete display in the following format:
;
;	 ----------------------------------------
;	|180  Mem 87%|Bar 99999 Bt 02: 01| PUNCH |
;	|120  01 02 03 04 05 06 07 08 09 10 11 12|
;	 ----------------------------------------
;
; /?/
;------------------------------------------------------------------------------

prrdis	call	defdis		; Default display (Lower line + LHS)
;
; Display PRR top line
prrdist	call	cursor_off
	ld	hl,prrh1@	; PRR mode headings: line 1
	call	dismes
;
; Display % Memory & Bar/Bt/Fract
	call	btdis		; Display bar/beat & % free memory
	ret


; * Display headings

prrh1@	defb	DLIN1+5		; Cursor pos'n: line 1
	defb	.len
	defb	"Mem   %|Bar       Bt   : 01|       "
.len	equ	$ - prrh1@ - 2


;------------------------------------------------------------------------------
; Is performance a stub?
;
; This routine examines the current performance data to see if it has less than
; 7 SDUs, returning a C condition if so.
;
; In:	open_lenp holding pointer to perf length in header table
;
; Out:	C state if stub or less than stub else NC
;
; /af, hl/
;------------------------------------------------------------------------------

stub?	ld	hl,(open_lenp)
	inc	hl
	ld	a,(hl)
	or	a		; Top byte of length > 0 ?
	ret	nz		; If so, NC return
;
	dec	hl
	ld	a,(hl)
	cp	7		; If >= 7 SDUs NC return
	ret


;------------------------------------------------------------------------------
; Init performance stub
;
; This is called on a transition from pr0 to pr2 state.  It is the equivalent
; of iniseq in RR mode and makes the current performance into a 6-event
; "stub" consisting of:
;
; 		SOS   CNFSPE   TEMSPE   LTPSPE   HTPSPE   EOS
;
; The perf length in header table plus tmpend/lep/let/sdu_free are set
; accordingly.
;
; In:	(ix+sospt.) holding pointer to perf
;	sdulen = 3 or 4
;	open_lenp holding pointer to perf length in header table
;
; Out:	lep pointing at the HTPSPE event
;	tmpend pointing to end of EOS event
;	perf length in header table = 6
;	sdu_free initialised
;	let := 000000H  ( = curtim )
;
; /?/
;------------------------------------------------------------------------------

inistub	ld	ix,prfpst
	ld	l,(ix+sospt.)
	ld	h,(ix+sospt.+1)


; * Make stub, setting lep & tmpend

	ld	(hl),SOS
	call	prrx1
	inc	hl
;
	ld	(hl),CNFSPE
	inc	hl
	ld	a,(curcnf)
	ld	(hl),a
	call	prrx1		; Fill rest of event with 0, moving pointer
;
	ld	(hl),TEMSPE
	inc	hl
	ld	a,(curtem)
	ld	(hl),a
	call	prrx1		; Fill rest of event with 0, moving pointer
;
	ld	(hl),LTPSPE
	inc	hl
	ld	a,(curtp)
	ld	(hl),a
	call	prrx1		; Fill rest of event with 0, moving pointer
;
	ld	(lep),hl	; Point last event ptr at this event
	ld	(hl),HTPSPE
	inc	hl
	ld	a,(curtp+1)
	ld	(hl),a
	call	prrx1		; Fill rest of event with 0, moving pointer
;
	ld	(hl),EOS
	call	prrx1
	ld	(tmpend),hl	; Point tmpend at end of perf


; * Set perf length in header table & sdu_free

	ld	hl,(open_lenp)
	ld	(hl),6		; Set perf length := 6
	inc	hl
	ld	(hl),0
	call	calcfre		; Calculate NVRAM freespace (sdu_free)


; * Set let := 000000H

	ld	hl,let
	call	filz3		; Fill 3 bytes with 0
	ret


; * Compression subroutine

prrx1	call	filz
	dec	hl
	call	movifuc
	ret


;------------------------------------------------------------------------------
; Check for & handle replace: perf version
;
; NB: This is only called prior to a PRR to PSR transition.
;------------------------------------------------------------------------------

pchkrpl	ld	a,(scrafg)
	or	a		; Recorded to scratch seq?
	ret	z		; If not, no replace reqd
;
	call	scrafre		; Also return if nothing recorded
	ret	c


; * Here if new material has been recorded to scratch perf

	call	tmpstop		; All notes off & stop clock
				;
	call_bank	src_prc_001c,2 	; Graham's routine: ask user if he wants to
				;   do a replace, and if so do it.
	ret


;***********************  GENERAL PERF ROUTINES  ******************************

;------------------------------------------------------------------------------
; Perf runner
;
; In
;------------------------------------------------------------------------------

prun	ld	a,1		; Normally run Perf with 1 clock pulse advance
;
; This entry point used by locater for larger advance
prunl	ld	ix,prfpst	; Perf PST
	bit	0,(ix+state.)
	ret	z		; Return if it has reached EOS
;
	call	setqt		; curtimq := curtim + advance
	call	mrun_p		; Main runner
	call	nbrun_p		; NB runner
	ret


;------------------------------------------------------------------------------
; Transfer single byte to PB
;
; This is a general-purpose routine for transferring a single byte into the
; performance buffer.
;
; In:	a	Byte to insert in buffer
;
; Out:	Carry set if not enough space, else NC
;
; /af, c, hl/
;------------------------------------------------------------------------------

putpb1	ld	c,a
	ld	a,(pbfre)
	sub	1			; (Not dec a !)  Space for one byte ?
	ret	c			; Return C condition if not
;
	ld	(pbfre),a		; There is space so update free count
	ld	hl,(pbadd)		; Get add pointer
	ld	(hl),c			; Put byte in buffer
;
	inc	l			; Bump add pointer (100H auto-loop)
	ld	(pbadd),hl		; Update Add pointer
	or	a			; NC condition
	ret


;------------------------------------------------------------------------------
; Transfer block of bytes to PB
;
; This is a general-purpose routine for transferring a block of bytes into the
; performance buffer.
;
; This handles the temporary shift of tempo & low TP specifiers reqd to get
; them through the pb - see SWNOTES for details.
;
; In:	b	Byte count for transfer ( >= 1 )
;	hl	Pointer to lowest byte in block
;
; Out:	Carry set if not enough space, else NC
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

putpb:

; * Check whether shift required

	ld	a,(hl)
	cp	TEMSPE
	jr	z,.shift
	cp	LTPSPE
	jr	nz,.L20		; If neither, skip shift


; * Here for tempo or low TP specifiers: do temp pb shift

.shift	xor	a		; Default value for 2nd data byte
	inc	hl		; Move up to first data byte
	srl	(hl)		; Shift out its lowest bit ...
	rla			; ... and shift it into 2nd data byte
	inc	hl
	ld	(hl),a		; Keep 2nd data byte
;
	dec	hl
	dec	hl		; hl back to start of buffer
	ld	b,3		; Byte count always 3


; * Prepare for transfer

.L20	ld	a,(pbfre)
	sub	b			; Is there space in pb for new block ?
	ret	c			; Return C condition if not
;
	ld	(pbfre),a		; There is space so update free count
	ld	de,(pbadd)		; Get Add pointer
	ld	a,d			; Keep MSB for special fast loop
	ld	c,b
	ld	b,0			; Also transfer count to bc
;
.loop	ldi				; Transfer byte, update pntrs & count
	ld	d,a			; Restore MSB of Add pntr
	jp	pe,.loop		; Loop till whole block transferred
					; (pe condition means bc not = 0)
;
	ld	(pbadd),de		; Update Add pointer
	or	a			; NC condition
	ret


;------------------------------------------------------------------------------
; Get next event from Performance Buffer
;
; Routine getpbev returns the next complete event from the pb, updating the
; pointers.  An event is 1 to 3 bytes long; this routine stops transfer when
; any one of 3 conditions occurs:
;
;   a) A new ID byte ( >= 80H ) is detected in buffer
;   b) The buffer empties (ie the free count = buffer length)
;   c) 3 bytes have been transferred
;
; NB: 	This routine handles restoration of tempo and low TP specifiers which
;	undergo a shift on passing through the pb (see SWNOTES for details).
;	These are returned as 2-byte events in unshifted form.
;
; In:	evbufg supplying 3 free bytes for temp storage
;
; Out:	C condition if buffer empty else NC and ...
;	hl pointing to removed event (ie to base of evbufg)
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

getpbev	ld	a,(pbfre)
	ld	c,a		; Keep free count in c
	sub	PBLEN		; Buffer empty ?
	jr	z,.empty	; If so, set C & ret
;
	neg			; a now has buffer byte count
	ld	b,3		; Max no of bytes to pick up
	cp	b		; Count >= 3 ?
	jr	nc,.L10		; Jump if so
	ld	b,a		; If count < 3, put it in b
;
.L10	ld	hl,(pbrem)	; Source: Buffer remove pointer
	ld	de,evbufg	; Destination: Put bytes in evbufg
	ld	a,(hl)		; Get first byte from buffer


; * Transfer 1 - 3 bytes into evbufg

.loop	ld	(de),a		; Put byte in evbufg
	inc	l		; Inc source pointer (100H auto-loop)
	inc	e		; & dest pointer
	inc	c		; & free count
;
	ld	a,(hl)
	cp	80H		; ID byte ( >= 80H) ?
	jr	nc,.done	; If so, complete event done
	djnz	.loop		; Also complete event if count in b runs out


; * Complete event transferred

.done	ld	a,c
	ld	(pbfre),a	; Keep new free count
	ld	(pbrem),hl


; * Check for tempo or low TP specifier

	ld	hl,evbufg	; Point hl at event
	ld	a,(hl)
	cp	TEMSPE
	jr	z,.shift
	cp	LTPSPE
	jr	nz,.okex	; If neither, just return


; * Here for tempo or low TP specifiers: restore pb shift

.shift	inc	hl
	inc	hl		; Move up to 2nd data byte
	ld	a,(hl)
	rrca			; Move bit 0 into carry
;
	dec	hl
	rl	(hl)		; Shift 1st data byte left, restoring bit 0
				;   from carry
	dec	hl		; Point hl at start of event again


; * Here if returning an event

.okex	or	a		; Set NC condition
	ret


; * Here if buffer empty

.empty	scf			; Set C condition
	ret


;------------------------------------------------------------------------------
; Performance Ckey event handler
;
; This is used in PSP and PRP modes, plus prr1.  It checks whether rcvd event
; is a Ckey event, and if so interprets as On/Off rather than Press/Release.
;
; In:	evbufg holding event
;
; Out:	Z state if it was a Ckey event & has been handled.
;
; /af/ if not Ckey event
;------------------------------------------------------------------------------

prfcky	ld	a,(evbufg)	; Get event
;
	cp	CKEY_ON
	jr	c,.nck		; NZ return if < CKEY_ON
	cp	CKEY_ON + 12
	jr	c,.ckon		; If < CKEY_ON + 12, it's a Ckey On event
;
	cp	CKEY_OF
	jr	c,.nck		; NZ return if < CKEY_OF
	cp	CKEY_OF + 12
	jr	c,.ckof		; If < CKEY_OF + 12, it's a Ckey Off event


; * Not a Ckey event

.nck	or	0FFH		; NZ return
	ret


; * Ckey On event

.ckon	sub	CKEY_ON
	call	ixpst
	call	ckyon
	xor	a		; Z return
	ret


; * Ckey Off event

.ckof	sub	CKEY_OF
	call	ixpst
	call	ckyof
	xor	a		; Z return
	ret


;************************  LOCATER ROUTINES  **********************************

;------------------------------------------------------------------------------
; MIDI song pointer locater
;------------------------------------------------------------------------------

locmsp	di
	call	calcmsp		; Pick up MSP value & convert to 24-bit time
	ld	(curtimc),hl
	ld	(curtimc+2),a	; curtimc now has time to locate to


; * Establish whether to locate forward from current time or from time 0

	call	cmpc		; Compare: curtim - curtimc
	ret	z		; If equal, no need to locate
	call	nc,lrst		; If curtimc < curtim, do locate from curtim 0
	jr	locate		; Do the locate itself


;------------------------------------------------------------------------------
; Locate TO curtim.  This is used in SR to RR transition
;------------------------------------------------------------------------------

loccur	di
	call	cur2c		; curtimc := curtim
	call	lrst		; Locate from curtim 0

; ... drop through into locate


;------------------------------------------------------------------------------
; Do locate itself
;------------------------------------------------------------------------------

locate	ld	a,1
	ld	(locatfg),a	; Set locate flag
	ei			; Clock ints may now inc curtimc
	call	locdis		; "Locating.. Please Wait"
	call	dmpnb_m		; Silence all procs by dumping NBs
	call	mut_m		; Mute procs 0 - 11


; * Locater: outer loop

.oloop	ld	a,LOCRES/2	; Run performance 1/2 LOCRES ahead
	call	prunl
;
; First inner loop: Pick up all events inserted by prun
.ev	call	getpbev		; Get perf buffer event if any
	jr	c,.L20		; Jump if no events
	call	prfcky		; Perf Ckey event handler (On/Off)
	call	nz,hevdef	; If not Ckey event use default event handler
	jr	.ev		; Loop till no more events in pb
;
.L20	call	run_m		; Call main runner
;
; Second inner loop: move curtim + counters forward by LOCRES pulses
	ld	b,LOCRES	; Locater resolution
.iloop	push	bc
	call	incct		; Inc curtim
	call	runcnts		; Run counters.  NB: METRONOME SUPPRESSED
;
	call	cmpc		; Compare: curtim - curtimc
	jr	nc,.fin		; If curtim >= curtimc, locate is finished
	pop	bc
	djnz	.iloop
;
	jr	.oloop		; Loop till curtim >= curtimc


; * Here when locate loop is finished

.fin	di
	pop	bc		; Clear stack
;
	xor	a
	ld	(locatfg),a
	ei
	call	unmut_m		; Unmute procs 0 - 11
	call	defdis		; Restore default display
	ret


;------------------------------------------------------------------------------
; Pick up & calculate MSP
;
; This picks up the MSP value from evbufg & multiplies it by 24 to get a 24-bit
; time value in units of 96 ppqn.
;
; Out:	24-bit time value in regs ahl
;
; /af, b, de, hl/
;------------------------------------------------------------------------------

calcmsp	xor	a		; Use a for top byte of MSP
	ld	hl,(evbufg+1)	; Get MSP as two 7-bit chunks
	sla	l		; 2 x MSP now in hl
	add	hl,hl		; 4 x MSP (still 16-bit)
	add	hl,hl		;
	rla			; 8 x MSP now in ahl
;
	ld	b,a
	push	hl		; Keep x8 version
	add	hl,hl		;
	rla			; 16 x MSP now in ahl
;
	pop	de
	add	hl,de
	adc	a,b		; 24 x MSP now in ahl - this is time value
	ret


;------------------------------------------------------------------------------
; Set curtimc := curtim and vice versa
;------------------------------------------------------------------------------

; * curtimc := curtim

cur2c	ld	hl,curtim
	ld	de,curtimc
	call	ld3		; Load 3 bytes
	ret


; * curtim := curtimc

;c2cur	ld	hl,curtimc
;	ld	de,curtim
;	call	ld3		; Load 3 bytes
;	ret


;------------------------------------------------------------------------------
; Locater restart
;
; This restart routine is used by the locater when doing a locate forward from
; time 0.
;
; Currently this calls urp to ensure behaviour similar behaviour as a run from
; curtim 0 (eg redyfg behaviour), but this could result in multiple
; destination message transmission in some cases - does that matter?
;
; /?/
;------------------------------------------------------------------------------

lrst	call	urp
	ret


;------------------------------------------------------------------------------
; Compare curtim & curtimc  (curtim - curtimc)
;
; Out:	Z if curtim = curtimc
;	C if curtim < curtimc
;------------------------------------------------------------------------------

cmpc	ld	a,(curtimc)
	ld	d,a
	ld	hl,(curtimc+1)
	push	hl
	pop	bc		; curtimc now in bcd
	ld	hl,curtim+2
	call	cmp24r		; curtim - curtimc
	ret


;------------------------------------------------------------------------------
; Mute/Unmute procs 0 - 11
;
; /af, bc, de, ix/
;------------------------------------------------------------------------------

mut_m	ld	a,1
	jr	unmut_m.com

unmut_m	xor	a
.com	ld	hl,.rtn		; Do $rtn for procs 0 - 11
	jp	do12

.rtn	ld	(ix+mutfg.),a
	ret
