;*****************************************************************************
;	MPS X1 Source Code.		Copyright ZYKLUS Ltd 1987
;*****************************************************************************
;
;	Module:	SRFUNC
;
;*****************************************************************************
;	GM	13/06/87
;*****************************************************************************
;
;	Description
;
;	This module contains all of the Stop/Record Edit Menu functions
;	and some Menu functions used by performance stop/record edit.
;
;
;****************************************************************************
;
;	Global Definitions
;
;***************************************************************************
;
;
; global	sr_prc_001, sr_prc_001a, sr_prc_002, sr_prc_004, sr_prc_005
; global	sr_prc_008, sr_prc_008a, sr_prc_008b, sr_prc_009, src_prc_000
; global	sr_prc_009f, sr_prc_009g, src_prc_000, psr_prc_001, psr_001
; global	sr_prc_010, sr_010, re_mes, sr_nam_003, sr_nam_004
; global	src_prc_001, src_prc_001a, src_prc_001b, src_prc_001c
; global	src_prc_001d, src_prc_001e, src_prc_002, src_prc_003
; global	src_prc_008, src_prc_005, src_prc_006, src_prc_007
; global	src_prc_004, sr_len_prs, sr_val_prs
; global	val_inc, val_dec, tmp_inc, tmp_dec, gen_srev

;****************************************************************************
;
;	EXTERNAL DEFINITIONS
;
;****************************************************************************
;
;
;	GENEQU Externals
;
;	extern	NOTE, MI_NOF, RSF_ON, RSF_OF, ENF_ON, ENF_OF, CF_ON, CF_OF
;	extern 	TRIG, GAT_ON, GAT_OF, IETEXN, NLTEXN, MI_NON, PLY_P, PLY_R
;	extern  RE_P, RE_R, PRF_P, PRF_R, RS_P, RS_R, TEM_P, TEM_R
;	extern	CNF_P, CNF_R, ENT_P, ENT_R, WHINC, WHDEC, MI_PPR, CKEY_P
;	extern	MI_CM, CKEY_R, MI_PRG, TEMINC, TEMDEC, CNFSPE, TEMSPE
;	extern	LTPSPE, HTPSPE, MI_CPR, FKEY_P, MI_PB, FKEY_R, SOS, EOS
;     	extern	MI_SYS, MI_CK, CMD_P, GOP_P, COP_P, ASQ_P, ADS_P, INF_P
;	extern	TUN_P, DEL_P, SOP_P, SLI_P, MOV_P, LEN_P, VAL_P
;	extern 	SOP_R, SLI_R, MOV_R, LEN_R, VAL_R, CARTNP
;
;	extern	DLIN1, DLIN2, BLOCK, MAXSEQ, MAXPRF, MAXCNF, MINTEM, MINTC1
;	extern	MAXTC1, MOBWARN, MOBCRIT, MAXDENS, MTO_L, MTO_S, FLO_L, FLO_S
;	extern	PSTLEN, MSTLEN, IBLEN, PBLEN, MOBLEN, NBIFRE, NBIFEN, NBIREM
;	extern	SPLAY, RP, SR, RR, PSP, PRP, PSR, PRR, C_DCFR, C_DCR, C_ECFR
;	extern	C_EC, C_DTFR, C_DTR, C_ETFR, C_ETF, C_ET, SBEEP, LBEEP
;	extern	DEFVEL, TEMCF, MINFRE, RRMAXN, B1C, B1J, B2C, B2J, DFO

;	extern	memcon, sio1ad, sio1ac, sio1bd, sio1bc, sio2ad, sio2ac
;	extern	sio2bd, sio2bc, ctc0, ctc1, ctc2, ctc3, pioad, pioac, piobd
;	extern	piobc, dis_c, dis_d, ledbk0, ledbk1, ledbk2, ledbk3, buzzer
;	extern	keybk0, keybk1, keybk2, keybk3, keybk4, keybk5

;
;
;	gmutil External Definitions
;
; extern	str_sr_003, src_mnu_001, src_mnu_001a, src_mnu_001b
; extern	src_mnu_001c, src_des_001, src_des_001a, src_des_001b
; extern	src_des_001c, str_sp_001
; extern	sr_mnu_010, knote.
; extern	sr_des_009, sr_mnu_009, str_sp_043, str_sr_001, str_sr_002
; extern	fp_dis, get_cnf, get_seqh, get_perh, get_seqi, get_peri
; extern	mnu_whlf, mnu_whlb, mnu_enter, fet_mnup, fet_mprc
; extern	h_acon, chn_con, divide, note_con, fp_dsp2, fp_dsp1
; extern	vrt_str1, vrt_str2, vrt_mes1, vrt_mes2, wrt_vrt1, wrt_vrt2
; extern	clr_vrt1, clr_vrt2, clr_all1, clr_all2, format_w
; extern	dst_inc, dst_dec, clr_s1l1, clr_s1l2, clr_s2l1, clr_s2l2
; extern	intcfg_m, intcfg_s, iseqh_m, iseqh_s, iperh_m, iperh_s
; extern	iseq_dat, init_idx, open_seq, open_perf, close_seq, close_perf
; extern	mov_seq_ups, mov_per_ups, mov_seq_dns, mov_per_dns
; extern	mov_sdu_upm, mov_sdu_ups, mov_sdu_dnm, mov_sdu_dns
; extern	compact, calc_sdulen, ixoffset, trn_hl_ix, trn_hl_iy
; extern	trn_hl_de, trn_ix_hl, trn_iy_hl
; extern	delete_seq, delete_perf, delete_cfg, groutev
; extern	get_ctrk, get_sqnam, sq_inc, sq_dec, dspev, num_con
; extern	getibev, routev, sq_inc1, sq_dec1, cf_inc, cf_dec, get_cfnam
; extern	init_var, midi_mde, set_mnu, tim_vrt1, cmp_24, subtra_24
; extern	sb_24_16, ad_24_16, tim_calc, tim_calc_i, mem_vrt1
; extern	val2tim, val2val, delete_sdu, insert_sdu, othr_con
; extern	events_d, sn_dsp, sr_prc_006, do_replace, get_reltim
; extern	sr_ctm_upd, timb_set, bin2dec, get_nxt, div_24, prc_mnu_sp
; extern	psr2psp, get_head, prc_evnts, get_pfnam, up_seqp, cartnp
; extern	nxt_start, sr_mnu_009a, sr_mnu_009b, sec_delete
; extern	chk_curtim, stub?, inistub
;
;	need to write link routine sr2sp
; extern	sr2sp
;
;****************************************************************************
;
;	External Definitions
;
;****************************************************************************
;
;	External Routines
;
; extern	cursor_b, cursor_l, cursor_p, cursor_off, cursor_on
; extern	disstr, dwdis, cwdis, wrglob, fkill_p, dmpnb_p
; extern	chkcart, selinl, selcart, sbeep, lwait, urk, wren, wrprot
; extern	incct, decct, ixpst, lisnots, scan_m, run_m, scan_p
; extern	setcled, nulcpt, putmobe, ctrans, setpst, cledof, cledon
; extern	cledfl, setwhsf, sr2rr
; extern	localon, localof, chkrstn, rini_m, lng2st
; extern	setact, rngst, zpram_m, urp
;
;	gmram externals ( my vram)
;
; extern	state_cur, mnuopt, mnupnt, screen1, screen2, curcur, curval
; extern	sdulen, tmpseq, tmpend, tmpst, pnt_cnf, curtrk
; extern	notebuf, lock_wnd
; extern	quotient, remaind, divisor, result, numval, sdu_free
; extern	num_bt, frc_bt, bar_len, base_stp, stp_len, not_len
; extern	sr_status1, sr_status2, ad_rslt, sb_rslt, endtim, cur_iet
; extern	prv_iet, tmpev, tmpev1, curev, tmpbuf, evcnt, evst, evend
; extern	evdsp_s, evdsp_e, evbuf, cevtim, tmpnxt, notcnt
; extern	notbuf, tmpval, tmpval1, maxnot, mobev, nxttim
; extern	numcur, num_val, bt_res, jmpval, tmpcur, tmpnt, tmpdif
; extern	maxcnt, balcnt, lnbuf, whact, reltim, pit., pot.
; extern	des_val, tmplen, evnt_len, type1, type2, end_sec, start_sec
;
;
;	NVRAM definitions
;
; extern	curcnf, cnfigs, sqhdrs, pfhdrs, sixtab, pixtab
; extern	verif, seqs, ends
; extern	curtim, curtimb
; extern	wrpkey, membnk, cksrce, icppqn, ocppqn, gdfmsk, ancpmsk
; extern	mtctl, perlen, qlev, curtem, nxtem, nxcnf, curprf, curtp
; extern	memima, qtab, modeno
;
;	Note !!! these to be added to nvram!!!!!
;
; extern	curseq, open_lenp, open_state
;
; extern	state., plfg., nep., net., rmode.

jpto_srfunc	equ	8000h
CURBNK	=	2		; Bank 2


;****************************************************************************
;
;	PERFORMANCE STOP-RECORD EDIT, Entry point from Perf Stop Play
;
;****************************************************************************

psr_prc_001	call	wren			; enable write if not protect
		jr	z,.loco			;
		jr	nc,.loco		; okat to continue
		jp_bank	psr2psp,1		; back to perf stop play
.loco		call	clr_sect		; clear section time markers
		ld	a,12			; track 12 is perf
		ld	(curtrk),a		;
		call	tim_zero		; reset curtim and curtimb
		ld	a,(curprf)		; current performance
		call	open_perf		; open performance
		call_bank	stub?,1			; see if just stub
		jr	nc,.loc1		; no so dont init
		call_bank	inistub,1		; setup perf stub
.loc1		di				;
		call_bank	urp,1			; universal restart bulid pst's
psr_001		call_bank	chk_curtim,1		; see if curtim < eos time
		call	set_rest		; do rest of setup
		call_bank	zpram_m,1		; zero pitch bend etc
		ld	a,(curtrk)		;
		call	ixpst			;
		call_bank	setact,1		; Perf active, null CP etc
		call_bank	scan_p,1		; scan for perf
		call	set_rest1		; set up display
		ld	a,LN1CL+00		; curs pos
		ld	b,3			;
		ld	hl,per_msg		;
		call	vrt_str1		; "Per" to screen1
		ld	a,1			; set for perf
		jp	sr_prc_005a		; go to use common sr code
;
per_msg		defb	"Per"			;


;***************************************************************************
;
;	SEQUENCE STOP-RECORD/EDIT  INITIAL ENTRY FROM STOP PLAY
;
;***************************************************************************

;---------------------------------------------------------------------------
;	Record Edit Key pressed in Stop Play
;
;	 ----------------------------------------
;	|R/E: Press a key below to select seq    |
;	|   : 05 11 15 12 13 21 22 43 34 21 10 32|
;	 ----------------------------------------
;---------------------------------------------------------------------------

sr_prc_001	call	clr_sect		; clear section time markers
		call	re_mes			; display re prompt message
sr_001_001	equ	$
.loc1		call	getibev			; input buffer event ?
		jr	c,.loc1			; nope...try again
		ex	de,hl			; de points to input event
		ld	hl,sr_ev_001		; valid event list
		call	groutev			; check if valid event
		jr	nc,sr_001_002		; valid event
sr_prc_001a	call	sbeep			; invalid..error
		jr	sr_001_001			; more...events

sr_001_002	dspev_bank				; dispatch valid event
		jr	sr_001_001			; if ever returns

sr_ev_001	defb	.lens			;
		defw	sr_prc_002		; Ctrl key press
		defb	B2J
;
		defw	0			; Ctrl key release
		defb	B2J			;
;
		defb	RE_P			; Record edit pressed
		defw	sr2sp			; back to stop play
		defb	B1J			;
;
		defb	PLY_P			; Play pressed
		defw	sr2sp			; back to stop play
		defb	B1J			;
;
.lens		equ	( $-sr_ev_001-7)/4

;--------------------------------------------------------------------------
;	Ctrl key pressed when at state sr_prc_001
;
;	Initial entry to stop record/edit
;
;--------------------------------------------------------------------------

sr_prc_002	call	wren			; enable write if not protect
		jr	z,.loco			; okay to continue
		jr	nc,.loco		;
		jp_bank	sr2sp,1			; back to stop play
.loco		push	de			; save ctrl key event pntr
		ex	de,hl			;
		ld	a,(hl)			; fetch ctrl key pressed
		ld	b,CKEY_P		;
		sub	b			; conv to track no
		ld	(curtrk),a		; save track
		call	get_ctrk		; point to track in config
		ld	a,(ix+ct_seq.)		; fetch tracks seq assign
		cp	0ffh			; test if thru
		pop	de			;
		jr	nz,.loc1		;
		jp_bank	sr2sp,1			; cannot edit thru seq !!
.loc1		push	de			; save ctrl key event pntr
		call	tim_zero		; reset curtim and curtimb

;	now set the current r/e seq track to run
		pop	hl			; fetch Ctrl key
;--------------------------------------------------------------------------
;	Open the r/e tracks sequence for edit
;--------------------------------------------------------------------------

		call	set_open		; perform open

;---------------------------------------------------------------------------
;	Note: PK 22/9/87: See below for RR re-entry point.
;---------------------------------------------------------------------------

; Only passes through here on initial entry from SP mode
		di				;
		call_bank	urk,1			; universal restart build pst's
		call	set_rest		; do rest of setup
;
sr_prc_004	; PK 22/9/87.  Call to rsttim removed (called in urk above)
;
; Re-entry point from RR mode.  Also jumps here from below in SR re-entry case.
sr_prc_005	call_bank	rini_m,1		; Init LEDS, seq durations, etc
		call_bank	zpram_m,1		; Zero pitch-bend, etc
;
		ld	a,(curtrk)		;
		call	ixpst			;
		call_bank	localof,1		; turn local off on RE dest'n
		call_bank	rngst,1			; Get RE sostim<=curtim<=eostim
		call_bank	setact,1		; RE sq active, null CP, etc
		call_bank	scan_m,1		; init scan pointers etc
		call	set_rest1		; restore msg text
		xor	a			; set for sequence
sr_prc_005a	call	upd_mem			; initial beat and bar values
;
		ld	a,(curseq)		;
		inc	a			; make user no seq
		call	h_acon			; conv seq no to ascii dec
		ld	ix,screen1+4		;
		ld	(ix+0),b		; write to screen
		ld	(ix+1),c		;
		ld	hl,curtim		;
		call	upd_evntim		; update time and events
		call	cursor_on		; turn cursor on
		ld	a,1			;
		ld	(state_cur),a		; set to on state
		call_bank	sn_dsp,1		; step & note val,stp display
		jp_bank	sr_prc_006,1		; entry to (srprc) bank1
;
; !!!! set wheel assignment to event buffer, PETE how to do !!!!

;----------------------------------------------------------------------------
;	R/E Pressed when already in record edit mode
;
;	First close the current track and restore it's rmode.
;	Then allow user to select new track (seq) for edit
;----------------------------------------------------------------------------

sr_prc_008:
; ?		ld	a,(curtrk)		; fetch track to close
; ?		call	get_ctrk		; point to tracks config data
; ?		ld	a,(ix+ct_rmod.)		; fetch rmode
; ?		and	03h			;
; ?		push	af			; save rmode
		ld	a,(curtrk)		;
		call	ixpst			; fetch process entry
		call_bank	localon,1		; turn local on not re now !!
; ?		pop	af			;
; ?		ld	(ix+rmode.),a		; restore tracks rmode
; ?		ld	a,(curtrk)		;
		call	close_seq		; close the seq
		call_bank	fp_dsp2,1		; seq & dest assign to screen1
		ld	hl,str_sp_043		; R/E : Press key msg
		call	vrt_mes2		; copy to screen1
		call	wrt_vrt2		; update display
		call	cursor_off		; turn cursor off
sr_008_001	equ	$
.loc1		call	getibev			; input buffer event ?
		jr	c,.loc1			; wait for one
		ex	de,hl			;
		ld	hl,sr_ev_008		; valid event list
		call	groutev			; check if event valid ?
		jr	nc,sr_008_002		; it's valid
sr_prc_008a	call	sbeep			; error
		jr	sr_008_001		; wait for valid event

sr_008_002	dspev_bank				; process event...invoke
		jr	sr_008_001			; if returns

sr_prc_008b	push	de			; here if ctrl key event
		ex	de,hl			;
		ld	a,(hl)			; fetch ctrl key
		ld	b,CKEY_P		;
		sub	b			; conv to track no
		ld	(curtrk),a		; save new track no
		call	get_ctrk		; point to config track data
		ld	a,(ix+ct_seq.)		; fetch seq assign
		pop	de			;
		cp	0ffh			; thru seq
		jr	nz,.loc2		;
		jp_bank	sr2sp,1			; error can't edit thru seq
.loc2		push	de			;

;	here if valid seq to edit
		ld	hl,curtim		; make times the same
		ld	de,curtimb		;
		call	val2val			; update curtimb
		pop	hl			; fetch event id
						;
sr_prc_008c	call	set_open		;
		jr	nc,.ok			; Jump if open OK
		jp_bank	sr2sp,1			; cant open
; Here if seq opened OK				;
.ok		call	set_rest		; do rest of track setup
		call_bank	rini_m,1		; Get seq durations (etc)
						; (reqd by lng2st)
		ld	a,(curtrk)
		call	ixpst
		ld	a,(curtp)		; fetch lower trig profile
		bit	aln#,a			; align set ?
		jr	nz,.loc4		; Jump if so
; Here if TP aln not set
.loc3		call_bank	chkrstn,1		; TP dependent restart, no RQ
		jp	sr_prc_005		; go to open seq for edit
; Here if TP aln set
.loc4		call_bank	lng2st,1		; aln set, so sostim := longest
		call	clr_sect		; clear section time markers
		jp	sr_prc_005

sr_ev_008	defb	.lens			;
		defw	sr_prc_008b		; ctrk key pressed
		defb	B2J			;
;
		defw	0			; ctrl key released
		defb	B2J			;
;
		defb	RE_R			; Record edit released
		defw	sr_prc_008c		; back to orig track state
		defb	B2J			;
;
.lens		equ	( $-sr_ev_008-7)/4

;***************************************************************************
;
;	SEQUENCE OPTIONS MENU HANDLER
;
;***************************************************************************

;---------------------------------------------------------------------------
;	Sequence option key pressed in main Stop Record Edit
;
;	Allow user to change TIME SIG, KEYNOTE ,POST QUANTISATION and NAME
;	for the seq currently being edited.
;---------------------------------------------------------------------------

sr_prc_009	ld	a,6			;
		call	setwhsf			; set wheel scale factor
		call	clr_all2		; clear screen2
		ld	a,(curcur)		;
		ld	(tmpcur),a		; save scrren1 cursor for now
		ld	hl,sr_mnu_009		; Seq Option menu
		call	vrt_mes2		; copy to screen2
		ld	a,(curseq)		;
		call	get_head		; point to header
		ld	a,(ix+h_ts.)		; fetch time sig
		ld	(tmpval),a		; save tsig locally
		call	tsig_dsp		; time sig to screen1
		ld	a,1			;
		ld	(state_cur),a		; cursor on
		ld	a,LN2CL+18		; cursor position
		ld	(curcur),a		;
		call	cursor_l		; line cursor
		call	wrt_vrt2		; update display

;	here to change time sig numerator
.loc1		ld	hl,sr_ev_tn		;
		call	prc_evnts		; process events
		jr	.loc1			; try again

sr_ev_tn	defb	.lens+NCKTYP		;
;
		defb	WHINC			; Wheel forward
		defw	sr_tsg_n1		; adjust tsig numerator
		defb	B2C			;
;
		defb	ENT_P			; Enter pressed
		defw	sr_tsg_n3		; save tsig numerator
		defb	B2J			;
;
.lens		equ	( $-sr_ev_tn-1)/4

;	here to inc tsig numerator
sr_tsg_n1	ld	a,(tmpval)		;
		and	0f8h			; extract numerator
		ld	c,8			;
		add	a,c			;
		ld	c,a			;
sr_tsg_n1a	ld	a,(tmpval)		;
		and	07h			;
		add	a,c			; update tsig
		ld	(tmpval),a		; save new tsig
		call	tsig_dsp		; update tsig to screen2
		call	wrt_vrt2		; update display
		ret				; more tsig changes

;	here if enter pressed when edit of tsig numerator
sr_tsg_n3	ld	a,(curseq)		;
		call	get_head		; point to header
		ld	a,(tmpval)		; fetch time sig
		ld	(ix+h_ts.),a		; save tsig to header
;	fall thru to tsig denominator change
;--------------------------------------------------------------------------
;	Seq Options time sig denominator change
;--------------------------------------------------------------------------

sr_tsg_d0	ld	a,LN2CL+20		; set cursor position
		ld	(curcur),a		;
		call	wrt_vrt2		; update display
.loc1		ld	hl,sr_ev_td		; event list
		call	prc_evnts		; process events
		jr	.loc1			; more...

sr_ev_td	defb	.lens+NCKTYP		;
;
		defb	WHINC			; Wheel forward
		defw	sr_tsg_d1		; adjust tsig denominator
		defb	B2C			;
;
		defb	ENT_P			; Enter pressed
		defw	sr_tsg_d3		; save tsig denominator
		defb	B2J			;
;
.lens		equ	( $-sr_ev_td-1)/4

;	here for inc tsig denominator
sr_tsg_d1	ld	a,(tmpval)		;
		and	07h			; extract denom
		inc	a			;
		cp	2			;
		jr	z,.L1			;
		jr	c,.L1			;
		xor	a			;
.L1		ld	c,a			;
sr_tsg_d1a	ld	a,(tmpval)		;
		and	0f8h			;
		or	c			;
		ld	(tmpval),a		;
		call	tsig_dsp		;
		call	wrt_vrt2		;
		ret				;

;	here for save of tsig
sr_tsg_d3	ld	a,(curseq)		;
		call	get_head		;
		ld	a,(tmpval)		;
		ld	(ix+h_ts.),a		; save tsig

;----------------------------------------------------------------------------
;	Sequence Options Keynote Editing
;----------------------------------------------------------------------------
sr_kn_000	ld	a,(modeno)		; seq or perf
		bit	2,a			;
		jp	nz,sr_nam_000		; no Key note for perf
		call	clr_all2		;
		ld	hl,sr_mnu_009a		;
		call	vrt_mes2		; keynote message
		xor	a			;
		ld	(state_cur),a		; cursor off
;	conv key note for display
		ld	a,(curseq)		;
		call	get_seqh		; fetch header
		ld	a,(ix+h_kn.)		; fetch knote from header
		ld	(tmpval),a		; save keynote
.loc1a		ld	a,(tmpval)		;
		call	note_con		; conv note for display
		ld	iy,screen2+58		;
		ld	(iy+0),a		; save note name
		xor	a			;
		cp	b			;
		jr	nz,.loc1		; sharp needed
		ld	(iy+1),20h		; space
		jr	.loc2			;
.loc1		ld	(iy+1),SHARP		;
.loc2		ld	(iy+2),c		; write octave
		call	wrt_vrt2		; update display
		ld	hl,sr_ev_kn		; keynote event list
		call	prc_evnts		; process events
		jr	.loc1a			; back to update display

sr_ev_kn	defb	.lens+NCKTYP		;
;
		defb	MI_NON			; Midi note on
		defw	sr_kn_004		; adjust keynote
		defb	B2C			;
;
		defb	ENT_P			; Enter pressed
		defw	sr_kn_001		; save key note
		defb	B2J			;
;
.lens		equ	( $-sr_ev_kn-1)/4

;	here if enter pressed
sr_kn_001	ld	a,(tmpval)		; fetch knote
		ld	b,a			;
		ld	a,(curseq)		;
		call	get_seqh		; point to header
		ld	(ix+h_kn.),b		; save key note
		jp	sr_prc_010		; go to process quantise

;	here if midi note on
sr_kn_004	ex	de,hl			; hl points to event
		inc	hl			; point to note number
		ld	a,(hl)			;
		cp	24			;
		jr	c,.loc2			; error
		cp	119			;
		jr	z,.loc1			;
		jr	nc,.loc2		; error
.loc1		ld	(tmpval),a		; save note number
		ret				;
.loc2		call	sbeep			;
		ret				;

;---------------------------------------------------------------------------
;	Seq Options Change Name
;---------------------------------------------------------------------------

sr_nam_000	xor	a			;
		ld	(type1),a		; set processing 1st char
		call	clr_all2		;
		ld	hl,sr_mnu_009b		; set name msg
		call	vrt_mes2		;
		ld	a,(modeno)		; seq or perf ?
		bit	2,a			;
		jr	z,.loc0			; seq
		ld	a,(curseq)		;
		call	get_pfnam		; point perf name
		jr	.loc00			;
.loc0		ld	a,(curseq)		;
		call	get_sqnam		; point to seq name
.loc00		ld	b,6			;
		ld	a,LN2CL+17		; cursor start for name
		ld	(curcur),a		; set cursor position
		call	vrt_str2		; copy name to screen2
		ld	a,1			;
		ld	(state_cur),a		; set cursor active
sr_nam_001	ld	a,(type1)		;
		ld	ix,screen2+57		;
		ld	e,a			;
		ld	d,0			;
		add	ix,de			; point to char of name
		ld	(tmpnt),ix		;
		call	wrt_vrt2		; update display

.loc1		ld	hl,sr_ev_nam		;
		call	prc_evnts		;
		jr	.loc1			; more...

sr_ev_nam	defb	.lens+NCKTYP		;
;
		defb	WHINC			; name char forward
		defw	sr_nam_003		; adjust name char
		defb	B2C			;
;
		defb	WHDEC			; name char backwards
		defw	sr_nam_004		; adjust name char
		defb	B2C			;
;
		defb	ENT_P			; Enter pressed
		defw	sr_nam_002		; save name or do next char
		defb	B2J			;
;
.lens		equ	( $-sr_ev_nam-1)/4

;	here if enter pressed
sr_nam_002	ld	a,(type1)		; fetch char of name changing?
		cp	5			; last char ?
		jr	z,.loc1			; finished update of name ?
		inc	a			;
		ld	(type1),a		;
		ld	a,(curcur)		;
		inc	a			;
		ld	(curcur),a		;
		jp	sr_nam_001		; back for next char of name
;	here if finished last name item
.loc1		ld	a,(curseq)		;
		call	get_head		; point to header
		ld	de,h_nam.		; name offset
		add	ix,de			;
		push	ix			;
		pop	de			; destination
		ld	hl,screen2+57		; source
		ld	bc,6			;
		ldir				; save name to header
		jp	sr_prc_009g		; done
;	here ot inc char in name field
sr_nam_003	ld	ix,(tmpnt)		;
		ld	a,(ix+0)		; fetch char to change
		cp	20h			;
		jr	c,sr_nam_003a		;
		inc	a			;
		cp	5ah			;
		jr	z,sr_nam_003a.l1			; okay
		jr	c,sr_nam_003a.l1			;
sr_nam_003a	ld	a,20h			;
.l1		ld	(ix+0),a		; save char to screen2
		call	wrt_vrt2		; update scrren 2
		ret				;
;	here to dec char in name field
sr_nam_004	ld	ix,(tmpnt)		;
		ld	a,(ix+0)		; fetch char to change
		dec	a			;
		cp	5ah			;
		jr	z,sr_nam_003a		;
		jr	nc,sr_nam_003a		;
		cp	20h			;
		jr	z,.loc1			;
		jr	nc,.loc1		;
		ld	a,5ah			;
.loc1		ld	(ix+0),a		; save new value
		call	wrt_vrt2		; update scrren 2
		ret				;
;-------------------------------------------------------------------------
;	here to exit from Seq Options
;-------------------------------------------------------------------------

sr_prc_009f	jp	sr_prc_010		; go to set quantisation
;
;	Exit point to return to Main Stop Play mode
;
sr_prc_009g	ld	a,3			; set wheel scale factor
		call	setwhsf			;
		ld	a,(curtrk)		;
		call	ixpst			;
		call_bank	dmpnb_p,1		; dump note buffer
		call_bank	scan_p,1		; do scan of re track
		xor	a			;
		call	upd_mem			; init time value and set mem
		call	pst_kn			; update key note
		ld	a,1			; set display window locked
		ld	(lock_wnd),a		; save lock state
		ld	hl,(curev)		;
		push	hl			;
		call	upd_evntim		; update time and events disp
		pop	hl			; restore event pointer
		ld	(curev),hl		;
		ld	a,(tmpcur)		; restore orig cursor
		ld	(curcur),a		;
		xor	a			;
		ld	(lock_wnd),a		; clear display window lock
		ld	a,1			;
		ld	(state_cur),a		; cursor on
		call_bank	sn_dsp,1		; update step value
		jp_bank	sr_prc_006,1		; back to main sr loop
;-------------------------------------------------------------------------
;	Set the Quantisation Level dialogue
;-------------------------------------------------------------------------

sr_prc_010	call	clr_all2		; clear virt screen2
		ld	hl,sr_mnu_010		; set quant level msg
		call	vrt_mes2		; copy to screen2
		ld	a,(curseq)		;
		call	get_head		; fetch pointer to seq header
		ld	a,(ix+h_q.)		; fetch current quant value
sr_010		ld	(tmpval),a		;
		call	quant			; fetch display form
		ld	a,LN2CL+20		; set cursor position
		ld	b,4			; char count
		call	vrt_str2		;
		ld	a,LN2CL+23		;
		ld	(curcur),a		; set place for cursor
		call	wrt_vrt2		; copy screen2 to display
;
.loc1		call	getibev			; set cursor to line
		jr	c,.loc1			;
		ex	de,hl			;
		ld	hl,gen_srev		; general event ?
		call	groutev			;
		jr	c,.loc2			; not general ..see if local
		dspev_bank				; dispatch event
		jr	.loc1			; try again
;	here to check for local event
.loc2		ex	de,hl			;
		ld	a,(hl)			; fetch input event
		cp	ENT_P			; enter pressed
		jr	z,sr_prc_010c		; exit done quant setting
		cp	WHINC			;
		jr	z,sr_prc_010a		; forward
		cp	WHDEC			;
		jr	z,sr_prc_010b		; backwards
		jr	.loc1			; see if valid event
;	here for forward index
sr_prc_010a	ld	a,(tmpval)		;
		cp	24			;
		jr	nz,.loc4		; not at max
		ld	a,1			;
		ld	(tmpval),a		;
		jp	sr_010			; back for more...
.loc4		call	quant			; fetch current value in table
		ld	de,4			;
		add	hl,de			; point to next entry
		ld	a,(hl)			; fetch number value
		ld	(tmpval),a		;
		jp	sr_010			; more...
;	here for bacward index
sr_prc_010b	ld	a,(tmpval)		;
		cp	1			;
		jr	nz,.loc5		; not at min
		ld	a,24			;
		ld	(tmpval),a		;
		jp	sr_010			;
.loc5		call	quant			; fetch current index value
		ld	de,6			; offset backwards
		or	a			; clear carry
		sbc	hl,de			;
		ld	a,(hl)			;
		ld	(tmpval),a		; save new value
		jp	sr_010			;
;	here if enter pressed
sr_prc_010c	ld	a,(curseq)		;
		call	get_head		; fetch seq header
		ld	a,(tmpval)		; fetch new quant value
		ld	(ix+h_q.),a		; and save to header
		call	q_set			; set quant level for process
		jp	sr_nam_000		; go to set seq/perf name

;--------------------------------------------------------------------------
;	Utilities used for quantisation setting
;--------------------------------------------------------------------------

; routine to fetch the fractional value for quantisation
quant		push	bc			;
		push	de			;
		push	ix			;
		push	iy			;
;
		ld	e,a			; current value
		ld	d,0			;
		ld	bc,5			; length of 1 entry
		ld	ix,qntab		; start of table
		ld	a,11			;
.loc1		ld	l,(ix+0)		;
		ld	h,0			;
		or	a			;
		sbc	hl,de			;
		jr	z,.loc2			; found value
		add	ix,bc			; point to next entry
		dec	a			;
		jr	nz,.loc1		; more...
		jr	.loc3			; not found ???
;
.loc2		push	ix			;
		pop	hl			;
		inc	hl			; point to text string
.loc3		pop	iy			;
		pop	ix			;
		pop	de			;
		pop	bc			;
		ret				; done
;
;	Table for quantisation
;
qntab		defb	1			;
		defb	"1/96"			;
		defb	2			;
		defb	"1/48"			;
		defb	3			;
		defb	"1/36"			;
		defb	4			;
		defb	"1/24"			;
		defb	6			;
		defb	"1/16"			;
		defb	8			;
		defb	"1/12"			;
		defb	12			;
		defb	"1/8 "			;
		defb	16			;
		defb	"1/6 "			;
		defb	24			;
		defb	"1/4 "			;
		defb	32			;
		defb	"1/3 "			;
		defb	48			;
		defb	"1/2 "			;
; end of table
;
;	Routine to set the new keynote in the process state table
;
pst_kn		ld	a,(curseq)		; fetch current seq/perf
		call	get_head		; get header pointer
		ld	b,(ix+h_kn.)		; fetch key note
		push	bc			;
		ld	a,(curtrk)		;
		call	ixpst			; fetch process state table
		pop	bc			;
		ld	(ix+knote.),b		; save key note value
		ret				;

;	Routine to update the current quantisation level in process tables
;
q_set		ld	a,(curtrk)		;
		ld	b,a			;
		add	a,b			; x 2
		add	a,b			; x 3
		inc	a			;
		ld	e,a			;
		ld	d,0			;
		ld	hl,qtab			;
		add	hl,de			; point to offset for process
		push	hl			;
		ld	a,(curseq)		;
		call	get_head		; fetch point to header
		ld	a,(ix+h_q.)		;
		pop	hl			;
		ld	(hl),a			; save quant value
		ret				; done

;--------------------------------------------------------------------------
;	Record Edit message display routine
;
;	Used in stop rec and also called from run record
;--------------------------------------------------------------------------

re_mes		call	clr_all1		;
		call_bank	fp_dsp2,1		; display seq & dest assign
		ld	hl,str_sp_043		; R/E : Press key msg
		call	vrt_mes2		; copy to screen1
		call	wrt_vrt2		; display screen1
		call	cursor_off		; turn curs off
		ret				; done

;--------------------------------------------------------------------------
;	Time Signature Conversion Utilities
;--------------------------------------------------------------------------

;	display the time signature
tsig_dsp	ld	a,(tmpval)		;
		call	tsig_num		; process numerator
		ld	iy,screen2+57		;
		ld	(iy+0),b		;
		ld	(iy+1),c		;
		ld	(iy+2),"/"		;
		ld	a,(tmpval)		;
		call	tsig_den		; process denominator
		ld	(iy+3),b		;
		ld	(iy+4),c		;
		ret

;	conv tsig numerator for display
;	In	a	tsig value to conv
;	Out:	b	ms of num
;		c	ls of num

tsig_num	and	0f8h			; extract numerator
		or	a			;
		srl	a			;
		srl	a			;
		srl	a			;
		inc	a			;
		call	h_acon			;
		ld	a,30h			;
		cp	b			;
		ret	nz			;
		ld	b,20h			;
		ret				;

;	conv tsig denominator
;	reg states as for tsig_num

tsig_den	push	hl			;
		and	07h			; extract denom
		add	a,a			;
		ld	hl,tsigtab		;
		ld	e,a			;
		ld	d,0			;
		add	hl,de			;
		ld	b,(hl)			;
		inc	hl			;
		ld	c,(hl)			;
		pop	hl			;
		ret				;

tsigtab		defb	"2 4 8 16"

;--------------------------------------------------------------------------
;	Stop Record Commands menu 1
;
;	 ----------------------------------------
;	|            - Commands -                |
;	|  PUNCH-IN  PUNCH-OUT  CANCEL-PUNCH  >>>|
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

src_prc_000	ld	a,(curcur)		;
		ld	(tmpcur),a		; save scrren1 cursor for now
src_prc_001	ld	a,(modeno)		; seq /perf ?
		bit	2,a			;
		jp	nz,src_prc_001a		; PUNCH not allowed for perf
		call	clr_all2		; clear vrt screen2
		ld	hl,str_sp_001		; command msg
		call	vrt_mes2		;
		ld	hl,src_mnu_001		; commands menu 1
		call	vrt_mes2		;
		ld	a,1			;
		ld	(state_cur),a		; cursor on
		ld	a,OPT1			;
		ld	(mnuopt),a		;
		ld	hl,src_des_001		;
		call	set_mnu			;
;	for choice menu branch with no return
		jp	prc_mnu_sp		;

;--------------------------------------------------------------------------
;	Stop Record Commands menu 1a
;
;	 ----------------------------------------
;	|            - Commands -                |
;	|<< SET-START-SECTION  SET-END-SECTION >>|
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

src_prc_001a	call	clr_all2		; clear vrt screen2
		ld	hl,str_sp_001		; command msg
		call	vrt_mes2		;
		ld	hl,src_mnu_001a		; commands menu 1a
		call	vrt_mes2		;
		ld	a,1			;
		ld	(state_cur),a		; cursor on
		ld	a,OPT2			;
		ld	(mnuopt),a		;
		ld	hl,src_des_001a		;
		call	set_mnu			;
;	for choice menu branch with no return
		jp	prc_mnu_sp		;

;--------------------------------------------------------------------------
;	Stop Record Commands menu 1b
;
;	 ----------------------------------------
;	|            - Commands -                |
;	|<<<  CANCEL-SECTION  DELETE-SECTION     |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

src_prc_001b	call	clr_all2		; clear vrt screen2
		ld	hl,str_sp_001		; command msg
		call	vrt_mes2		;
		ld	hl,src_mnu_001b		; commands menu 1b
		call	vrt_mes2		;
		ld	a,1			;
		ld	(state_cur),a		; cursor on
		ld	a,OPT2			;
		ld	(mnuopt),a		;
		ld	hl,src_des_001b		;
		call	set_mnu			;
;	for choice menu branch with no return
		jp	prc_mnu_sp		;
;--------------------------------------------------------------------------
;	Stop Record Commands menu 1c
;
;	 ----------------------------------------
;	|Warning:Old Data at PunchIn will be Lost|
;	|Replace with New PUNCH-IN Data  Y / N   |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

src_prc_001c	call	clr_all2		; clear vrt screen2
		ld	hl,str_sr_003		; warning message
		call	vrt_mes2		;
		ld	hl,src_mnu_001c		; commands menu 1b
		call	vrt_mes2		;
		ld	a,1			;
		ld	(state_cur),a		; cursor on
		ld	a,OPT1			;
		ld	(mnuopt),a		;
		ld	hl,src_des_001c		;
		call	set_mnu			;
;	for choice menu branch with no return
		jp	prc_mnu_sp		;

;	Here for the Replace paths in response to the above dialogue
src_prc_001d	call_bank	do_replace,1		; perform the replace
		ret				;

src_prc_001e	call_bank	up_seqp,1		; restore seq /perf pointers
		ret				; no replace

;---------------------------------------------------------------------------
;	Processes for stop record used to set the Punch-In and
;	Punch-Out points for use by Run Record
;
;	If the point to be set is not in range then an error message
;	is displayed and the punch point is not set
;---------------------------------------------------------------------------

;	Set the Punch-IN Point
src_prc_002	ld	ix,curtim
		call_bank	get_reltim,1		; fetch relative time
		ld	a,(curtrk)		;
		call	ixpst			;
		push	ix			;
		pop	hl			;
		ld	de,pot.+2		; see if punch-out set
		add	hl,de			;
		ld	a,(hl)			;
		cp	0ffh			; punch out test
		jr	z,.loc1			; punch out not set
;	here if punch out set
		dec	hl			;
		dec	hl			;
		ld	de,reltim		; point to time for punch in
		push	ix			;
		call	cmp_24			; check if punch out > in
		pop	ix			;
		jr	z,.loc2			; error cannot set
		jr	c,.loc2			;
;	here to set the punch in time
.loc1		ld	de,pit.			;
		add	ix,de			;
		push	ix			;
		pop	de			;
		ld	hl,reltim		;
		call	val2val			; update punch in point
		jp	sr_prc_009g		; exit to main srmode
;	here if error cannot set punch in point
.loc2		equ	$
src_002		call	clr_all2		; clear screen
		ld	hl,pmes1		;
		call	vrt_mes2		;
		ld	hl,pmes2		;
src_prc_002a	call	vrt_mes2		;
		call	wrt_vrt2		;
		call	sbeep			;
		ld	b,20			; 1 sec wait
		call	lwait			;
		jp	sr_prc_009g		; exit to main sr mode

;	here to set Punch-Out time
src_prc_003	ld	ix,curtim
		call_bank	get_reltim,1		; fetch relative time
		ld	a,(curtrk)		;
		call	ixpst			;
		push	ix			;
		pop	hl			;
		ld	de,pit.+2		; see if punch-in set
		add	hl,de			;
		ld	a,(hl)			;
		cp	0ffh			; punch in test
		jr	z,.loc1			; punch in not set
;	here if punch in set
		dec	hl			;
		dec	hl			;
		ld	de,reltim		; point to time for punch out
		push	ix			;
		call	cmp_24			; check if punch out > in
		pop	ix			;
		jr	z,.loc2			; error cannot set
		jr	nc,.loc2		;
;	here to set the punch out time
.loc1		ld	de,pot.			;
		add	ix,de			;
		push	ix			;
		pop	de			;
		ld	hl,reltim		;
		call	val2val			; update punch out point
		jp	sr_prc_009g		; exit to main srmode
;	here if error cannot set punch out point
.loc2		equ	$
src_003		call	clr_all2		; clear screen
		ld	hl,pmes1		;
		call	vrt_mes2		;
		ld	hl,pmes2		;
		call	vrt_mes2		;
		jp	src_prc_002a		; exit

;	Here to cancel the Punch-In and Punch-Out points

src_prc_004	ld	a,(curtrk)		;
		call	ixpst			;
		ld	a,0ffh			; set disabled flag
		ld	(ix+pit.+2),a		; clear punch in
		ld	(ix+pot.+2),a		; clear punch out
		jp	sr_prc_009g		; exit to main sr mode

pmes1		defb	LN1CL+00		;
		defb	.lens			;
		defb	"Warning:Cannot set"
.lens		equ	$ - pmes1 - 2
pmes2		defb	LN1CL+00		;
		defb	.lens			;
		defb	"Out of Range"
.lens		equ	$ - pmes2 - 2

;----------------------------------------------------------------------------
;	Set section start and end, Cancel section and Delete section
;----------------------------------------------------------------------------

src_prc_005	call	fet_reltim		; fetch relative time
		ld	a,(end_sec+2)		; fetch end of section
		cp	0ffh			; at end ?
		jr	z,.loc1			; end not set
;	here if end section set
		ld	hl,end_sec		; point to end time
		ld	de,reltim		;
		call	cmp_24			; see if new start sect less
		jp	z,src_002		;
		jp	c,src_002		;
;	here to set Start Section time
.loc1		ld	hl,reltim		;
		ld	de,start_sec		;
		call	val2val			;
		jp	sr_prc_009g		; go to exit path

;	Set End Section
src_prc_006	call	fet_reltim		; fetch relative time
		ld	a,(start_sec+2)		; see if start set
		cp	0ffh			;
		jr	z,.loc1			; start not set
;	here if start section set, check that new end sec greater
		ld	hl,start_sec		;
		ld	de,reltim		;
		call	cmp_24			; see if less than ?
		jp	z,src_002		; error out of range
		jp	nc,src_002		;
;	here to set the new End Section
.loc1		ld	hl,reltim		;
		ld	de,end_sec		;
		call	val2val			; set end section
		jp	sr_prc_009g		; go to exit to sr main

;	Cancel section Start and End times
src_prc_007	call	clr_sect		; clear section times
		jp	sr_prc_009g		; exit main sr

clr_sect	ld	a,0ffh			;
		ld	(start_sec+2),a		;
		ld	(end_sec+2),a		;
		ret				;

;	here to Delete a section
src_prc_008	call_bank	sec_delete,1		; delete a section
		ld	a,e			; fetch status
		or	a			;
		jr	z,.loc2			; done it
;	here if couldn't delete as error in section time markers
		call	clr_all2		;
		ld	hl,illegal		;
		call	vrt_mes2		;
		ld	hl,delete		; couldnt delete msg
		jp	src_prc_002a		;
;	here if delete of section performed
.loc2		jp_bank	sr_prc_006,1		; back to main loop

illegal		defb	LN1CL+00		;
		defb	.lens			;
		defb	"Warning: Illegal Section Time"
.lens		equ	$ - illegal - 2

delete		defb	LN1CL+00		;
		defb	.lens			;
		defb	"Did not Delete"
.lens		equ	$ - delete - 2


fet_reltim	ld	ix,curtim		;
		call_bank	get_reltim,1		;
		ret				;

;----------------------------------------------------------------------------
;	Stop Record Value key processing
;
;	Allows alteration of the following types of events
;	Note velocity, Midi patch change, Tempo specifier, config specifier
;
;----------------------------------------------------------------------------

sr_val_prs	call_bank	sr_ctm_upd,1		; curtim to cevtim
		ld	a,e			; e = 0 if time same
		or	a			;
		jr	z,.loc1			; already on event so cont..
.loca		jp_bank	sr_prc_006,1		; see if user wants event
;	here to check event type..val processing allowed ?
.loc1		ld	a,(curcur)		;
		ld	(tmpcur),a		; save cursor for now
		call	clr_oct			; clear octave name field
		ld	ix,(curev)		;
		ld	hl,(curev)		;
		ld	a,(hl)			; fetch event id
		cp	NOTE			;
		jr	c,sr_val_001		; process note velocity change
		cp	MI_PRG			;
		jr	z,sr_val_002		; Midi prog change
		cp	TEMSPE			;
		jr	z,sr_val_003		; Tempo specifier
		cp	CNFSPE			;
		jr	z,sr_val_004		; config specifier
		cp	MI_PB			;
		jp	z,sr_val_007		; Pitch Bend
		cp	MI_PPR			;
		jp	z,sr_val_008		; Poly Pressure
		cp	MI_CPR			;
		jp	z,sr_val_009		; Channel Pressure
		cp	MI_CM			;
		jp	z,sr_val_010		; Control Mode event
		jr	.loca			; done...event val chng illegal
;	here for note velocity change
sr_val_001	ld	a,(sdulen)		;
		cp	3			; compact has no velocity
		jp	z,sr_prc_009g		;
		ld	hl,val_ev_01		; velocity change table
		ld	(des_val),hl		; save table pointer
		ld	hl,vel_msg		; velocity message
		call	vrt_mes1		;
		ld	a,(ix+3)		; fetch velocity value
		ld	(tmpval),a		; save as temp value
		jr	sr_val_com		; go to common loop
;	here for Midi program change
sr_val_002	ld	hl,val_ev_02		; Midi prog event table
		ld	(des_val),hl		; save table pointer
		ld	hl,prg_msg		; Midi prog message
		call	vrt_mes1		; to screen1
		ld	a,(ix+1)		; fetch prog number
		ld	(tmpval),a		;
		jr	sr_val_com		; go to common loop
;	here for Tempo Change
sr_val_003	ld	hl,val_ev_03		; Tempo event table
		ld	(des_val),hl		;
		ld	hl,tmp_msg		; Tempo message
		call	vrt_mes1		; to screen1
		ld	a,(ix+1)		; fetch tempo value
		ld	(tmpval),a		;
		jr	sr_val_com		; go to common loop
;	here for Config specifier change
sr_val_004	ld	hl,val_ev_04		; Config event table
		ld	(des_val),hl		;
		ld	hl,cnf_msg		; Config message
		call	vrt_mes1		; to screen1
		ld	a,(ix+1)		; fetch config value
		ld	(tmpval),a		;
;	Here for the common handler for value key processing
sr_val_com	ld	a,(tmpval)		; fetch value to display
		inc	a			; conv to user units
		ld	hl,screen1+74		; screen addr for value
		call	bin2dec			; conv value and put screen1
		ld	a,1			;
		ld	(state_cur),a		; cursor on
		call	wrt_vrt1		; update display
;
.loc1		call	getibev			; fetch input buffer event
		jr	c,.loc1			; wait for event
		ex	de,hl			;
		ld	hl,(des_val)		; fetch table pointer
		call	groutev			; see if valid local event
		jr	c,.loc3			; no see if general event
		dspev_bank				; dispatch local event
		jr	sr_val_com		; back for further events
;	here to check for general event
.loc3		ld	hl,gen_srev		;
		call	groutev			;
		jr	c,.loc1			; not valid event
		dspev_bank				; displatch general event
		jr	.loc1			; if ever returns
;	here if VAL Released when editing note velocity
sr_val_005	ld	a,(tmpval)		;
		ld	ix,(curev)		;
		ld	(ix+3),a		; save new velocity value
sr_val_005a	jp	sr_prc_009g		; done....
;	here for VAL Released for other value functions
sr_val_006	ld	a,(tmpval)		;
		ld	ix,(curev)		;
		ld	(ix+1),a		; save new value
		jr	sr_val_005a		; done...
; Here for other midi mode events
sr_val_007	ld	hl,pb_msg		; pitch bend msg
		jr	sr_val_010.loc1			;
sr_val_008	ld	hl,ppr_msg		; Poly Pressure msg
		jr	sr_val_010.loc1			;
sr_val_009	ld	hl,cpr_msg		; Channel pressure
		jr	sr_val_010.loc1			;
sr_val_010	ld	hl,cm_msg		; Control Mode
.loc1		call	vrt_mes1		; message to screen1
		ld	a,1			;
		ld	(state_cur),a		; cursor on
		call	wrt_vrt1		; update screen1 to display
.loc2		call	getibev			;
		jr	c,.loc2			; wait for event
		ld	a,(hl)			;
		cp	VAL_R			; val release ?
		jr	nz,.loc2		;
		jp	sr_prc_009g		; done.. exit

;	Note velocity event table
val_ev_01	defb	.lens+NCKTYP		;
;
		defb	WHINC			; Wheel forward
		defw	val_inc			; adjust velocity value
		defb	B2C			;
;
		defb	WHDEC			; Wheel backward
		defw	val_dec			; adjust velocity value
		defb	B2C			;
;
		defb	VAL_R			; VAL Released
		defw	sr_val_005		; save velocity value
		defb	B2J			;
;
.lens		equ	( $-val_ev_01-1)/4

;	Midi Prog change event table
val_ev_02	defb	.lens+NCKTYP		;
;
		defb	WHINC			; Wheel forward
		defw	val_inc			; adjust Midi prog value
		defb	B2C			;
;
		defb	WHDEC			; Wheel backward
		defw	val_dec			; adjust Midi prog value
		defb	B2C			;
;
		defb	VAL_R			; VAL Released
		defw	sr_val_006		; save Midi prog value
		defb	B2J			;
;
.lens		equ	( $-val_ev_02-1)/4

;	Tempo change event table
val_ev_03	defb	.lens+NCKTYP		;
;
		defb	WHINC			; Wheel forward
		defw	tmp_inc			; adjust tempo value
		defb	B2C			;
;
		defb	WHDEC			; Wheel backward
		defw	tmp_dec			; adjust tempo value
		defb	B2C			;
;
		defb	VAL_R			; VAL Released
		defw	sr_val_006		; save tempo value
		defb	B2J			;
;
.lens		equ	( $-val_ev_03-1)/4

;	Config change event table
val_ev_04	defb	.lens+NCKTYP		;
;
		defb	WHINC			; Wheel forward
		defw	cf_inc			; adjust config value
		defb	B2C			;
;
		defb	WHDEC			; Wheel backward
		defw	cf_dec			; adjust config value
		defb	B2C			;
;
		defb	VAL_R			; VAL Released
		defw	sr_val_006		; save config value
		defb	B2J			;
;
.lens		equ	( $-val_ev_04-1)/4

;	Value utilities and messages
val_inc		ld	a,(tmpval)		;
		inc	a			;
val_inc1	and	7fh			;
		ld	(tmpval),a		;
		ret				;

val_dec		ld	a,(tmpval)		;
		dec	a			;
		jr	val_inc1		;

tmp_inc		ld	a,(tmpval)		;
		cp	0ffh			;
		jr	nz,.loc1		;
		ld	a,38			;
.loc1		inc	a			;
		ld	(tmpval),a		;
		ret				;

tmp_dec		ld	a,(tmpval)		;
		cp	39			;
		jr	nz,.loc1		;
		ld	a,00h			;
.loc1		dec	a			;
		ld	(tmpval),a		;
		ret				;

;	Messages
vel_msg		defb	LN2CL+24
		defb	.len_
		defb	"Velocity "
.len_		equ	$ - vel_msg - 2
;
prg_msg		defb	LN2CL+24
		defb	.len_
		defb	"Midi Prog"
.len_		equ	$ - prg_msg - 2
;
tmp_msg		defb	LN2CL+24
		defb	.len_
		defb	"Tempo    "
.len_		equ	$ - tmp_msg - 2
;
cnf_msg		defb	LN2CL+24
		defb	.len_
		defb	"Config   "
.len_		equ	$ - cnf_msg - 2
;
pb_msg		defb	LN2CL+24
		defb	.len_
		defb	"Pitch Bend"
.len_		equ	$ - pb_msg - 2
ppr_msg		defb	LN2CL+24
		defb	.len_
		defb	"Poly Pressure"
.len_		equ	$ - ppr_msg - 2
cpr_msg		defb	LN2CL+24
		defb	.len_
		defb	"Chan Pressure"
.len_		equ	$ - cpr_msg - 2
cm_msg		defb	LN2CL+24
		defb	.len_
		defb	"Other Midi"
.len_		equ	$ - cm_msg - 2

;--------------------------------------------------------------------------
;	Length function
;	Allows the user to adjust the note length of a note event.
;	The routine is designed to handle the cases where note length
;	extenders have to be inserted or removed depending on whether a
;	16 bit nlt is required
;--------------------------------------------------------------------------

sr_len_prs	call_bank	sr_ctm_upd,1		; curtim to cevtim
		ld	a,e			; e = 0 if time same
		or	a			;
		jr	z,.locb			; already on event so cont..
.loca		jp_bank	sr_prc_006,1		; see if user wants event
;	here to check event type
.locb		ld	a,(curcur)		;
		ld	(tmpcur),a		; save cursor for now
		call	clr_oct			; clear octave name field
		ld	hl,(curev)		;
		ld	a,(hl)			;
		cp	NOTE			; note event
		jr	c,.loc1			; yep it's a note
		jr	.loca			; not a note so no length
;	here for note length handling
.loc1		ld	ix,(curev)		;
		ld	a,(ix+2)		; fetch nlt byte
		or	a			; see if zero
		jr	nz,.loc2		; nope... so 8 bit note length
		ld	hl,(curev)		;
		call	fet_nxt			; point to next sdu
		ld	a,(hl)			; fetch sdu's id
		cp	NLTEXN			; note extender ?
		jr	z,.loc3			; has NLTEXN
		xor	a			; nlt = 0
.loc2		ld	e,a			;
		ld	d,0			;
		ld	(tmplen),de		; save as temp note length
		ld	a,1			; set 8 bit note length type
		ld	(evnt_len),a		; save type
		jr	.loc4			; go to handle display
;	here fo 16 bit note extender
.loc3		push	hl			;
		pop	ix			;
		ld	e,(ix+1)		; fetch ls of note length ext
		ld	d,(ix+2)		;
		ld	(tmplen),de		; save temp note length
		ld	a,2			; set note extender type length
		ld	(evnt_len),a		; save type
;	here for note length display handling
.loc4		ld	hl,len_str		;
		call	vrt_mes1		;
		ld	hl,tmplen+2		;
		xor	a			;
		ld	(hl),a			; clear top part of 24bit value
;	here to calc length of note in bar, beat and frac of beat
sr_len_001	ld	hl,tmplen		;
		ld	de,bar_len		; bar length
		call	div_24			; how many bar's ?
		ld	hl,(quotient)		;
		ld	a,h			;
		or	l			; see if zero ?
		jr	nz,.len01		; not zero
		call	clr_bar			; clear bar field
		jr	.len02			;
.len01		call	num_con			; do convert of bars
.len02		ld	hl,(remaind)		; fetch beats
		ld	de,(bt_res)		;
		call	divide			; calc number of beats
		ld	(num_bt),hl		;
		ld	(frc_bt),de		;
;	now display the time of note length
		ld	a,LN2CL+26		; offset for bar
		ld	b,5			;
		ld	hl,num_val		; bar value
		call	vrt_str1		; copy to screen1
		ld	a,(num_bt)		;
		or	a			;
		jr	nz,.len03		; not zero
		ld	bc,2030h		; space, 0
		jr	.len04			;
.len03		call	h_acon			;
.len04		ld	ix,screen1		;
		ld	(ix+73),b		; beat number
		ld	(ix+74),c		;
		ld	a,(frc_bt)		;
		ld	hl,screen1+76		; point to frac beat pos
		call	bin2dec			;
		ld	a,1			;
		ld	(state_cur),a		; cursor on
		call	wrt_vrt1		; update display
;	here for event processing
.loc6		call	getibev			; fetch input buffer events
		jr	c,.loc6			; wait for event
		ex	de,hl			;
		ld	hl,len_ev_001		; local length event list
		call	groutev			; see if valid local ev
		jr	c,.loc7			; no..see if general event
		dspev_bank				; dispatch local event
		jp	sr_len_001		; update display
;	here to check if general event
.loc7		ld	hl,gen_srev		;
		call	groutev			;
		jr	c,.loc6			;
		dspev_bank				; dispatch general event
		jr	.loc6			; if ever returns
;	here to inc note length
sr_len_002	ld	hl,(tmplen)		; fetch temp length value
		ld	a,0ffh			;
		cp	h			;
		jr	nz,.loc1		;
		cp	l			;
		ret	z			; at max value inc not allowed
.loc1		inc	hl			;
		ld	(tmplen),hl		;
		ret				;
;	here to dec note length
sr_len_003	ld	hl,(tmplen)		;
		ld	a,h			;
		or	l			;
		ret	z			; at min value
		dec	hl			;
		ld	(tmplen),hl		;
		ret				;
;	here for LENGTH Released , update the note length
sr_len_004	ld	a,(evnt_len)		; what length before ?
		cp	1			;
		jr	nz,.loc2		; was 16 bit...see if still
;	here if was 8 bit...see if still
		ld	de,(tmplen)		; fetch new length
		ld	a,d			;
		or	a			;
		jr	nz,.loc1		; now 16 bit
.loca		ld	ix,(curev)		; still 8 bit
		ld	(ix+2),e		; save new 8 bit nlt
		jr	.loc5			; done...
;	here if was 8 bit but now 16 bit nlt
.loc1		ld	ix,(curev)		;
		ld	(ix+2),0		; clear 8 bit nlt field
		call	get_inpt		; point to next sdu
		call	insert_sdu		; make room for nlt extender
.loc1a		ld	(ix+0),NLTEXN		;
		ld	de,(tmplen)		;
		ld	(ix+1),e		; save new 16 bit nlt
		ld	(ix+2),d		;
		jr	.loc5			; done...
;	here if was 16 bit...see if still is ?
.loc2		ld	de,(tmplen)		;
		ld	a,d			;
		or	a			;
		jr	z,.loc3			; now 8bit
		ld	ix,(curev)		;
		call	get_inpt		; fetch pointer ix to nltexn
		jr	.loc1a			; update nltexn
;	here if now 8 bit..was 16 , remove nltexn sdu
.loc3		ld	ix,(curev)
		call	get_inpt		; point to nltexn sdu
		call	delete_sdu		;
		ld	de,(tmplen)		;
		jr	.loca			; update 8 bit nlt

.loc5		jp	sr_prc_009g		; back to main sr mode

;	Note length event table
len_ev_001	defb	.lens+NCKTYP		;
;
		defb	WHINC			; Wheel forward
		defw	sr_len_002		; adjust note length value
		defb	B2C			;
;
		defb	WHDEC			; Wheel backward
		defw	sr_len_003		; adjust note length value
		defb	B2C			;
;
		defb	LEN_R			; LENGTH Released
		defw	sr_len_004		; save note length value
		defb	B2J			;
;
.lens		equ	( $-len_ev_001-1)/4

get_inpt	ld	b,0			;
		ld	a,(sdulen)		;
		ld	c,a			;
		add	ix,bc			;
		ret				;

;	length bar,beat and frac msg
len_str		defb	LN2CL+23
		defb	.len_
		defb	"Bar     Bt  :   "
.len_		equ	$ - len_str - 2

;--------------------------------------------------------------------------
;	Stop Record GENERAL Events list
;--------------------------------------------------------------------------

gen_srev	defb	.lens+NCKTYP		; length of list
;
		defb	PLY_P			; play key
		defw	sr_prc_009g		; main stop record
		defb	B2J			;
;
		defb	RE_P			; record edit key
		defw	sr_prc_009g		; main stop record
		defb	B2J			;
;
		defb	CARTNP			; CART not present
		defw	cartnp			; Go to restart
		defb	B1J			;
;
.lens		equ	($-gen_srev-1)/4
;
;---------------------------------------------------------------------------
;	Branch processor called from all menu handlers that
;	only consist of an item choice
;	The routine will invoke the process for any valid events
;---------------------------------------------------------------------------
;****** not used now use prc_mnu_sp with mode check ************
;prc_mnu_sr	equ	$
;		ld	a,6			; set wheel scale factor
;		call	setwhsf			;
;
;$loc1		call	getibev			; any events
;		jr	c,$loc1			; no try again...
;
;		ex	de,hl			; de points to event
;		ld	hl,mnuev		; menu event list
;		call	groutev			; vaild menu event ?
;		jr	c,$loc2			; no see if general event
;		dspev@				; dispatch the menu event
;		jr	c,$loc1			; no dispatch needed
;		ld	b,B2J			; set branch bank2
;		dspev@				; enter pressed in choice menu
;		jr	$loc1			; more....if returns
;	here to check if a general stop play event
.loc2		ld	hl,gen_srev		; valid general event list
;		call	groutev			; check if valid event
;		jr	c,$loc1			; no ...wait for valid event
;		dspev@				; dispatch event
;		jr	$loc1			; more...if returns !!
;
;----------------------------------------------------------------------------
;	Exit path for stop record
;----------------------------------------------------------------------------

sr_exit_srfunc		ld	a,(curtrk)		;
		call	ixpst			;
		call_bank	localon,1		; local back on for re track
		call_bank	close_seq,2		; !! Use a call ??  (Pete)
		jp_bank	sr2sp,1			; stop play bank1

;---------------------------------------------------------------------------
;	Restore the cursor position using the value in curval
;---------------------------------------------------------------------------

set_curs	ld	a,(curval)		; fetch cursor pos
		ld	(curcur),a		;
		call	cursor_p		;
		ret				;

;--------------------------------------------------------------------------
;	Open the r/e tracks sequence for edit
;--------------------------------------------------------------------------
set_open	ld	a,(curtrk)		;
		call	get_ctrk		; fetch ix pnt to track
		ld	a,(ix+ct_seq.)		; fetch track seq no

		call	open_seq		; open the seq for edit
		ret				;
;----------------------------------------------------------------------------
;	Setting of various items for Stop Record new Track selected
;----------------------------------------------------------------------------

set_rest	ld	a,3			; set wheel scale factor
		call	setwhsf			;
		ei				;
		ld	a,(modeno)		;
		bit	2,a			; perf ?
		jr	nz,.loc1		;
		ld	a,(curtrk)		; fetch current track
; 20/7/87 moved setting of state. and plfg. placed before call to scan_m
		call	cledfl			; set led to flash

;	now set up the step and note defaults
.loc1		ld	de,24			; = 1/8
		ld	(base_stp),de		; set default base step
;	now initialise and setup the display
		call	clr_all1		; clear screen1
		call_bank	nxt_start,1		; fetch start next
;	here to init the free space count
		ld	de,(tmpend)		;
		or	a			;
		sbc	hl,de			; calc diff in bytes
		ld	a,(sdulen)		;
		ld	e,a			;
		ld	d,0			;
		call	divide			; conv to sdu's
		ld	(sdu_free),hl		; save free byte count
		xor	a			;
		ld	(evcnt),a		;
		ld	(balcnt),a		;
		ld	(notcnt),a		;
		ld	(sr_status1),a		;
		ld	(sr_status2),a		;
;------------------------------------------------------------------------
;	Set up the Stop Record Edit display
;
;	 ----------------------------------------
;	|Seq 27 :Stp :Bar 1109:C G C D#G A#D F   |
;	|Mem 72%:1/24:Bt 11:23:5 5 6 6 6 6 7 7  T|
;	 ----------------------------------------
;------------------------------------------------------------------------

set_rest1	ld	hl,str_sr_001		; Seq, Stp, Bar msg
		call	vrt_mes1		; copy to screen1
		ld	hl,str_sr_002		; Mem,Bt msg
		call	vrt_mes1		;
		ret				;
;----------------------------------------------------------------------------

tim_zero	ld	ix,curtim		;
		ld	(ix+0),0		; init curtim
		ld	(ix+1),0		;
		ld	(ix+2),0		;
		ld	ix,curtimb		;
		ld	(ix+0),0		; init curtimb
		ld	(ix+1),0		;
		ld	(ix+2),0		;
		ret				; done

;---------------------------------------------------------------------------
;	Clear the octave name field
;---------------------------------------------------------------------------

clr_oct		ld	hl,screen1+63		;
		ld	b,15			; count
		ld	a,20h			;
.loc1		ld	(hl),a			;
		inc	hl			;
		djnz	.loc1			;
		ret				;

;----------------------------------------------------------------------------
;	Clear the Note length BAR filed
;----------------------------------------------------------------------------

clr_bar		ld	hl,num_val		;
		ld	b,5			; count
		ld	a,20h			;
.loc1		ld	(hl),a			;
		inc	hl			;
		djnz	.loc1			;
		ret				;
;----------------------------------------------------------------------------
;	Fetch pointer to next sdu
;----------------------------------------------------------------------------

fet_nxt		push	de			;
		ld	a,(sdulen)		;
		ld	e,a			;
		ld	d,0			;
		add	hl,de			;
		pop	de			;
		ret				;
;---------------------------------------------------------------------------
;	Init time calc and set % memfree display value
;---------------------------------------------------------------------------

upd_mem		call_bank	tim_calc_i,1		; init time calc
		call	mem_vrt1		; update memory free to disp
		ret				;
;---------------------------------------------------------------------------
;	Time display and event s display
;---------------------------------------------------------------------------

upd_evntim	call_bank	tim_vrt1,1		; display current time
		call_bank	events_d,1		; dsiplay events
		ret				;
