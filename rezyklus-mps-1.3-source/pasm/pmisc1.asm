;******************************************************************************
; MPS Source Code.  				Copyright ZYKLUS Ltd 1987
;******************************************************************************
;
; Module: PMISC1
;
; PK PROM bank 1 resident misc routines
;
;******************************************************************************
; PRK  4/9/87  Module created
;******************************************************************************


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
; extern	cptab., pit., pot., sostim., qptr.
; extern	mobfre., tisfg., mobadd., mobrem., siod., sioc.
; extern	redyfg, sflcnt, qtab, running, tmpend, sdulen, prfpst
; extern	curprg, tmpprg

; extern	nvram, globlk, membnk, cksrce, icppqn, ocppqn, mocctl, dfmsk
; extern	ancpmsk, mtctl, perlen, globlen, verif, wrpkey, curtem
; extern	nxtem, curcnf, nxcnf, curprf, curtp, sixtab, pixtab, sqhdrs
; extern	pfhdrs, cnfigs, seqs
; extern	Ctp., Ctem., Crq., Crng., Cnam.

; extern	wrprot, clrdis, dismes, disstr, lbeep, getibev, dmpnb_m
; extern	bin2dec, ctrans, putmobe, putmob1, putmob, wtenter
; extern	setcnf, setp_m, upcnf, fkill_m, T_tempo, T_cnf, whass?
; extern	filz3, do12, rstprf, upp_m, rst_m, srst_m
; extern	cdismes, ldiv

; extern	get_reltim

; global	localof, localon, alnof_m, zpram_m, zpram_p, zmidi_m
; global	cartnp, disdec, disdec2, fract96
; global	modulo, getblkp, gethdrp, cmp24r, sub24
; global	enaclk, disaclk, tmpstop, getsosa, getsopa
; global	getqptr, ld3, getdest, sendmdm, chkmp, sendmp

; global	rstcyp, rstctrs, rsttim
; global	xseqfre, rseqfre, scrafre
; global	chkur, ur, urk, chkurp, urp
; global	dwent


; **********************  PART 1: RESTART ROUTINES ****************************

;------------------------------------------------------------------------------
; Check for & handle Universal Restart
;
; This is called on SP - RP transition.  It does UR if Play key is held.
;------------------------------------------------------------------------------

chkur	call	plyhld?		; Play key held?
	call	z,ur		; Do UR if so
	ret


;------------------------------------------------------------------------------
; Universal restart: (SP - RP transition version)
;
; This UR routine puts all procs and timing back to curtim 0 without changing
; their state.  It is called on a SP - RP transition when the PLAY key is held
; to force a restart.  Like all UR routines it updates all procs from the
; current Config, sending all main & effect destination messages.
;
; Ints: Disabled on exit
;
; /af, bc, de, hl, ix, iy/
;------------------------------------------------------------------------------

ur	call	dmpnb_m		; Silence all procs
;
	di
	call	setcnf		; Set current config.  (Also sets up cnfptr)
;
	xor	a		; Use Time Sig of seq in pos'n 0
	call	inibt		; Init beat variables using this TS
	call	rsttim		; Reset CT & clocker counters
;
	call	setp_m		; Set 12 procs
	call	upcnf		; Do config data update immediately
	call	upp_m		; Do process data updates (upproc) immediately
	call	rst_m		; Restart all procs ...
	call	srst_m		; ... and all silent runners
;
	xor	a		; Reset notes-held count
	ld	(nheld),a


; * If no procs running, force restart & re-align on next activation

	call	nruning		; Any procs running?
	or	a
	jr	z,.L60		; If none running, set redyfg & realnfg
	ld	a,0FFH		; Procs running, so reset them (inced to 0)
;
.L60	inc	a		; a := 0 or 1
	ld	(redyfg),a
	ld	(realnfg),a
	ret


;------------------------------------------------------------------------------
; Universal restart killing procs 0 - 11, etc
;
; This routine is more powerful than ur (above) and is used during transitions
; between static modes (eg PLAY - RECORD) and after using function keys in
; SP etc.  It calls ur but also kills processes 0 - 11 & resets certain
; parameters.
;
; Ints: Disabled on exit
;
; /af, bc, de, hl, ix, iy/
;------------------------------------------------------------------------------

urk	call	ur		; Universal restart
	call	fkill_m		; Reset plfg, uffg, state, ncp
	call	inilc		; Init low-level clock params
	call	rstcyp		; Reset the 5 cycle pointers in cytab
;
	ld	a,0FFH
	ld	(curprg),a	; SR prog nos used by scanner.  Init to
	ld	(tmpprg),a	;   dummy (illegal) value to force send.


; * Tempo/Config handling

	call	whass?		; Current wheel/ENTER assignment
	jp	nz,T_cnf	; Jump if assigned to config
	jp	T_tempo		; Else do tempo handling
	ret


;------------------------------------------------------------------------------
; Check for & handle Universal Restart: Performance version
;
; This is called on PSP - PRP transition.
;------------------------------------------------------------------------------

chkurp	call	plyhld?		; Play key held?
	call	z,urp		; Do URP if so
;
	ld	ix,prfpst	; Point ix at Perf PST
	bit	0,(ix+state.)	; Perf active?
	call	z,urp		; If not, do restart even when PLAY not held
	ret


;------------------------------------------------------------------------------
; Universal restart: Performance version
;
; Ints: Disabled on exit
;
; /af, bc, de, hl, ix, iy/
;------------------------------------------------------------------------------

urp	call	urk		; Do UR killing procs 0 - 11
	call	rstprf		; Restart performance
	ret


;------------------------------------------------------------------------------
; Is PLAY key held down?
;
; Out: 	Z if held
;
; /af/
;------------------------------------------------------------------------------

plyhld?	in	a,(keybk1)
	bit	ply#,a		; Play held down?  Low = Z if so.
	ret


;------------------------------------------------------------------------------
; Find out how many of processes 0 - 11 are running
;
; Out:	a holding number of procs running
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

nruning	xor	a		; Init count
	ld	hl,.rtn
	jp	do12		; Do $rtn for procs 0 - 11

.rtn	bit	0,(ix+state.)	; Bit 0 set if running
	ret	z
	inc	a
	ret


;------------------------------------------------------------------------------
; Reset cycle pointers
;
; This routine gets called during a universal restart and also if TP cycle
; is set manually or during a config change.  It resets the 5 cycle pointers
; in cytab - one general pointer plus one for each group.  These are set to
; the process BEFORE the one to start from.
;
; /af, hl/
;------------------------------------------------------------------------------

rstcyp	ld	hl,cytab
	ld	a,11
	ld	(hl),a		; General cycle pointer := 11
;
	inc	hl
	ld	(hl),2		; Group 0 cycle pointer
	inc	hl
	ld	(hl),5		; Group 1 cycle pointer
	inc	hl
	ld	(hl),8		; Group 2 cycle pointer
	inc	hl
	ld	(hl),11		; Group 3 cycle pointer
	ret


;------------------------------------------------------------------------------
; Init low-level clock parameters
;
; This is called from urst.  It uses the data in the global & semi-global
; blocks to init the low-level clock variables and the CTC time constants.
; These basically control the pre-clocker interrupt behaviour (sync in, etc)
; and the 'free running' clocks - ie the Sync Out clock and the poller clock.
;
; /af, bc, hl/
;------------------------------------------------------------------------------

inilc:

; 23/10/87: CTC Ch 2 (Sync O/P) handling moved to enaclk & disaclk

; * Init CTC Ch3 (poller interrupt)

	ld	a,C_ETF		; En ints, timer/256, TC follows, no reset
	out	(ctc3),a
	xor	a		; TC = 256
	out	(ctc3),a


; * Check clock source

	ld	a,(cksrce)	; Clock source
	or	a
	ret	z		; If internal, nothing more to do


; * Ext clock, so switch off CTC Ch1 till first ext pulse

	ld	a,C_DTR		; Disable ints, timer/256, reset
	out	(ctc1),a
;
	ld	a,(cksrce)	; Clock source
	cp	1		; MIDI clock?
	jr	z,.L24		; If so, set up for 24 ppqn clock


; * Sync In clock, so set CTC Ch0 to counter, TC = 1

	ld	a,C_ECFR	; Enable ints, counter, TC follows, reset
	out	(ctc0),a
	ld	a,1
	out	(ctc0),a


; * Check input clock rate

	ld	a,(icppqn)
	cp	96		; Input clock at 96 ppqn?
	jr	nz,.slo		; Jump if not


; * Here for Sync In clock at 96 ppqn

	ld	a,1
	ld	(icsf),a	; These probably aren't used ...
	ld	(iccnt),a	;   ... but set just in case!
	ld	(tc1),a
	ret


; * Here for slow ext clocks (Sync or MIDI at 24 or 48 ppqn)

.slo	ld	b,2		; Scaling factor for IC at 48 ppqn
;
	ld	a,(icppqn)
	cp	48
	jr	z,.load
;
.L24	ld	b,4		; Must be 24 ppqn, so IC scaling factor = 4
;
.load	ld	a,b
	ld	(icsf),a	; Load IC scaling factor
;
	xor	a
	ld	(iccnt),a	; IC count starts at 0
;
	ld	a,39		; IC time constant starts at 39 (fastest)
	ld	(tc1),a
	ret


;------------------------------------------------------------------------------
; Init beat parameters
;
; This routine initialises the beat size & no of beats in bar (btsiz & nbeats)
; using the time sig of the seq in the specified position.
;
; In:	a 	Process number (0 - 11) to get seq TS from
;
; Out:	btsiz	Beat size (192, 96 or 48)
;	nbeats	No of beats in bar
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

inibt	call	getblkp		; Get pointer to pos'n block for this process
	ld	a,(hl)		; Get seq number
	call	gethdrp		; Get pointer to seq header for this seq
	jr	c,.bad		; Jump if seq no > 98
;
	inc	hl		; hl now pointing to time sig to use
	ld	a,(hl)		; Get time sig
	ld	c,a		; Keep it
	and	00000111B	; Isolate denom
	ld	hl,.ttab
	call	ctrans		; Translate denom to beat size in ck pulses
	ld	b,a		; Keep btsiz in b
	jr	c,.bad		; Jump if TS denom not valid
;
	ld	a,c
	and	11111000B	; Isolate numerator (true val = binary + 1)
	rrca
	rrca
	rrca			; Shift num. to ls bit positions
	inc	a		; True val is binary + 1
	jr	.L30
;
.bad 	ld	b,96		; Here if TS not valid: set to 4/4
	ld	a,4
;
.L30	ld	(nbeats),a
	ld	a,b
	ld	(btsiz),a
	ret


; * Time sig denominator translation table
;   --------------------------------------

.ttab	defb	.len
;
	defb	0		; True denom = 2
	defb	192
;
	defb	1		; True denom = 4
	defb	96
;
	defb	2		; True denom = 8
	defb	48
;
.len	equ	($-.ttab-1)/2


;------------------------------------------------------------------------------
; Reset timing
;
; This routine inits curtim = 000000H and all master clock counters := 1.
; Note that this initialisation means the counters are synced relative to
; curtim = 1 (see SWNOTES for more info).
;
; Note 31/10/87: Previously set all qctrs & sostims.  (Removed - see ods&ens)
;
; Ints:	DI only
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

rsttim	di
	ld	hl,curtim
	call	filz3		; Put 000000H in curtim
	call	rstctrs		; Restart MC counters
	ret


;------------------------------------------------------------------------------
; Restart misc counters
;
; /a/
;------------------------------------------------------------------------------

rstctrs	ld	a,1
	ld	(bsizcnt),a
	ld	(btcnt),a
	ld	(moccnt),a
	ld	(rqcnt),a
	ld	(sflcnt),a
	ret


; **************************  PART 2: GENERAL *********************************

;------------------------------------------------------------------------------
; Transfer various MIDI commands to current destination
;
; In:	ix pointing to base of PST (gets proc dest from PST)
;
; Ints:	DI + EI
;------------------------------------------------------------------------------

; * Local Off

localof	ld	hl,.mess
	jr	tx3		; Transmit 3 bytes
;
.mess	defb	MI_CM
	defb	122
	defb	0


; * Local On

localon	ld	hl,.mess
	jr	tx3
;
.mess	defb	MI_CM
	defb	122
	defb	127


; * All notes off

alnof_p	ld	hl,.mess
	jr	tx3
;
.mess	defb	MI_CM
	defb	123
	defb	0


; * Zero pitch-bend (to mid value)

zpb	ld	hl,.mess
	jr	tx3
;
.mess	defb	MI_PB
	defb	00H
	defb	40H		; 4000H is mid-value of pitch-bend


; * Modulation controller to zero: requires 2 messages (MSB + LSB)

zmod	ld	hl,.mmess	; MSB message
	call	tx3
	ld	hl,.lmess
	jr	tx3
;
.mmess	defb	MI_CM
	defb	1		; Modulation control MSB number
	defb	0		; Zero value
;
.lmess	defb	MI_CM
	defb	33		; Modulation control LSB number
	defb	0		; Zero value


; * Channel pressure to zero

zcpr	ld	hl,.mess
	ld	b,2		; Only 2 bytes to send
	call	putmobe
	ei
	ret
;
.mess	defb	MI_CPR
	defb	0


;------------------------------------------------------------------------------
; Transmit 3 bytes & re-enable ints (used by above routines)
;
; In:	hl pointing to event (normally in PROM)
;	ix pointing to base of PST (gets proc dest from PST)
;
; Ints:	DI + EI
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

tx3	ld	b,3
	call	putmobe		; Send message
	ei
	ret


;------------------------------------------------------------------------------
; Zero misc MIDI params - one process
;
; This resets the following parameters to their null value for the current
; process:
;
; 1. Pitch-bend
; 2. Modulation controller
; 3. Channel pressure
;
; In:	ix pointing to base of PST (gets proc dest from PST)
;
; /af, bc, de, hl, iy/
;
; Ints:	DI + EI
;------------------------------------------------------------------------------

zpram_p	call	zpb
	call	zmod
	call	zcpr
	ret


;------------------------------------------------------------------------------
; Drastic MIDI message routines for procs 0 - 11.  Sent on mode changes.
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

; * All notes off (Sent on Run to Stop transitions in play modes)

alnof_m	ld	hl,alnof_p
	jp	do12


; * Zero misc MIDI parameters (Pitch Bend/Modulation/Channel Pressure)

zpram_m	ld	hl,zpram_p
	jp	do12


; * Both the above (used on exit from record modes)

zmidi_m	call	alnof_m
	call	zpram_m
	ret


;------------------------------------------------------------------------------
; Send MIDI start/stop/continue messages all output busses which have the MIDI
; Output Clock (MOC) enabled.
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

sndstrt	ld	a,MI_STRT
	jr	sndcont.com

sndstop	ld	a,MI_STOP
	jr	sndcont.com

sndcont	ld	a,MI_CONT


; * Common code

.com	ld	hl,evbufx
	ld	(hl),a
	ld	b,1
	call	sndcebs		; Send to all (MIDI O/P) Clock-Enabled busses
	ret


;------------------------------------------------------------------------------
; Send MIDI Song Pointer messages all output busses which have the MIDI
; Output Clock (MOC) enabled.
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

sndmsp	push	ix
	ld	a,(modeno)
	cp	RR		; Currently in RR mode?
	jr	nz,.oth		; Jump if not
;
; Here in RR mode: Load (curtim - RE sostim) to lde
	ld	ix, curtim
	call	get_reltim	; curtim - RE sostim
	ld	e,(ix+0)
	ld	d,(ix+1)
	ld	l,(ix+2)
	jr	.all
;
; Here if not RR mode: Load curtim to lde
.oth	ld	de,(curtim)
	ld	a,(curtim+2)
	ld	l,a


; * Here in all modes
;   Calculate MSP value (curtim/24) & truncate to 14 bit (2 x 7 bit)

.all	ld	bc,12		; Divisor
	call	ldiv		; de now holds 2 x MSP val (with 2 extra bits)
	res	7,d
	srl	e		; de now has 2 x 7-bit MSP


; * Put in evbufx & transmit on all MOC busses

	ld	hl,evbufx+2
	ld	(hl),d		; MSB last
	dec	hl
	ld	(hl),e		; LSB first
	dec	hl
	ld	(hl),MI_SNGP
;
	ld	hl,evbufx
	ld	b,3		; Event length
;
; !!! Added 12/1/88.  Don't send MSP if it's 0.  (START command implies 0.)
	ld	a,d
	or	e
	call	nz,sndcebs	; Send to all (MIDI O/P) Clock-Enabled busses
	pop	ix
	ret


;------------------------------------------------------------------------------
; Send message to all (MIDI Output) Clock-Enabled busses
;
; /af, c, de, hl/
;------------------------------------------------------------------------------

sndcebs	push	iy
	ld	iy,mstabs	; Point at first MST
	ld	a,(mocctl)
	ld	c,a		; MOC enabled bits to c
	ld	a,4		; Loop count
;
.loop	bit	0,c		; Clock enabled on this bus?
	jr	z,.nx		; If not, jump to next bus
;
	push	af
	push	bc
	push	hl
	call	putmob
	pop	hl
	pop	bc
	pop	af
;
.nx	srl	c		; Shift next clock-enabled bit into bit 0
	ld	de,MSTLEN	; Length of 1 MOB state table
	add	iy,de		; Move up to next MST
	dec	a
	jr	nz,.loop
;
	pop	iy
	ret


;------------------------------------------------------------------------------
; Send MIDI prog change to current dest'n
;
; In:	ix pointing to PST
;	(hl) holding prog number
;
; /?/
;------------------------------------------------------------------------------

sendmp	ld	e,(ix+dsmst.)
	ld	d,high (mstabs)
	push	de
	pop	iy		; iy now pointing to dest'n MST
;
	ld	c,(ix+dschn.)
	call	sendmpy		; Common routine - see below
	ei
	ret


;------------------------------------------------------------------------------
; Get MIDI destination from pos'n data
;
; In:	hl pointing to dest byte in pos'n data block
;
; Out:	c holding destination channel nybble
;	iy pointing to destination MOB State Table (MST)
;
; /af, c, de, iy/
;------------------------------------------------------------------------------

getdest	ld 	a,(hl)		; Get message destination byte
	and	0FH		; Isolate channel nybble
	ld	c,a		; Keep channel in c
;
	ld	a,(hl)		; Get dest'n byte again
	and	00110000B	; Isolate MIDI bus number
	rrca			; Turn into offset (00H, 08H, 10H, 18H)
	ld	e,low (mstabs)	; LSB of lowest MST addresses
	add	a,e
	ld	e,a
	ld	d,high (mstabs)
	push	de
	pop	iy		; iy now pointing to MST for message dest'n
	ret


;------------------------------------------------------------------------------
; Main dest message handler
;
; This routine handles decoding and transmission of the main dest messages.
; These consist of MIDI mode, Local On/Off & MIDI Prog Change options.
;
; In:	hl pointing to main dest byte in pos'n data block
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

sendmdm call	getdest		; Get main destination
	push	bc		; Keep channel nybble (c)


; * Set up first & last bytes of mode message in temp buffer

	ld	a,MI_CM		; Controller/mode event
	or	c		; Merge in channel nybble
	ld	(evbufx),a
;
	xor	a
	ld	(evbufx+2),a 	; Last byte normally 0


; * Omni on/off message handling

	inc	hl		; Move up to MIDI Mode byte
	push	hl
	bit	2,(hl)		; Invoke omni or mono/poly messages?
	jr	z,.L40		; Jump if not
;
	ld	a,124		; Load omni off value
	bit	1,(hl)
	jr	nz,.L25		; Jump if omni off is what's reqd
;
	inc	a		; Else change a to omni on value
;
.L25	ld	(evbufx+1),a
	ld	hl,evbufx
	ld	b,3
	call	putmob		; Send omni on or off message


; * Mono/poly message handling

	pop	hl		; Recover MIDI mode byte pointer
	push	hl
;
	ld	a,126		; Load mono value
	bit	0,(hl)
	jr	nz,.L30		; Jump if mono is what's reqd
;
	inc	a		; Else change a to poly value
;
.L30	ld	(evbufx+1),a
	ld	hl,evbufx
	ld	b,3
	call	putmob		; Send mono or poly message


; * Handle MIDI local on/off message

.L40	pop	hl		; Recover MIDI mode byte pointer
	push	hl
	bit	5,(hl)		; Local on/off message invoke bit set?
	jr	z,.L50
;
	ld	a,122		; Local on/off value
	ld	(evbufx+1),a
;
	xor	a		; Local OFF value
	bit	4,(hl)
	jr	z,.L45		; Jump if local off is what's reqd
;
	ld	a,127		; Local ON value
;
.L45	ld	(evbufx+2),a
	ld	hl,evbufx
	ld	b,3
	call	putmob		; Send local on or off message


; * Handle MIDI program change message

.L50	pop	hl		; Recover pos'n data pointer
	inc	hl		; Move up to MIDI prog change byte (main dest)
	pop	bc		; Recover channel nybble
	call	chkmp
	ret


;------------------------------------------------------------------------------
; Check for / Send MIDI prog event
;
; In:	hl pointing to MIDI Prog byte in pos'n data block
; 	c holding destination channel nybble
;	iy pointing to destination MOB State Table (MST)
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

; * Check if invoke bit set & if so send MIDI prog event

chkmp	bit	7,(hl)		; Program message invoke bit set?
	ret	z		; Finished if not


; * Send MIDI prog change to dest'n defined by iy & c
;   This entry point is used by sendmp above

sendmpy	ld	a,MI_PRG	; MIDI program change event
	or	c		; Merge in channel nybble
	ld	(evbufx),a
;
	ld	a,(hl)
	and	7FH		; Reset top bit to get prog number
	ld	(evbufx+1),a
;
	ld	hl,evbufx
	ld	b,2		; Event length
	call	putmob		; Send MIDI prog change message
	ret


;------------------------------------------------------------------------------
; Load 3 bytes to specified address & return pointer
;
; In:	hl 	Source pointer for 3 bytes
;	de	Destination pointer
;
; Out:	hl 	Pointer to start of destination ( = de on entry )
;	b	Count = 3
;
; /bc, de, hl/
;------------------------------------------------------------------------------

ld3	push	de
	ldi
	ldi
	ldi
	pop	hl
	ld	b,3
	ret


;------------------------------------------------------------------------------
; Clock control routines
;------------------------------------------------------------------------------

; /af, bc, de, hl, iy/
tmpstop	push	ix
	call	dmpnb_m
	call	disaclk
	pop	ix
	ret


; * Enable clock.  2/12/87: This sends MSP then MIDI Start if MSP = 0, else
;   MIDI Continue
; /af, bc, de, hl, iy/

enaclk	call	sndmsp		; Send MIDI song pointer on all MOC busses
;
; Start clock
	ld	a,1
	ld	(running),a
;
; Set up CTC Ch 2 (Sync Output)
	ld	a,C_DCFR	; Dis ints, counter, TC follows, reset
	out	(ctc2),a
	ld	a,(ocppqn)
	call	fract96		; Convert ppqn to MC divider value
	out	(ctc2),a
;
; Check MSP for Start/Continue decision
	ld	hl,(evbufx+1)	; MSP value (set up by sndmsp)
	ld	a,h
	or	l
	jp	z,sndstrt	; Send Start if MSP = 0
	jp	sndcont		; Else continue


; /af, bc, de, hl, iy/
disaclk	xor	a
	ld	(running),a
	call	sndstop		; Send MIDI stop command to all MOC busses
;
; Switch off CTC Ch 2 (Sync Output)
	ld	a,C_DTR		; Disable ints, timer/256, reset
	out	(ctc2),a
	ret


;------------------------------------------------------------------------------
; Cartidge not present handling:
;
; This is called from background code after a poller interrupt has detected
; that cart mem is selected but no cart is present (or has been removed) and
; has signalled this by putting a CARTNP event in the ib.  This routine
; displays the "Cart not present" message, waits for an ENTER press & does a
; system restart.
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

cartnp	call	wrprot		; Write-protect NVRAM
	call	tmpstop		; Ensure NBs are dumped & clock is stopped
	call	lbeep		; Error beep
;
	ld	hl,dwent.mes1	; "Cart not present" message (line 1)
	call	cdismes		; Clear & display message


; * 8/12/87: This is now used as entry point by various routines

dwent	ld	hl,.mes2	; Restart message (line 2)
	call	dismes
;
	call	wtenter		; Wait for ENTER key press
	call	clrdis		; Clear display again
;
	di
	jp	0000H		; Restart system


; * Message line 1

.mes1	defb	DLIN1		; Cursor pos'n - line 1
	defb	.len1
	defb	"Cartridge not present"
.len1	equ	$ - .mes1 - 2


; * Message line 2

.mes2	defb	DLIN2		; Cursor pos'n - line 2
	defb	.len2
	defb	"Press ENTER to restart system"
.len2	equ	$ - .mes2 - 2


;------------------------------------------------------------------------------
; Display number in decimal
;
; This routine converts the supplied binary input number to a 3-digit ASCII
; decimal number and displays it at the current cursor position.
;
; In: a		Binary number
;
; /af, bc, hl/
;------------------------------------------------------------------------------

disdec	ld	hl,strbuf	; Temp display string buffer
	call 	bin2dec		; Convert number to dec, putting it in strbuf
	ld	hl,strbuf	; Pointer back to start of buffer
	xor	a		; Retain current cursor pos'n
	ld	b,3		; Char count
	call	disstr
	ret


;------------------------------------------------------------------------------
; Display number as 2-digit decimal, left-justified
;
; This converts a supplied number (less than 100) to decimal & displays it
; as 2 left-justified digits.  If the number is < 10 it writes a space to the
; right of the single digit - ie 2 chars are always written to the display.
; If the supplied number is > 99, this displays the 2 LS digits only.
;
; In: a		Binary number < 100
;
; /af, bc, hl/
;------------------------------------------------------------------------------

disdec2	ld	hl,strbuf	; Temp display string buffer
	call 	bin2dec		; Convert number to dec, putting it in strbuf
	inc	hl
	ld	(hl)," "	; Put a space after units digit
;
	ld	hl,strbuf+1	; Pointer back to tens digit
	ld	a,(hl)
	cp	"0"		; Tens digit = "0"
	jr	nz,.dis		; If not, go & display
;
	inc	hl		; Move up to units digit


; * Display number

.dis	xor	a		; Retain current cursor pos'n
	ld	b,2		; Char count
	call	disstr
	ret


;------------------------------------------------------------------------------
; Fraction of 96
;
; This routine returns 96/n for any value n which will divide into 96 with
; no remainder.
;
; In	a	Input value	 1  2  3  4  6  8  12 16 24 32 48 96
;
; Out	a	Output value	96 48 32 24 16 12   8  6  4  3  2  1
;	Carry set if input value is not one of the above.
;
; /af/
;------------------------------------------------------------------------------

fract96	push	bc		; (ctrans alters b)
	push	hl
	ld	hl,.ttab	; Translation table
	call	ctrans
	pop	hl
	pop	bc
	ret


.ttab	defb	.len
;
	defb	1
	defb	96
;
	defb	2
	defb	48
;
	defb	3
	defb	32
;
	defb	4
	defb	24
;
	defb	6
	defb	16
;
	defb	8
	defb	12
;
	defb	12
	defb	8
;
	defb	16
	defb	6
;
	defb	24
	defb	4
;
	defb	32
	defb	3
;
	defb	48
	defb	2
;
	defb	96
	defb	1
;
.len	equ	($-.ttab-1)/2


;------------------------------------------------------------------------------
; 8 bit modulo calculator
;
; This does a modulo (remainder) calculation of one 8-bit value against
; another.
;
; In:	a	dividend
;	d	modulo base (divisor)
;
; Out:	e	remainder
;
; /af, c, de/
;------------------------------------------------------------------------------

modulo	ld	e,0
	or	a
	ret	z		; If dividend is 0, return remainder = 0
;
	ld	c,a		; Keep dividend
	ld	a,d		; Modulo base
	cp	2		; < 2?
	ret	c		; If so, return remainder = 0


; * Dividend is >= 1, base is >= 2

	ld	a,c		; Get dividend in a
;
.loop	sub	d
	jr	nc,.loop	; Keep subtracting base till residue < 0
;
	add	a,d		; Add base to make +ve
	ld	e,a		; This is remainder
	ret


;------------------------------------------------------------------------------
; 24-bit register-based compare
;
; This is a register-based compare routine used by the NB search routines, etc.
;
; In:	b	MSB
;	c	Mid byte   }  Number X
;	d	LSB
;
;	hl	Pointer to MSB (top byte) of 3-byte number Y.
;		NB: THIS NUMBER MUST NOT CROSS A XX00h BOUNDARY.
;
; Out:	Z condition if X = Y
;	C condition if X > Y
;
; /af, l/
;------------------------------------------------------------------------------

cmp24r	ld	a,(hl)
	cp	b		; MSB:  Y - X
	ret	nz
;
	dec	l
	ld	a,(hl)
	cp	c		; Mid byte:  Y - X
	ret	nz
;
	dec	l
	ld	a,(hl)
	cp	d		; LSB:  Y - X
	ret


;------------------------------------------------------------------------------
; 24-bit subtract: (hl) := (hl) - (de)
;
; In:	de pointing to LSB of 3-byte number X
;	hl pointing to LSB of 3-byte number Y  (result put here)
;
; Out: 	3-byte result (Y - X) overwrites Y
;	C condition if result < 0, else NC
;
; NB: NEITHER NUMBER MAY CROSS A XX00H BOUNDARY
;
; /af, de, hl/
;------------------------------------------------------------------------------

sub24	ex	de,hl
	ld	a,(de)
	sub	(hl)
	ld	(de),a
;
	inc	e
	inc	l
	ld	a,(de)
	sbc	a,(hl)
	ld	(de),a
;
	inc	e
	inc	l
	ld	a,(de)
	sbc	a,(hl)
	ld	(de),a
	ret

;------------------------------------------------------------------------------
; Get pointer to qtab entry from PST
;
; In:	ix pointing to PST
;
; Out:	hl pointing to qtab entry for this process
;
; /hl/
;------------------------------------------------------------------------------

getqptr	ld	l,(ix+qptr.)
	ld	h,high (qtab)
	ret


;------------------------------------------------------------------------------
; Get pointer to pos'n block for specified process
;
; In:	a holding process number (0 - 11)
;	cnfptr set up
;
; Out:	hl pointing to pos'n block
;
; /af, de, hl/
;------------------------------------------------------------------------------

getblkp	rlca
	rlca
	rlca			; x 8 (Length of a pos'n block)
;
	ld	e,a
	ld	d,0
	ld	hl,(cnfptr)
	add	hl,de		; hl now pointing to pos'n block
	ret


;------------------------------------------------------------------------------
; Get pointer to seq header for specified seq number
;
; In:	a holding seq number (0 - 98)
;
; Out:	hl pointing to seq header
;	If seq number > 98, returns seq 0 header & C condition
;
; /af, de, hl/
;------------------------------------------------------------------------------

gethdrp	cp	MAXSEQ+1
	jr	nc,.erret
;
	ld	l,a
	ld	h,0		; hl now holding seq no
;
	add	hl,hl		; x 2
	add	hl,hl		; x 4
	add	hl,hl		; x 8
	add	hl,hl		; x 16
;
	ld	de,sqhdrs
	add	hl,de
	or	a		; NC condition
	ret


.erret	ld	hl,sqhdrs	; Default to seq 0 header
	scf			; C condition
	ret


;------------------------------------------------------------------------------
; Get start address of seq/perf from sixtab/pixtab
;
; In: 	a seq or perf number
;
; Out:	de start address of seq/perf
;
; /de, hl/
;------------------------------------------------------------------------------

getsopa	ld	hl,pixtab
	jr	gcom
;
getsosa	ld	hl,sixtab
gcom	ld	e,a
	ld	d,0
	sla	e		; 2 x sqno
	sla	e		; 4 x sqno (May be > 255)
	rl	d
	add	hl,de		; hl now pointing to sixtab/pixtab entry
;
	ld	e,(hl)
	inc	hl
	ld	d,(hl)
	ret


;------------------------------------------------------------------------------
; Check if current seq is free/illegal
;
; This version of seqfre is used when calling from ACT etc, where sdulen is
; not necessarily set up.  Instead it uses (ix+sqtyp.) to set up the SDU
; length.
;
; In:	ix pointing to PST
;
; Out:	C condition if seq is free or illegal
;
; /af, bc, hl/
;------------------------------------------------------------------------------

xseqfre	ld	l,(ix+sospt.)
	ld	h,(ix+sospt.+1)
	ld	a,4		; Default SDU length
	bit	0,(ix+sqtyp.)
	jr	z,.L20		; Jump if uncompacted
	ld	a,3		; Compacted, so SDU length := 3
;
.L20	call	seqfre
	ret


;------------------------------------------------------------------------------
; Establish whether RE seq is free/illegal
;
; This version of seqfre is called from RREC etc, where sdulen holds the SDU
; length for the RE sequence.
;
; In:	ix pointing to PST for RE process
;	SDU length (3 or 4) in sdulen
;
; Out:	C condition if free or illegal (doesn't start with SOS)
;
; /af, bc, hl/
;------------------------------------------------------------------------------

rseqfre	ld	l,(ix+sospt.)
	ld	h,(ix+sospt.+1)
	ld	a,(sdulen)
	call	seqfre
	ret


;------------------------------------------------------------------------------
; Establish whether scratch seq is free/illegal
;
; In:	tmpend pointing to location before start of scratch seq
;	SDU length (3 or 4) in sdulen
;
; Out:	C condition if free or illegal (doesn't start with SOS)
;
; /af, bc, hl/
;------------------------------------------------------------------------------

scrafre	ld	hl,(tmpend)
	inc	hl
	ld	a,(sdulen)
	call	seqfre
	ret


;------------------------------------------------------------------------------
; Common routine to check whether a seq is free/illegal
;
; This examines the seq (or perf) pointed to by hl, returning a C condition if
; the seq is free or does not start with SOS (obviouisly illegal).
;
; In:	hl pointing to start of seq
;	a holding SDU length (3 or 4)
;
; Out:	C condition if seq is free or illegal
;
; /af, bc, hl/
;------------------------------------------------------------------------------

seqfre	ld	c,a
	ld	b,0		; SDU length to bc
;
	ld	a,(hl)
	cp	SOS
	jr	nz,.fre		; If no SOS at start, treat as free
;
	add	hl,bc		; Move forward 1 SDU
	ld	a,(hl)
	cp	EOS
	jr	z,.fre		; If 2nd event is EOS, seq is free


; * Return points

	or	a		; NC return if not free
	ret

.fre	scf			; C return if free
	ret
