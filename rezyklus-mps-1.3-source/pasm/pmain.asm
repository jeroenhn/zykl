;******************************************************************************
; MPS Source Code.  				Copyright ZYKLUS Ltd 1987
;******************************************************************************
;
; Module: PMAIN
;
; This has top-level routines for main modes and the links between them.
; (PK modes: SP, RP, RR, PRP, PRR.)
;
;******************************************************************************
; PRK  25/5/87.  Module properly started
;******************************************************************************


CURBNK	=	1	; default bank


; extern	prfpst
; extern	modeno, mtabptr, plfg., state., running, redyfg
; extern	sostim.

; extern	curtp

; extern	A_ckyp, A_ckyr, A_non, A_nof, A_cfon, A_cfof
; extern	A_ppr, A_smidi, A_lmidi, A_ltp, A_htp
; extern	T_whinc, T_whdec, T_tempo, T_cnf, T_enter
; extern	T_tinc, T_tdec, T_tspe, T_cspe

; extern	getibev, run_m, prun, ckyss_m, alleds, dmpnb_m, dmpnb_p
; extern	fkill_m, ixpst
; extern	ur, chkur, urk, urp, chkurp, selbnk1, selbnk2, cartnp
; extern	enaclk, disaclk
; extern	getpbev, locmsp, rstn_m, zmidi_m, alnof_m
; extern	hev_d, hev_b1c, hev_b1j
; extern	wrprot, wren, cg0, cg1, cg2, dismes, filz, filz3
; extern	prfcky, wrsglob

; extern	spc_prc_001, spg_prc_001, spf_prc_001, sps_prc_001
; extern	spd_prc_001, spe_prc_001, pspe_prc_001, spt_prc_001

; extern	rr, prr, iniprf, rstprf
; extern	sr_prc_001, sr_prc_005, psr_prc_001, psr_001
; extern	info

; global	go_sp, sp, spmsk, deftab, hevdef

; Mode transitions, also used by other modules:

; global	sp2rp, sp2sr, sp2psp, rp2sp, sr2sp, sr2rr, sr2psp, rr2sr
; global	psp2sp, psp2prp, psp2psr, prp2psp, psr2sp, psr2psp, psr2prr
; global	prr2psr, sr2rr_s, psr2prr_s


;*****************************  SECTION 1  ************************************

;------------------------------------------------------------------------------
; Mode 0: Stopped Play
;------------------------------------------------------------------------------

sp_mode	call	getibev		; Get input event if any
	jr	c,sp_mode		; Keep looping till there is an event
;
	call	hevdef		; Check deftab for event & handle if found
	jr	nc,sp_mode		; If ev. found in deftab, loop back for more
;
	ld	hl,sptab	; SP mode router table
	ld	c,CURBNK
	call	hev_d		; Handle event: descripted type
	jr	sp_mode		; Keep looping till jump out of mode


; * Stopped Play event router table

sptab	defb	.len+NCKTYP	; No special Ckey handlers
;
	defb	RS_P		; Run/Stop key press
	defw	sp2rp		; Jump to link into RP mode
	defb	B1J
;
	defb	RSF_ON		; Run/Stop footswitch
	defw	sp2rp		; Jump to link into RP mode
	defb	B1J
;
	defb	MI_CONT		; MIDI continue command
	defw	sp2rp_c		; Special link to force a continue
	defb	B1J
;
	defb	MI_STRT
	defw	sp2rp_s		; Special link to force a restart
	defb	B1J
;
	defb	RE_P		; Rec/Edit key press
	defw	sp2sr		; Jump to link into SR mode
	defb	B1J
;
	defb	PRF_P		; Perf key press
	defw	sp2psp		; Jump to link into PSP mode
	defb	B1J
;
	defb	CMD_P		; Commands key press
	defw	spc_prc_001
	defb	B2C
;
	defb	GOP_P		; General Options key press
	defw	spg_prc_001
	defb	B2C
;
	defb	COP_P		; Config Options key press
	defw	spf_prc_001
	defb	B2C
;
	defb	ASQ_P		; Assign Seq key press
	defw	sps_prc_001
	defb	B2C
;
	defb	ADS_P		; Assign Dest key press
	defw	spd_prc_001
	defb	B2C
;
	defb	INF_P		; Info key press
	defw	info
	defb	B2C
;
	defb	TUN_P		; Tune key press
	defw	spt_prc_001
	defb	B2C
;
	defb	DEL_P		; Delete key press
	defw	spe_prc_001
	defb	B2C
;
.len	equ	($-sptab-1)/4


;------------------------------------------------------------------------------
; Mode 1: Run Play
;------------------------------------------------------------------------------

rp	call	getibev		; Get input event if any
	jr	c,.L50		; Jump if none ready
;
	call	hevdef		; Check deftab for event & handle if found
	jr	nc,.L50		; Jump if ev. found & handled
;
	ld	hl,rptab	; RP mode router table.
	call	hev_b1j		; Handle event (bank 1 jumps)


; * Call the runner

.L50	call_bank	run_m,1		; Call runner (in bank 1)
	jr	rp		; Keep looping till jump out of mode


; * RP mode event router table.  Bank 1 jumps only

rptab	defb	.len+UNDTYP+NCKTYP	; Undescripted & no Ckey handlers
;
	defb	RS_P		; Run/Stop key press
	defw	rp2sp		; Jump to link into SP mode
;
	defb	RSF_ON		; Run/Stop footswitch
	defw	rp2sp		; Jump to link into SP mode
;
	defb	MI_STOP		; MIDI Stop command
	defw	rp2sp		; Jump to link into SP mode
;
.len	equ	($-rptab-1)/3


;------------------------------------------------------------------------------
; Mode 4: Performance Stopped Play
;
; Comes here AFTER performance select code.
;------------------------------------------------------------------------------

psp	call	getibev		; Get input event if any
	jr	nc,.ev		; Jump if event rcvd
;
	call	getpbev		; Get perf buffer event if any
	jr	c,psp		; If no event, loop back
	call	prfcky		; Perf Ckey event handler (On/Off)
	jr	z,psp		; If event handled, loop back
;
.ev	call	hevdef		; Check deftab for event & handle if found
	jr	nc,psp		; If ev. found in deftab, loop back for more
;
	ld	hl,psptab	; PSP mode router table
	ld	c,CURBNK
	call	hev_d		; Handle event: descripted type
	jr	psp		; Keep looping till jump out of mode


; * PSP mode event router table

psptab	defb	.len+NCKTYP	; No special Ckey event handlers
;
	defb	RS_P		; Run/Stop key press
	defw	psp2prp		; Jump to link into PRP mode
	defb	B1J
;
	defb	RSF_ON		; Run/Stop footswitch
	defw	psp2prp		; Jump to link into PRP mode
	defb	B1J
;
	defb	MI_CONT		; MIDI continue command
	defw	psp2prp_c	; Special link to force a continue
	defb	B1J
;
	defb	MI_STRT
	defw	psp2prp_s	; Special link to force a restart
	defb	B1J
;
	defb	RE_P		; Rec/Edit key press
	defw	psp2psr		; Jump to link into PSR mode
	defb	B1J
;
	defb	PRF_P		; Perf key press
	defw	psp2sp		; Jump to link back to SP mode
	defb	B1J
;
	defb	MI_SNGP		; MIDI Song Pointer
	defw	locmsp		; Call to MSP locater
	defb	B1C
;
	defb	CMD_P		; Commands key press
	defw	spc_prc_001
	defb	B2C
;
	defb	GOP_P		; General Options key press
	defw	spg_prc_001
	defb	B2C
;
	defb	DEL_P		; Delete key press
	defw	pspe_prc_001
	defb	B2C
;
.len	equ	($-psptab-1)/4


;------------------------------------------------------------------------------
; Mode 5:  Performance Run Play
;------------------------------------------------------------------------------

prp	call	getibev		; Get input event if any
	jr	nc,.ev		; Jump if event rcvd
;
	call	prun		; Performance runner
	call	getpbev		; Get perf buffer event if any
	jr	c,.L50		; Jump if no event
	call	prfcky		; Perf Ckey event handler (On/Off)
	jr	z,.L50		; Jump if event handled
;
.ev	call	hevdef		; Check deftab for event & handle if found
	jr	nc,.L50		; Jump if ev. found & handled
;
	ld	hl,prptab	; PRP mode router table.
	call	hev_b1j		; Handle event (bank 1 jumps)


; * Runner

.L50	call	run_m		; Call runner
	jr	prp		; Keep looping till jump out of mode


; * PRP mode event router table.  Bank 1 jumps only

prptab	defb	.len+UNDTYP+NCKTYP	; Undescripted & no Ckey handlers
;
	defb	RS_P		; Run/Stop key press
	defw	prp2psp		; Jump to link into PSP mode
;
	defb	RSF_ON		; Run/Stop footswitch
	defw	prp2psp		; Jump to link into P8SP mode
;
	defb	MI_STOP		; MIDI Stop command
	defw	prp2psp		; Jump to link into PSP mode
;
	defb	MI_SNGP		; MIDI Song Pointer
	defw	prpmsp		; NB: This is effectively a call (rets to PRP)
;
.len	equ	($-prptab-1)/3


; * PRP mode MIDI Song Pointer support

prpmsp	call	locmsp		; Do MSP locate
	jr	prp


;------------------------------------------------------------------------------
; * Default event router table: used by SP, RP + performance modes
;------------------------------------------------------------------------------

; * Compression subroutine: Default table event handling

hevdef	ex	de,hl		; Input event pointer to de
	ld	hl,deftab	; Default event router table
	call	hev_b1c		; Handle event (bank 1 call)
	ret


; * Default router table: bank 1 calls

deftab	defb	.len+UNDTYP	; Undescripted type table (all bank 1 calls)
;
	defw	A_ckyp		; Ckey press: Activator version
	defw	A_ckyr		; Ckey release: Activator version
;
	defb	MI_NON		; Note-on
	defw	A_non
;
	defb	MI_NOF		; Note-off
	defw	A_nof
;
	defb	WHINC		; Wheel increment
	defw	T_whinc
;
	defb	WHDEC		; Wheel decrement
	defw	T_whdec
;
	defb	CF_ON		; Control footswitch on
	defw	A_cfon
;
	defb	CF_OF		; Control footswitch off
	defw	A_cfof
;
	defb	TRIG		; Trigger in
	defw	A_cfon		; Treat as control footswitch on
;
	defb	MI_PPR		; Poly-pressure
	defw	A_ppr		; Passed by thru procs after ranging
;
	defb	MI_PRG		; MIDI program change
	defw	A_smidi		; Short MIDI: passed by thru procs, no ranging
;
	defb	MI_CPR		; MIDI channel pressure
	defw	A_smidi		; Short MIDI: passed by thru procs, no ranging
;
	defb	MI_CM		; Controller/mode
	defw	A_lmidi		; Long MIDI: passed by thru procs, no ranging
;
	defb	MI_PB		; Pitch-bend
	defw	A_lmidi		; Long MIDI: passed by thru procs, no ranging
;
	defb	LTPSPE		; Low TP specifier
	defw	A_ltp
;
	defb	HTPSPE		; High TP specifier
	defw	A_htp
;
	defb	TEM_P		; Tempo key press
	defw	T_tempo
;
	defb	CNF_P		; Config key press
	defw	T_cnf
;
	defb	ENT_P		; Enter key press
	defw	T_enter
;
	defb	ENF_ON		; Enter footswitch on
	defw	T_enter
;
	defb	CARTNP		; Warning from int code that cart is selected
	defw	cartnp		;   but no cartridge is present
;
; Following events only occur in PSP & PRP modes
	defb	TEMINC		; Tempo incrementor
	defw	T_tinc
;
	defb	TEMDEC		; Tempo decrementor
	defw	T_tdec
;
	defb	TEMSPE		; Tempo specifier
	defw	T_tspe
;
	defb	CNFSPE		; Config specifier
	defw	T_cspe
;
.len	equ	($-deftab-5)/3


;****************************  SECTION 2  *************************************

;------------------------------------------------------------------------------
; Key Masks
;------------------------------------------------------------------------------

; * Mode 0: Stopped Play key mask.  Also used in PSP mode.

spmsk:
pspmsk:	defb	11111111B	; Bank 0:  Press
	defb	11111111B	; 	   Release
;
	defb	11111111B	; Bank 1:  Press
	defb	00001111B	; 	   Release
;
	defb	11111111B	; Bank 2:  Press
	defb	00000000B	; 	   Release
;
	defb	01111111B	; Bank 3:  Press
	defb	00000000B	; 	   Release
;
	defb	11111111B	; Bank 4:  Press
	defb	10000000B	;          Release
;
	defb	00000001B	; Bank 5:  Press
	defb	00000000B	;          Release
;
	defb	00010111B	; Ancillary:  On
	defb	00000100B	; 	      Off


; * Mode 1: Run Play key mask.  Also used in PRP & PRR modes.

rpmsk:
prpmsk:
prrmsk:	defb	11111111B	; Bank 0:  Press
	defb	11111111B	; 	   Release
;
	defb	00111111B	; Bank 1:  Press
	defb	00001111B	; 	   Release
;
	defb	11111111B	; Bank 2:  Press
	defb	00000000B	; 	   Release
;
	defb	01111111B	; Bank 3:  Press
	defb	00000000B	; 	   Release
;
	defb	00000000B	; Bank 4:  Press
	defb	00000000B	;          Release
;
	defb	00000001B	; Bank 5:  Press
	defb	00000000B	;          Release
;
	defb	00010111B	; Ancillary:  On
	defb	00000100B	; 	      Off


; * Mode 2: Stopped Rec/Edit key mask

srmsk	defb	11111111B	; Bank 0:  Press
	defb	00000000B	; 	   Release
;
	defb	11001111B	; Bank 1:  Press
	defb	00000000B	; 	   Release
;
	defb	00010111B	; Bank 2:  Press
	defb	00000000B	; 	   Release
;
	defb	01100000B	; Bank 3:  Press
	defb	00000000B	; 	   Release
;
	defb	11111111B	; Bank 4:  Press
	defb	01111000B	;          Release
;
	defb	00000001B	; Bank 5:  Press
	defb	00000001B	;          Release
;
	defb	00010111B	; Ancillary:  On
	defb	00000100B	; 	      Off


; * Mode 4: Run Rec/Edit key mask

rrmsk	defb	11111111B	; Bank 0:  Press
	defb	00000000B	; 	   Release
;
	defb	01001111B	; Bank 1:  Press
	defb	00000000B	; 	   Release
;
	defb	00000111B	; Bank 2:  Press
	defb	00000000B	; 	   Release
;
	defb	01000000B	; Bank 3:  Press
	defb	00000000B	; 	   Release
;
	defb	00000000B	; Bank 4:  Press
	defb	00000000B	;          Release
;
	defb	00000001B	; Bank 5:  Press
	defb	00000000B	;          Release
;
	defb	00010111B	; Ancillary:  On
	defb	00000100B	; 	      Off


; * Mode 6: Stopped Record key mask

psrmsk:	defb	11111111B	; Bank 0:  Press
	defb	11111111B	; 	   Release
;
	defb	11111111B	; Bank 1:  Press
	defb	00011111B	; 	   Release
;
	defb	11111111B	; Bank 2:  Press
	defb	00000000B	; 	   Release
;
	defb	01111111B	; Bank 3:  Press
	defb	00000000B	; 	   Release
;
	defb	11111111B	; Bank 4:  Press
	defb	01111000B	;          Release
;
	defb	00000001B	; Bank 5:  Press
	defb	00000001B	;          Release
;
	defb	00010111B	; Ancillary:  On
	defb	00000100B	; 	      Off


;------------------------------------------------------------------------------
; Mode to mode links
;
; All mode transitions pass through these links.
;------------------------------------------------------------------------------

;---------------------  STATIC MODE TRANSITIONS  ------------------------------

;********
sp2sr	call	fkill_m		; Kill procs 0 - 11
	call	zmidi_m		; Send MIDI "All notes off" & zero misc params
	call	setsr		; Set SR mask/modeno/LEDs
;
; * Force the timing TP to rst . aln' . rq'
	ld	hl,curtp
	ld	a,(hl)
	and	11111000B	; Reset aln# & rq#
	or	00000001B	; Set rst#
	call	wrsglob
	jp_bank	 sr_prc_001,2	; SR mode initial entry point
; NB: Call to urk done in Graham's code AFTER seq opening


;********
sp2psp	call	urkz
	call	iniprf		; Select performance number & init/restart perf
	jp	c,psp2sp	; Go back to SP if cancelled or error
	jp	go_psp


;********
sr2sp	call	urkz
	jp	go_sp


;********
sr2psp	call	urkz
	call	iniprf		; Select performance number & initialise data
	jp	c,psp2sp	; Go to SP if cancelled or error
	jp	go_psp


;********
psp2sp	call	urkz
	jp	go_sp


;********
psp2psr	call	fkill_m		; Kill procs 0 - 11
	call	zmidi_m		; Send MIDI "All notes off" & zero misc params
	call	setpsr		; Set PSR mask/modeno/LEDs
	jp_bank	psr_prc_001,2	; PSR mode initial entry point
; NB: Call to urp done in Graham's code AFTER seq opening


;********
psr2sp	call	urkz
	jp	go_sp


;********
psr2psp	call	urkz
	call	rstprf
	jp	go_psp


; * Compression subroutine

urkz	call	urk
	call	zmidi_m		; Send MIDI "All notes off" & zero misc params
	ret


;----------------------  STOP - RUN TRANSITIONS  ------------------------------

;********
; Entry point for manual RUN select
sp2rp	call	chkur		; Check for & handle universal restart
	jp	go_rp		;   (sends MIDI start comd if reqd)
;
; Entry points on receiving MIDI start & continue commands
sp2rp_s	call	ur		; Do a universal restart (no kill).
sp2rp_c	jp	go_rp


;********
; Entry points for manual RUN select and MIDI commands
;
sr2rr_s	call	rstn_m		; Record mode timing restart (see RREC module)
sr2rr	jp	go_rr


;********
; Entry point for manual RUN select
psp2prp	call	chkurp		; Check for & handle univ. restart - perf ver.
	jp	go_prp		;   (sends MIDI start comd if reqd)
;
; Entry points on receiving MIDI start & continue commands
psp2prp_s	call	urp	; Universal restart - perf version.
psp2prp_c	jp	go_prp


;********
; Entry points for manual RUN select and MIDI commands
;
psr2prr_s	call	urp		; Universal restart - perf version ???
psr2prr		jp	go_prr


;----------------------  RUN - STOP TRANSITIONS  ------------------------------

;********
rp2sp	call	disaclk		; Disable clock
	call	dmpnb_m		; Switch all notes off
	call	alnof_m		; Send MIDI "All notes off" for safety
	jp	go_sp


;********
rr2sr	call	disaclk		; Disable clock
	call	setsr		; Set SR mask/modeno/LEDs
	jp_bank	 sr_prc_005,2	; SR mode re-entry point from RR


;********
prp2psp	call	disaclk		; Disable clock
	call	dmpnb_m		; Switch all notes off
	call	alnof_m		; Send MIDI "All notes off" for safety
	jp	go_psp


;********
prr2psr	call	disaclk		; Disable clock
	call	fkill_m		; Procs 0 - 11 are dead in PSR mode
	call	alnof_m		; Send MIDI "All notes off" for safety
	call	setpsr		; Set PSR mask/modeno/LEDs
	jp_bank	psr_001,2	; PSR re-entry point from PRR


;------------------------------------------------------------------------------
; Mode entry links
;
; These are entry links into the 8 modes.  They contain code which is common
; to entering each mode regardless of which mode is being exited.
;------------------------------------------------------------------------------

; Stopped Play
; ------------

go_sp	call	wrprot
	ld	hl,spmsk
	ld	(mtabptr),hl	; Set up pointer to mask table
;
	ld	a,SPLAY
	ld	(modeno),a
	call	alleds		; Update all LED states
	ei
;
	call	setcg0
	call	setcg1
	jp	sp_mode


; Run Play
; --------

go_rp	ld	hl,rpmsk
	ld	(mtabptr),hl	; Set up pointer to mask table
;
	ld	a,RP
	ld	(modeno),a
	call	alleds		; Update all LED states
	call	enaclk		; Enable master clock
	ei
	jp	rp


; Stopped Record.
; NB: SR mode has different entry points so this is handled as subroutine
; -----------------------------------------------------------------------

setsr	call	wren
	ld	hl,srmsk
	ld	(mtabptr),hl	; Set up pointer to mask table
;
	ld	a,SR
	ld	(modeno),a
	call	alleds		; Update all LED states
	ei
;
	call	setcg2
	ret


; Run Record
; ----------

go_rr	xor	a
	ld	(redyfg),a
;
	ld	hl,rrmsk
	ld	(mtabptr),hl	; Set up pointer to mask table
;
	ld	a,RR
	ld	(modeno),a
	call	alleds		; Update all LED states
	ei
	jp	rr

; Note: enaclk called in rr code


; Performance Stopped Play
; ------------------------

go_psp	call	wrprot
	ld	hl,pspmsk
	ld	(mtabptr),hl	; Set up pointer to mask table
;
	ld	a,PSP
	ld	(modeno),a
	call	alleds		; Update all LED states
	ei
;
	call	setcg1
	jp	psp


; Performance Run Play
; --------------------

go_prp	ld	a,12
	call	ixpst		; Point ix at PST 12
	ld	(ix+state.),1	; Ensure perf is active
;
	ld	hl,prpmsk
	ld	(mtabptr),hl	; Set up pointer to mask table
;
	ld	a,PRP
	ld	(modeno),a
	call	alleds		; Update all LED states
	call	enaclk		; Enable master clock
	ei
	jp	prp


; Performance Stopped Record
; NB: PSR mode has different entry points so this is handled as subroutine
; -----------------------------------------------------------------------

setpsr	ld	h,high (prfpst)
	ld	l,sostim.
	call	filz3		; Reset Perf sostim := 0
;
	call	wren
	ld	hl,psrmsk
	ld	(mtabptr),hl	; Set up pointer to mask table
;
	ld	a,PSR
	ld	(modeno),a
	call	alleds		; Update all LED states
	ei
;
	call	setcg2
	ret


; Performance Run Record
; ----------------------

go_prr	ld	hl,prrmsk
	ld	(mtabptr),hl	; Set up pointer to mask table
;
	ld	a,PRR
	ld	(modeno),a
	call	alleds		; Update all LED states
	ei
;
	call	setcg1
	jp	prr

; Note: enaclk called in prr code


;------------------------------------------------------------------------------
; Special display char invoke routines
;------------------------------------------------------------------------------

setcg0	ld	hl,cg0
	jr	setcg2.com

setcg1	ld	hl,cg1
	jr	setcg2.com

setcg2	ld	hl,cg2
.com	call	selbnk2
	call	dismes
	call	selbnk1
	ret
