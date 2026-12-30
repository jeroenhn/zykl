;*****************************************************************************
;	MPS X1 Source Code.		Copyright ZYKLUS Ltd 1987
;*****************************************************************************
;
;	Module:	GMAIN
;
;*****************************************************************************
;	GM	13/06/87
;*****************************************************************************
;
;	Description
;
;	This module contains the main Stop/Record Edit control loop.
;	Also Performance Stop/Record Edit control loop
;
;
;****************************************************************************
;
;	Global Definitions
;
;***************************************************************************
;
;
; global	sr_prc_006, sr_prc_007, psr_prc_006
; global	up_tim, upd_srdsp

;****************************************************************************
;
;	EXTERNAL DEFINITIONS
;
;****************************************************************************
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

;	gmutil External Definitions
;
; extern	sr_cky_prs, sr_prc_008, sr_prc_009, sr_ent_prs, sr_ent_rel
; extern	sr_whf_001, sr_whb_001, sr_not_on, sr_not_off, sr_sld_prs
; extern	sr_sld_rel, sr_mov_prs, sr_mov_rel, sr_del_prs
; extern	sr_gat_on, sr_gat_of, sr_fot_on, sr_fot_of, sr_mid_ev
; extern	sr_prs_cky, sr_tmp_prs, sr_tmp_rel
; extern	sr_tp_low, sr_tp_hgh, sr_cnf_sp, sr_sng_ptr, sr_sng_str
; extern	sr_sng_cnt, sr_prc_000, sr_val_prs, sr_len_prs
; extern	sr2psp, psr2prr, psr2psp, cartnp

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
; extern	delete_seq, delete_perf, delete_cfg
; extern	get_ctrk, get_sqnam, sq_inc, sq_dec, dspev, num_con, groutev
; extern	getibev, routev, sq_inc1, sq_dec1, cf_inc, cf_dec, get_cfnam
; extern	init_var, midi_mde, set_mnu, tim_vrt1, cmp_24, subtra_24
; extern	sb_24_16, ad_24_16, tim_calc, tim_calc_i, mem_vrt1
; extern	val2tim, val2val, delete_sdu, insert_sdu, othr_con
;
;	need to write link routine sr2sp
; extern	sr2sp, src_prc_000, srg_prc_000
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
; extern	disstr, dwdis, cwdis, wrglob, fkill_p
; extern	chkcart, selinl, selcart, sbeep, lwait, urst, wren, wrprot
; extern	incct, decct, ixpst, lisnots, scan_m, run_m, scan_p
; extern	setcled, nulcpt, putmobe, ctrans, setpst, cledof, cledon
; extern	cledfl, surst, setwhsf, sr2rr, events_d, gtdur_m, localon
; extern	gtdur_p, src_prc_001, rltp
;
;	gmram externals ( my vram)
;
; extern	state_cur, mnuopt, mnupnt, screen1, screen2, curcur
; extern	sdulen, tmpseq, tmpend, tmpst, pnt_cnf, curtrk
; extern	notebuf
; extern	quotient, remaind, divisor, result, numval, sdu_free
; extern	num_bt, frc_bt, bar_len, base_stp, stp_len, not_len
; extern	sr_status1, sr_status2, ad_rslt, sb_rslt, endtim, cur_iet
; extern	prv_iet, tmpev, tmpev1, curev, tmpbuf, evcnt, evst, evend
; extern	evdsp_s, evdsp_e, evbuf, cevtim, tmpnxt, notcnt
; extern	notbuf, tmpval, tmpval1, maxnot, mobev, nxttim
; extern	numcur, num_val, bt_res, jmpval, tmpcur, tmpnt, tmpdif
; extern	maxcnt, balcnt, lnbuf, whact
;
;
;	NVRAM definitions
;
; extern	curcnf, cnfigs, sqhdrs, pfhdrs, sixtab, pixtab
; extern	verif, seqs, ends
; extern	curtim, curtimb
; extern	wrpkey, membnk, cksrce, icppqn, ocppqn, gdfmsk, ancpmsk
; extern	mtctl, perlen, qlev, curtem, nxtem, nxcnf, curprf, curtp
; extern	memima, modeno
;
;	Note !!! these to be added to nvram!!!!!
;
; extern	curseq, open_lenp, open_state
;
; extern	state., plfg., nep., net., rmode.

jpto_gmain	equ	8000h


CURBNK	=	1				; Bank 1

;---------------------------------------------------------------------------
;	Main Stop Record/Edit Process Loop
;---------------------------------------------------------------------------

sr_prc_006	ld	a,(modeno)		;
		bit	2,a			;
		jp	nz,psr_prc_006		; go to performance mode
		call	chk_tim			; see if curtim changed ?
		jr	z,sr_prc_007		; any input events ?


;	time has changed, update the background time
		call	up_tim			; update the time
;	here to call either the scanner

		call	scan_m				;
		call	upd_srdsp		; update dsiplay evnts etc
		jp	sr_prc_006		; back to top of loop
;---------------------------------------------------------------------------
;	Main Performance Stop Record/Edit Process Loop
;---------------------------------------------------------------------------

psr_prc_006	call	chk_tim			; see if curtim changed ?
		jr	z,psr_prc_007		; any input events ?


;	time has changed, update the background time
		call	up_tim			; update the time
;	here to call either the scanner

		call	scan_p			;
		call	upd_srdsp		; update dsiplay evnts etc
		jp	psr_prc_006		; back to top of loop

;---------------------------------------------------------------------------
;	Main Stop Record/Edit Input Event Handler
;---------------------------------------------------------------------------

;	Performance Stop Record event handler
psr_prc_007	call	getibev			;
		jp	c,psr_prc_006		; no time change
		ex	de,hl			;
		ld	hl,psr_ev_007		; event list perf
		jr	sr_prc_007a		; go to handle event
;	Stop Record Event handler
sr_prc_007	call	getibev			; any input events ?
		jp	c,sr_prc_006		; no, any time change

;	here if input buffer event

		ex	de,hl			;
		ld	hl,sr_ev_007		; valid events list
sr_prc_007a	call	groutev			; check if valid input
		jr	nc,.loc1		; yep... valid input
		ld	hl,sr_ev_com		; common event list Perf and sq
		call	groutev			;
		jr	nc,.loc1		;
		jr	sr_prc_006		; time changed ?

;	process the valid input event
.loc1		dspev_bank				; invoke input event process
		jp	sr_prc_006		; time changed ?

;---------------------------------------------------------------------------
;	Utilities for Main Stop Record and Perf Stop Record loops
;---------------------------------------------------------------------------

upd_srdsp	call	mem_vrt1		; % memory val to screen1
		ld	hl,curtim		;
		call	tim_vrt1		; time display, bar and beat
		call_bank	events_d,1		; active events display
		ret				;

up_tim		di				;
		ld	hl,curtim		;
		ld	de,curtimb		;
		call	val2val			; curtim -> curtimb
		ei				;
		ld	a,(curtrk)		;
		call	ixpst			;
;		call@	gtdur_p,1		; duration cooment out 26/11/87
		ret				;

chk_tim		ld	hl,curtim		; current time
		ld	de,curtimb		; background current time
		call	cmp_24			; see if time changed
		ret				;

;----------------------------------------------------------------------------
;	Main Common Input Event Table (Stop Record and Perf Stop Record)
;----------------------------------------------------------------------------

sr_ev_com	defb	.lens+NCKTYP		;
;
		defb	SEQ_OP			; Seq Options
		defw	sr_prc_009		; handle seq options
		defb	B2J			;
;
		defb	GOP_P			; general options
		defw	srg_prc_000		; stop rec genopts
		defb	B2J			;
;
		defb	CARTNP			; cart not present
		defw	cartnp			;
		defb	B1J			;
;
		defb	MI_STRT			; midi start command
		defw	sr_sng_str		; handle start
		defb	B1J			;
;
		defb	MI_CONT			; midi continue command
		defw	sr_sng_cnt		; handle continue
		defb	B1J			;
;
		defb	CMD_P			; commands key
		defw	src_prc_000		; first commans menu
		defb	B2J			;
;
		defb	ENF_ON			; enter footswitch on
		defw	sr_ent_prs		; handle enter pressed
		defb	B1C			;
;
		defb	ENF_OF			; enter footswitch off
		defw	sr_ent_rel		; handle enter released
		defb	B1C			;
;
		defb	ENT_P			; enter
		defw	sr_ent_prs		; handle enter pressed
		defb	B1C			;
;
		defb	ENT_R			; enter released
		defw	sr_ent_rel		; handle enter release
		defb	B1C			;
;
		defb	WHINC			; wheel forward
		defw	sr_whf_001		;
		defb	B1C			;
;
		defb	WHDEC			; wheel backwards
		defw	sr_whb_001		;
		defb	B1C			;
;
		defb	MI_NON			; midi note on
		defw	sr_not_on		; process note on
		defb	B1C			;
;
		defb	MI_NOF			; midi note off
		defw	sr_not_off		; process note off
		defb	B1C			;
;
		defb	SLIDEP			; slide pressed
		defw	sr_sld_prs		;
		defb	B1C			;
;
		defb	SLIDER			; slide released
		defw	sr_sld_rel		;
		defb	B1C			;
;
		defb	MOVEP			; move pressed
		defw	sr_mov_prs		;
		defb	B1C			;
;
		defb	MOVER			; move released
		defw	sr_mov_rel		;
		defb	B1C			;
;
		defb	DELP			; delete pressed
		defw	sr_del_prs		; handle event delete
		defb	B1C			;
;
;		defb	MI_PPR			; midi poly pressure
;		defw	sr_mid_ev		; process as midi event
;		defb	B1C			;
;
;		defb	MI_CM			; midi control event
;		defw	sr_mid_ev		; process as midi event
;		defb	B1C			;
;
		defb	MI_PRG			; midi program
		defw	sr_mid_ev		; process as midi event
		defb	B1C			;
;
;		defb	MI_CPR			; midi channel pressure
;		defw	sr_mid_ev		; process as midi event
;		defb	B1C			;
;
;		defb	MI_PB			; midi pitch bend
;		defw	sr_mid_ev		; process as midi event
;		defb	B1C			;
;
		defb	VAL_P			; value key pressed
		defw	sr_val_prs		; sub menu for val
		defb	B2J			;
;
		defb	LEN_P			; length key pressed
		defw	sr_len_prs		; sub menu for length
		defb	B2J			;
;
.lens		equ	($-sr_ev_com -1)/4
;
;----------------------------------------------------------------------------
;	Main Loop Input Event Table specific only to STOP RECORD
;----------------------------------------------------------------------------

sr_ev_007	defb	.lens			;
		defw	sr_cky_prs		; ctrl key press
		defb	B1C			;
;
		defw	0			; ctrl key release
		defb	B1J			;
;
		defb	PLY_P			; Play pressed
		defw	sr_exit_gmain			; back to Stop Play
		defb	B1J			;
;
		defb	RE_P			; Rec/Edit
		defw	sr_prc_008		; select new track to edit
		defb	B2J			;
;
		defb	PRF_P			; performance
		defw	sr2psp			; go to perf stop play
		defb	B1J			;
;
		defb	RS_P			; Run/Stop pressed
		defw	sr2rr			; back to stop play
		defb	B1J			;
;
		defb	RSF_ON			; Run/Stop footswitch on
		defw	sr2rr			; back to stop play
		defb	B1J			;
;
		defb	CF_ON			; ctrl footswitch on
		defw	sr_gat_on		; handle gate pressed
		defb	B1C			;
;
		defb	CF_OF			; ctrl footswitch off
		defw	sr_gat_of		; handle gate released
		defb	B1C			;
;
.lens		equ	($-sr_ev_007 -7)/4
;
;----------------------------------------------------------------------------
;	Main Loop Input Event Table specific to (Performance Stop Record)
;----------------------------------------------------------------------------

psr_ev_007	defb	.lens			;
		defw	sr_prs_cky		; ctrl key press
		defb	B1C			;
;
		defw	0			; ctrl key release not valid
		defb	B1J			;
;
		defb	MI_SNGP			; midi song pointer
		defw	sr_sng_ptr		; handle song pointer
		defb	B1C			;
;
		defb	PLY_P			; Play pressed
		defw	psr_exit		; back to Perf Stop Play
		defb	B1J			;
;
		defb	TEM_P			; tempo key
		defw	sr_tmp_prs		; allow setting of tempo
		defb	B1C			;
;
		defb	TEM_R			; tempo released
		defw	sr_tmp_rel		;
		defb	B1C			;
;
		defb	RS_P			; Run/Stop pressed
		defw	psr2prr			; go to perf run record
		defb	B1J			;
;
		defb	RSF_ON			; Run/Stop footswitch on
		defw	psr2prr			; go to perf run record
		defb	B1J			;
;
		defb	CF_ON			; footswitch on
		defw	sr_fot_on		;
		defb	B1C			;
;
		defb	CF_OF			; footswitch off
		defw	sr_fot_of		;
		defb	B1C			;
;
		defb	LTPSPE			; low trig prof
		defw	sr_tp_low		;
		defb	B1C			;
;
		defb	HTPSPE			; high trig prof
		defw	sr_tp_hgh		;
		defb	B1C			;
;
		defb	CNF_P			; config pressed
		defw	sr_cnf_sp		;
		defb	B1C			;
;
.lens		equ	($-psr_ev_007 -7)/4
;

sr_exit_gmain		ld	a,(curtrk)		;
		call	ixpst			;
		call_bank	localon,1		; local back on for re track
		call_bank	close_seq,2		; close the sequence
		jp_bank	sr2sp,1			; back to bank1

psr_exit	call_bank	close_perf,2		; close performance
		jp_bank	psr2psp,1		; back to stop mode
