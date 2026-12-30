;******************************************************************************
; MPS Source Code.  				Copyright ZYKLUS Ltd 1987
;******************************************************************************
;
; Module: TC
;
; This has all background code associated with tempo & config control.  It
; does not include initialisation or interrupt code, but does include config
; and process update routines.
;
; All PMAIN entry-level routines in this module have names starting with T_ .
;
;******************************************************************************
; PRK  10/6/87.  Module started
;******************************************************************************


CURBNK	=	1	; default bank


; extern	vram, mstabs, ivtab, intret, hldtab, oldtab, ontab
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
; extern	cptab., mobfre., tisfg., mobadd., mobrem., siod., sioc.
; extern	qtab, pit., pot., locatfg

; extern	nvram, globlk, membnk, cksrce, icppqn, ocppqn, mocctl, dfmsk
; extern	ancpmsk, mtctl, perlen, qlev, globlen, verif, wrpkey, curtem
; extern	nxtem, curcnf, nxcnf, curprf, curtp, sixtab, pixtab, sqhdrs
; extern	pfhdrs, cnfigs, seqs
; extern	Ctp., Ctem., Crq., Crng., Cnam.

; extern	redyfg, sflcnt, cupfg, cpdis., actid, tmpptr

; extern	wrsglob, sdiv, cwdis, disstr, bin2dec, A_ltp, A_htp
; extern	fkill_p, ckyon, dmpnb_p, putmob, rsttim, setwhsf
; extern	dischr, disdec, gethdrp, getblkp, getqptr, getsosa
; extern	rstpu_p, do12, clrdis, dismes, cdismes


; extern	fp_dis, getdest, sendmdm, chkmp, prrdist	; !BANK!

; global	T_whinc, T_whdec, T_tempo, T_cnf, T_enter
; global	T_tinc, T_tdec, T_tspe, T_cspe
; global	setcnf, setp_m, chkup, upcnf, upproc, upp_m, settem
; global	intck?, whass?, distc, defdis, locdis


;------------------------------------------------------------------------------
; Performance tempo specifier
;
; This entry point is used in PRP mode etc to process TEMSPE events.  Note
; that these always affect current tempo only, never next tempo.
;------------------------------------------------------------------------------

T_tspe	call	intck?		; Internal clock?
	ret	nz		; No action if ext clock
;
	ld	a,(evbufg+1)	; Get tempo value
	cp	MINTEM
	ret	c		; Ignore event if < MINTEM
;
	ld	hl,curtem
	call	wrsglob		; Write new curtem value to semi-global block
				; ... and drop thru to T_tempo

;------------------------------------------------------------------------------
; Tempo Key Press handler
;
; This assigns tempo control to the wheel & Enter key, sets the tempo LED to
; flash, and displays the current & next tempo nos.
;
; /af, bc, hl/
;------------------------------------------------------------------------------

T_tempo	call	asstem		; Assign tempo to wheel & enter key
	call	intck?		; Internal clock?
	ld	a,(curtem)
	call	z,settem	; If internal clock, invoke curtem
	call	distems		; Display current & next tempos (or "EXT CLK")
	ret


;------------------------------------------------------------------------------
; Assign tempo to wheel & Enter key.  Also flash tempo LED.
;
; /af, hl/
;------------------------------------------------------------------------------

asstem	xor	a
	ld	(whact),a	; Wheel assignment := 0 (tempo)
;
	ld	a,1
	call	setwhsf		; Wheel scaling for tempo control
;
	ld	hl,fltab+1
	res	tem#,(hl)	; Set tempo LED to flash
	set 	cnf#,(hl)	; Switch off config LED
	ret


;------------------------------------------------------------------------------
; Performance config specifier
;
; This entry point is used in PRP mode etc to process CNFSPE events.
;------------------------------------------------------------------------------

T_cspe	ld	a,(evbufg+1)	; Get config value
	call	chacnf		; Change config as if ENTER pressed (below)
				; ... and drop thru to T_cnf

;------------------------------------------------------------------------------
; Config Key Press handler
;
; This assigns config control to the wheel & Enter key, sets the config LED to
; flash, and displays the current & next config nos.
;
; /af, bc, hl/
;------------------------------------------------------------------------------

T_cnf	ld	a,1
	ld	(whact),a	; Wheel assignment := 1 (config)
;
	ld	a,4
	call	setwhsf		; Wheel scaling for config control
;
	ld	hl,fltab+1
	res	cnf#,(hl)	; Set config LED to flash
	set 	tem#,(hl)	; Switch off tempo LED
;
	call	discnfs		; Display current & next config nos
	ret


;------------------------------------------------------------------------------
; Wheel-inc & wheel-dec event handlers
;
; These cause one of the following actions, depending on the current wheel
; assignment (whact), the clock source (cksrce) and whether the tempo key is
; held down:
;
; 1. Inc/dec next tempo value (whact & cksrce = 0, tempo held)
; 2. Inc/dec cur tempo, updating CTC time const (whact & cksrce = 0, tempo hld)
; 3. No action (whact = 0, cksrce <> 0)
; 4. Inc/dec next config number (whact = 1)
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

; * Wheel inc event

T_whinc	ld	d,1		; d is wheel direction (1 = ckwise)
	jr	T_whdec.com		; Jump to inc/dec common code


; * Wheel dec event

T_whdec	ld	d,-1		; d is wheel direction (-1 = antickwise)
	jr	.com		; Jump to inc/dec common code


; * Inc/dec common code

.com	call	whass?		; Wheel/ENTER assignment ?
	jr	nz,adjnxc	; If config, adjust next config no
;
	call	intck?		; Internal clock?
	ret	nz		; No action if ass to tempo & ext clock
;
	in	a,(keybk1)
	bit	tem#,a		; Tempo key held?
	jr	z,adjcurt	; If so, adjust current tempo and CTC tc
	jr	adjnxt		; Otherwise adjust next tempo


;------------------------------------------------------------------------------
; Performance tempo inc/dec
;
; These entry points are used in PRP mode etc to process TEMINC & TEMDEC
; events.  Note that these always affect current tempo only, never next tempo.
;------------------------------------------------------------------------------

; * Tempo inrementor

T_tinc	ld	d,1		; d = 1 for inc
	jr	T_tdec.tcom		; Jump to inc/dec common code


; * Tempo decrementor

T_tdec	ld	d,-1		; d = -1 for dec


; * Common code

.tcom	call	intck?		; Internal clock?
	ret	nz		; No action if ext clock
	call	asstem		; Assign tempo to wheel & enter key & drop
				;   thru to adjcurt

;------------------------------------------------------------------------------
; Adjust current tempo
;
; Wheel inc & dec events branch here when wheel is assigned to tempo, clocking
; is internal and the tempo key is held down.  TEMINC & TEMDEC events also
; branch here when replaying a performance.  This incs or decs the current
; tempo and calls settem + distems (see below).
;
; In:	d	Wheel direction:  1 for wheel inc (ckwise)
;				 -1 for wheel dec (antickwise)
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

adjcurt	ld	a,(curtem)
	add	a,d		; Inc or dec a
	call	settem		; Invoke new tempo
	call	distems		; Display current & next tempos
	ret


;------------------------------------------------------------------------------
; Set tempo
;
; This sets curtem to the supplied value and invokes this tempo by updating
; CTC tc1 to adjust the master clock speed.
;
; Added 18/10/87: PRR mode support.  Sets actid := 1 to tell prr if event
; causes a real tempo change (ie curtem update).
;
; In:	a 	New value for curtem
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

settem	cp	MINTEM
	ret	c		; Ignore event if < MINTEM
;
	call	settem5		; Subroutine below
	ld	a,1
	ld	(actid),a	; Tell PRR mode that event caused curtem update
	ret


; * This subroutine used on tempo change in Config update

settem5	ld	hl,curtem
	call	wrsglob		; Write new curtem value to semi-global block
;
	ld	d,a		; d := curtem
	ld	hl,TEMCF	; Tempo/tc1 conversion factor
	call	sdiv		; Convert tempo to tc
;
	ld	a,C_ETF		; En ints, timer/256, tc follows, NO RESET
	out	(ctc1),a
	ld	a,l		; Get new tc1
	out	(ctc1),a
	ret


;------------------------------------------------------------------------------
; Adjust next tempo
;
; Wheel inc & dec events branch here when wheel is assigned to tempo, clocking
; is internal and the tempo key is NOT held.  This checks that the new tempo
; value is valid and if so adjusts nxtem and displays current & next tempos.
;
; In:	d	Wheel direction:  1 for wheel inc (ckwise)
;				 -1 for wheel dec (antickwise)
;
; /af, bc, hl/
;------------------------------------------------------------------------------

adjnxt	ld	hl,nxtem
	ld	a,(hl)
	add	a,d
	ret	z		; Ignore event if inc'd past FFH
;
	cp	MINTEM
	ret	c		; Ignore event if dec'd past MINTEM
;
	call	wrsglob		; Write new nxtem value to semi-global block
	call	distems
	ret


;------------------------------------------------------------------------------
; Adjust next config no
;
; Wheel inc & dec events branch here when wheel is assigned to config.  This
; checks that the new config no is valid and if so adjusts nxcnf and displays
; current & next config nos.
;
; In:	d	Wheel direction:  1 for wheel inc (ckwise)
;				 -1 for wheel dec (antickwise)
;
; /af, bc, hl/
;------------------------------------------------------------------------------

adjnxc	ld	hl,nxcnf
	ld	a,(hl)
	add	a,d
	ret	m		; Ignore event if dec'd past 0
	jr	nz,.L20


; * Special case: nxcnf = 0 is only allowed if curcnf is > 0

	ld	a,(curcnf)
	or	a
	ret	z		; Ignore if curcnf = 0
;
	xor	a		; nxcnf = 0
	jr	.L30


; * Upper limit check: stop at max config no

.L20	cp	MAXCNF+1	; Inc'd past max config no?
	ret	nc		; Ignore event if so


; * Next config no is valid - set & display it

.L30	call	wrsglob		; Write new value of nxcnf to semi-global block
	call	discnfs		; Display next & current config values
	ret


;------------------------------------------------------------------------------
; Display Tempos or Configs depending on current assignment
;------------------------------------------------------------------------------

distc	call	whass?		; Current wheel/ENTER assignment?
	jr	nz,discnfs	; Jump if Config

; ... Drop through to distems


;------------------------------------------------------------------------------
; Display tempos
;
; This is used to display current & next tempo when using internal clock.
; They are displayed in the 2 fields at the LHS of the display.  If the clock
; is external, it writes "EXT CLK" to the 2 fields.
;
; /af, bc, hl/
;------------------------------------------------------------------------------

distems	call	intck?		; Internal clock?
	jr	nz,.ext		; Jump if ext clock


; * Here if internal clock

	ld	a,DLIN1
	call	cwdis		; Cursor to top left for next
	ld	a,(nxtem)
	call	disdec
;
	ld	a,DLIN2
	call	cwdis		; Cursor to bottom left for current
	ld	a,(curtem)
	call	disdec
;
	call	clr4		; Clear 2 spaces in each line after tempo
	ret


; * Here if external clock

.ext	ld	hl,ext@_tc		; "EXT"
	ld	b,3
	ld	a,DLIN1
	call	disstr
;
	ld	hl,clk@		; "CLK"
	ld	b,3
	ld	a,DLIN2
	call	disstr
;
	call	clr4		; Clear 2 spaces in each line after tempo
	ret

ext@_tc	defb	"EXT"
clk@	defb	"CLK"


;------------------------------------------------------------------------------
; Display config nos
;
; This displays current & next config nos in the 2 fields at the LHS of the
; display.  Note that the displayed numbers are user-numbered, ie 1 greater
; than the binary value.
;
; /af, bc, hl/
;------------------------------------------------------------------------------

discnfs	ld	a,DLIN1
	call	cwdis		; Cursor to top left for next
	ld	a,(nxcnf)
	inc	a		; Change to user numbering (binary val + 1)
	call	disdec
;
	ld	a,DLIN2
	call	cwdis		; Cursor to bottom left for current
	ld	a,(curcnf)
	inc	a
	call	disdec
;
	ld	c,"C"
	ld	a,DLIN1		; Put "C" at top left
	call	dischr
	ld	a,DLIN2
	call	dischr
;
	call	clr4		; Clear 4 char spaces after tempo/config fields
	ret


;------------------------------------------------------------------------------
; Clear 4 spaces (2 in each line) after tempo/config fields
;
; Used in displaying tempo & config.
;
; /af, b, hl/
;------------------------------------------------------------------------------

clr4	ld	hl,blnk@
	ld	b,2
	ld	a,DLIN1+3
	call	disstr
;
	ld	hl,blnk@
	ld	b,2
	ld	a,DLIN2+3
	call	disstr
	ret

blnk@	defb	"  "


;------------------------------------------------------------------------------
; Is clock internal?
;
; Out:	Z if internal clock, NZ if MIDI or sync clock
;
; /af/
;------------------------------------------------------------------------------

intck?	ld	a,(cksrce)
	or	a
	ret


;------------------------------------------------------------------------------
; What is current wheel/ENTER assignment?
;
; Out:	Z if tempo, NZ if config
;
; /af/
;------------------------------------------------------------------------------

whass?	ld	a,(whact)
	or	a
	ret


;------------------------------------------------------------------------------
; Enter Key Press
;
; Jumps here in the main loops of SP & RP modes when the Enter key is pressed.
; It causes one of the following actions:
;
; 1. Set curtem := nxtem, executing tempo change (whact & cksrce = 0)
; 2. No action (whact = 0, cksrce <> 0)
; 3. Set curcnf := nxcnf, executing config change (whact := 1)
;
; Added 18/10/87: PRR mode support.  Sets actid := 1 if event causes a real
; tempo change (ie curtem update) - this is done by settem above.
; Sets actid := 2 if it causes a config change.
;
; /af, bc, de, hl, ix, iy/
;------------------------------------------------------------------------------

T_enter	call	whass?		; Wheel/ENTER assignment ?
	jr	nz,.cnf		; Jump if wheel & ENTER assigned to config
;
	call	intck?		; Internal clock?
	ret	nz		; Ignore event if external


; * Do tempo change

	ld	a,(nxtem)
	call	settem
	call	distems
	ret


; * Do config change:  update curcnf & nxcnf and invoke new config

.cnf	ld	a,(nxcnf)
chacnf	cp	MAXCNF+1	; Valid config no?
	ret	nc		; Ignore if not
;
	ld	hl,curcnf
	call	wrsglob		; Set curcnf := nxcnf in semi-global block
;
	inc	a		; Inc nxcnf
	cp	MAXCNF+1	; Valid config no?
	jr	c,.L20		; Jump if so
	xor	a		; Loop back to config 0
;
.L20	ld	hl,nxcnf
	call	wrsglob		; Set nxcnf := nxcnf + 1 or := 0
;
	ld	hl,rstpu_p
	call	do12		; Reset punch-points on procs 0 - 11
;
	call	setcnf		; Do first level of config change
	call	setp_m		; Do first level of process change
;
	ld	a,(modeno)
	cp	PRR		; In PRR mode?
	ret	nz		; Return if not
;
	ld	a,(locatfg)	; Doing a locate?
	or	a
	ret	nz		; Return if so
;
; PRR mode support
	call	prrdist		; Refresh display top line
	ld	a,2
	ld	(actid),a	; Tell PRR mode that event caused config change
	ret


;------------------------------------------------------------------------------
; Set Config
;
; This is the first level of config change handling - it occurs immediately
; on ENTER key press, etc.  The actions are:
;
; 1. Display current & next config numbers
; 2. If invoke bit set, get new TP from cnf and do reqd TP actions (LEDs etc)
; 3. Adjust RQ level to new value.  NB: This doesn't come into effect until the
;    start of the next beat - see SWNOTES for details.
; 4. Pick up new range & range offset values.
; 5. Set cupfg to force a config update on next process activation
;
; In:	curcnf & nxcnf set up
;
; Out:	cnfptr set up (among other things!)
;
; /af, bc, de, hl, ix/
;------------------------------------------------------------------------------

setcnf	call	defdis		; Default display for new config

; * Index into new config

	ld	a,(curcnf)	; Get new config no (0 - 23)
	ld	d,a
	ld	e,0
	srl	d
	rr	e		; de := 128 x config No
;
	ld	hl,cnfigs
	add	hl,de		; hl now pointing at base of new config
	ld	(cnfptr),hl	; Keep for later reference


; * If TP invoke bit set, handle TP update (in same way as TP specifier)

	ld	de,Ctp.+1
	add	hl,de		; hl now pointing to high TP byte in new config
	bit	7,(hl)		; Is TP invoke bit set?
	jr	z,.L25		; Jump if not
;
	dec	hl
	dec	hl		; Point de at byte BELOW TP in config ...
	ex	de,hl		; ... This conforms to input reqd by A_ltp.
;
	call	A_ltp		; LTP change actions.  (Retns de inced by one)
	call	A_htp		; High TP change actions


; * If TP align is set after config change, request a re-align
;   This causes an immediate update of all procs on the next activation
;   NB: THIS APPLIES EVEN IF A TP CHANGE HAS NOT BEEN INVOKED OR IF TP ALIGN
;       WAS ALREADY SET (ie not just on an align ON transition).

.L25	ld	a,(curtp)
	bit	aln#,a		; Is align bit set in new TP?
	jr	z,.L30		; Jump if not
;
	ld	a,1		; Always request a re-align if TP aln is set
	ld	(realnfg),a	;   in new Config.


; * Relative Quantisation handling

.L30	ld	hl,(cnfptr)
	ld	de,Crq.
	add	hl,de
	ld	a,(hl)
	ld	(rqlev),a		; Set rel quant level


; * Copy config range params to VRAM

.L40	ld	hl,(cnfptr)
	ld	de,Crng.
	add	hl,de		; hl now pointing at range params
;
	ld	de,rngtab
	ld	bc,9		; Byte count (4 btm notes + 1 top + 4 offsets)
	ldir			; Do copy


; * Set config update flag

	ld	a,1
	ld	(cupfg),a
	ret


;------------------------------------------------------------------------------
; Set all 12 procs
;
; This is the first level of process change handling - it occurs immediately
; on the ENTER key press.  The actions for each proc are:
;
; 1. Set pupfg: forces process update on subsequent process activation.
; 2. If process is not active, set keynote in PST and quantisation level in
;    qtab based on seq header data.
; 3. Send effect destination message (if any).
; 4. Handle Ckey startup state.
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

setp_m:	ld	hl,(cnfptr)	; Point to first pos'n data block in new config
	ld	(tmpptr),hl
	ld	hl,setp_p
	jp	do12


; * Routine for each proc & pos'n data block

setp_p	ld	(ix+pupfg.),1	; Set process update flag
;
	ld	hl,(tmpptr)	; Get pointer to pos'n data block
	ld	a,(ix+state.)
	or	a		; Process active?
	call	z,setknq	; If not, set process knote & qlev from seq hdr
;
	ld	de,5
	add	hl,de		; hl now pointing to effect destination byte
	call	getdest		; Get effect dest
	inc	hl		; Move up to effect prog number byte
	call	chkmp		; Send MIDI prog event to effect dest if reqd


; * Ckey startup state handling

	ld	hl,(tmpptr)	; Get pointer to pos'n data block
	inc	hl
	ld	a,(modeno)
	cp	SR
	jr	z,.nx
	cp	RR
	jr	z,.nx		; Skip Ckey startup if SR or RR mode
;
	bit	3,(hl)		; Invoke Ckey startup state?
	call	nz,ckyss	; Call if so


; * Move up to next pos'n block & return to do12 for next PST

.nx	ld	de,7		; hl already up one in data block so only add 7
	add	hl,de
	ld	(tmpptr),hl	; Move tmpptr up to next pos'n data block
	ret


;------------------------------------------------------------------------------
; Set seq keynote & qlevel
;
; In:	hl pointing to base of pos'n data block
;	ix pointing to PST
;
; /af, de/
;------------------------------------------------------------------------------

setknq	push	hl		; Keep pos'n data pointer
	ld	a,(hl)		; Get seq no
	call	gethdrp		; Get pointer to seq header
	ld	a,(hl)		; Get keynote (first byte in header)
	ld	(ix+knote.),a	; Set keynote in PST
;
	ld	de,5
	add	hl,de
	ld	a,(hl)		; Qlevel now in a
	call	getqptr		; Get pointer to qtab entry
	inc	hl		; Level is 2nd byte
	ld	(hl),a		; Update with new value
;
	pop	hl
	ret


;------------------------------------------------------------------------------
; Handle Ckey startup state for 1 proc
;
; This is called from setp_m if the Ckey startup state invoke bit is set.
;
; In 	ix pointing to base of PST
;	hl pointing to byte 1 of pos'n data block
;
; /af, bc, de, iy/
;------------------------------------------------------------------------------

ckyss	push	hl
;
	bit	2,(hl)		; Is ss On or Off?
	jr	nz,.on		; Jump if On


; * Here if ss is Off - ie kill process

	call	fkill_p
	pop	hl
	ret


; * Here if ss is On

.on	call	chkup		; Do cnf/proc update here, as Ckey On event
				;   handler might step without updating PST.
	call	ckyon		; Ckey On event handler
	pop	hl
	ret


;------------------------------------------------------------------------------
; Check for & handle Config & Process update requests, etc
;
; This gets called at the time of all proc activations, etc.  It calls upcnf
; and upproc to carry out config & process update requests if reqd.  (The
; update requests are cupfg & ix+pupfg; these get set on a Config change and
; are acted upon later.)
;
; This routine also checks the state of the 'ready' flag.  If set, it calls
; rstctrs to reset the clocker counters.  It then resets the ready flag to
; terminate the ready state.
;
; Ints:	DI + EI
;
; In:	ix pointing to PST
;
; Out:	18/1/88.  No return conditions
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

chkup	di
	call	upcnf		; Do config update if reqd
	call	upproc		; Do CURRENT process update if reqd


; * Ready state handling

	ld	hl,redyfg
	ld	a,(hl)
	ld	(hl),0		; Terminate ready state
	or	a		; Are we in a ready state?
	call	nz,rsttim	; If so, restart from curtim 0
	ei
	ret


;------------------------------------------------------------------------------
; Update config
;
; This is called from chkup on the first activation of ANY process after a
; config change.  It handles updating of tempo (if invoke bit set)
;
; In: 	cnfptr holding base address of new config
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

upcnf:

; !!! New 18/1/88
	ld	hl,cupfg
	ld	a,(hl)
	or	a		; Config update requested?
	ret	z		; Return if not
;
	ld	(hl),0		; Reset config update request flag


; * Tempo handling

	ld	hl,(cnfptr)
	ld	de,Ctem.
	add	hl,de
;
	ld	a,(hl)		; Get tempo value from config
	cp	MINTEM		; Check whether tempo is to be invoked ( <> 0 )
	ret	c		;   and that it's valid.  Ret if not.
;
	call	intck?		; Internal clock?
	ret	nz		; Ignore tempo change if external
;
	ld	a,(hl)		; Get tempo from config again
	ld	hl,nxtem	; Point to nxtem
	call	wrsglob		; Write new value to nxtem in semi-glob block
	call	settem5		; Set tempo, also writing it to curtem
	ret


;------------------------------------------------------------------------------
; Update procs 0 - 11
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

upp_m	ld	hl,upproc
	jp	do12


;------------------------------------------------------------------------------
; Update process
;
; This is called from chkup on the first activation of each process after a
; config change.  It sets up the PST to correspond with the position data in
; the current config & and transmits the main destination messages (if reqd).
;
; 16/9/87: This also calls setknq to set the keynote & qlev - if process was
;	   active over the Config change, these will not have been updated.
;
; In:	ix pointing to PST
;	cnfptr set up
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

upproc:

; !!! New 18/1/88
	bit	0,(ix+pupfg.)	; Process update requested?
	ret	z		; Return if not
;
	ld	(ix+pupfg.),0	; 18/1/88  Reset process update request flag


; * Do process update

	call	dmpnb_p		; Process might be active, so first dump NB
;
	ld	a,(ix+procno.)
	call	getblkp		; Get position block pointer for this proc
	push	hl		; Keep it


; * Set up Cpitch control disabled flag (ix+cpdis.)

	inc	hl
	ld	a,(hl)
	and	10000000B	; Isolate Cpitch disable flag
	rlca
	ld	(ix+cpdis.),a


; * Send process startup messages (if reqd)

	inc	hl		; hl now pointing to main dest byte
	call	getdest		; Get main dest
	ld	(ix+dschn.),c	; Keep dest channel
	push	iy
	pop	de		; Destination MST address to de
	ld	(ix+dsmst.),e	; Keep LSB
;
	call	sendmdm		; Send main dest messages.


; * Set up seq no & return if THRU

	pop	hl		; Recover pos'n block pointer
	ld	a,(hl)		; Get seq no
	ld	(ix+sqno.),a
	cp	0FFH		; Thru seq?
	ret	z		; If so, nothing more to do


; * Update knote, qlev (in qtab), rmode & velocity ratio

	call	setknq 		; Set knote & qlev from seq hdr data
				; Note: pos'n block ptr in hl preserved
	inc	hl
	ld	a,(hl)
	and	00000011B	; Isolate rmode bits
	ld	(ix+rmode.),a
;
	ld	a,(hl)
	and	01110000B	; Isolate velocity ratio bits
	rrca
	rrca
	rrca
	rrca			; Move down to ls bits
	ld	(ix+velrat.),a


; * Get SOS address from Seq Index Table

	ld	a,(ix+sqno.)
	call	getsosa		; Get start of seq address from sixtab (in de)
;
	ld	(ix+sospt.),e
	ld	(ix+nep.),e
	ld	(ix+sospt.+1),d
	ld	(ix+nep.+1),d


; * Get seq type (compacted or not) from seq header

	ld	a,(ix+sqno.)
	call	gethdrp		; Get pointer to seq header
;
	ld	de,4
	add	hl,de
	ld	a,(hl)		; Get seq type
	and	00000001B	; Isolate bit 0
	ld	(ix+sqtyp.),a
	ret


;------------------------------------------------------------------------------
; Set up default display.
;
; This is called during mode & config changes, etc.  Normally it uses Graham's
; fp_dis to display current seq & dest assignments, then displays tempos or
; configs in the 2 LH fields (depending on whact).  The exception is during a
; locate (ie if locatfg > 0); in this case it displays "Locating.. Please
; Wait" in top line.  This is reqd because Locates can cause Config changes.
;
; /?/
;------------------------------------------------------------------------------

defdis	ld	a,(locatfg)
	or	a		; Locating?
	jr	nz,locdis	; Jump if so


; * Normal display

	call_bank	fp_dis,2	; Seq & dest assignments
	call	distc		; Tempo or Config in LH field
	ret


; * "Locating.." display

locdis	ld	hl,.lmes
	call	cdismes
	ret
;
.lmes	defb	DLIN1+5		; Cursor pos'n
	defb	.len
	defb	"Locating... Please Wait"
.len	equ	$ - .lmes - 2


;////////////////////////////// End of TC /////////////////////////////////////
