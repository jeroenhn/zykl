;*****************************************************************************
;	MPS X1 Source Code.		Copyright ZYKLUS Ltd 1987
;*****************************************************************************
;
;	Module:	SPFUNC.ASM
;
;*****************************************************************************
;	GM	2/06/87
;*****************************************************************************
;
;	Description
;
;	This module contains all of the main Stop/Play menu and parameter
;	setting functions for stop/play. It also includes some common
;	Stop Record "General Options"
;
;
;****************************************************************************
;
;	Global Definitions
;
;***************************************************************************
;
; global	spc_prc_001, spc_prc_004, pspe_prc_001, spt_prc_001
; global	spc_prc_004a, spc_004, spc_004a, spc_prc_005, spc_prc_005a
; global	spc_prc_005c, spc_prc_005d, spc_prc_005e, spc_prc_005f
; global	spc_005, spc_005a, spc_prc_006, spc_prc_007a, spc_prc_007b
; global	spc_prc_008a, spc_prc_009, spc_prc_009a
; global	spc_prc_009b, spc_prc_010, spc_prc_010a, spc_prc_010b
; global	spc_prc_010c, spc_prc_017, spc_prc_017a, spc_prc_017b
; global	spc_prc_017c, spc_prc_017d, spc_017, spc_prc_dum
; global	spc_prc_006a, spc_prc_006b, spc_prc_006c
; global	spc_prc_007c, spc_prc_007d, spc_prc_007e, spc_prc_013

; global	spg_prc_dum, spg_prc_001, spg_prc_001a, spg_prc_001b
; global	spg_prc_002, spg_prc_003, spg_prc_003a, spg_prc_003b
; global	spg_prc_004, spg_prc_011, spg_prc_004a
; global	spg_prc_004b, spg_prc_004c, spg_prc_004d, spg_prc_004e
; global	spg_prc_004f, spg_prc_004g, spg_prc_004h
; global	spg_prc_009a, spg_prc_009b
; global	spg_prc_011a, spg_prc_011b, spg_prc_011c
; global	spg_prc_011d, spg_prc_012a, spg_prc_012b, spg_prc_013a
; global	spg_prc_013b, spg_prc_014a, spg_prc_014b, spg_prc_015a
; global	spg_prc_015b, spg_prc_009

; global	sps_prc_001, sps_prc_002, sps_prc_002a, sps_prc_003
; global	sps_prc_004, sps_prc_004a, sps_prc_004b, sps_prc_004c
; global	sps_prc_005, sps_prc_005a, sps_prc_005b, sps_prc_005c
; global	sps_prc_005d, sps_prc_005e

; global	spd_prc_001, spd_prc_002, spd_prc_003, spd_prc_004
; global	spd_prc_005, spd_prc_005a, spd_prc_005b, spd_prc_005c
; global	spd_prc_005d, spd_prc_006, spd_prc_006a, spd_prc_007
; global	spd_prc_007a, spd_prc_007b, spd_prc_008, spd_prc_008a
; global	spd_prc_009, spd_prc_009a, spd_prc_003a, spd_prc_003d

; global	spe_prc_001, spe_prc_002, spe_prc_002a, spe_prc_003
; global	spe_prc_003a

; global	spf_prc_001, spf_prc_004
; global	spf_prc_002a, spf_prc_003, spf_prc_006a, spf_prc_007
; global	sp_exit, set_mnu, prc_evnts, prc_mnu_sp, selperf

; global	srg_prc_000, srg_prc_001, srg_prc_002, srg_prc_016

;
;	Module messag.asm Externals
;

; extern	spc_mnu_001, spc_mnu_004
; extern	spc_mnu_005, spc_mnu_006, spc_mnu_007, spc_mnu_008
; extern	spc_mnu_009, spc_mnu_010, spc_mnu_011, spc_mnu_012
; extern	spc_mnu_013, spc_mnu_014, spc_mnu_015, spc_mnu_016
; extern	spc_mnu_017, spc_mnu_004a
;
; extern	spg_mnu_001, spg_mnu_002, spg_mnu_003, spg_mnu_004
; extern	spg_mnu_008
; extern	spg_mnu_009, spg_mnu_011, spg_mnu_012
; extern	spg_mnu_013, spg_mnu_014, spg_mnu_015, spg_mnu_004a
; extern	spg_mnu_004c, spg_mnu_011a
;
; extern	spf_mnu_001, spf_mnu_002, spf_mnu_003, spf_mnu_004
; extern	spf_mnu_005, spf_mnu_006, spf_mnu_007, spf_mnu_008
; extern	spf_mnu_009, spf_mnu_010, spf_mnu_011, spf_mnu_012
; extern	spf_mnu_013, spf_mnu_014, spf_mnu_015, spf_mnu_016
; extern	spf_mnu_017
;
; extern	spd_mnu_001, spd_mnu_002, spd_mnu_003, spd_mnu_004
; extern	spd_mnu_005, spd_mnu_006, spd_mnu_007, spd_mnu_008
; extern	spd_mnu_009, spd_mnu_003a, spd_mnu_003b
;
; extern	sps_mnu_001, sps_mnu_004, sps_mnu_005
;
; extern	srg_mnu_001, srg_mnu_002, srg_mnu_016, sr_prc_009g
; extern	sr_mnu_009b, sr_nam_003, sr_nam_004
;
; extern	spc_des_001, spc_des_004
; extern	spc_des_005, spc_des_006, spc_des_007a, spc_des_007b
; extern	spc_des_007c, spc_des_008a, spc_des_008b, spc_des_008c
; extern	spc_des_011, spc_des_012
; extern	spc_des_013, spc_des_014, spc_des_015, spc_des_016
; extern	spc_des_017, spc_des_017a, spc_des_004a, spc_des_005a
;
; extern	spg_des_001, spg_des_002, spg_des_003
; extern	spg_des_008
; extern	spg_des_009, spg_des_011, spg_des_012
; extern	spg_des_013, spg_des_014, spg_des_015, spg_des_004
; extern	spg_des_011a, spg_des_004a, spg_des_004c
;
; extern	spf_des_001, spf_des_002
; extern	spf_des_006, spf_des_008
; extern	spf_des_009, spf_des_010, spf_des_015
;
; extern	spd_des_003, spd_des_004
; extern	spd_des_006, spd_des_007, spd_des_008
;
; extern	sps_des_001, sps_des_004, sps_des_005
;
; extern	srg_des_001, srg_des_002
;

;
; extern	str_sp_001, str_sp_002, str_sp_004, str_sp_005
; extern	str_sp_006a, str_sp_005a, str_sp_005b, str_sp_006b
; extern	str_sp_006, str_sp_007, str_sp_008, str_sp_009
; extern	str_sp_010, str_sp_011, str_sp_012, str_sp_013
; extern	str_sp_013a, str_sp_013b
; extern	str_sp_014, str_sp_016, str_sp_017
; extern	str_sp_003, str_sp_018, str_sp_009a, str_sp_009b
; extern	str_sp_019, str_sp_020, str_sp_021, str_sp_022
; extern	str_sp_023, str_sp_024, str_sp_025, str_sp_026
; extern	str_sp_027, str_sp_028, str_sp_029, str_sp_030
; extern	str_sp_031, str_sp_032, str_sp_033, str_sp_034
; extern	str_sp_035, str_sp_036, str_sp_037, str_sp_038
; extern	str_sp_039, str_sp_040, str_sp_041, str_sp_042
; extern	str_sp_043, str_sp_044, str_sp_045, str_sp_046
; extern	str_sp_007a, str_sp_007b, str_sp_047
;
; extern	str_sr_001, str_sr_002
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
;
;	extern	DLIN1, DLIN2, BLOCK, MAXSEQ, MAXPRF, MAXCNF, MINTEM, MINTC1
;	extern	MAXTC1, MOBWARN, MOBCRIT, MAXDENS, MTO_L, MTO_S, FLO_L, FLO_S
;	extern	PSTLEN, MSTLEN, IBLEN, PBLEN, MOBLEN, NBIFRE, NBIFEN, NBIREM
;	extern	SPLAY, RP, SR, RR, PSP, PRP, PSR, PRR, C_DCFR, C_DCR, C_ECFR
;	extern	C_EC, C_DTFR, C_DTR, C_ETFR, C_ETF, C_ET, SBEEP, LBEEP
;	extern	DEFVEL, TEMCF, MINFRE, RRMAXN, B1C, B1J, B2C, B2J, DFO
;
;	extern	memcon, sio1ad, sio1ac, sio1bd, sio1bc, sio2ad, sio2ac
;	extern	sio2bd, sio2bc, ctc0, ctc1, ctc2, ctc3, pioad, pioac, piobd
;	extern	piobc, dis_c, dis_d, ledbk0, ledbk1, ledbk2, ledbk3, buzzer
;	extern	keybk0, keybk1, keybk2, keybk3, keybk4, keybk5

;****************************************************************************
;
;	gmutil External Definitions
;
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
; extern	trn_hl_de, trn_ix_hl, trn_iy_hl, midump, miload
; extern	delete_seq, delete_perf, delete_cfg
; extern	get_ctrk, get_sqnam, sq_inc, sq_dec, dspev, num_con
; extern	getibev, routev, sq_inc1, sq_dec1, cf_inc, cf_dec, get_cfnam
; extern	init_var, midi_mde, groutev, pf_inc, pf_dec, bin2dec
; extern	val_inc, val_dec, do_delete, tmp_inc, tmp_dec, cartnp
; extern	get_pfnam, tpleds, gen_srev, get_curcnf
; extern	tun_ini, tun_ckp, tun_non, tun_kill
; extern	get_iet, get_prev, iet_upd, up_seqp, fet_prev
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
; extern	disstr, dwdis, cwdis, wrglob, setwhsf, wrsglob, urp
; extern	chkcart, selinl, selcart, sbeep, lwait, urk, wren, wrprot
; extern	alleds
;
;	gmram externals ( my vram)
;
; extern	state_cur, mnuopt, mnupnt, screen1, screen2, curcur, tmpcur
; extern	sdulen, tmpseq, tmpend, tmpst, pnt_cnf, curtrk
; extern	notebuf, tmpdif
; extern	quotient, remaind, divisor, result, numval, sdu_free
; extern	num_bt, frc_bt, bar_len, base_stp, stp_len, not_len
; extern	sr_status1, sr_status2, ad_rslt, sb_rslt, endtim, cur_iet
; extern	prv_iet, tmpev, tmpev1, curev, tmpbuf, evcnt, evst, evend
; extern	evdsp_s, evdsp_e, evbuf, cevtim, tmpnxt, notcnt, balcnt
; extern	notbuf, tmpval, tmpval1, maxnot, mobev, nxttim
; extern	numcur, num_val, bt_res, jmpval, type1, type2, tmpnt, des_val
;
;
;	NVRAM definitions
;
; extern	curcnf, cnfigs, sqhdrs, pfhdrs, sixtab, pixtab
; extern	verif, seqs, ends
; extern	curtim, curtimb
; extern	wrpkey, membnk, cksrce, icppqn, ocppqn, gdfmsk, ancpmsk
; extern	mtctl, perlen, qlev, curtem, nxtem, nxcnf, curprf, curtp
; extern	memima, whact, mocctl, dfmsk, modeno, inchn
;
;	Note !!! these to be added to nvram!!!!!
;
; extern	curseq, open_lenp, open_state
;
jpto_spfunc	equ	8000h


CURBNK	=	2


;
;--------------------------------------------------------------------------
;	Stop Play Commands menu 1
;
;	 ----------------------------------------
;	|            - Commands -                |
;	|    COPY  APPEND  DUMP  LOAD  FORMAT    |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spc_prc_001	ld	hl,str_sp_001		; command msg
		ld	de,spc_mnu_001		; commands menu 1
		ld	a,OPT1			;
		ld	bc,spc_des_001		;
;	for choice menu branch with no return
		jp	prc_menu		;

;--------------------------------------------------------------------------
;	Stop Play Commands menu 2
;
;	 ----------------------------------------
;	|            - Commands -                |
;	| <<<  QUANTISE  COMPACT  DECOMPACT  >>> |
;	 ----------------------------------------
;	!!!!!!!!!!! Not Required for VERSION 1 !!!!!!!!!!!!!!!
;--------------------------------------------------------------------------

;spc_prc_002	call	clr_all2		; clear vrt screen2
;		ld	hl,str_sp_001		; command msg
;		call	vrt_mes2		;
;		ld	hl,spc_mnu_002		; commands menu 2
;		call	vrt_mes2		;
;		ld	a,1			;
;		ld	(state_cur),a		; cursor on
;		ld	a,OPT2			;
;		ld	(mnuopt),a		;
;		ld	hl,spc_des_002		;
;		call	set_mnu			;
;	for choice menu branch with no return
;		jp	prc_mnu_sp		;

;--------------------------------------------------------------------------
;	Stop Play Commands menu 3
;
;	 ----------------------------------------
;	|            - Commands -                |
;	| <<<  DUMP  LOAD  FORMAT                |
;	 ----------------------------------------
;	!!!!!!!!!!! Not Required for VERSION 1 !!!!!!!!!!!!!!!
;--------------------------------------------------------------------------

;spc_prc_003	call	clr_all2		; clear vrt screen2
;		ld	hl,str_sp_001		; command msg
;		call	vrt_mes2		;
;		ld	hl,spc_mnu_003		; commands menu 3
;		call	vrt_mes2		;
;		ld	a,1			;
;		ld	(state_cur),a		; cursor on
;		ld	a,OPT2			;
;		ld	(mnuopt),a		;
;		ld	hl,spc_des_003		;
;		call	set_mnu			;
;	for choice menu branch with no return
;		jp	prc_mnu_sp		;

;--------------------------------------------------------------------------
;	Stop Play DUMP Commands menu
;
;	 ----------------------------------------
;	|          -  Dump Command -             |
;	|      Int>Cart  Int>MIDI  Cart>MIDI     |
;	 ----------------------------------------
;	Allow user to specify source and destination for dump
;	Initially only Int>Cart supported
;--------------------------------------------------------------------------

spc_prc_004	call	gwren			; enable write, no ret protect
		ld	hl,str_sp_002		; Dump msg
		ld	de,spc_mnu_004		; src and dest options menu
		ld	a,OPT1			;
		ld	bc,spc_des_004		; menu descriptor
		jp	prc_menu		; menu choice selection

;	Here if Int>Cart selected, user must confirm the transfer

spc_prc_004a	call	chkcart			; cart present ?
		jr	nc,spc_004		; yep
spc_carterr	call	selinl			; reset internal
		call	clr_all2		; cart not present
		ld	hl,cart_err		; cart error msg
		call	vrt_mes2		;
		call	wrt_vrt2		; screen2 to display
		call	sbeep			;
		ld	b,60			; 3 sec wait
		call	lwait			; long wait
		jp	sp_exit			; back to main stop play

cart_err	defb	LN1CL+00			;
		defb	.lens			;
		defb	"Cartridge not present or not formatted"
.lens		equ	$ - cart_err - 2

;	Here if cartridge present

spc_004		call	clr_all2		;
		ld	hl,str_sp_045		; Warning:Cartridge overwrite
		call	vrt_mes2		;
		ld	hl,spc_mnu_004a		; wish to cont msg
		call	vrt_mes2		;
		ld	a,OPT1			;
		ld	(mnuopt),a		;
		ld	hl,spc_des_004a		;
		call	set_mnu			;
		call	sbeep			;
		jp	prc_mnu_sp		;

;	Here to copy INTERNAL to CARTRIDGE

spc_004a	ld	de,membnk		; point to start mem to copy
		ld	hl,0ffffh		; end of memory
		or	a			;
		sbc	hl,de			; calc count of bytes to copy
		push	hl			;
		pop	bc			;
		ex	de,hl			; hl point to start
		ld	a,(memima)		; fetch bank status
		push	af			; save bank status
.loc1		ld	a,(memima)		;
		res	0,a			; protect on
		res	1,a			; set internal
		out	(memcon),a		; update bank port state
		ld	e,(hl)			; fetch char from int
		set	1,a			; set cart
		set	0,a			; set write enabled
		out	(memcon),a		;
		ld	(hl),e			; save to cart
		inc	hl			; point to next
		dec	bc			;
		ld	a,b			;
		or	c			;
		jr	nz,.loc1		; more to copy
;	Here once completed
		ld	hl,verif		;write verify to cart
		ld	e,12h			;
		ld	(hl),e			;
		ld	e,34h			;
		inc	hl			;
		ld	(hl),e			;
		pop	af			; restore port status
		ld	(memima),a		;
		out	(memcon),a		;

		call	clr_all2		; clear screen2
		ld	hl,cart_oky		;
		call	vrt_mes2		;
		call	wrt_vrt2		;
		call	sbeep			;
		ld	b,60			; 3 sec wait
		call	lwait			;
		jp	sp_exit			;

cart_oky	defb	LN1CL+00			;
		defb	.lens			;
		defb	"Dump to Cartridge Completed"
.lens		equ	$ - cart_oky - 2

;--------------------------------------------------------------------------
;	Stop Play LOAD Commands menu
;
;	 ----------------------------------------
;	|          -  Load Command -             |
;	|      Cart>Int  MIDI>Int  MIDI>Cart     |
;	 ----------------------------------------
;	Allow user to specify source and destination for dump
;	Initially only Cart>Int supported
;--------------------------------------------------------------------------

spc_prc_005	call	gwren			; enable write, no ret protect
		ld	hl,str_sp_003		; Load msg
		ld	de,spc_mnu_005		; src and dest options menu
		ld	a,OPT1			;
		ld	bc,spc_des_005		; menu descriptor
		jp	prc_menu		; menu choice selection

;	Here if Cart>Int selected, user must confirm the transfer

spc_prc_005a	call	chkcart			; cart present ?
		jr	nc,spc_005		; yep
		jp	spc_carterr		; cart error msg


;	Here if cartridge present

spc_005		call	clr_all2		;
		ld	hl,str_sp_046		; Warning:Internal overwrite
		call	vrt_mes2		;
		ld	hl,spc_mnu_004a		; wish to cont msg
		call	vrt_mes2		;
		ld	a,OPT1			;
		ld	(mnuopt),a		;
		ld	hl,spc_des_005a		;
		call	set_mnu			;
		call	sbeep			;
		jp	prc_mnu_sp		;

;	Here to copy CARTRIDGE to INTERNAL

spc_005a	ld	de,membnk		; point to start mem to copy
		ld	hl,0ffffh		; end of memory
		or	a			;
		sbc	hl,de			; calc count of bytes to copy
		push	hl			;
		pop	bc			;
		ex	de,hl			; hl point to start
		ld	a,(memima)		; fetch bank status
		push	af			; save bank status
.loc1		ld	a,(memima)		;
		res	0,a			; protect on
		set	1,a			; set cartridge
		out	(memcon),a		; update bank port state
		ld	e,(hl)			; fetch char from int
		res	1,a			; set internal
		set	0,a			; set write enabled
		out	(memcon),a		;
		ld	(hl),e			; save to cart
		inc	hl			; point to next
		dec	bc			;
		ld	a,b			;
		or	c			;
		jr	nz,.loc1		; more to copy
;	Here once completed
		ld	hl,verif		;write verify to cart
		ld	e,12h			;
		ld	(hl),e			;
		ld	e,34h			;
		inc	hl			;
		ld	(hl),e			;
		pop	af			; restore port status
		ld	(memima),a		;
		out	(memcon),a		;

		call	clr_all2		; clear screen2
		ld	hl,int_oky		;
		call	vrt_mes2		;
		call	wrt_vrt2		;
		call	sbeep			;
		ld	b,60			; 3 sec wait
		call	lwait			;
		jp	sp_exit			;

int_oky		defb	LN1CL+00			;
		defb	.lens			;
		defb	"Load to Internal Completed"
.lens		equ	$ - int_oky - 2

;--------------------------------------------------------------------------
;	Stop Play MIdi dump and load commands
;
;--------------------------------------------------------------------------

;	here for midi load to internal memory
spc_prc_005c	call	selinl			; select internal
		call	miload			; call pete's dump routine
		jr	spc_prc_005g		; done
;	here for midi load to cartridge memory
spc_prc_005d	call	selcart			; select cart memory
		call	chkcart			; cart present
		jp	c,spc_carterr		; cart error
		call	miload			; pete's load routine
		jr	spc_prc_005g		; done
;	here for midi dump from internal memeory
spc_prc_005e	call	selinl			;
		call	midump			;
		jr	spc_prc_005g		;
;	here for midi dump from cart memory
spc_prc_005f	call	selcart			; select cart
		call	chkcart			;
		jp	c,spc_carterr		; cart error
		call	midump			;
spc_prc_005g	jp	sp_exit			; done

;--------------------------------------------------------------------------
;	Stop Play Copy Commands
;
;	 ----------------------------------------
;	|            COPY COMMANDS               |
;	|      Sequence  Config  Performance     |
;	 ----------------------------------------
;	Allow user to specify type of structure to copy
;
;--------------------------------------------------------------------------

spc_prc_006	call	gwren			; enable write, no ret protect
		ld	hl,str_sp_004		;
		ld	de,spc_mnu_006		;
		ld	a,OPT1			;
		ld	bc,spc_des_006		; point to menu descriptor
		jp	prc_menu		; menu choice handler

;	here to set for sequence copy
spc_prc_006a	xor	a			; set sequence type
		ld	(type2),a		;
		jr	spc_prc_007a		; go set SRC and DEST banks
;	here to set for config copy
spc_prc_006b	ld	a,2			; set config type
		jr	spc_006			;
;	here to set for performance copy
spc_prc_006c	ld	a,1			; set perf type
spc_006		ld	(type2),a		;
		jr	spc_prc_007a		; go set SRC and DEST banks
;--------------------------------------------------------------------------
;	Stop Play Sequence Copy Command
;
;	 ----------------------------------------
;	|            COPY COMMANDS               |
;	|      Int>Int  Int>Cart  Cart>Int       |
;	 ----------------------------------------
;	Allow user to specify src and dest memory banks
;
;--------------------------------------------------------------------------

spc_prc_007a	ld	hl,str_sp_004		;
		ld	de,spc_mnu_007		;
		ld	a,OPT1			;
		ld	bc,spc_des_007a		; point to menu descriptor
		jp	prc_menu		; menu choice handler

;	here to set INT>INT transfer
spc_prc_007b	xor	a			;
		ld	(type1),a		; save banks
		jr	spc_007a		;
;	here to set INT>CART transfer
spc_prc_007c	ld	a,2			;
		jr	spc_007			;
;	here to set CART>INT transfer
spc_prc_007d	ld	a,1			;
		jr	spc_007			;
;	here to set CART>CART transfer
spc_prc_007e	ld	a,3			;
spc_007		ld	(type1),a		; save type
		call	selcart			; select cartridge
		ld	a,(verif)		;
		cp	12h			;
		jp	nz,spc_carterr		;
		ld	a,(verif+1)		;
		cp	34h			;
		jp	nz,spc_carterr		;
		call	selinl			; select internal
spc_007a	ld	a,(type2)		; what type of copy ?
		cp	2			;
		jp	z,spc_prc_009		; config copy
		cp	1			;
		jp	z,spc_prc_011		; performance copy
		jp	spc_prc_010		; sequence copy
;--------------------------------------------------------------------------
;	Stop Play Sequence Copy Command  Menu 2
;
;	 ----------------------------------------
;	|            COPY COMMANDS               |
;	|    <<<     Cart>Cart                   |
;	 ----------------------------------------
;	Allow user to specify src and dest memory banks
;
;--------------------------------------------------------------------------

spc_prc_008a	ld	hl,str_sp_004		;
		ld	de,spc_mnu_008		;
		ld	a,OPT1			;
		ld	bc,spc_des_008a		; point to menu descriptor
		jp	prc_menu		; menu choice handler

;--------------------------------------------------------------------------
;	Stop Play Config Copy Select CONFIG source
;
;	 ----------------------------------------
;	|            CONFIG TO COPY              |
;	|      Config        Name                |
;	 ----------------------------------------
;	Allow user to specify src config
;
;--------------------------------------------------------------------------

spc_prc_009	call	clr_all2		; clear screen2
		ld	hl,str_sp_006a		;
		call	vrt_mes2		;
		ld	hl,spc_mnu_009		;
		call	vrt_mes2		;
;	default config to copy is current config
		call	src_mem			; set SRC bank
		ld	a,(curcnf)		; current config
		ld	(tmpval),a		; save for change
.loc1		ld	a,(tmpval)
		call	cnf_dsp			; display config no and name
		ld	hl,spc_ev_009		; local descriptor
		call	prc_evnts		; process events
		jr	.loc1			; if returns

;	local event list
spc_ev_009	defb	.lens+NCKTYP		;
;
		defb	WHINC			; wheel forward
		defw	cf_inc			; inc config
		defb	B2C			;
;
		defb	WHDEC			; wheel back
		defw	cf_dec			; dec config
		defb	B2C			;
;
		defb	ENT_P			; enter pressed, finish select
		defw	spc_prc_009a 	; go to select dest cnfg
		defb	B2J			;
;
.lens		equ	($-spc_ev_009-1)/4


;--------------------------------------------------------------------------
;	Stop Play Config Copy Select CONFIG destination
;
;	 ----------------------------------------
;	|            COPY TO CONFIG              |
;	|      Config        Name                |
;	 ----------------------------------------
;	Allow user to specify dest config
;
;--------------------------------------------------------------------------

spc_prc_009a	ld	a,(tmpval)		; fetch source config
		ld	(tmpval1),a		; and save it
		ld	hl,str_sp_006b		;
		call	vrt_mes2		;
		call	dst_mem			; set DEST memory bank
		xor	a			; dest default = cnfg 0
		ld	(tmpval),a		;
.loc1		ld	a,(tmpval)		;
		call	cnf_dsp			; display config no and name
		ld	hl,spc_ev_009a		;
		call	prc_evnts		; input event process
		jr	.loc1			;

;	local event list
spc_ev_009a	defb	.lens+NCKTYP		;
;
		defb	WHINC			; wheel forward
		defw	cf_inc			; inc config
		defb	B2C			;
;
		defb	WHDEC			; wheel back
		defw	cf_dec			; dec config
		defb	B2C			;
;
		defb	ENT_P			; enter pressed, finish select
		defw	spc_prc_009b 	; go to copy src to dest cnfg
		defb	B2J			;
;
.lens		equ	($-spc_ev_009a-1)/4

;--------------------------------------------------------------------------
;	Copy Source to Destination Config
;
;	Later need to add check to user, if sure wishes to do !!
;
;--------------------------------------------------------------------------


spc_prc_009b	call	clr_all2		;
		xor	a			;
		ld	(state_cur),a		; mark cursor off
		ld	hl,copycnf		; msg being done
		call	vrt_mes2		;
		call	wrt_vrt2		; update display
;	here to perform the copy of config
		call	src_mem			; set SRC memory bank
		ld	a,(tmpval1)		; fetch source config
		call	get_cnf			; point to start
		push	ix			; save
		call	dst_mem			; set DST memory bank
		ld	a,(tmpval)		; fetch dest config
		call	get_cnf			;
		push	ix			;
		pop	de			; dest
		pop	hl			; src
		ld	bc,c_end.		; config length
		call	do_copy			; do copy
		ld	b,20			; 1 sec wait
		call	lwait			;
		jp	sp_exit			; done

copycnf		defb	LN1CL+00			;
		defb	.lens			;
		defb	"Copying Config"
.lens		equ	$ - copycnf - 2

;--------------------------------------------------------------------------
;	Stop Play Sequence Copy Select SEQUENCE source
;
;	 ----------------------------------------
;	|          SEQUENCE TO COPY              |
;	|      Sequence        Name              |
;	 ----------------------------------------
;	Allow user to specify src sequence
;
;--------------------------------------------------------------------------

spc_prc_010	call	clr_all2		; clear screen2
		ld	hl,str_sp_005a		;
		call	vrt_mes2		;
		ld	hl,spc_mnu_010		;
		call	vrt_mes2		;
;	default config to copy is current config
		xor	a			; default seq
		ld	(tmpval),a		; save for change
		call	src_mem			; set SRC memory bank
.loc1		ld	a,(tmpval)		;
		call	seq_dsp			; display seq no and name
		ld	hl,spc_ev_010		;
		call	prc_evnts		;
		jr	.loc1			;

;	local event list
spc_ev_010	defb	.lens+NCKTYP		;
;
		defb	WHINC			; wheel forward
		defw	sq_inc1			; inc seq
		defb	B2C			;
;
		defb	WHDEC			; wheel back
		defw	sq_dec1			; dec seq
		defb	B2C			;
;
		defb	ENT_P			; enter pressed, finish select
		defw	spc_prc_010a 	; go to select dest cnfg
		defb	B2J			;
;
.lens		equ	($-spc_ev_010-1)/4

;--------------------------------------------------------------------------
;	Stop Play Sequence Copy Select SEQUENCE destination
;
;	 ----------------------------------------
;	|            COPY TO SEQUENCE            |
;	|      Sequence      Name                |
;	 ----------------------------------------
;	Allow user to specify dest seq
;
;--------------------------------------------------------------------------

spc_prc_010a	ld	a,(tmpval)		; fetch source seq
		ld	(tmpval1),a		; and save it
		ld	hl,str_sp_005b		;
		call	vrt_mes2		;
		xor	a			; dest default = seq 0
		ld	(tmpval),a		;
		call	dst_mem			; set DST memory bank
.loc1		ld	a,(tmpval)		;
		call	seq_dsp			; display seq no and name
		ld	hl,spc_ev_010a		;
		call	prc_evnts		; process events
		jr	.loc1			;

;	local event list
spc_ev_010a	defb	.lens+NCKTYP		;
;
		defb	WHINC			; wheel forward
		defw	sq_inc1			; inc seq
		defb	B2C			;
;
		defb	WHDEC			; wheel back
		defw	sq_dec1			; dec seq
		defb	B2C			;
;
		defb	ENT_P			; enter pressed, finish select
		defw	spc_prc_010b	 	; go to copy src to dest cnfg
		defb	B2J			;
;
.lens		equ	($-spc_ev_010a-1)/4

;--------------------------------------------------------------------------
;	Copy Source to Destination Sequence
;
;	Later need to add check to user, if sure wishes to do !!
;
;--------------------------------------------------------------------------


spc_prc_010b	call	clr_all2		;
		xor	a			;
		ld	(state_cur),a		; mark cursor off
		ld	hl,copyseq		; msg being done
		call	vrt_mes2		;
		call	wrt_vrt2		; update display
;	here to perform the copy of seq
		ld	a,(tmpval)		; check if src and dest same ?
		ld	b,a			;
		ld	a,(tmpval1)		;

;	here to copy the sequence header to destination seq
		call	dst_mem			; select DST memory bank
		ld	a,(tmpval)		;
		call	open_seq		; open dest seq for edit
		call	src_mem			; select SRC memory bank
		ld	a,(tmpval1)		; fetch source seq
		call	get_seqh		; point to src header
		push	ix			; save it
		call	dst_mem			; select DST memory bank
		ld	a,(tmpval)		; fetch dest seq
		call	get_seqh		; point to it's header
		push	ix			;
		pop	de			; destination header
		pop	hl			; source header
		ld	bc,h_end.+1		; length of header
		call	do_copy			; transfer header src->dest

;	now copy the sequence data from src -> dest
		call	dst_mem			;
		ld	a,(tmpval)		;
		call	get_seqi		; fetch dest index entry
		call	sub2			; get dest and calc free space
		push	hl			;
		call	src_mem			; select src memory
		ld	a,(tmpval1)		;
		call	get_seqi		; fetch src index entry
		call	sub3			; src start , and calc free
		pop	hl			; fetch free len of dest
		or	a			;
		sbc	hl,de			; calc if room in dest
		jp	z,spc_010d		; no room
		jp	c,spc_010d		;

;	here if room to copy src to dest
		push	de			; save src count
		ld	a,(tmpval1)		;
		call	get_seqi		;
		ld	l,(ix+0)		; src start
		ld	h,(ix+1)		;
		call	dst_mem			; select DST memory bank
		ld	a,(tmpval)		;
		call	get_seqi		;
		ld	e,(ix+0)		; dest start
		ld	d,(ix+1)		;
		pop	bc			; fetch byte count of src
		inc	bc			; one more
		call	do_copy			; trans src seq data -> dest

		call	dst_inc			; select DST memory bank
		call	close_seq		; close the destination seq

spc_prc_010c	ld	b,20			; 1 sec wait
		call	lwait			;
		jp	sp_exit			; done

spc_010d	call	clr_all2		;
		ld	hl,insuf		; insufficient space msg
		call	vrt_mes2		;
		call	wrt_vrt2		; update the display
		call	sbeep			;
		jr	spc_prc_010c		; done


copyseq		defb	LN1CL+00			;
		defb	.lens			;
		defb	"Copying Sequence"
.lens		equ	$ - copyseq - 2

copyper		defb	LN1CL+00			;
		defb	.lens			;
		defb	"Copying Performance"
.lens		equ	$ - copyper - 2

insuf		defb	LN1CL+00			;
		defb	.lens			;
		defb	"Memory Full Cannot Copy"
.lens		equ	$ - insuf - 2

;--------------------------------------------------------------------------
;	Stop Play Performance Copy Select PERFOMANCE source
;
;	 ----------------------------------------
;	|       PERFORMANCE TO COPY              |
;	|   Performance        Name              |
;	 ----------------------------------------
;	Allow user to specify src sequence
;
;--------------------------------------------------------------------------

spc_prc_011	call	clr_all2		; clear screen2
		ld	hl,str_sp_007a		;
		call	vrt_mes2		;
		ld	hl,spc_mnu_011		;
		call	vrt_mes2		;
;	default perf to copy
		xor	a			; default seq
		ld	(tmpval),a		; save for change
		call	src_mem			; set SRC memory bank
.loc1		ld	a,(tmpval)		;
		call	per_dsp			; display perf no and name
		ld	hl,spc_ev_011		;
		call	prc_evnts		;
		jr	.loc1			;

;	local event list
spc_ev_011	defb	.lens+NCKTYP		;
;
		defb	WHINC			; wheel forward
		defw	pf_inc			; inc perf
		defb	B2C			;
;
		defb	WHDEC			; wheel back
		defw	pf_dec			; dec perf
		defb	B2C			;
;
		defb	ENT_P			; enter pressed, finish select
		defw	spc_prc_011a 		; go to select dest perf
		defb	B2J			;
;
.lens		equ	($-spc_ev_011-1)/4

;--------------------------------------------------------------------------
;	Stop Play Performance Copy Select PERFORMANCE destination
;
;	 ----------------------------------------
;	|         COPY TO PERFORMANCE            |
;	|   Performance      Name                |
;	 ----------------------------------------
;	Allow user to specify dest seq
;
;--------------------------------------------------------------------------

spc_prc_011a	ld	a,(tmpval)		; fetch source seq
		ld	(tmpval1),a		; and save it
		ld	hl,str_sp_007b		;
		call	vrt_mes2		;
		xor	a			; dest default = seq 0
		ld	(tmpval),a		;
		call	dst_mem			; set DST memory bank
.loc1		ld	a,(tmpval)		;
		call	per_dsp			; display perf no and name
		ld	hl,spc_ev_011a		;
		call	prc_evnts		; process events
		jr	.loc1			;

;	local event list
spc_ev_011a	defb	.lens+NCKTYP		;
;
		defb	WHINC			; wheel forward
		defw	pf_inc			; inc perf
		defb	B2C			;
;
		defb	WHDEC			; wheel back
		defw	pf_dec			; dec perf
		defb	B2C			;
;
		defb	ENT_P			; enter pressed, finish select
		defw	spc_prc_011b	 	; go to copy src to dest perf
		defb	B2J			;
;
.lens		equ	($-spc_ev_011a-1)/4

;--------------------------------------------------------------------------
;	Copy Source to Destination Performance
;
;	Later need to add check to user, if sure wishes to do !!
;
;--------------------------------------------------------------------------

spc_prc_011b	call	clr_all2		;
		xor	a			;
		ld	(state_cur),a		; mark cursor off
		ld	hl,copyper		; msg being done
		call	vrt_mes2		;
		call	wrt_vrt2		; update display
;	here to perform the copy of seq
		ld	a,(tmpval)		; check if src and dest same ?
		ld	b,a			;
		ld	a,(tmpval1)		;

;	here to copy the sequence header to destination seq
		call	dst_mem			; select DST memory bank
		ld	a,(tmpval)		;
		call	open_perf		; open dest perf for edit
		call	src_mem			; select SRC memory bank
		ld	a,(tmpval1)		; fetch source perf
		call	get_perh		; point to src header
		push	ix			; save it
		call	dst_mem			; select DST memory bank
		ld	a,(tmpval)		; fetch dest perf
		call	get_perh		; point to it's header
		push	ix			;
		pop	de			; destination header
		pop	hl			; source header
		ld	bc,h_end.+1		; length of header
		call	do_copy			; transfer header src->dest

;	now copy the performance data from src -> dest
		call	dst_mem			;
		ld	a,(tmpval)		;
		call	get_peri		; fetch dest index entry
		call	sub2			; get dst pointer calc free
		push	hl			;

		call	src_mem			; select src memory
		ld	a,(tmpval1)		;
		call	get_peri		; fetch src index entry
		call	sub3			; fetch src point, frees space
		pop	hl			; fetch free len of dest
		or	a			;
		sbc	hl,de			; calc if room in dest
		jp	z,spc_010d		; no room
		jp	c,spc_010d		;

;	here if room to copy src to dest
		push	de			; save src count
		ld	a,(tmpval1)		;
		call	get_peri		;
		ld	l,(ix+0)		; src start
		ld	h,(ix+1)		;
		call	dst_mem			; select DST memory bank
		ld	a,(tmpval)		;
		call	get_peri		;
		ld	e,(ix+0)		; dest start
		ld	d,(ix+1)		;
		pop	bc			; fetch byte count of src
		inc	bc			; one more
		call	do_copy			; trans src seq data -> dest

		call	dst_mem			; select DST memory bank
		call	close_perf		; close the destination perf
		jp	spc_prc_010c		;

;--------------------------------------------------------------------------
;	Stop Play Sequence APPEND Select SEQUENCE source
;
;	 ----------------------------------------
;	|          SEQUENCE TO APPEND            |
;	|      Sequence        Name              |
;	 ----------------------------------------
;	Allow user to specify src sequence
;
;--------------------------------------------------------------------------

spc_prc_013	call	gwren			; enable write, no ret protect
		call	clr_all2		; clear screen2
		ld	hl,str_sp_009a		;
		call	vrt_mes2		;
		ld	hl,spc_mnu_010		;
		call	vrt_mes2		;
;	default seq to copy
		xor	a			; default seq
		ld	(tmpval),a		; save for change
.loc1		ld	a,(tmpval)		;
		call	seq_dsp			; display seq no and name
		ld	hl,spc_ev_013		;
		call	prc_evnts		;
		jr	.loc1			;

;	local event list
spc_ev_013	defb	.lens+NCKTYP		;
;
		defb	WHINC			; wheel forward
		defw	sq_inc1			; inc seq
		defb	B2C			;
;
		defb	WHDEC			; wheel back
		defw	sq_dec1			; dec seq
		defb	B2C			;
;
		defb	ENT_P			; enter pressed, finish select
		defw	spc_prc_013a	 	; go to select dest seq
		defb	B2J			;
;
.lens		equ	($-spc_ev_013-1)/4

;--------------------------------------------------------------------------
;	Stop Play Sequence APPEND Select SEQUENCE destination
;
;	 ----------------------------------------
;	|          APPEND TO SEQUENCE            |
;	|      Sequence      Name                |
;	 ----------------------------------------
;	Allow user to specify dest seq
;
;--------------------------------------------------------------------------

spc_prc_013a	ld	a,(tmpval)		; fetch source seq
		ld	(tmpval1),a		; and save it
		ld	hl,str_sp_009b		;
		call	vrt_mes2		;
		xor	a			; dest default = seq 0
		ld	(tmpval),a		;
.loc1		ld	a,(tmpval)		;
		call	seq_dsp			; display seq no and name
		ld	hl,spc_ev_013a		;
		call	prc_evnts		; process events
		jr	.loc1			;

;	local event list
spc_ev_013a	defb	.lens+NCKTYP		;
;
		defb	WHINC			; wheel forward
		defw	sq_inc1			; inc seq
		defb	B2C			;
;
		defb	WHDEC			; wheel back
		defw	sq_dec1			; dec seq
		defb	B2C			;
;
		defb	ENT_P			; enter pressed, finish select
		defw	spc_prc_013b	 	; go to copy src to dest seq
		defb	B2J			;
;
.lens		equ	($-spc_ev_013a-1)/4

;--------------------------------------------------------------------------
;	Here to process the APPEND
;
;	The routine will check that their is sufficient room
;	If not an error will be flagged
;	Else the append will proceed, The SOS event of the SRC seq iet
;	will be added to the DST seq's last event iet before the EOS marker
;
;---------------------------------------------------------------------------

spc_prc_013b	call	clr_all2		; clear screen2
		xor	a			;
		ld	(state_cur),a		; cursor off
		ld	hl,appendm		; append message
		call	vrt_mes2		;
		call	wrt_vrt2		; update display
;
		ld	a,(tmpval)		; fetch dest seq
		call	open_seq		; open the sequence
		ld	a,(tmpval1)		; src seq
		call	get_seqh		; get src header
		ld	e,(ix+h_ln.)		; get src length
		ld	d,(ix+h_ln.+1)		;
		ld	hl,(sdu_free)		; get free space
		or	a			;
		sbc	hl,de			; see if room for append
		jp	z,spc_010d		; no roomm..error
		jp	c,spc_010d		;
;	here if room to perform the append
		push	de			; save src sdu length
		ld	a,(tmpval1)		; get src index
		call	get_seqi		;
		ld	e,(ix+0)		; fetch src start pointer
		ld	d,(ix+1)		;
		call_bank	get_iet,1		; get SOS iet time
		ld	(tmpdif),de		; save SOS iet time
;	here to fetch the DST seq iet end time (ie: the iet of event before EOS
		ld	hl,(tmpend)		; fetch end DST
		dec	hl			;
		dec	hl			;
		dec	hl			;
		ex	de,hl			; diff interface fet_prev(de)
		call_bank	fet_prev,1		; get prev ev start pointer
		ld	(tmpev),de		; pointer to prev
		call_bank	get_iet,1		; fetch prev's iet
		ld	hl,(tmpdif)		; SRC SOS iet time
		or	a			;
		add	hl,de			; calc new time
		ex	de,hl			; time to de
		call_bank	iet_upd,1		; update DST last event iet
		pop	hl			; SRC sdu count
		or	a			; ietexn added ?
		jr	nz,.loc2		; added ietexn so count okay
.loc1		dec	hl			; don't need SOS sdu
.loc2		add	hl,hl			; X2
		add	hl,hl			; X4, conv to byte count
		push	hl			;
		pop	bc			; count
		ld	de,(tmpend)		;
		push	de			;
		pop	hl			; both point to tempend
		add	hl,bc			; point to end dest
		dec	hl			;
		dec	hl			;
		dec	hl			;
		dec	hl			;
		ex	de,hl			; swap src and dest
		push	hl			;
		ld	a,(tmpval1)		; fetch src
		ld	hl,tmpval		; point to dest
		cp	(hl)			;
		pop	hl			;
		jr	z,.loc3			; same seq
		call	get_seqi		; fetch src index
		ld	l,(ix+2)		;
		ld	h,(ix+3)		; fetch src tmpend
.loc3		lddr				; perform the append
;	Now update the DST seq length and tmpend values
		call_bank	up_seqp,1		;
		call	close_seq		; close the DST seq
		jp	spc_prc_010c		; done..time wait for exit

appendm		defb	LN1CL+00		;
		defb	.lens			;
		defb	"Appending Sequence"
.lens		equ	$ - appendm - 2

;--------------------------------------------------------------------------
;	Stop Play FORMAT a Memory Bank
;
;	 ----------------------------------------
;	|               - Format -               |
;	|      INTERNAL               CARTRIDGE  |
;	 ----------------------------------------
;	Allow user to specify Bank to format
;
;--------------------------------------------------------------------------

spc_prc_017	ld	hl,str_sp_044		; format msg
		ld	de,spc_mnu_017		;
		ld	a,OPT1			;
		ld	bc,spc_des_017		;
		jp	prc_menu		;

;	here if internal memory selected for formatting
spc_prc_017a	xor	a			;
		ld	(tmpval),a		; set internal memory to format
		ld	a,(memima)		; current bank selection
		res	1,a			; select internal
		out	(memcon),a		;
		ld	a,(verif)		; check if formatted
		cp	12h			;
		jp	nz,spc_017		; no..so okay to format
		ld	a,(verif+1)		;
		cp	34h			;
		jp	nz,spc_017		;

;	here if internal mem has data , ask user if really wants to destroy!!
		ld	a,(memima)		;
		out	(memcon),a		;
		call	clr_all2		;
		ld	hl,str_sp_046		; internal warn msg destroyed
		call	vrt_mes2		;
		jp	spc_prc_017d		; confirm dialogue

;	here if cartridge selected for formatting
spc_prc_017b	call	chkcart			; cart present ?
		jr	nc,spc_prc_017c		; yep..
		jp	spc_prc_004a		; cart not pres error msg

;	here if cart present
spc_prc_017c	ld	a,1			; set cart to format
		ld	(tmpval),a		;
		ld	a,(memima)		; fetch current bank state
		set	1,a			; select cart
		out	(memcon),a		;
		ld	a,(verif)		;
		cp	12h			;
		jr	nz,spc_017		;
		ld	a,(verif+1)		;
		cp	34h			;
		jr	nz,spc_017		;

;	here if cartridge already has data
		ld	a,(memima)		;
		out	(memcon),a		;
		call	clr_all2		;
		ld	hl,str_sp_045		; cart destroyed msg
		call	vrt_mes2		;
spc_prc_017d	ld	hl,spc_mnu_004a		; ***CORRECT ??? ***
		call	vrt_mes2		;
		ld	a,OPT1			;
		ld	(mnuopt),a		;
		ld	hl,spc_des_017a		;
		call	set_mnu			;
		jp	prc_mnu_sp		; branch  menu choice handler

;	here to format the memory bank selected
spc_017		ld	a,(tmpval)		; fetch bank user selected
		or	a			;
		jr	nz,.loc2		; cart to format
		ld	a,(memima)		;
		set	0,a			; set write enabled
		res	1,a			; select internal
		out	(memcon),a		; select internal to format
.loc1		call	init_var		; initialise globals
		call	format_w		; format seq,perf and cnfg's
		ld	a,(memima)		;
		out	(memcon),a		;
		jp	sp_exit			; format completed

.loc2		ld	a,(memima)		;
		set	0,a			; select write enabled
		set	1,a			; select cart
		out	(memcon),a		;
		jr	.loc1			; format cart

;--------------------------------------------------------------------------
;	Dummy Process for menu paths without functions coded
;--------------------------------------------------------------------------

spg_prc_dum	equ	$
spc_prc_dum	call	clr_all2		; clear screen2
		ld	hl,dumstr1		;
		call	vrt_mes2		;
		ld	hl,dumstr2		;
		call	vrt_mes2		;
		call	wrt_vrt2		; screen2 to display
		call	cursor_off		;
		call	sbeep			;
.loc1		call	getibev			; fetch input event
		jr	c,.loc1			; try again
		ld	a,(hl)			; fetch event
		cp	ENT_P			; enter pressed
		jr	nz,.loc1		; try again
		jp	sp_exit			; back to main stop play

dumstr1		defb	LN1CL+00			;
		defb	.lens			;
		defb	"Function not present"
.lens		equ	$ - dumstr1 - 2

dumstr2		defb	LN2CL+00			;
		defb	.lens			;
		defb	"Press ENTER key to continue"
.lens		equ	$ - dumstr2 - 2

;--------------------------------------------------------------------------
;	Stop Play	General Options menu 1
;
;	 ----------------------------------------
;	|          - General Options -           |
;	|  INT/CART   WRITE-PROTECT   CLOCK   >>>|
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spg_prc_001	call	clr_all2		; clear screen2
		ld	hl,str_sp_012		; gen option msg
		call	vrt_mes2		;
		ld	hl,spg_mnu_001		;
		call	vrt_mes2		;
		ld	a,1			;
		ld	(state_cur),a		;
		ld	a,(memima)		; which bank selected ?
		bit	1,a			;
		jr	nz,.loc1		; cart selected
		ld	a,OPT1			; internal selected
		jr	.loc2			;
.loc1		ld	a,OPT2			; cart selected
.loc2		ld	(mnuopt),a		;
		ld	hl,spg_des_001		;
		call	set_mnu			;
		jp	prc_mnu_sp		; branch menu choice handler

;	Here to select internal memory bank
spg_prc_001a	ld	a,0			;
		ld	hl,membnk		;
		call	wrglob			;
		call	selinl			; select internal
		jp	sp_exit			; done

;	here to select Cartridge memory bank
spg_prc_001b	ld	a,1			;
		ld	hl,membnk		;
		call	wrglob			;
		call	chkcart			; cart present ?
		jp	c,sp_exit		; no so can't select
		call	selcart			; select cartridge
;		call	carton			; cart led on
		jp	sp_exit			; done

;--------------------------------------------------------------------------
;	Stop Play	General Options menu 2
;
;	 ----------------------------------------
;	|          - General Options -           |
;	|<<<  ANCILLARY IN/OUT   DATA-FILTER     |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spg_prc_002	ld	hl,str_sp_012		; gen option msg
		ld	de,spg_mnu_002		;
		ld	a,OPT2			; cart selected
		ld	bc,spg_des_002		;
		jp	prc_menu		; branch menu choice handler

;--------------------------------------------------------------------------
;	Set Memory Banks Write protect state
;
;	 ----------------------------------------
;	| INTERNAL  MEMORY CAN BE WRITTEN TO     |
;	|  Set Write Protection  ON / OFF        |
;	 ----------------------------------------
;
;	 ----------------------------------------
;	| CARTRIDGE MEMORY IS PROTECTED          |
;	|  Set Write Protection  ON / OFF        |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spg_prc_003	call	clr_all2		; clear screen2
		ld	hl,spg_mnu_003		;
		call	vrt_mes2		;
		ld	a,(membnk)		; current bank settings
		bit	0,a			; which bank selected ?
		jr	nz,.loc1		; cart
		ld	hl,str_sp_013a		; internal msg
		jr	.loc2			;
.loc1		ld	hl,str_sp_013b		; cart msg
.loc2		call	vrt_mes2		;
		ld	a,(wrpkey)		;
		bit	0,a			; check current write state ?
		jr	nz,.loc3		; protect on
		ld	hl,str_sp_013		; write eneable msg
		ld	a,OPT2			;
		jr	.loc4			;
.loc3		ld	hl,str_sp_014		; write protect msg
		ld	a,OPT1			;
.loc4		ld	(mnuopt),a		;
		call	vrt_mes2		;
		ld	a,1			;
		ld	(state_cur),a		; set cursor on
		ld	hl,spg_des_003		;
		call	set_mnu			;
		jp	prc_mnu_sp		; branch to menu choice handler

;	here if write protect on
spg_prc_003a	ld	a,1			;
		ld	hl,wrpkey		;
		call	wrglob			; set state to protect
		ei				;
		call	wrprot			; set write protect
		jp	sp_exit			;

;	here if write enabled
spg_prc_003b	xor	a			; set enabled
		ld	hl,wrpkey		;
		call	wrglob			;
		call	wren			; set write enabled
		jp	sp_exit			;

;--------------------------------------------------------------------------
;	Stop Play / Record	General Options menu 4
;
;	 ----------------------------------------
;	|          Set Clock Source              |
;	|         INTERNAL  MIDI  EXT/SYNC       |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spg_prc_004	call	gwren			; enable write, no ret protect
		ld	a,(cksrce)		; fetch clock source setting
		ld	(mnuopt),a		; set up menu option
		ld	hl,str_sp_016		; clock source msg
		ld	de,spg_mnu_004		;
		ld	bc,spg_des_004		;
		ld	a,(mnuopt)		;
		jp	prc_menu		; branch menu choice handler

spg_prc_004a	ld	 a,0			; set internal
		jr	spg_004			; done...
spg_prc_004b	ld	a,1			; set MIDI clock
		jr	spg_004			;
spg_prc_004c	ld	a,2			;
spg_004		ld	(cksrce),a		; save new clock source
		jr	spg_004a		; go set input clock
;--------------------------------------------------------------------------
;	Stop Play / Record	General Options menu 4a and b
;
;	 ----------------------------------------
;	|          Input Clock PPQN              | <-- or "Output Clock PPQN"
;	|             24  48  96                 |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spg_004a	xor	a			;
		ld	(tmpval),a		; flag setting INPUT clock
		call	clr_all2		; clear screen2
		ld	hl,str_sp_017		; input ppqn msg
		call	vrt_mes2		;
		ld	hl,spg_mnu_004a		;
		call	vrt_mes2		;
		ld	a,1			;
		ld 	(state_cur),a		;
		ld	a,(icppqn)		; fetch input clock ppqn
spg_004b	ld	h,0			;
		ld	l,a			;
		ld	de,24			;
		call	divide			; divide by 24 for option
		ld	a,l			;
		dec	a			;
		cp	3			;
		jr	nz,.loc1		;
		dec	a			; for 96 ppqn
.loc1		ld	(mnuopt),a		; set up menu option
		ld	hl,spg_des_004a		;
		call	set_mnu			;
		jp	prc_mnu_sp		; branch menu choice handler

spg_prc_004d	ld	a,24			; set clock ppqn
		jr	spg_004f		;
spg_prc_004e	ld	a,48			; set clock ppqn
		jr	spg_004f		;
spg_prc_004f	ld	a,96			; set clock ppqn
spg_004f	push	af			;
		call	fet_ppqn		;
		pop	af			;
		ld	(hl),a			; save clock setting
		ld	a,(tmpval)		; fetch input or output flag
		or	a			;
		jr	nz,spg_004g		; output so done..set outclock
		inc	a			;
		ld	(tmpval),a		;
		ld	hl,str_sp_018		;
		call	vrt_mes2		;
		ld	a,(ocppqn)		; fetch out clock ppqn
		jp	spg_004b		; back to handle out clock

fet_ppqn	ld	hl,icppqn		;
		ld	a,(tmpval)		;
		ld	e,a			;
		ld	d,0			;
		add	hl,de			;
		ret				;
;--------------------------------------------------------------------------
;	Stop Play / Record	General Options menu 4c
;
;	 ----------------------------------------
;	|          - General Options -           |
;	| MIDI Output Clock  ON / OFF            |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spg_004g	ld	a,1			; set type 1 bus A start
		ld	(type1),a		;
		call	clr_all2		;
		ld	hl,str_sp_012		;
		call	vrt_mes2		;
		ld	hl,spg_mnu_004c		;
		call	vrt_mes2		;
spg_4g		ld	a,(type1)		; fetch bus no
		add	a,40h			; conv to ascii
		ld	hl,screen2+51		;
		ld	(hl),a			; save bus to screen
		call	fet_state		; see if bus on or off
		jr	z,.loc1			; it's off
		ld	a,OPT1			; on
		jr	.loc2			;
.loc1		ld	a,OPT2			; set off
.loc2		ld	(mnuopt),a		; set option
		ld	a,1			;
		ld	(state_cur),a		; cursor on
		ld	hl,spg_des_004c		;
		call	set_mnu			;
		jp	prc_mnu_sp		;
;	here for set the bus to ON
spg_prc_004g	call	set_bus			; set the bus on
		jr	spg_004h		;
;	here for reset of bus OFF
spg_prc_004h	call	res_bus			; set bus off
spg_004h	ld	a,(type1)		;
		inc	a			;
		ld	(type1),a		;
		cp	5			;
		jr	nz,spg_4g		; more buses to set
		jp	what_exit		; perform exit function

;	set the bus indicated by (type1) on
set_bus		ld	hl,mocctl		; point to midi out byte
		ld	a,(type1)		;
		cp	1			;
		jr	nz,.loc1		;
		set	0,(hl)			;
		ret				;
.loc1		cp	2			;
		jr	nz,.loc2		;
		set	1,(hl)			;
		ret				;
.loc2		cp	3			;
		jr	nz,.loc3		;
		set	2,(hl)			;
		ret				;
.loc3		set	3,(hl)			;
		ret				;

;	reset the bus indicated by (type1) OFF
res_bus		ld	hl,mocctl		; point to midi out byte
		ld	a,(type1)		;
		cp	1			;
		jr	nz,.loc1		;
		res	0,(hl)			;
		ret				;
.loc1		cp	2			;
		jr	nz,.loc2		;
		res	1,(hl)			;
		ret				;
.loc2		cp	3			;
		jr	nz,.loc3		;
		res	2,(hl)			;
		ret				;
.loc3		res	3,(hl)			;
		ret				;

;	fetch state of  the bus indicated by (type1)
fet_state	ld	hl,mocctl		; point to midi out byte
		ld	a,(type1)		;
		cp	1			;
		jr	nz,.loc1		;
		bit	0,(hl)			;
		ret				;
.loc1		cp	2			;
		jr	nz,.loc2		;
		bit	1,(hl)			;
		ret				;
.loc2		cp	3			;
		jr	nz,.loc3		;
		bit	2,(hl)			;
		ret				;
.loc3		bit	3,(hl)			;
		ret				;

;--------------------------------------------------------------------------
;	Stop Play / Record	General Options menu 5
;
;	 ----------------------------------------
;	|          Ancillary I/O Polarity        |
;	| RUN/STOP  +ve / -ve                    |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

;spg_prc_005	call	clr_all2		; clear screen2
;		ld	hl,str_sp_015		; ancillary msg
;		call	vrt_mes2		;
;		ld	hl,spg_mnu_005		;
;		call	anc_set			; set up ancillary menu
;		bit	rsf#,a			; run/stop
;		call	pol_opt			; determine polarity option
;		ld	hl,spg_des_005		;
;		call	set_mnu			;
;		jp	prc_mnu_sp		; branch menu choice handler
;
;spg_prc_005a	ld	a,(ancpmsk)		; fetch mask
;		res	rsf#,a			; run/stop +ve
;		jr	spg_prc_005c		; go to set enter polarity

;spg_prc_005b	ld	a,(ancpmsk)		; fetch mask
;		set	rsf#,a			; run/stop -ve
;spg_prc_005c	ld	(ancpmsk),a		; save new polarity
;		jr	spg_prc_006		;

;--------------------------------------------------------------------------
;	Stop Play / Record	General Options menu 6
;
;	 ----------------------------------------
;	|          Ancillary I/O Polarity        |
;	| ENTER  +ve / -ve                       |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

;spg_prc_006	call	clr_s2l2		; clear screen2 line 2
;		ld	hl,spg_mnu_006		;
;		call	anc_set			; set up ancillary menu
;		bit	entf#,a			; enter footswitch
;		call	pol_opt			; determine polarity option
;		ld	hl,spg_des_006		;
;		call	set_mnu			;
;		jp	prc_mnu_sp		; branch menu choice handler
;
;spg_prc_006a	ld	a,(ancpmsk)		; fetch mask
;		res	entf#,a			; run/stop +ve
;		jr	spg_prc_006c		; go to set enter polarity
;
;spg_prc_006b	ld	a,(ancpmsk)		; fetch mask
;		set	entf#,a			; run/stop -ve
;spg_prc_006c	ld	(ancpmsk),a		; save new polarity
;		jr	spg_prc_007		;

;--------------------------------------------------------------------------
;	Stop Play / Record	General Options menu 7
;
;	 ----------------------------------------
;	|          Ancillary I/O Polarity        |
;	| CONTROL  +ve / -ve                     |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

;spg_prc_007	call	clr_s2l2		; clear screen2 line 2
;		ld	hl,spg_mnu_007		;
;		call	anc_set			; set up ancillary menu
;		bit	ctlf#,a			; control footswitch
;		call	pol_opt			; determine polarity option
;		ld	hl,spg_des_007		;
;		call	set_mnu			;
;		jp	prc_mnu_sp		; branch menu choice handler
;
;spg_prc_007a	ld	a,(ancpmsk)		; fetch mask
;		res	ctlf#,a			; run/stop +ve
;		jr	spg_prc_007c		; go to set enter polarity
;
;spg_prc_007b	ld	a,(ancpmsk)		; fetch mask
;		set	ctlf#,a			; run/stop -ve
;spg_prc_007c	ld	(ancpmsk),a		; save new polarity
;		jr	spg_prc_010		;

;--------------------------------------------------------------------------
;	Stop Play / Record	General Options menu 10
;
;	 ----------------------------------------
;	|          Ancillary I/O Polarity        |
;	| GATE  +ve / -ve                        |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

;spg_prc_010	call	clr_s2l2		; clear screen2 line 2
;		ld	hl,spg_mnu_010		;
;		call	anc_set			; set up ancillary menu
;		bit	gat#,a			; gate output
;		call	pol_opt			; determine polarity option
;		ld	hl,spg_des_010		;
;		call	set_mnu			;
;		jp	prc_mnu_sp		; branch menu choice handler
;
;spg_prc_010a	ld	a,(ancpmsk)		; fetch mask
;		res	gat#,a			; run/stop +ve
;		jr	spg_prc_010c		; go to set enter polarity
;
;spg_prc_010b	ld	a,(ancpmsk)		; fetch mask
;		set	gat#,a			; run/stop -ve
;spg_prc_010c	ld	(ancpmsk),a		; save new polarity
;
;	Type of exit depends on the mode
;
what_exit	equ	$
spg_prc_010d	ld	a,(modeno)		; mode number
		cp	0			; stop play
		jp	sp_exit			; done for stop play
		jp	sr_prc_009g		; stop record exit functions

;--------------------------------------------------------------------------
;	Stop Play / Record	General Options menu 9
;
;	 ----------------------------------------
;	|                                        |
;	|     INTERNAL METRONOME  ON / OFF       |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spg_prc_009	call	clr_all2		; clear screen2
		ld	hl,spg_mnu_009		;
		call	vrt_mes2		;
		ld	a,(mtctl)		; metronome ctrl
		bit	0,a			;
		jr	z,.loc1			; it's off
		xor	a			; it's on
		jr	.loc2			;
.loc1		ld	a,1			;
.loc2		ld	(mnuopt),a		;
		ld	hl,spg_des_009		;
		call	set_mnu			;
		jp	prc_mnu_sp		; branch menu choice handler

spg_prc_009a	ld	a,3			; set metronome active
		ld	(mtctl),a		;
		jr	spg_prc_009c		; go to set new filter

spg_prc_009b	ld	a,2			; set internal metro off
spg_prc_009c	ld	(mtctl),a		; save new metro setting
		jp	what_exit		;
;--------------------------------------------------------------------------
;	Stop Play / Record	General Options menu 11
;
;	 ----------------------------------------
;	|          Data Filter Setting           |
;	| Set MIDI INPUT Channel OMNI  ON / OFF  |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spg_prc_011	call	gwren			; write enable, no ret if prot
		ld	a,(inchn)		; fetch input channel
		bit	7,a			; test if omni on or off ?
		jr	z,.loc1			; set omni on
		ld	a,OPT2			; set omni off
		jr	.loc2			;
.loc1		ld	a,OPT1			; set omni on option
.loc2		ld	(mnuopt),a		; set up menu option
		ld	hl,str_sp_019		; data filter message
		ld	de,spg_mnu_011		;
		ld	bc,spg_des_011		;
		ld	a,(mnuopt)		;
		jp	prc_menu		; branch menu choice handler

spg_prc_011a	ld	a,(inchn)		; fetch input channel
		res	7,a			; set omni on
		ld	(inchn),a		; save new setting
		jp	spg_prc_011e		; go to set rest of data filt

;--------------------------------------------------------------------------
;	Stop Play / Record	General set INPUT CHANNEL Number
;
;	 ----------------------------------------
;	|          Data Filter Setting           |
;	| Set MIDI INPUT Channel  1              |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spg_prc_011b	ld	a,(inchn)		; fetch input channel
		and	7fh			;
		ld	(tmpseq),a		; save input chan temp
;	 prepare the screen message
		call	clr_all2		; clear screen2
		ld	hl,str_sp_019		; data filt msg
		call	vrt_mes2		; copy to screen2
		ld	hl,spg_mnu_011+2	; point to msg string
		ld	a,LN2CL+00		; cursor pos
		ld	b,23			; count of chars
		call	vrt_str2		; update to screen2
.loc1		ld	a,(tmpseq)		;
		and	0fh			;
		call	chn_con			; conv current dest assign
		ld	ix,screen2		;
		ld	(ix+65),e		; write ls of dest
		ld	a,1			;
		ld	(state_cur),a		; set cursor on
		ld	a,LN2CL+25		;
		ld	(curcur),a		; set cursor position
		call	wrt_vrt2		; write screen2 to display
;	here to await an event
.loc3		ld	hl,spg_ev_011		;
		call	prc_evnts		;
		jr	.loc1			;
;
;	Local event list
;
spg_ev_011	defb	.lens+NCKTYP		; length
;
		defb	WHINC			; wheel forward
		defw	dst_inc			; inc seq number
		defb	B2C			;
;
		defb	WHDEC			; wheel backwards
		defw	dst_dec			; dec seq number
		defb	B2C			;
;
		defb	ENT_P			; enter pressed
		defw	spg_011		 	; save new input channel
		defb	B2J			;
;
.lens		equ	($ - spg_ev_011 - 1) / 4

spg_011		ld	a,(tmpseq)		; fetch input channel
		and	0fh			; mask all but chan
		set	7,a			; set omni off
		ld	(inchn),a		; save channel
;	fall thru to setting of note data filter spg_prc_011e
;--------------------------------------------------------------------------
;	Stop Play / Record	General Options menu 11a
;
;	 ----------------------------------------
;	|          Data Filter Setting           |
;	| NOTE DATA  IGNORE / ACCEPT             |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spg_prc_011e	call	clr_all2		; clear screen2
		ld	hl,str_sp_019		; data filter msg
		call	vrt_mes2		;
		ld	hl,spg_mnu_011a		;
		call	filt_set		; set up data filt menu
		bit	not#,a			; note
		call	pol_opt			; determine polarity option
		ld	hl,spg_des_011a		;
		call	set_mnu			;
		jp	prc_mnu_sp		; branch menu choice handler

spg_prc_011c	ld	a,(dfmsk)		; fetch mask
		res	not#,a			; ignore
		jr	spg_prc_011f		; go to set new filter

spg_prc_011d	ld	a,(dfmsk)		; fetch mask
		set	not#,a			; accept
spg_prc_011f	ld	(dfmsk),a		; save new filter setting
		jr	spg_prc_012		;

;--------------------------------------------------------------------------
;	Stop Play / Record	General Options menu 12
;
;	 ----------------------------------------
;	|          Data Filter Setting           |
;	| MIDI PROG CHANGE  IGNORE / ACCEPT      |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spg_prc_012	call	clr_s2l2		; clear screen2 line 2
		ld	hl,spg_mnu_012		;
		call	filt_set		; set up data filt menu
		bit	prg#,a			; MIDI prog change
		call	pol_opt			; determine polarity option
		ld	hl,spg_des_012		;
		call	set_mnu			;
		jp	prc_mnu_sp		; branch menu choice handler

spg_prc_012a	ld	a,(dfmsk)		; fetch mask
		res	prg#,a			; ignore
		jr	spg_prc_012c		; go to set new filter

spg_prc_012b	ld	a,(dfmsk)		; fetch mask
		set	prg#,a			; accept
spg_prc_012c	ld	(dfmsk),a		; save new filter setting
		jr	spg_prc_013		;

;--------------------------------------------------------------------------
;	Stop Play / Record	General Options menu 13
;
;	 ----------------------------------------
;	|          Data Filter Setting           |
;	| PRESSURE DATA  IGNORE / ACCEPT         |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spg_prc_013	call	clr_s2l2		; clear screen2 line 2
		ld	hl,spg_mnu_013		;
		call	filt_set		; set up data filt menu
		bit	prs#,a			; MIDI pressure change
		call	pol_opt			; determine polarity option
		ld	hl,spg_des_013		;
		call	set_mnu			;
		jp	prc_mnu_sp		; branch menu choice handler

spg_prc_013a	ld	a,(dfmsk)		; fetch mask
		res	prs#,a			; ignore
		jr	spg_prc_013c		; go to set new filter

spg_prc_013b	ld	a,(dfmsk)		; fetch mask
		set	prs#,a			; accept
spg_prc_013c	ld	(dfmsk),a		; save new filter setting
		jr	spg_prc_014		;

;--------------------------------------------------------------------------
;	Stop Play / Record	General Options menu 14
;
;	 ----------------------------------------
;	|          Data Filter Setting           |
;	| PITCH BEND  IGNORE / ACCEPT            |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spg_prc_014	call	clr_s2l2		; clear screen2 line 2
		ld	hl,spg_mnu_014		;
		call	filt_set		; set up data filt menu
		bit	pb#,a			; Pitch bend
		call	pol_opt			; determine polarity option
		ld	hl,spg_des_014		;
		call	set_mnu			;
		jp	prc_mnu_sp		; branch menu choice handler

spg_prc_014a	ld	a,(dfmsk)		; fetch mask
		res	pb#,a			; ignore
		jr	spg_prc_014c		; go to set new filter

spg_prc_014b	ld	a,(dfmsk)		; fetch mask
		set	pb#,a			; accept
spg_prc_014c	ld	(dfmsk),a		; save new filter setting
		jr	spg_prc_015		;

;--------------------------------------------------------------------------
;	Stop Play / Record	General Options menu 15
;
;	 ----------------------------------------
;	|          Data Filter Setting           |
;	| OTHER DATA  IGNORE / ACCEPT            |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spg_prc_015	call	clr_s2l2		; clear screen2 line 2
		ld	hl,spg_mnu_015		;
		call	filt_set		; set up data filt menu
		bit	oth#,a			; Other data
		call	pol_opt			; determine polarity option
		ld	hl,spg_des_015		;
		call	set_mnu			;
		jp	prc_mnu_sp		; branch menu choice handler

spg_prc_015a	ld	a,(dfmsk)		; fetch mask
		res	oth#,a			; ignore
		jr	spg_prc_015c		; go to set new filter

spg_prc_015b	ld	a,(dfmsk)		; fetch mask
		set	oth#,a			; accept
spg_prc_015c	ld	(dfmsk),a		; save new filter setting
		jp	spg_prc_010d		; done.. ret to sr or sp ?

;---------------------------------------------------------------------------
;	Stop Record General Options
;
;---------------------------------------------------------------------------
;--------------------------------------------------------------------------
;	Stop Record	General Options menu 1
;
;	 ----------------------------------------
;	|          - General Options -           |
;	|  NOTE-LENGTH   METRONOME   CLOCK    >>>|
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

srg_prc_000	ld	a,(curcur)		; fetch cursor
		ld	(tmpcur),a		; save cursor
srg_prc_001	ld	hl,str_sp_012		; gen opt's  msg
		ld	de,srg_mnu_001		;
		ld	a,OPT1			;
		ld	bc,srg_des_001		;
		jp	prc_menu		; branch menu choice handler

;--------------------------------------------------------------------------
;	Stop Record	General Options menu 2
;
;	 ----------------------------------------
;	|          - General Options -           |
;	|<<<   ANCILLARY IN/OUT   DATA-FILTER    |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

srg_prc_002	ld	hl,str_sp_012		;
		ld	de,srg_mnu_002		;
		ld	a,OPT2			;
		ld	bc,srg_des_002		;
		jp	prc_menu		; branch menu choice handler
;--------------------------------------------------------------------------
;	Stop Record	General Options menu 16
;
;	 ----------------------------------------
;	|    Set Note Length % of Step Size      |
;	|                 117                    |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

srg_prc_016	call	clr_all2		; clear screen2
		ld	hl,srg_mnu_016		;
		call	vrt_mes2		;
.loc1		ld	a,(perlen)		; fetch note percentage
		ld	hl,screen2+59		;
		call	bin2dec			;
		ld	a,LN2CL+21		; cursor position
		ld	(curcur),a		;
		call	wrt_vrt2		; update display
;
.loc2		ld	hl,srg_ev_016		;
		call	prc_evnts		;
		jr	.loc1			;

;	here for % increment
srg_prc_016a	ld	a,(perlen)		;
		inc	a			;
		ld	(perlen),a		; save it
		ret				;
;	here for % decrement
srg_prc_016b	ld	a,(perlen)		;
		dec	a			;
		ld	(perlen),a		;
		ret				;

;	Note Percentage event list
srg_ev_016	defb	.lens+NCKTYP		;
;
		defb	WHINC			;
		defw	srg_prc_016a		; % inc
		defb	B2C			;
;
		defb	WHDEC			;
		defw	srg_prc_016b		; % dec
		defb	B2C			;
;
		defb	ENT_P			;
		defw	sr_prc_009g		; exit to main sr mode
		defb	B2J			;

.lens		equ	($-srg_ev_016-1)/4	;

;---------------------------------------------------------------------------
;	General Option Utilities
;---------------------------------------------------------------------------
;	Determine ancillary I/O polarity setting
pol_opt		jr	z,.loc1			; it's +ve
		ld	a,OPT2			; set -ve
		jr	.loc2			;
.loc1		ld	a,OPT1			; set +ve
.loc2		ld	(mnuopt),a		;
		ret				; done

; output menu to screen2 and set cursor state for ancillary menu's
;anc_set		call	vrt_mes2		;
;		ld	a,1			;
;		ld	(state_cur),a		;
;		ld	a,(ancpmsk)		; fetch ancillary polarity mask
;		ret				;
; output menu to screen2 and set cursor state for data filter menu's
filt_set	call	vrt_mes2		;
		ld	a,1			;
		ld	(state_cur),a		;
		ld	a,(dfmsk)		; fetch data filter mask
		ret				;

;--------------------------------------------------------------------------
;	Assign Sequence menu 1
;
;	 ----------------------------------------
;	|     - Assign Sequence : Config xx -    |
;	|    SINGLE ASSIGN    ASSIGN-12-FREE     |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

sps_prc_001	call	gwren			; enable write, no ret protect
		call	clr_all2		; clear vrt screen2
		ld	hl,str_sp_035		;
		call	vrt_mes2		; write to screen 2
		ld	hl,sps_mnu_001		; menu pointer
		call	vrt_mes2		; write screen2
;
		ld	a,(curcnf)		; current config
		inc	a			; conv to user value
		call	h_acon			; conv to ascii dec
		ld	ix,screen2		; point to screen2
		ld	a,LN1CL+32		; offset for config
		call	ixoffset		; point to screen 2 l1,col32
		ld	(ix+0),b		; ms of config
		ld	(ix+1),c		; ls of config
;	here to set the menu descriptor, option and the cursor state
		ld	a,1			;
		ld	(state_cur),a		; set cursor on
		ld	a,OPT1			; set option 1 of menu
		ld	(mnuopt),a		; and save
		ld	hl,sps_des_001		; point to menu descriptor
		call	set_mnu			; setup and display menu
;	for choice menu branch with no return
		jp	prc_mnu_sp		; branch to await menu event
;
;
;--------------------------------------------------------------------------
;	Assign Sequence menu 2
;
;	 ----------------------------------------
;	|ASS SQ: Press key below or ENTER to exit|
;	|Cxx: s1 s2 s3 s4 s5 s6 s7 s8 s9 sa sb sc|
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

sps_prc_002	call	clr_all2		; clear screen2
		ld	hl,screen1 + LNCNT	; point to main stop play seqs
		ld	a,LN2CL+00		; cursor to line 2 col 00
		ld	b,LNCNT			; chars to copy
		call	vrt_str2		; copy seqs for config
;
		ld	hl,str_sp_036		; ASS SQ msg
		call	vrt_mes2		; copy to screen2
		ld	ix,screen2 + LNCNT	;
		ld	(ix+0),"C"		; config
		ld	(ix+3),BLOCK		;
		ld	a,(curcnf)		; fetch current config no
		inc	a			; convert to user value
		call	h_acon			; conv to ascii dec
		ld	(ix+1),b		; ms of config
		ld	(ix+2),c		; ls of config
		xor	a			;
		ld	(state_cur),a		; set cursor off
		call	wrt_vrt2		; screen2 to display
;	here to await an event
.loc1		ld	hl,sps_ev_002		;
		call	prc_evnts		;
		jr	.loc1			;
;
;	local event list
;
sps_ev_002	defb	.lens			; length of list
		defw	sps_prc_002a 	; CTRL key press
		defb	B2J			;
;
		defw	0			; ctrl key release
		defb	B2J			;
;
		defb	ENT_P			; Enter key pressed
		defw	sp_exit 		; branch to main stop play
		defb	B2J			;
;
.lens		equ	($ - sps_ev_002 - 7) / 4
;
;
;--------------------------------------------------------------------------
;	Assign Sequence menu 2a
;
;	Here for single sequence assignment
;
;	 ----------------------------------------
;	|      Seq No    Name   Length           |
;	|        xx      FRED    1057            |
;	 ----------------------------------------
;                ^
;		 |
;	     variable
;
;--------------------------------------------------------------------------

sps_prc_002a	ex	de,hl			;
		ld	a,(hl)			; fetch ctrl key
		ld	b,CKEY_P			; base ctrl key value
		sub	b			; subtract ctrl key offset
		ld	(curtrk),a		; save current track no
		call	get_ctrk		; point to track for cur cnfig
;
		ld	a,(ix+0)		; fetch current seq assigned
		ld	(tmpseq),a		; set current seq assign
;	 prepare the screen message
.loc1		call	clr_all2		; clear screen2
		ld	hl,str_sp_037		; Seq No msg
		call	vrt_mes2		; copy to screen2
		ld	a,(tmpseq)		;
		inc	a			;
		call	h_acon			; conv current seq assign
		ld	ix,screen2		;
		ld	(ix+52),b		; write ms of seq no
		ld	(ix+53),c		; write ls of seq no
;	here to calculate length of current seq
		ld	a,(tmpseq)		;
		cp	0ffh			; test if THRU seq
		jr	z,.loc2			; go if thru seq
		call	get_seqi		; get sequence index
		call	calc_sdulen		; calc number events for seq
		call	num_con			; convert 16bit no to ascii
		ld	b,5			; count
		ld	a,LN2CL+27		; cursor at line 1 col 27
		ld	hl,numval		; point to length string
		call	vrt_str2		; copy length to screen2
;	here to fetch the current sequence name
		ld	a,(tmpseq)		;
		call	get_sqnam		; point to seq name
		ld	b,6			; chars in name
		ld	a,LN2CL+18		; cursor pos for name
		call	vrt_str2		; copy name to screen2
.loc2		ld	a,1			;
		ld	(state_cur),a		; set cursor on
		ld	a,LN2CL+12		;
		ld	(curcur),a		; set cursor position
		call	wrt_vrt2		; write screen2 to display
;	here to await an event
.loc3		ld	hl,sps_ev_002a		;
		call	prc_evnts		;
		jr	.loc1			;

;
;	Local event list
;
sps_ev_002a	defb	.lens+NCKTYP		; length
;
		defb	WHINC			; wheel forward
		defw	sq_inc			; inc seq number
		defb	B2C			;
;
		defb	WHDEC			; wheel backwards
		defw	sq_dec			; dec seq number
		defb	B2C			;
;
		defb	ENT_P			; enter pressed
		defw	sps_prc_004 	; save seq to track..set rmode
		defb	B2J			;
;
.lens		equ	($ - sps_ev_002a - 1) / 4
;
;--------------------------------------------------------------------------
;	Assign 12 free sequences
;	The routine searches thru sequence headers looking for seq's
;	with no data.
;	A sequence with only an sdu length of 2 has no data (just SOS/EOS)
;--------------------------------------------------------------------------

sps_prc_003	xor	a			;
		ld	d,0ffh			; write thru mode to all tracks
.loc1		call	get_ctrk		; point to cur config track
		ld	(ix+0),0ffh		; make all thru mode
		inc	a			; bump track number
		cp	NUMTRK			; finished
		jr	nz,.loc1		; no more....
;
		xor	a			; seq 0
		ld	(tmpseq),a		; save start seq
		ld	(curtrk),a		; trk 0
.loc2		call	get_seqh		; fetch header to seq
		ld	e,(ix+h_ln.)		; ms of sdu length
		ld	d,(ix+h_ln.+1)		; ls of sdu length
		ld	hl,2			;
		scf				;
		ccf				;
		sbc	hl,de			;
		jr	c,.loc3			; seq not free try next
;	here if seq free
		ld	(tmpseq),a		; save free seq no
		ld	a,(curtrk)		; current track
		call	get_ctrk		; point to track seq assign
		ld	a,(tmpseq)		;
		ld	(ix+0),a		; save free seq to config
		ld	a,(curtrk)		;
		inc	a			; next track
		ld	(curtrk),a		; save it
		cp	NUMTRK			;
		jr	z,.loc4			; finished all tracks done
.loc3		ld	a,(tmpseq)		;
		inc	a			; bump seq no
		ld	(tmpseq),a		;
		cp	NUMSEQ			;
		jr	z,.loc4			; finished no more seq's
		jr	.loc2			; more....
;	here when finished
.loc4		jp	sp_exit			; back to main stop play
;
;--------------------------------------------------------------------------
;	Assign Sequence menu 4
;
;	Here for sequence repeat mode assignment (R-Mode)
;	Enters here when ENTER key pressed from state
;
;	 ----------------------------------------
;	|           - Repeat Mode -              |
;	|     REPEAT  SINGLE-SHOT  HOLD-AT-END   |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

sps_prc_004	ld	a,(curtrk)		; fetch current track
		call	get_ctrk		; point curent track
		ld	a,(tmpseq)		; fetch new seq no to save
		ld	(ix+0),a		; save new seq no
		ld	a,(ix+ct_rmod.)		; fetch current r-mode
		and	03h			; mask all but repeat data
		ld	(mnuopt),a		; option to point to
;
		ld	hl,str_sp_038		; repeat msg
		ld	de,sps_mnu_004		; R-Mode type selection menu
		ld	a,(mnuopt)		;
		ld	bc,sps_des_004		; point to menu descriptor
;	here to process menu events
		jp	prc_menu		; branch to stop play menu ev
;	set repeat mode
sps_prc_004a	ld	b,0			; repeat
		jr	sps_prc_004c.loc1
;	set single-shot
sps_prc_004b	ld	b,1			; single shot
		jr	sps_prc_004c.loc1
;	set hold on last event
sps_prc_004c	ld	b,2
;
.loc1		ld	a,(curtrk)		;
		call	get_ctrk		; point to track
		ld	a,(ix+ct_rmod.)		; fetch r mode byte
		and	0fch			; remove current r mode
		or	b			; add new r mode
		ld	(ix+ct_rmod.),a		; save new r mode
		jp	sps_prc_005		; go to set velocity ratio
;
;
;--------------------------------------------------------------------------
;	Assign Sequence menu 5
;
;	Set Internal External velocity ratio
;
;	 ----------------------------------------
;	|Set  INTERNAL/EXTERNAL  Velocity ratio  |
;	|   0/100  25/75  50/50  75/25  100/0    |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

sps_prc_005	ld	a,(curtrk)		; curent track
		call	get_ctrk		; point curtrk config data
		ld	a,(ix+ct_rmod.)		; fetch rmode byte
		and	0f0h			; want velocity only
		srl	a			; move vel to bottom nibble
		srl	a			;
		srl	a			;
		srl	a			;
		ld	(mnuopt),a		; set current velocity option
;
		ld	hl,str_sp_042		; Set INT/EXT veloc msg
		ld	de,sps_mnu_005		; ratio options menu
		ld	a,(mnuopt)		;
		ld	bc,sps_des_005		; point to menu descriptor
;	here to await events
		jp	prc_menu		; branch to stop play menu ev
;
;	here for velocity ratio 0/100
sps_prc_005a	ld	b,0			;
		jr	sps_prc_005e.loc1			;
;	here for velocity ratio 25/75
sps_prc_005b	ld	b,010h			;
		jr	sps_prc_005e.loc1			;
;	here for velocity ratio 50/50
sps_prc_005c	ld	b,020h			;
		jr	sps_prc_005e.loc1			;
;	here for velocity ratio 75/25
sps_prc_005d	ld	b,030h			;
		jr	sps_prc_005e.loc1			;
;	here for velocity ratio 100/0
sps_prc_005e	ld	b,040h			;
;
.loc1		ld	a,(curtrk)		;
		call	get_ctrk		;
		ld	a,(ix+ct_rmod.)		; fetch rmode byte
		and	0fh			; mask old velocity setting
		or	b			; add new velocity setting
		ld	(ix+ct_rmod.),a		; save new veloc ratio
		jp	sp_exit			; back main stop play
;
;
;--------------------------------------------------------------------------
;	Assign Destination menu 1
;
;	 ----------------------------------------
;	|ASS DST:Press key below or ENTER to exit|
;	|Cxx: s1 s2 s3 s4 s5 s6 s7 s8 s9 sa sb sc|
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spd_prc_001	call	gwren			; enable write, no ret protect
		call	clr_all2		; clear screen2
		ld	hl,screen1		; point to main stop play dest
		ld	a,LN2CL+00		; cursor to line 2 col 00
		ld	b,LNCNT			; chars to copy
		call	vrt_str2		; copy seqs for config
;
		ld	hl,spd_mnu_001		; ASS DST msg
		call	vrt_mes2		; copy to screen2
		ld	ix,screen2 + LNCNT	;
		ld	(ix+0),"C"		; config
		ld	(ix+3),BLOCK		;
		ld	a,(curcnf)		; fetch current config no
		inc	a			; convert to user value
		call	h_acon			; conv to ascii dec
		ld	(ix+1),b		; ms of config
		ld	(ix+2),c		; ls of config
		xor	a			;
		ld	(state_cur),a		; set cursor off
		call	wrt_vrt2		; screen2 to display
;	here to await an event
.loc1		ld	hl,spd_ev_001		;
		call	prc_evnts		;
		jr	.loc1			;
;
;	local event list
;
spd_ev_001	defb	.lens			; length of list
		defw	spd_prc_002	 	; CTRL key press
		defb	B2J			;
;
		defw	0			; ctrl key release
		defb	B2J			;
;
		defb	ENT_P			; Enter key pressed
		defw	sp_exit 		; branch to main stop play
		defb	B2J			;
;
.lens		equ	($ - spd_ev_001 - 7 ) / 4
;
;
;--------------------------------------------------------------------------
;	Assign Destination menu 2
;
;	Here for single destination assignment
;
;	 ----------------------------------------
;	|         - Assign Destination -         |
;	|  Set Destination to  xx                |
;	 ----------------------------------------
;               	        ^
;			        |
;	    		    variable
;
;--------------------------------------------------------------------------

spd_prc_002	ex	de,hl			;
		ld	a,(hl)			; fetch ctrl key
		ld	b,CKEY_P			; base ctrl key value
		sub	b			; subtract ctrl key offset
		ld	(curtrk),a		; save current track no
		call	get_ctrk		; point to track for cur cnfig
;
		ld	a,(ix+ct_dest.)		; fetch current dest assigned
		ld	(tmpseq),a		; set current dest assign
;	 prepare the screen message
		call	clr_all2		; clear screen2
		ld	hl,str_sp_030		; Assign DST msg
		call	vrt_mes2		; copy to screen2
		ld	hl,spd_mnu_002		; Set Destination to ..msg
		call	vrt_mes2		; copy to screen2
.loc1		ld	a,(tmpseq)		;
		call	chn_con			; conv current dest assign
		ld	ix,screen2		;
		ld	(ix+60),d		; write ms of dest
		ld	(ix+61),e		; write ls of dest
		ld	a,1			;
		ld	(state_cur),a		; set cursor on
		ld	a,LN2CL+20		;
		ld	(curcur),a		; set cursor position
		call	wrt_vrt2		; write screen2 to display
;	here to await an event
.loc3		ld	hl,spd_ev_002		;
		call	prc_evnts		;
		jr	.loc1			;
;
;	Local event list
;
spd_ev_002	defb	.lens+NCKTYP		; length
;
		defb	WHINC			; wheel forward
		defw	dst_inc			; inc seq number
		defb	B2C			;
;
		defb	WHDEC			; wheel backwards
		defw	dst_dec			; dec seq number
		defb	B2C			;
;
		defb	ENT_P			; enter pressed
		defw	spd_prc_008	 	; save dest to track..
		defb	B2J			;
;
.lens		equ	($ - spd_ev_002 - 1) / 4
;
;--------------------------------------------------------------------------
;	Assign Destination menu 3
;
;	Change destination options
;
;	 ----------------------------------------
;	|         - Assign Destination -         |
;	|  Set Effect Active  N/Y                |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spd_prc_003	call	fet_cnf			; fetch config pointer
		ld	a,(ix+ct_eprg.)		; get current setting
		bit	7,a			;
		call	set_opt			; select yes no option
		ld	hl,str_sp_030		; assign msg
		ld	de,spd_mnu_003		; change dest options
		ld	bc,spd_des_003		; menu descriptor
		jp	prc_menu		; branch to general menu handle

;--------------------------------------------------------------------------
;	Assign Destination menu 3a
;
;	Here for set effect destination assignment
;
;	 ----------------------------------------
;	|         - Assign Destination -         |
;	|  Set Effect Destination  xx            |
;	 ----------------------------------------
;               	           ^
;			           |
;	    		    variable
;
;--------------------------------------------------------------------------

spd_prc_003a	ld	a,(curtrk)		; get current track no
		call	get_ctrk		; point to track for cur cnfig
;
		ld	a,(ix+ct_edst.)		; fetch current effect dest
		ld	(tmpseq),a		; set current dest assign
;	 prepare the screen message
		call	clr_all2		; clear screen2
		ld	hl,str_sp_030		; Assign DST msg
		call	vrt_mes2		; copy to screen2
		ld	hl,spd_mnu_003a		; Set Destination to ..msg
		call	vrt_mes2		; copy to screen2
.loc1		ld	a,(tmpseq)		;
		call	chn_con			; conv current dest assign
		ld	ix,screen2		;
		ld	(ix+68),d		; write ms of dest
		ld	(ix+69),e		; write ls of dest
		ld	a,1			;
		ld	(state_cur),a		; set cursor on
		ld	a,LN2CL+28		;
		ld	(curcur),a		; set cursor position
		call	wrt_vrt2		; write screen2 to display
;	here to await an event
.loc3		ld	hl,spd_ev_003a		;
		call	prc_evnts		;
		jr	.loc1			;
;
;	Local event list
;
spd_ev_003a	defb	.lens+NCKTYP		; length
;
		defb	WHINC			; wheel forward
		defw	dst_inc			; inc seq number
		defb	B2C			;
;
		defb	WHDEC			; wheel backwards
		defw	dst_dec			; dec seq number
		defb	B2C			;
;
		defb	ENT_P			; enter pressed
		defw	spd_prc_003b	 	; save dest to track..
		defb	B2J			;
;
.lens		equ	($ - spd_ev_003a - 1) / 4

;--------------------------------------------------------------------------
;	Assign Destination menu 3b
;
;	Select Effect Program
;
;	 ----------------------------------------
;	|         - Assign Destination -         |
;	|  Select Effect Program                 |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spd_prc_003b	ld	a,(curtrk)		; get current track no
		call	get_ctrk		; point to track for cur cnfig
;
		ld	a,(tmpseq)		; fetch destination
		ld	(ix+ct_edst.),a		; save current effect dest

		call	clr_s2l2		; clear screen2 line 2
		ld	hl,spd_mnu_003b		; Select midi mode menu
		call	vrt_mes2		; copy to screen2
		ld	a,(curtrk)		; current track
		call	get_ctrk		; point to track start data
		ld	a,(ix+ct_eprg.)		; fetch effect prog setting
		and	7fh			; only midi prog
		ld	(tmpval),a		; save current midi prog
		ld	a,1			;
		ld	(state_cur),a		; coursor on
		ld	a,LN2CL+24		;
		ld	(curcur),a		; set cursor position
.loc1		ld	a,(tmpval)		; fetch midi prog setting
		inc	a			;
		ld	hl,screen2+64		;
		call	bin2dec			; conv to ascii dec
		call	wrt_vrt2		; copy screen2 to display
;	here to await an event
.loc2		ld	hl,spd_ev_003b		;
		call	prc_evnts		;
		jr	.loc1			;
;
;	Local event list for Select Midi Program
;
spd_ev_003b	defb	.lens+NCKTYP
;
		defb	WHINC			; Wheel forward
		defw	val_inc			; inc midi prog
		defb	B2C			;
;
		defb	WHDEC			; Wheel backwards
		defw	val_dec			; dec midi prog
		defb	B2C			;
;
		defb	ENT_P			; Enter pressed
		defw	spd_prc_003c	 	; save new effect prog -> sp
		defb	B2J			;
;
.lens		equ	($-spd_ev_003b - 1)/4
;
;	here to save new effect program
;
spd_prc_003c	ld	a,(curtrk)		;
		call	get_ctrk		; point to current track
		ld	a,(tmpval)		; fetch new midi prog number
		set	7,a			; set midi prog active
		ld	(ix+ct_eprg.),a		; save new effect prog number
		jp	sp_exit			; go to EXIT
;
;
;	here to save  effect program inactive
;
spd_prc_003d	ld	a,(curtrk)		;
		call	get_ctrk		; point to current track
		ld	a,(ix+ct_eprg.)		; fetch effect prog
		res	7,a			; set inactive state
		ld	(ix+ct_eprg.),a		; save new effect prog number
		jp	sp_exit			; go to EXIT
;--------------------------------------------------------------------------
;	Assign Destination menu 4
;
;	Set Midi Mode Active ?
;
;	 ----------------------------------------
;	|         - Assign Destination -         |
;	|  Set MIDI Mode Active  N/Y             |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spd_prc_004	call	fet_cnf			; fetch config pointer
		ld	a,(ix+ct_mode.)		; get current setting
		bit	2,a			;
		call	set_opt			; select yes no option
		ld	hl,str_sp_030		; assign msg
		ld	de,spd_mnu_004		; Set Midi mode active
		ld	bc,spd_des_004		; menu descriptor
		jp	prc_menu		; branch to general menu handle
;
;--------------------------------------------------------------------------
;	Assign Destination menu 5
;
;	Select Midi Mode
;
;	 ----------------------------------------
;	|         - Assign Destination -         |
;	|  Select MIDI MODE    Omni              |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spd_prc_005	call	clr_s2l2		; clear screen2 line 2
		ld	hl,spd_mnu_005		; Select midi mode menu
		call	vrt_mes2		; copy to screen2
		ld	a,(curtrk)		; current track
		call	get_ctrk		; point to track start data
		ld	a,(ix+ct_mode.)		; fetch midi mode setting
		and	03h			; only midi mode
		ld	(tmpval),a		; save current midi mode
		ld	a,1			;
		ld	(state_cur),a		; coursor on
		ld	a,LN2CL+17		;
		ld	(curcur),a		; set cursor position
.loc1		ld	a,(tmpval)		; fetch midi mode setting
		ld	b,31h			;
		add	a,b			; conv to asii dec
		ld	ix,screen2		;
		ld	(ix+57),a		; mode to screen2
		ld	a,(tmpval)		;
		call	midi_mde		; point to midi mode msg
		call	vrt_mes2		; copy mode to screen2
		call	wrt_vrt2		; copy screen2 to display
;	here to await an event
.loc2		ld	hl,spd_ev_005		;
		call	prc_evnts		;
		jr	.loc1			; more...
;
;	Local event list for Select Midi Mode
;
spd_ev_005	defb	.lens+NCKTYP
;
		defb	WHINC			; Wheel forward
		defw	spd_prc_005a		; inc midi mode
		defb	B2C			;
;
		defb	WHDEC			; Wheel backwards
		defw	spd_prc_005b		; dec midi mode
		defb	B2C			;
;
		defb	ENT_P			; Enter pressed
		defw	spd_prc_005c 	; save new midi mode -> prc6
		defb	B2J			;
;
.lens		equ	($-spd_ev_005-1)/4
;
;	here for midi mode inc
spd_prc_005a	ld	a,(tmpval)		;
		inc	a			;
		cp	4			; at wrap point ?
		jr	nz,.loc1		; no
		xor	a			;
.loc1		ld	(tmpval),a		; save new midi mode
		ret				;
;	here for midi mode dec
spd_prc_005b	ld	a,(tmpval)		;
		or	a			; at wrap point ?
		jr	z,.loc1			; yes
		dec	a			;
		jr	.loc2			;
.loc1		ld	a,3			;
.loc2		ld	(tmpval),a		; save new midi mode
		ret				;
;	here to save new midi mode
spd_prc_005c	ld	a,(tmpval)		;
		set	2,a			; set active state
		ld	b,a			;
		ld	a,(curtrk)		;
		call	get_ctrk		; point to current track
		ld	a,(ix+ct_mode.)		; fetch current value
		and	0fch			; remove old midi mode setting
		or	b			; add new midi mode
		ld	(ix+ct_mode.),a		; save new midi mode..config
		jp	spd_prc_006		; branch to SET LOCAL Mode
;	here to set MIDI Mode inactive
spd_prc_005d	ld	a,(curtrk)		;
		call	get_ctrk		; point to start current track
		res	2,(ix+ct_mode.)		; set inactive midi mode
		jp	spd_prc_006		; branch to SET LOCAL Mode
;
;--------------------------------------------------------------------------
;	Assign Destination menu 6
;
;	Set Local Mode Active ?
;
;	 ----------------------------------------
;	|         - Assign Destination -         |
;	|  Set Local Mode Active  N/Y            |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spd_prc_006	call	fet_cnf			; fetch config pointer
		ld	a,(ix+ct_mode.)		; get current setting
		bit	5,a			;
		call	set_opt			; select yes no option

		ld	hl,str_sp_030		; assign msg
		ld	de,spd_mnu_006		; Set LOCAL mode active
		ld	bc,spd_des_006		; menu descriptor
		jp	prc_menu		; branch to general menu handle
;
;	here to set local mode inactive
;
spd_prc_006a	ld	a,(curtrk)		;
		call	get_ctrk		; point to current track
		res	5,(ix+ct_mode.)		; set local mode INACTIVE
		jp	spd_prc_003		; go to set EFFECT ACTIVE ?
;
;--------------------------------------------------------------------------
;	Assign Destination menu 7
;
;	Select Local Mode
;
;	 ----------------------------------------
;	|         - Assign Destination -         |
;	|  Select Local Mode   ON/OFF            |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spd_prc_007	ld	a,(curtrk)		;
		call	get_ctrk		; point to current track
		bit	4,(ix+ct_mode.)		; Local on or off ?
		jr	z,.loc1			; it's off
		ld	a,OPT1			; it's on
		jr	.loc2			;
.loc1		ld	a,OPT2			; menu option reflects setting
.loc2		ld	(mnuopt),a		; save current option number
		ld	hl,str_sp_030		; assign msg
		ld	de,spd_mnu_007		; Set LOCAL mode
		ld	bc,spd_des_007		; menu descriptor
		jp	prc_menu		; branch to general menu handle
;
;	here to set local mode ON
;
spd_prc_007a	ld	a,(curtrk)		;
		call	get_ctrk		; point to current track
		set	5,(ix+ct_mode.)		; set local mode ACTIVE
		set	4,(ix+ct_mode.)		; set local mode ON
		jp	spd_prc_003		; branch to set EFFECT ACTIVE ?
;
;	here to set local mode off
;
spd_prc_007b	ld	a,(curtrk)		;
		call	get_ctrk		; point to current track
		set	5,(ix+ct_mode.)		; set local mode ACTIVE
		res	4,(ix+ct_mode.)		; set local mode OFF
		jp	spd_prc_003		; branch to set EFFECT ACTIVE?
;
;--------------------------------------------------------------------------
;	Assign Destination menu 8
;
;	Set MIDI Program Active ?
;
;	 ----------------------------------------
;	|         - Assign Destination -         |
;	|  Set MIDI PROGRAM Active  N/Y          |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spd_prc_008	ld	a,(curtrk)		;
		call	get_ctrk		; point to trk for config
		ld	a,(tmpseq)		; fetch new dest setting
		ld	(ix+ct_dest.),a		; save new dest to track
;

		call	fet_cnf			; fetch config pointer
		ld	a,(ix+ct_prog.)		; get current setting
		bit	7,a			;
		call	set_opt			; select yes no option

		ld	hl,str_sp_030		; assign msg
		ld	de,spd_mnu_008		; Set MIDI Prog active
		ld	bc,spd_des_008		; menu descriptor
		jp	prc_menu		; branch to general menu handle
;
;	here to set MIDI Prog inactive
;
spd_prc_008a	ld	a,(curtrk)		;
		call	get_ctrk		; point to current track
		res	7,(ix+ct_prog.)		; set MIDI PROG INACTIVE
		jp	spd_prc_004		; branch to set MIDI MODE
;
;--------------------------------------------------------------------------
;	Assign Destination menu 9
;
;	Select Midi Program
;
;	 ----------------------------------------
;	|         - Assign Destination -         |
;	|  Select MIDI PROGRAM                   |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spd_prc_009	call	clr_s2l2		; clear screen2 line 2
		ld	hl,spd_mnu_009		; Select midi mode menu
		call	vrt_mes2		; copy to screen2
		ld	a,(curtrk)		; current track
		call	get_ctrk		; point to track start data
		ld	a,(ix+ct_prog.)		; fetch midi prog setting
		and	7fh			; only midi prog
		ld	(tmpval),a		; save current midi prog
		ld	a,1			;
		ld	(state_cur),a		; coursor on
		ld	a,LN2CL+22		;
		ld	(curcur),a		; set cursor position
.loc1		ld	a,(tmpval)		; fetch midi prog setting
		inc	a			;
		ld	hl,screen2+60		;
		call	bin2dec			; conv to ascii dec
		call	wrt_vrt2		; copy screen2 to display
;	here to await an event
.loc2		ld	hl,spd_ev_009		;
		call	prc_evnts		;
		jr	.loc1			;
;
;	Local event list for Select Midi Program
;
spd_ev_009	defb	.lens+NCKTYP
;
		defb	WHINC			; Wheel forward
		defw	val_inc			; inc midi prog
		defb	B2C			;
;
		defb	WHDEC			; Wheel backwards
		defw	val_dec			; dec midi prog
		defb	B2C			;
;
		defb	ENT_P			; Enter pressed
		defw	spd_prc_009a 	; save new midi prog -> sp
		defb	B2J			;
;
.lens		equ	($-spd_ev_009 - 1)/4
;
;	here to save new midi mode
;
spd_prc_009a	ld	a,(curtrk)		;
		call	get_ctrk		; point to current track
		ld	a,(tmpval)		; fetch new midi prog number
		set	7,a			; set midi prog active
		ld	(ix+ct_prog.),a		; save new midi prog number
		jp	spd_prc_004		; go to set MIDI MODE
;
;**************************************************************************
;
;	Performance Mode Stop Play functions
;
;**************************************************************************

;--------------------------------------------------------------------------
;	Performance Stop Play  PERFOMANCE
;
;	 ----------------------------------------
;	|         Select Performance             |
;	|   Performance        Name              |
;	 ----------------------------------------
;	Allow user to specify Performance
;	In	uses current performance as default (curprf)
;
;	Out	a = performance selected
;		C set if no perf selected
;
;--------------------------------------------------------------------------

selperf		call	clr_all2		; clear screen2
		ld	hl,str_sp_047		; select perf msg
		call	vrt_mes2		;
		ld	hl,spc_mnu_011		;
		call	vrt_mes2		;
;	default perf to copy
		ld	a,(curprf)		; default seq
		ld	(tmpval),a		; save for change
.loc1		ld	a,(tmpval)		;
		call	per_dsp			; display perf no and name
		xor	a			;
		ld	(state_cur),a		; cursor off
		call	wrt_vrt2		; update display
;
.loc2		call	getibev			;
		jr	c,.loc2
		ex	de,hl			;
		ld	hl,selperf_ev		;
		call	groutev			;
		jr	c,.loc2			; wait for valid event
		dspev_bank				; dispatch event
		jr	.loc1			; if returns

;	local event list
selperf_ev	defb	.lens+NCKTYP		;
;
		defb	WHINC			; wheel forward
		defw	pf_inc			; inc perf
		defb	B2C			;
;
		defb	WHDEC			; wheel back
		defw	pf_dec			; dec perf
		defb	B2C			;
;
		defb	ENT_P			; enter pressed, finish select
		defw	selperf1 		; go to select dest perf
		defb	B2J			;
;
		defb	PLY_P			; PLAY pressed
		defw	selperf2 		; perf not selected
		defb	B2J			;
;
		defb	PRF_P			; PERF pressed, finish select
		defw	selperf2 		; perf not selected
		defb	B2J			;
;
.lens		equ	($-selperf_ev-1)/4

;	here for performance selected
selperf1	ld	a,(tmpval)		; fetch perf no user selected
		or	a			; set selected state
		ret
;	here if perf not selected
selperf2	scf				; set not select
		ret				;

;--------------------------------------------------------------------------
;	Performance Delete
;--------------------------------------------------------------------------

pspe_prc_001	call	wren			; enable write , if not protect
		ret	c			; cannot do protected
		call	do_delete		; delete perf
		call_bank	urp,1			; perf universal restart
		ret				;

;--------------------------------------------------------------------------
;	Delete Sequence or Configuration
;
;	 ----------------------------------------
;	|DELETE: Press a key below, or CNFG key  |
;	|C17: 01 03 10 12 15 16 17 23 24 25 26 31|
;	 ----------------------------------------
;
;	Entered when delete key pressed in stop play
;--------------------------------------------------------------------------

spe_prc_001	call	gwren			; enable write, no ret protect
		call	clr_all2		;
		call_bank	fp_dsp2,2		; front panel to screen2
		ld	hl,str_sp_039		;
		call	vrt_mes2		;
		ld	ix,screen2+40		;
		ld	(ix+0),"C"		; config no
		ld	a,(curcnf)		;
		inc	a			; make user number
		call	h_acon			; conv to ascii dec
		ld	(ix+1),b		; ms cnfg no
		ld	(ix+2),c		;
		call	cursor_off		;
		ld	a,1			;
		ld	(state_cur),a		; set curs off state
		call	wrt_vrt2		;

;	here to await event
.loc1		ld	hl,spe_ev_001		;
		call	prc_evnts		;
		jr	.loc1			;

spe_ev_001	defb	.lens			;
		defw	spe_prc_002 	; ctrl key = seq delete
		defb	B2J			;
;
		defw	0			;
		defb	B2J			;
;
		defb	CNF_P			; config pressed
		defw	spe_prc_003 	; delete config
		defb	B2J			;
;
		defb	DELR			; delete released
		defw	sp_exit 		;
		defb	B2J			;
;
.lens		equ	( $-spe_ev_001-7)/4

;--------------------------------------------------------------------------
;	Stop Play Sequence Delete, Select SEQUENCE to delete
;
;	 ----------------------------------------
;	|      Delete Current Sequence ?         |
;	|      Sequence      Name                |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spe_prc_002	push	de			; save event pointer
		pop	hl			;
		ld	a,(hl)			; fetch ctrl key
		ld	b,CKEY_P			;
		sub	b			; calc track
		call	get_ctrk		; fetch track pointer
		ld	a,(ix+ct_seq.)		; fetch seq assigned
		cp	0ffh			; test if thru seq ?
		jp	z,sp_exit		; cannot delete thru seq
		ld	(tmpval),a		; and save seq no

		call	clr_all2		;
		ld	hl,str_sp_041		; dlete seq msg
		call	vrt_mes2		;
		ld	hl,spc_mnu_010		;seq no name menu
		call	vrt_mes2		;
		ld	a,1			;
		ld	(state_cur),a		; cursor on

.loc1		ld	a,(tmpval)		;
		call	seq_dsp			; display seq no and name

.loc3		ld	hl,spe_ev_002		;
		call	prc_evnts		;
		jr	.loc1			;

;	local event list
spe_ev_002	defb	.lens+NCKTYP		;
;
		defb	WHINC			; wheel forward
		defw	sq_inc1			; inc seq
		defb	B2C			;
;
		defb	WHDEC			; wheel back
		defw	sq_dec1			; dec seq
		defb	B2C			;
;
		defb	ENT_P			; enter pressed, finish select
		defw	spe_prc_002a 	; go to delete seq
		defb	B2J			;
;
.lens		equ	($-spe_ev_002-1)/4

;---------------------------------------------------------------------------
;	Here to delete the sequence
;---------------------------------------------------------------------------

spe_prc_002a	ld	a,(tmpval)		; fetch seq to delete
		call	delete_seq		; perform delete
		jp	sp_exit			; done

;--------------------------------------------------------------------------
;	Stop Play Config Delete, Select CONFIG to delete
;
;	 ----------------------------------------
;	|      Delete Current Config ?           |
;	|      Config        Name                |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spe_prc_003	ld	a,(curcnf)		; fetch current config
		ld	(tmpval),a		;
		call	clr_all2		;
		ld	hl,str_sp_040		;
		call	vrt_mes2		;
		ld	hl,spc_mnu_009		;
		call	vrt_mes2		;

.loc1		ld	a,(tmpval)		;
		call	cnf_dsp			; display config no and name

.loc3		ld	hl,spe_ev_003		;
		call	prc_evnts		;
		jr	.loc1			;

;	local event list
spe_ev_003	defb	.lens+NCKTYP		;
;
		defb	WHINC			; wheel forward
		defw	cf_inc			; inc cnfg
		defb	B2C			;
;
		defb	WHDEC			; wheel back
		defw	cf_dec			; dec cnfg
		defb	B2C			;
;
		defb	ENT_P			; enter pressed, finish select
		defw	spe_prc_003a 	; go to delete config
		defb	B2J			;
;
.lens		equ	($-spe_ev_003-1)/4

;---------------------------------------------------------------------------
;	Here to delete the config
;---------------------------------------------------------------------------

spe_prc_003a	ld	a,(tmpval)		; fetch cnfg to delete
		call	intcfg_s		; perform delete, by init of
		jp	sp_exit			; done

;---------------------------------------------------------------------------
;	Config Options
;---------------------------------------------------------------------------

spf_prc_001	equ	$		; go to ctrl key start up

;---------------------------------------------------------------------------
;	Set Config option Ctrl key startup state
;
;
;	 ----------------------------------------
;	|Press CTRL key to set its STARTUP state |
;	:     ON ON OF    ON    OF ON OF OF    ON:
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spf_prc_004	call	gwren			; enable write, no ret protect
		call	clr_all2		;
		ld	hl,spf_mnu_004		;
		call	vrt_mes2		; put to screen
		xor	a			;
		ld	(state_cur),a		; cursor off
spf_prc_004a	call	cstate_dsp		; display Ckey start states
		call	wrt_vrt2		; update display
;	here to await an event
.loc1		ld	hl,spf_ev_004		;
		call	prc_evnts		;
		jr	.loc1
;	Local event list
spf_ev_004	defb	.lens			;
		defw	spf_prc_004b		; ctrl key press
		defb	B2J			;
;
		defw	0			; no release
		defb	B2J			;
;
		defb	ENT_P			; enter pressed
		defw	spf_prc_005		; go to set PITCH trig state
		defb	B2J			;
;
.lens		equ	($-spf_ev_004-7)/4	;
;
;	Here to modify the state for a particular ctrl key
;
spf_prc_004b	call	fet_rmod		; fetch rmode for track
		and	0ch			; extract c key state data
		cp	0			;
		jr	nz,.loc1		; invoked
		set	3,a			; set invoked
		jr	.loc3			; done just save new setting
.loc1		cp	0Ch			;
		jr	z,.loc2			; active ..set not invoked
		set	2,a			; set invoked and active
		jr	.loc3			;
.loc2		xor	a			;
.loc3		ld	b,a			;
		ld	a,(ix+ct_rmod.)		; fetch old setting
		and	0f3h			; remove old c key state
		or	b			; add in the new state
		ld	(ix+ct_rmod.),a		; save new value
		jp	spf_prc_004a		; back for further events

;---------------------------------------------------------------------------
;	Set Config option Ctrl PITCH trig state
;
;
;	 ----------------------------------------
;	|Press CTRL key to set PITCH Trig  state |
;	:     ON ON OF OF ON ON OF ON OF OF ON ON:
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spf_prc_005	call	clr_all2		;
		ld	hl,spf_mnu_005		;
		call	vrt_mes2		; put to screen
		xor	a			;
		ld	(state_cur),a		; cursor off
spf_prc_005a	call	ctrg_dsp		; display Ckey PITCH states
		call	wrt_vrt2		; update display
;	here to await an event
.loc1		ld	hl,spf_ev_005		;
		call	prc_evnts		;
		jr	.loc1
;	Local event list
spf_ev_005	defb	.lens			;
		defw	spf_prc_005b		; ctrl key press
		defb	B2J			;
;
		defw	0			; no release
		defb	B2J			;
;
		defb	ENT_P			; enter pressed
		defw	spf_prc_002		; Go to set trig profile
		defb	B2J			;
;
.lens		equ	($-spf_ev_005-7)/4	;
;
;	Here to modify the PITCH trig for a particular ctrl key
;
spf_prc_005b	call	fet_rmod		; get the rmode from config
		bit	7,a			; check its state
		jr	z,.loc1			; set it
		res	7,a			; clear it
		jr	.loc2			;
.loc1		set	7,a			; set pitch trig
.loc2		ld	(ix+ct_rmod.),a		; save new value
		jp	spf_prc_005a		; back for further events

;---------------------------------------------------------------------------
;	Routine to write the current ctrl key states to screen2 line 2
;---------------------------------------------------------------------------

cstate_dsp	call	state1			; set up tracks
.loc1		call	state2			; space to screen 2 fetch rmod
		and	0ch			; mask all but ckey state
		cp	0			;
		jr	nz,.loc3		; not blank
		ld	a,20h			;
		ld	(hl),a			;
		inc	hl			;
		ld	(hl),a			;
		inc	hl			;
.loc2		ld	bc,NXTTRK		; offset to next track
		add	ix,bc			; point to next track start
		dec	d			;
		jr	nz,.loc1		; more ...
		ret

.loc3		cp	0ch			;
		call	state3			; update on/of display
		jr	.loc2
;	here to process PITCH Trig states
ctrg_dsp	call	state1			; set up tracks
.loc1		call	state2			; space to screen 2 fetch rmod
		and	80h			; mask all but ckey state
		cp	00h			;
		call	state3			; update on/of display
.loc2		ld	bc,NXTTRK		; offset to next track
		add	ix,bc			; point to next track start
		dec	d			;
		jr	nz,.loc1		; more ...
		ret

;	Routine to fetch the rmode for a particular track
fet_rmod	ex	de,hl			;
		ld	a,(hl)			; fetch key pressed
		ld	b,CKEY_P		;
		sub	b			; calc the track no
		ld	(curtrk),a		;
		call	get_ctrk		; fetch track index
		ld	a,(ix+ct_rmod.)		; fetch rmode byte
		ret				;
;	Fetch the number of tracks and config pointer
state1		ld	d,NUMTRK		; number of tracks
		ld	hl,screen2+44		;
		ld	a,(curcnf)		;
		call	get_cnf			; point to start of config
		ret				;
;	space to screen2 and fetch rmod
state2		ld	a,20h			;
		ld	(hl),a			; space to screen2
		inc	hl			;
		ld	a,(ix+ct_rmod.)		;
		ret				;
; Display "on" for active  and "of" for inactive
state3		jr	z,.loc4		; active ckey state
		ld	a,"O"			;
		ld	(hl),a			;
		inc	hl			;
		ld	a,"F"			; set OFf state
		ld	(hl),a			;
		inc	hl			;
		ret				; done ... do next
;
.loc4		ld	a,"O"			;
		ld	(hl),a			;
		inc	hl			;
		ld	a,"N"			; set ON state
		ld	(hl),a			;
		inc	hl			;
		ret				; done ... do next

;---------------------------------------------------------------------------
;	Set Config option Trigger active setting
;
;
;	 ----------------------------------------
;	|                                        |
;	:    Set Trigger Profile Active  N/Y     |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spf_prc_002	call	clr_all2		; clear screen 2
		ld	hl,spf_mnu_002		;
		call	vrt_mes2		;
		ld	a,1			;
		ld	(state_cur),a		;
		call	get_curcnf		;
		bit	7,(ix+c_tp2.)		; see if enabled
		jr	z,.loc1			;
		ld	a,OPT2			; set on, active tp
		jr	.loc2			;
.loc1		ld	a,OPT1			; menu option 1
.loc2		ld	(mnuopt),a		;
		ld	hl,spf_des_002		; descriptor
		call	set_mnu		;
		jp	prc_mnu_sp		; handle stop play menu

;	here to set for Trigger profile inactive
spf_prc_002a	call	get_curcnf		; fetch pointer to config
		res	7,(ix+c_tp2.)		; clear tp invoke bit
		jp	spf_prc_006		; go to set tempo

;---------------------------------------------------------------------------
;	Set Config option Trigger profile
;
;
;	 ----------------------------------------
;	|          Set Trigger Profile           |
;	:  Use TP Keys to alter.                 |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spf_prc_003	call	get_curcnf		; fetch pointer current cnfg
		ld	e,(ix+c_tp1.)		;
		ld	d,(ix+c_tp2.)		;
		ld	(curtp),de		; update trig prof current set
		call_bank	tpleds,1		; update leds
		call	clr_all2		; clear screen2
		ld	a,LN1CL+10		; cursor position
		ld	b,20			; count
		ld	hl,spf_mnu_002+2	; point to string
		call	vrt_str1		; string to screen2
		ld	hl,spf_mnu_003		;
		call	vrt_mes2		;
		xor	a			;
		ld	(state_cur),a		; cursor off
		call	wrt_vrt2		; update display
;
.loc1		ld	hl,spf_ev_003		; events list for trig prof
		call	prc_evnts		; process events
		jr	.loc1			; if returns
;	Set trig profile event list
spf_ev_003	defb	.lens+NCKTYP		;
;
		defb	ENT_P			; enter pressed
		defw	spf_prc_003c		; Go to set tempo active ?
		defb	B2J			;
;
		defb	LTPSPE			; Low byte of trig profile
		defw	spf_prc_003a		; Go to change trig prof
		defb	B2C			;
;
		defb	HTPSPE			; High byte of trig prof
		defw	spf_prc_003b		; Go to change trig prof
		defb	B2C			;
;
.lens		equ	($-spf_ev_003-1)/4	;

;	here for change to low trig prof byte
spf_prc_003a	call	trig1			;
		ld	hl, curtp		;
		call	trig2			; update the tp leds and state
		ret				;
;	here fo change to high trig prof byte
spf_prc_003b	call	trig1			;
		ld	hl,curtp+1		;
		call	trig2			; update the tp leds and state
		ret				;
;	here to save the new trigger profile
spf_prc_003c	call	get_curcnf		; point to current config
		ld	de,(curtp)		; fetch trig profile
		ld	(ix+c_tp1.),e		;
		set	7,d			; set tp active
		ld	(ix+c_tp2.),d		;
		jr	spf_prc_006		; go set TEMPO
;
trig1		ex	de,hl			;
		inc	hl			;
		ld	a,(hl)			; fetch new specifier TP
		ret				;
;
trig2		call	wrsglob			; update TP
		call_bank	tpleds,1		; update leds
		ret				;

;---------------------------------------------------------------------------
;	Set Config option Tempo active setting
;
;
;	 ----------------------------------------
;	|                                        |
;	:       Set Tempo Active  N/Y            |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spf_prc_006	call	clr_all2		; clear screen 2
		ld	hl,spf_mnu_006		;
		call	vrt_mes2		;
		ld	a,1			;
		ld	(state_cur),a		;
		ld	a,OPT1			; menu option 1
		ld	(mnuopt),a		;
		ld	hl,spf_des_006		; descriptor
		call	set_mnu			;
		jp	prc_mnu_sp		; handle stop play menu

;	here to set for Tempo inactive
spf_prc_006a	call	get_curcnf		; fetch pointer to config
		xor	a			; clear tempo don't invoke
		ld	(ix+c_tempo.),a		; clear tempo
		jp	spf_prc_010		; go to set Rel Quant

;---------------------------------------------------------------------------
;	Set Config option Tempo value
;
;
;	 ----------------------------------------
;	|                                        |
;	:          Select Tempo xxx              |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spf_prc_007	call	get_curcnf		; fetch pointer current cnfg
		ld	a,(ix+c_tempo.)		; get tempo
		or	a			; see if not invoked
		jr	nz,.loc1		;
		ld	a,120			; set to 120 tempo as default
.loc1		ld	(tmpval),a		; save tempo
		call	clr_all2		; clear screen2
		ld	hl,spf_mnu_007		;
		call	vrt_mes2		;
		ld	a,1			;
		ld	(state_cur),a		; cursor on
		ld	a,LN2CL+25		;
		ld	(curcur),a		; set cursor position
.loc2		ld	a,(tmpval)		; fetch tempo
		ld	hl,screen2+63		; position to write tempo
		call	bin2dec			; conv and trans screen2
		call	wrt_vrt2		; update display
;
		ld	hl,spf_ev_007		; events list for tempo
		call	prc_evnts		; process events
		jr	.loc2			; if returns
;	Set tempo event list
spf_ev_007	defb	.lens+NCKTYP		;
;
		defb	ENT_P			; enter pressed
		defw	spf_prc_007c		; Go to set tempo value
		defb	B2J			;
;
		defb	WHINC			;
		defw	tmp_inc			; Go to inc tempo
		defb	B2C			;
;
		defb	WHDEC			;
		defw	tmp_dec			; Go to dec tempo
		defb	B2C			;
;
.lens		equ	($-spf_ev_007-1)/4	;

;	here if enter pressed, save the new tempo value
spf_prc_007c	call	get_curcnf		; fetch pointer to config
		ld	a,(tmpval)		; fetch new tempo value
		ld	(ix+c_tempo.),a		; save to config
		jr	spf_prc_010		; go to set Rel Quant
;---------------------------------------------------------------------------
;	Set Config option Relative Quantisation
;
;
;	 ----------------------------------------
;	|     Set Relative Quantisation          |
;	:                1/48                    |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spf_prc_010	call	clr_all2		; clear screen2
		ld	hl,spf_mnu_010		; rel quant msg
		call	vrt_mes2		; copy to screen2
		call	get_curcnf		; fetch config pointer
		ld	a,(ix+c_relq.)		; fetch current rq val
		ld	(tmpval),a		; save it in temp
spf_010		ld	a,(tmpval)		;
		cp	24			;
		jr	nz,.loc1		; it's 48
		ld	hl,quart		; quarter msg
		jr	.loc2			;
.loc1		ld	hl,half			; half msg
.loc2		ld	a,LN2CL+16		; cursor pos
		ld	b,3			; count
		call	vrt_str2		; string to screen
		xor	a			;
		ld	(state_cur),a		; cursor off
		call	wrt_vrt2		; update display
;
		ld	hl,spf_ev_010		; event table
		call	prc_evnts		; process events
		jr	spf_010			; back if returns

spf_ev_010	defb	.lens+NCKTYP		;
;
		defb	ENT_P			; enter pressed
		defw	spf_prc_010c		; Go to set range
		defb	B2J			;
;
		defb	WHINC			;
		defw	spf_prc_010a		; Go to inc tempo
		defb	B2C			;
;
;
.lens		equ	($-spf_ev_010-1)/4	;

;	messages
quart	defb	"1/4"
half	defb	"1/2"

;	here to inc Rel quant
spf_prc_010a	ld	a,(tmpval)		;
		cp	24			;
		jr	nz,.loc1		;
		ld	a,48			;
		ld	(tmpval),a		;
		ret				;
.loc1		ld	a,24			;
		ld	(tmpval),a		;
		ret				;
;	here for enter pressed for Rel quant
spf_prc_010c	call	get_curcnf		; fetch pointer to config
		ld	a,(tmpval)		;
		ld	(ix+c_relq.),a		; save new rel quant
		jr	spf_prc_012		; go to set range
;---------------------------------------------------------------------------
;	Set Config option  Bottom note of each range
;
;
;	 ----------------------------------------
;	|                                        |
;	:          Set RNG  x  Start Note  C#3   |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spf_prc_012	xor	a			;
		ld	(type1),a		; set range 1
		ld	(tmpval1),a		; set note to compare
		ld	(state_cur),a		; cursor off
spf_012		call	clr_all2		;
		ld	hl,spf_mnu_012		;
		call	vrt_mes2		;
		ld	a,(type1)		;
		ld	(type2),a		;
.loc1		call	upd_rng			; update the ranges values
		call	wrt_vrt2		;
;
		ld	hl,spf_ev_012		; local evnt list
		call	prc_evnts		; process events
		jr	.loc1			; if returns
;	local event list
spf_ev_012	defb	.lens+NCKTYP		;
;
		defb	ENT_P			; enter pressed
		defw	spf_prc_012b		; Go to set range
		defb	B2J			;
;
		defb	MI_NON			; note on
		defw	spf_prc_012a		; Go to set new range
		defb	B2C			;
;
		defb	WHINC			; inc note value if allowed
		defw	spf_prc_012c		; Go to set new range
		defb	B2C			;
;
		defb	WHDEC			; dec note value if allowed
		defw	spf_prc_012d		; Go to set new range
		defb	B2C			;
;
;
.lens		equ	($-spf_ev_012-1)/4	;

;	here for new note for range
spf_prc_012a	call	rng_chk			; do range check
		jr	c,.loc1			; okay it's greater
		call	rng_err			; range error
		ret				;
.loc1		push	bc			; save new range value
		call	put_rng			; fetch range byte pointer
		pop	bc			; fetch new range val
		ld	(ix+0),b		; and save
		ret				;

;	here for enter when setting range
spf_prc_012b	ld	a,(type1)		; fetch range numb
		cp	3			;
		jp	z,spf_prc_016		; done low range...set high
		call	put_rng			;
		ld	a,(ix+0)		;
		ld	(tmpval1),a		; save value for next compare
		ld	a,(type1)		;
		inc	a			;
		ld	(type1),a		; save new range no
		jp	spf_012			; process new range
;	here for note value increment
spf_prc_012c	call	put_rng			;
		ld	a,(ix+0)		; fetch current value
		inc	a			;
		call	chk_rng			; save if in range
		ret
;	here for note value decrement
spf_prc_012d	call	put_rng			;
		ld	a,(ix+0)		; fetch current value
		dec	a			;
		call	chk_rng			; save if in range
		ret				;
; Check if the note is in range?
chk_rng		cp	(ix+1)			; check less than next
		jr	z,.loc4			;
		jr	nc,.loc4		;
		ld	b,a			;
		ld	a,(tmpval1)		; fetch prev range value
		cp	b			;
		jr	z,.loc4			;
		jr	nc,.loc4		; out of range
		ld	(ix+0),b		; save new note value for rng
		ret				;
.loc4		call	rng_err			; out range error
		ret
;---------------------------------------------------------------------------
;	Utility Routines used for Range and range offset setting
;---------------------------------------------------------------------------

rng_chk		ex	de,hl			;
		inc	hl			;
		ld	b,(hl)			; fetch new note rng val
		ld	a,(tmpval1)		; value to check against
		cp	b			;
		ret				;

;	Routine to fetch and display range numb and note numb
upd_rng		call	do_rng			; update range number
		call	upd_not			; update the note number
		ret				;

do_rng		ld	a,(type2)		;
		inc	a			;
		call	h_acon			; do dec conv
		ld	ix,screen2+59		;
		ld	(ix+0),c		; save range to screen2
		ret				;

upd_not		call	put_rng			; fetch pointer to current rng
		ld	a,(ix+0)		; fetch value
		call	note_con		; conv note
		ld	ix,screen2+73		;
		ld	(ix+0),a		; save note name
		xor	a			;
		cp	b			; see if sharp ?
		jr	nz,.L2			;
		ld	(ix+1),20h		;
		jr	.L3			;
.L2		ld	(ix+1),SHARP		;
.L3		ld	(ix+2),c		; save octave
		ret				; done

put_rng		call	get_curcnf		; fetch config pointer
		ld	de,c_rng1.		;
		add	ix,de			;
		ld	a,(type1)		;
		ld	e,a			;
		ld	d,0			;
		add	ix,de			; point to current rng value
		ret				; done

rng_err		ld	hl,rng_mes		;
		call	vrt_mes2		;
		call	wrt_vrt2		;
		call	sbeep			;
		ld	b,20			;
		call	lwait			;
		call	clr_s2l1		; clear error msg
		call	wrt_vrt2		;
		ret				; done

rng_mes		defb	LN1CL+10		;
		defb	.lens			;
		defb	"*** Cannot Overlap Ranges ***"
.lens		equ	$-rng_mes-2

;---------------------------------------------------------------------------
;	Set Config option  Top note of  range 4
;
;
;	 ----------------------------------------
;	|                                        |
;	:          Set RNG  4  Top Note    C#3   |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spf_prc_016	call	put_rng			; point to top range byte
		ld	a,(ix+0)		;
		ld	(tmpval1),a		;save prev value
		ld	a,(type1)		;
		inc	a			;
		ld	(type1),a		; save
		call	clr_all2		;
		ld	hl,spf_mnu_016		;
		call	vrt_mes2		;
.loc1		call	upd_not			; update note display
		call	wrt_vrt2		;
;
		ld	hl,spf_ev_016		;
		call	prc_evnts		;
		jr	.loc1			; more...

spf_ev_016	defb	.lens+NCKTYP		;
;
		defb	ENT_P			; enter pressed
		defw	spf_prc_017		; Go to set octave offsets
		defb	B2J			;
;
		defb	MI_NON			; note on
		defw	spf_prc_016a		; Go to set top note rng 4
		defb	B2C			;
;
		defb	WHINC			; inc note if allowed
		defw	spf_prc_016b		; Go to set top note rng 4
		defb	B2C			;
;
		defb	WHDEC			; inc note if allowed
		defw	spf_prc_016d		; Go to set top note rng 4
		defb	B2C			;
;
;
.lens		equ	($-spf_ev_016-1)/4	;

;	here for new range value
spf_prc_016a	call	rng_chk			; see if value allowed
		jr	z,.loc1			; yep
		jr	c,.loc1			;
		call	rng_err			; error
		ret				;
.loc1		push	bc			;
		call	put_rng			;
		pop	bc			;
		ld	(ix+0),b		; save new top note
		ret				;
;	here for inc of note range value
spf_prc_016b	call	put_rng			;
		ld	a,(ix+0)		; fetch prev value
		inc	a			;
spf_prc_016c	cp	7fh			; see if at max
		jr	z,.loc1			; okay
		jr	nc,.loc4		; range error
.loc1		ld	b,a			;
		ld	a,(tmpval1)		; fetch value before
		cp	b			; check greater than
		jr	z,.loc4			;
		jr	nc,.loc4		;
		ld	(ix+0),b		; save new value
		ret				;
.loc4		call	rng_err			;
		ret				;
;	here for note dec
spf_prc_016d	call	put_rng			;
		ld	a,(ix+0)		;
		dec	a			;
		jr	spf_prc_016c		; go check range

;---------------------------------------------------------------------------
;	Set Config option  Range Octave Offsets
;
;
;	 ----------------------------------------
;	|                                        |
;	:      Set RNG  x  Octave Offset  -3     |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spf_prc_017	xor	a			;
		ld	(type2),a		; set range numb
		ld	a,5			;
		ld	(type1),a		; set offset byte
spf_017		call	clr_all2		;
		ld	hl,spf_mnu_017		;
		call	vrt_mes2		;
.loc1		call	dsp_off			; display current offset
		call	wrt_vrt2		;

		ld	hl,spf_ev_017		; local event list
		call	prc_evnts		;
		jr	.loc1			; if returns

spf_ev_017	defb	.lens+NCKTYP		;
;
		defb	ENT_P			; enter pressed
		defw	spf_prc_017c		; Go to set range
		defb	B2J			;
;
		defb	WHINC			; octave offset inc
		defw	spf_prc_017a		; Go to set octave offsets
		defb	B2C			;
;
;
.lens		equ	($-spf_ev_017-1)/4	;

;	here for inc of octave offset
spf_prc_017a	call	put_rng			; fetch value
		ld	a,(ix+0)		;
		cp	60			;
		jr	nz,.loc1		; not at max
		ld	a,-60			; set to min
		ld	(ix+0),a		; save new offset
		ret				;
;	here to find the next value
.loc1		call	conv_oct		; find current octave value
		inc	hl			;
		inc	hl			; point to next value
		ld	a,(hl)			; fetch it
		push	af			;
		call	put_rng			; point to where saved
		pop	af			;
		ld	(ix+0),a		; save new octave offset
		ret				;

;	here if enter pressed
spf_prc_017c	ld	a,(type1)		;
		cp	8			; see if done all
		jr	z,spf_prc_018		; go to set config name
		inc	a			; next octave range to set
		ld	(type1),a		;
		ld	a,(type2)		;
		inc	a			;
		ld	(type2),a		;
		jp	spf_017			; do next ocatve range

;	routine to handle conversion of octave offset to display form
dsp_off		call	do_rng			; dsiplay range numb
		call	conv_oct		; do octave conversion
		ld	a,LN2CL+36		; set cursor pos
		ld	b,2			; count
		call	vrt_str2		; to screen2
		ret				; done
;	routine to search for value entry for octave offset
conv_oct	call	put_rng			;
		ld	e,(ix+0)		;
		ld	d,0			;
		ld	bc,3			; length of 1 entry
		ld	ix,octoff		; point at table
		ld	a,11			; count of entries
.loc1		ld	l,(ix+0)		;
		ld	h,0			; fetch entry val
		or	a			;
		sbc	hl,de			; see if same
		jr	z,.loc2			; found entry
		add	ix,bc			; point to next
		dec	a			;
		jr	nz,.loc1		; more..
		ret				; not found
.loc2		push	ix			;
		pop	hl			;
		inc	hl			; point to string
		ret				; done
;	octave offset value conversion table for display form
octoff		defb	-60			;
		defb	"-5"			;
		defb	-48			;
		defb	"-4"			;
		defb	-36			;
		defb	"-3"			;
		defb	-24			;
		defb	"-2"			;
		defb	-12			;
		defb	"-1"			;
		defb	0			;
		defb	" 0"			;
		defb	12			;
		defb	"+1"			;
		defb	24			;
		defb	"+2"			;
		defb	36			;
		defb	"+3"			;
		defb	48			;
		defb	"+4"			;
		defb	60			;
		defb	"+5"			;
;	end of octave offset table
;---------------------------------------------------------------------------
;	Set Config option  Config Name
;
;
;	 ----------------------------------------
;	|               Set Name                 |
;	:                FRED01                  |
;	 ----------------------------------------
;
;--------------------------------------------------------------------------

spf_prc_018	xor	a			;
		ld	(type1),a		; set processing 1st char
		call	clr_all2		;
		ld	hl,sr_mnu_009b		; set name msg
		call	vrt_mes2		;
		ld	a,(curcnf)		;
		call	get_cfnam		; point to config name
		ld	b,6			;
		ld	a,LN2CL+17		; cursor start for name
		ld	(curcur),a		; set cursor position
		call	vrt_str2		; copy name to screen2
		ld	a,1			;
		ld	(state_cur),a		; set cursor active
spf_018		ld	a,(type1)		;
		ld	ix,screen2+57		;
		ld	e,a			;
		ld	d,0			;
		add	ix,de			; point to char of name
		ld	(tmpnt),ix		;
		call	wrt_vrt2		; update display

.loc1		ld	hl,spf_ev_018		;
		call	prc_evnts		;
		jr	.loc1			; more...

spf_ev_018	defb	.lens+NCKTYP		;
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
		defw	spf_prc_018a		; save name or do next char
		defb	B2J			;
;
.lens		equ	( $-spf_ev_018-1)/4

;	here if enter pressed
spf_prc_018a	ld	a,(type1)		; fetch char of name changing?
		cp	5			; last char ?
		jr	z,.loc1			; finished update of name ?
		inc	a			;
		ld	(type1),a		;
		ld	a,(curcur)		;
		inc	a			;
		ld	(curcur),a		;
		jp	spf_018			; back for next char of name
;	here if finished last name item
.loc1		call	get_curcnf		; point to config
		ld	de,c_nam.		; name offset
		add	ix,de			;
		push	ix			;
		pop	de			; destination
		ld	hl,screen2+57		; source
		ld	bc,6			;
		ldir				; save name to header
		jp	sp_exit			; done

;----------------------------------------------------------------------------
;	TUNE Key functions
;----------------------------------------------------------------------------

spt_prc_001	call_bank	tun_ini,2		; display tune
.loc1		ld	hl,spt_ev_001		; local evnt list
		call	prc_evnts		;
		jr	.loc1			;
;	local event list
spt_ev_001	defb	.lens			;
		defw	tun_ckp			; ctrl key pressed
		defb	B2C			;
;
		defw	0			; no ctrl key release
		defb	B2J			;
;
		defb	MI_NON			; midi note on
		defw	tun_non			;
		defb	B2C			;
;
; !PK!		defb	RE_P			; record edit pressed
;		defw	spt_prc_002		; exit
;		defb	B2J			;
;
		defb	PLY_P			; play pressed exit
		defw	spt_prc_002		;
		defb	B2J			;
;
		defb	ENT_P			; Ditto ENTER pressed !PK!
		defw	spt_prc_002		;
		defb	B2J			;
;
.lens		equ	($-spt_ev_001-7)/4	;
;
;	here to exit from tune mode
spt_prc_002	call	tun_kill		; restore normal stop play
		jp	sp_exit			; done with tune......

;--------------------------------------------------------------------------
;	EXIT FROM STOP PLAY MODE
;--------------------------------------------------------------------------

; NB: bank_res write-protects memory, so call it only after the stop record
;     exit has been ruled out.

sp_exit		ld	a,(modeno)		; fetch mode number
		and	03h			; mask perf mode
		cp	2			;
		jp	z,sr_prc_009g		; stop record exit
;
		call	bank_res		; restore the memory bank
		call_bank	urk,1			; universal reset
		call	alleds			; Update all LED states !PK!
.loc1		ret				; back to main stop play


; * PK 11/12/87. bank_res re-written.  See below for old version
;   This attempts to make 100% sure that membnk/memima/LED/etc all agree.
;   However it may not always restore the original bank as some of the above
;   functions affect membnk (eg calls to selinl & selcart).
;   Note: Memory is always write-DISABLED on returning to SP mode regardless
;   of wrpkey.

bank_res	ld	a,(memima)
		and	11111100B		 ; Internal, write disabled
		ld	(memima),a
		out	(memcon),a
;
		ld	a,(membnk)		; Get internal value of membnk
		or	a			; Which is true bank?
		jr	z,.int			; If = 0 then internal
;
		call	chkcart			; cart present?
		jr	c,.int			; If not, select internal
;
; Do full cart select
		call	selcart
		ret
;
; Do full internal select
.int		call	selinl
		ret


;	Reset the bank and  write protect state on exit from stop play
;bank_res	ld	a,(membnk)		;
;		bit	0,a			;
;		ld	a,(memima)		;
;		jr	nz,$loc1		; set cart
;		res	1,a			; set internal mem
;		jr	$loc2			;
;$loc1		set	1,a			; set cart
;$loc2		ld	(memima),a		; save new ram bank setting
;		ld	a,(wrpkey)		; fetch write protect state
;		or	a			;
;		ld	a,(memima)		;
;		jr	nz,$loc3		; protect set
;		set	0,a			; set write enable
;		jr	$loc4			;
;$loc3		res	0,a			; set write protect
;$loc4		ld	(memima),a		; save new state
;		out	(memcon),a		; update hardware
;		ret				;

;--------------------------------------------------------------------------
;	Setup a menu and display it
;--------------------------------------------------------------------------

set_mnu		ld	(mnupnt),hl		; save descriptor
		call	fet_mnup		; point to current option descr
		ld	a,(ix+0)		; fetch curs pos for option
		ld	(curcur),a		; save as current cursor pos
		call	cursor_b		; set curs to block
		call	wrt_vrt2		; screen2 to display
		ret				;

;--------------------------------------------------------------------------
;	Stop Play MENU Event list
;--------------------------------------------------------------------------

mnuev		defb	.lens+NCKTYP		; length of list
;
		defb	WHINC			; wheel forward
		defw	mnu_whlf		; process forward selection
		defb	B2C			;
;
		defb	WHDEC			; wheel backward
		defw	mnu_whlb		; process backward selection
		defb	B2C			;
;
		defb	ENT_P			; enter pressed
		defw	mnu_enter		; handle enter process invoke
		defb	B2C			;
;
.lens		equ	($ - mnuev - 1) / 4
;
;--------------------------------------------------------------------------
;	Stop Play GENERAL Events list
;--------------------------------------------------------------------------

gen_spev	defb	.lens+NCKTYP		; length of list
;
		defb	CARTNP			; cartridge not present
		defw	cartnp		 	; start of commands
		defb	B1J			;
;
		defb	PLY_P			; play key
		defw	sp_exit 		; main stop play
		defb	B2J			;
;
		defb	RE_P			; record edit key
		defw	sp_exit 		; main stop play
		defb	B2J			;
;
.lens		equ	( $- gen_spev - 1) /4
;
;---------------------------------------------------------------------------
;	Routine to handle local and general events dispatch
;
;	In:	hl ->	local event table
;
;---------------------------------------------------------------------------

prc_evnts	ld	(des_val),hl		; save descriptor pointer
.loc1		call	getibev			; fetch event
		jr	c,.loc1			; wait for event
		ex	de,hl			;
		ld	hl,(des_val)		;
		call	groutev			; see if local event
		jr	c,.loc2			; no...see if general event
		jr	.loc4			; dispatch local event
.loc2		ld	hl,gen_spev		;
		call	groutev			; general event ?
		jr	c,.loc1			; nope...so wait for
.loc4		ld	(jmpval),hl		; save addr process
		bit	0,b			; jmp or call ?
		jr	z,.loc5			; it's a call
		pop	hl			; flush stack for jmp
		ld	hl,(jmpval)		;
.loc5		dspev_bank				; disapatch
		ret				; if call
;---------------------------------------------------------------------------
;	Set up the processing of "Select type menu's"
;	In: hl	->	1st line msg
;	    de	->	2nd line msg
;	    bc	->	event desriptor
;	    a	=	initial option to select
; NOTE: This proceedure is always invoked by an un conditional jump
;---------------------------------------------------------------------------

prc_menu	push	af			; save init option
		push	bc			; save event descriptor
		call	clr_all2		; clear screen2
		call	vrt_mes2		; line 1 msg
		ex	de,hl			;
		call	vrt_mes2		; line 2 msg
		ld	a,1			;
		ld	(state_cur),a		; cursor on
		pop	hl			; restore event descriptor
		pop	af			;
		ld	(mnuopt),a		;
		call	set_mnu			; set up the menu
		jp	prc_mnu_sp		; process stop play menu

;---------------------------------------------------------------------------
;	Branch processor called from all menu handlers that
;	only consist of an item choice
;	The routine will invoke the process for any valid events
;---------------------------------------------------------------------------

prc_mnu_sp	equ	$
		ld	a,8			; set wheel scale factor
		call	setwhsf			;
.loc1		call	getibev			; any events
		jr	c,.loc1			; no try again...
;
		ex	de,hl			; de points to event
		ld	hl,mnuev		; menu event list
		call	groutev			; vaild menu event ?
		jr	c,.loc2			; no see if general event
		dspev_bank				; dispatch the menu event
		jr	c,.loc1			; no dispatch needed
		ld	b,B2J			; set branch bank 2
		dspev_bank				; enter pressed in choice menu
		jr	.loc1			; more....if returns
;	here to check if a general stop play event
.loc2		ld	a,(modeno)		; fetch mode number
		cp	2			; see if stop record
		jr	z,.loc3			; set stop rec general ev
		ld	hl,gen_spev		; valid general event list
		jr	.loc4			;
.loc3		ld	hl,gen_srev		; stop record event list
.loc4		call	groutev			; check if valid event
		jr	c,.loc1			; no ...wait for valid event
		dspev_bank				; dispatch event
		jr	.loc1			; more...if returns !!
;
;--------------------------------------------------------------------------
;	Display Sequence no and name
;--------------------------------------------------------------------------

seq_dsp		call	get_sqnam		; point to seqs name
		call	dspit			; display name etc
		ret

;-------------------------------------------------------------------------
;	Dsiplay Performance no and name
;-------------------------------------------------------------------------

per_dsp		call	get_pfnam		; point to perfs name
		call	dspit			; dsiplay name etc
		ret
;-------------------------------------------------------------------------
;	Common name display routine
;-------------------------------------------------------------------------

dspit		ld	ix,screen2+62		;
		ld	b,6			; char count
.loc1		ld	a,(hl)			; fetch char of name
		and	07fh			;
		inc	hl			;
		ld	(ix+0),a		;
		inc	ix			;
		djnz	.loc1			; more....

		ld	a,LN2CL+15		;
		ld	(curcur),a		; save new cursor pos

		ld	a,(tmpval)		; fetch seq no
		inc	a			; conv to user no
		call	h_acon			; conv to ascii dec
		ld	ix,screen2+54		;
		ld	(ix+0),b		; ms seq  no
		ld	(ix+1),c		; ls seq no
		call	wrt_vrt2		; update display
		ret

;--------------------------------------------------------------------------
;	Display config no and name
;--------------------------------------------------------------------------

cnf_dsp		call	get_cfnam		; point to configs name
		call	dspit			; display name etc
		ret				;

		ld	ix,screen2+62		;
		ld	b,6			; char count
.loc1		ld	a,(hl)			; fetch char of name
		and	07fh			;
		inc	hl			;
		ld	(ix+0),a		;
		inc	ix			;
		djnz	.loc1			; more....

		ld	a,LN2CL+13		;
		ld	(curcur),a		; save new cursor pos

		ld	a,(tmpval)		; fetch config no
		inc	a			; conv to user no
		call	h_acon			; conv to ascii dec
		ld	ix,screen2+52		;
		ld	(ix+0),b		; ms cnfg no
		ld	(ix+1),c		; ls cnfg no
		call	wrt_vrt2		; update display
		ret

;---------------------------------------------------------------------------
;	Copy operations Source and Destination bank select routines
;	type1	bit 0 ( 0= int, 1=cart) for source bank
;	type1	bit 1 ( 0= int, 1=cart) for destination bank
;---------------------------------------------------------------------------

src_mem		push	af			;
		ld	a,(type1)		; fetch src bank setting ?
		bit	0,a			;
mem_com		ld	a,(memima)		; fetch current banking state
		jr	nz,.loc1		; set int bank
		res	1,a			;
		jr	.loc2			;
.loc1		set	1,a			; set cart
.loc2		set	0,a			; set write enable
		ld	(memima),a		; save new state
		out	(memcon),a		; set up bank latch
		pop	af			;
		ret				;

dst_mem		push	af			;
		ld	a,(type1)		; fetch requested bank setting
		bit	1,a			; check destination setting
		jr	mem_com			;  do common bit
;---------------------------------------------------------------------------
;	Routine to perform a copy function the handling of Source and
;	Destination bank selection in processed automatically
;	In	hl = src pointer
;		de = dst pointer
;		bc = byte count
;---------------------------------------------------------------------------

do_copy		call	src_mem			; select source bank
		ld	a,(hl)			; fetch byte to copy
		call	dst_mem			; select destination bank
		ex	de,hl			;
		ld	(hl),a			; copy the byte
		ex	de,hl			;
		inc	hl			; bump pointers
		inc	de			;
		dec	bc			;
		ld	a,b			;
		or	c			; see if count = 0
		jr	nz,do_copy		; more...
		ret				;

;----------------------------------------------------------------------------
;	Try and enable for write
;	If cannot then back to stop play
;----------------------------------------------------------------------------

gwren		call	wren			; enable write
		ret	z			;
		ret	nc			; done it
;	here if couldnt set write enable
		pop	hl			;
		jp	sp_exit			; exit from functions

;----------------------------------------------------------------------------
;	Routine for fetching the current track config pointer
;----------------------------------------------------------------------------

fet_cnf		ld	a,(curtrk)		;
		call	get_ctrk		; fetch track data
		ret				;

set_opt		jr	z,.loc1			; go set option 1
		ld	a,OPT2			;
		ret				;
.loc1		ld	a,OPT1			;
		ret				;

;-----------------------------------------------------------------------------
;	Subroutines used by seq and perf copy commands
;-----------------------------------------------------------------------------

sub2		ld	e,(ix+0)		; dest ls start
		ld	d,(ix+1)		; dest ms start
		ld	l,(ix+4)		; dest seq +1 start
		ld	h,(ix+5)		; dest seq +1 start
		or	a			;
		sbc	hl,de			; calc free space
		ret				;

sub3		ld	e,(ix+0)		; src ls start
		ld	d,(ix+1)		; src ms start
		ld	l,(ix+2)		; src ls end
		ld	h,(ix+3)		; src ms end
		or	a			;
		sbc	hl,de			; calc free space
		ex	de,hl			; src len in de
		ret				;
