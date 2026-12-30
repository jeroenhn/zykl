;*****************************************************************************
;	MPS X1 Source Code.		Copyright ZYKLUS Ltd 1987
;*****************************************************************************
;
;	Module:	SRPRC
;
;*****************************************************************************
;	GM	13/06/87
;*****************************************************************************
;
;	Description
;
;	This module contains all of the Sequence Stop/Record Edit functions
;	and some functions used by performance stop/record edit.
;	The background functions are contained in module SRFUNC
;
;****************************************************************************
;
;	Global Definitions
;
;***************************************************************************
;
;	!!!!! Make these external now!!!!!
;
; global	sr_cky_prs, sr_ent_prs, sr_ent_rel
; global	sr_whf_001, sr_whb_001, sr_not_on, sr_not_off, sr_sld_prs
; global	sr_sld_rel, sr_mov_prs, sr_mov_rel, sr_del_prs
; global	events_d, sn_dsp, get_reltim, get_sostim, do_replace
; global	sr_sng_ptr, sr_sng_str, sr_sng_cnt, up_seqp, sr_ctm_upd
; global	sr_mid_ev, sr_gat_on, sr_gat_of, sr_prs_cky
; global	sr_tmp_prs, sr_tmp_rel, sr_fot_on, sr_fot_of, sr_tp_low
; global	sr_tp_hgh, sr_cnf_sp, sec_delete, get_iet, get_prev, iet_upd
; global	timb_set, nxt_start, get_nxt, chk_curtim, fet_prev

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
;	gmutil External Definitions
;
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
; extern	val2tim, val2val, delete_sdu, insert_sdu, othr_con, doscan
; extern	calcmsp, sr2rr_s, psr2prr_s, psr2prr, ungibev, do_delete
; extern	psr_prc_001, sr_prc_009g, dmpnb_m, sr_prc_001
; extern	get_index, get_nxtidx, up_tim, upd_srdsp, stub?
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
; extern	disstr, dwdis, cwdis, wrglob, fkill_p
; extern	chkcart, selinl, selcart, sbeep, lwait, urst, wren, wrprot
; extern	incct, decct, ixpst, scan_m, run_m, scan_p
; extern	setcled, nulcpt, putmobe, ctrans, setpst, cledof, cledon
; extern	cledfl, surst, setwhsf, sr2rr, cmpsost, cmpeost
; extern	rstn_p, lng2st, setact, ininb_p
;
;	gmram externals ( my vram)
;
; extern	state_cur, mnuopt, mnupnt, screen1, screen2, curcur
; extern	sdulen, tmpseq, tmpend, tmpst, pnt_cnf, curtrk
; extern	notebuf, type1, type2, start_sec, end_sec
; extern	quotient, remaind, divisor, result, numval, sdu_free
; extern	num_bt, frc_bt, bar_len, base_stp, stp_len, not_len
; extern	sr_status1, sr_status2, ad_rslt, sb_rslt, endtim, cur_iet
; extern	prv_iet, tmpev, tmpev1, curev, tmpbuf, evcnt, evst, evend
; extern	evdsp_s, evdsp_e, evbuf, cevtim, tmpnxt, notcnt, othrbuf
; extern	notbuf, tmpval, tmpval1, maxnot, mobev, nxttim, lock_wnd
; extern	numcur, num_val, bt_res, jmpval, tmpcur, tmpnt, tmpdif
; extern	maxcnt, balcnt, lnbuf, whact, lncnt, reltim, not_fnd
; extern	tmptim, adreslt, old_end, ins_st, ins_end, new_st, new_end
; extern	sostim., pit., scra_tim, scra_end, scnep, scnet, sospt.
;
;
;	NVRAM definitions
;
; extern	curcnf, cnfigs, sqhdrs, pfhdrs, sixtab, pixtab
; extern	verif, seqs
; extern	curtim, curtimb, modeno
; extern	wrpkey, membnk, cksrce, icppqn, ocppqn, gdfmsk, ancpmsk
; extern	mtctl, perlen, qlev, curtem, nxtem, nxcnf, curprf, curtp
; extern	memima, reeosfg, ends
;
;	Note !!! these to be added to nvram!!!!!
;
; extern	curseq, open_lenp, open_state
;

; extern	state., plfg., nep., net., rmode., sqno.

jpto_srprc	equ	8000h


CURBNK	=	1			; Bank 1


;***************************************************************************
;
;	MIDI SONG POINTER HANDLERS
;
;***************************************************************************

;	here for midi song pointer, adjusts curtim to song time x 16
sr_sng_ptr	call_bank	calcmsp,1		; calc new curtim
		ld	ix,curtim		;
		ld	(ix+0),l		; update curtim
		ld	(ix+1),h		;
		ld	(ix+2),a		;
		call	chk_curtim		; not allowed past eostim
		ret				;

;	here for midi start command
sr_sng_str	ld	a,(modeno)		; seq or perf ?
		bit	2,a			;
		jr	nz,.loc1		; perf
		jp_bank	sr2rr_s,1		; start run play time = 0
.loc1		jp_bank	psr2prr_s,1		; start perf run play time = 0

;	here for midi continue command
sr_sng_cnt	ld	a,(modeno)		; seq or perf ?
		bit	2,a			;
		jr	nz,.loc1		; perf
		jp_bank	sr2rr,1			; cont run play at curtim
.loc1		jp_bank	psr2prr,1		; cont perf run play at curtim


;***************************************************************************
;
;	WHEEL FORWARD HANDLERS
;
;***************************************************************************

;	Top Level Wheel Forward State Handler

sr_whf_001	call	strip_whl		; flush further wheel events
		ld	a,(sr_status1)		; current status
;!!!!!!temp change to 7ch sholud be fch for simultaneous events
		and	07ch			; remove note and step flags
;	note buffer active ?
		bit	2,a			;
		jp	nz,sr_whf_002		; note buffer active
;	slide key held ?
		bit	3,a			;
		jp	nz,sr_whf_005		; slide held
;	move key held ?
		bit	4,a			;
		jp	nz,sr_whf_006		; move held
;	step held ?
;		bit	5,a			;
;		jp	nz,sr_whf_003		; step held
;	enter held ?
		bit	6,a			;
		jp	nz,sr_whf_004		; enter held
;	simultaneous events active
		bit	7,a			;
		jp	nz,sr_whf_007		; simultaneous events
;	see if the step key held
		in	a,(keybk2)		; fetch key bank
		bit	stp#,a			; step held
		jp	z,sr_whf_003		; wheel forward step held
;	see if Tempo held
		ld	a,(sr_status2)		;
		bit	5,a			; test tempo held
		jp	nz,sr_tmp_inc		; go add inc tempo event
;	normal wheel forward event
		ld	a,(reeosfg)		; see if at end ?
		or	a			;
		ret	nz			; at end so no further
		di				;
		call	incct			; inc curtim
		ei				;

;--------------------------------------------------------------------------
;	Wheel Forward		Note buffer active and Step held states
;--------------------------------------------------------------------------

sr_whf_002	ret				; nothing at present

;	Step Held State

sr_whf_003	call	get_endt		; calc the end time of seq/perf
		ld	hl,curtim		; point to current time
		ld	de,(bar_len)		; current bar length
		ld	a,1			; state to copy curtim->ad_rslt
		call	ad_24_16		; calc new curtim
		ld	hl,endtim		; end of seq/perf time
		ld	de,ad_rslt		; new curtim ?
		call	cmp_24			; new curtim > endtim ?
		jr	c,.loc2			; past end time
;	here to uppdate curtim
		ld	hl,ad_rslt		; new curtim
.loc1		call	val2tim			; update curtim
		ret				; back main process
.loc2		ld	hl,endtim		; set to end time
		jr	.loc1			;
;---------------------------------------------------------------------------
;	Wheel Forward		Enter key held state
;---------------------------------------------------------------------------

sr_whf_004	ld	a,(sr_status2)		;
		bit	6,a			; see if first press
		jr	z,.loc0			; no so continue
		res	6,a			; clear first press
		ld	(sr_status2),a		;
		call	evt_find		; find event time
		jr	z,.loc0			; on event so continue
		call	set_evt			; set curtim = cevtim
		ret				; done....

.loc0		ld	hl,(curev)		;
		ld	a,EOS			;
		cp	(hl)			; curev = end of seq
		jr	z,.loc1			; yes so finished
		ex	de,hl			;
		call	get_iet			; de = iet of current event
		push	af			;
		xor	a			;
		or	d			; iet = 0 ?
		or	e			;
		jp	z,sr_whf_007a		; process as simultaneous ev
.loca		pop	af			;
		ld	hl,curtim		;
		xor	a			; trans state
		call	ad_24_16		; calc new curtim
		ld	hl,ad_rslt		; new curtim
		call	val2tim			; update curtim
.loc1		ret				;

;--------------------------------------------------------------------------
;	Wheel Forward		Slide Held State
;
;	Causes the current event to move forward in time.
;	If the time of the prev events iet becomes a 16 bit value
;	then a time extender sdu is inserted and the current event
;	pointer is updated.
;	The routine also inc's the value of curtim
;--------------------------------------------------------------------------

sr_whf_005	ld	hl,(curev)		;
		call	inc_prev		; inc the previous event
;	update the value of curtim
.loc1		call	incct			;
		call	attach			; keep cursor attached curev
		ret				; back to main process

;--------------------------------------------------------------------------
;	Wheel Forward		Move Key Held State
;
;	Causes the current event to move forward in time . The current
;	events iet is decremented so that no time is added to the seq/perf.
;	If the time of the previous events iet becomes a 16 bit value then
;	a time extendersdu is added and the current event pointer updated.
;
;	If the current event is EOS then it's time cannot be adjusted and
;	move becomes equivalent to a slide operation ( time is added)
;
;	If the current events iet =0 the event is moved past the next event
;	and the 2 events are swapped. The iet of the new prev event will
;	be +1 and the iet of current event will be iet - 1.
;--------------------------------------------------------------------------

sr_whf_006	ld	de,(curev)		; fetch current event
		call	get_iet			; fetch iet of curent ev
		ld	a,d			;
		or	e			; iet = 0 ?
		jr	z,.loc3			; so swap curev & nxtev
;	curev iet not 0, or is EOS
.loc		ld	hl,(curev)		; fetch current ev pnt
		call	inc_prev		; inc prev event iet
;	test if dec of curev iet required ?
.loc1		ld	hl,(curev)		;
		ld	a,EOS			;
		cp	(hl)			; End of seq/perf ?
		jr	z,.loc2a		; yes
;	dec of curev required
.loc2		ld	de,(curev)		;
		ld	(tmpev),de		;
		call	get_iet			; fetch iet to dec
		call	iet_dec			; dec iet of the event
.loc2a		call	incct			; inc curtim
		call	attach			; attach cursor to curev
		ret				; back to main process
;	Here to swap the curev and nxtev as curev iet = 0
.loc3		ld	hl,(curev)		;
		ld	a,EOS			;
		cp	(hl)			;
		jr	z,.loc			; just inc prev = slide func
		call	sbeep
		ret				; SWAP NOT ALLOWED
;
;	Following section dummied for now move doesn't allow event swap
;		ex	de,hl			;
;		call	get_iet			;
;		ld	b,a			; count of sdu's to nxt event
;		ld	a,(sdulen)		;
;		ld	c,a			;
;		xor	a			;
;$loc4		add	a,c			;
;		djnz	$loc4			; calc bytes to nextevent
;		ld	d,0			;
;		ld	e,a			;
;		ld	hl,(curev)		;
;		ld	(tmpev),hl		;
;		add	hl,de			; nxt pnt
;		ld	(tmpev1),hl		;
;		call	swp_ev			; swap events
;		ret	c			; no swap back to main
;		ld	hl,(tmpev1)		;
;		ld	(curev),hl		; save new curev pnt
;		jp	sr_whf_006		; no do inc prev, dec curev

;---------------------------------------------------------------------------
;	Wheel Forward 		Simultaneous Event Handler
;---------------------------------------------------------------------------

sr_whf_007	ld	hl,(curev)		; current event
;		ld	a,EOS			;
;		cp	(hl)			; End of seq/perf ?
;		ret	z			; yes so exit
;
;		ex	de,hl			;
;		call	get_iet			; event time to nxt
;		push	af			; save a = sdu count for event
;		ld	a,d			;
;		or	e			;
;		jr	z,sr_whf_007a		; iet = 0
;	iet not 0
;		pop	af			;
;		di				;
;		call	incct			; inc curtim
;		ei				;
;		ret			; back to main process
;	iet = 0 , simultaneous events
sr_whf_007a	pop	af			; sdu count
		ld	hl,(curev)		;
		call	get_nxt			; pnt nxt event
		ld	(curev),hl		; make current
; New Cursor Handling 16/11/87
.loc1		ld	a,(evcnt)		;
		cp	8			;
		jr	z,.loc3			; equal to 8
		jr	c,.loc3			; less than 8
		ld	a,(curcur)		;
		cp	LN1CL+37		; see if at end buffer
		jr	z,.loc2			; yep
		ret	nc			; cannot be greater
		jr	.loc3			; less than handle as normal
;	here if equal to max cursor, see if can move display window forward?
.loc2		ld	de,(evdsp_e)		; fetch current window end
		inc	de			;
		ld	hl,(evend)		;
		or	a			;
		sbc	hl,de			; check not greater than
		ret	c			; cannot be greater
;	Here if display window can move forward
		ld	(evdsp_e),de		; update end window
		ld	hl,(evdsp_s)		;
		inc	hl			;
		ld	(evdsp_s),hl		; save new start window
		call	conv_ev			; update the display events
		call	wrt_vrt1		; write to display
		ret				; done
;	here if just normal cursor move forward
.loc3		ld	a,(curcur)		;
		ld	b,2			;
		add	a,b			; calc new position
		cp	LN1CL+37		; see if at max
		jr	z,.loc3a		;
		ret	nc			; cannot be greater
.loc3a		ld	(curcur),a		; save new cursor pos
		call	cwdis			; change cursor on screen
		ret				; done....
; OlD HANDLING MAY BE REMOVED LATER 16/11/87
;		ld	a,(hl)			; fetch id
;		call	find_ev			; find new current ev
;		jr	c,$loc1			; not found
;	the new curev is in the display window a = cursor pos
;		ld	(curcur),a		; save new cursor pos
;		call	cwdis			; update cursor on display
;		ret				; back to main process
;	event not in the window, search to end of display buff to find
;$loc1		ld	a,(evcnt)		;
;		cp	8			;
;		ret	z			; not present
;		ret	c			;
;		ld	hl,(evend)		; end of event buffer
;		ld	de,(evdsp_e)		; end of current display wind
;		or	a			;
;		sbc	hl,de			;
;		ret	z			; back to main process
;		ret	c			;
;	find the event
;		ld	b,l			; count of events to check
;		ld	hl,(evdsp_e)		;
;		ld	ix,(curev)		;
;		ld	a,(ix+0)		; event id to find
;$loc2		cp	(hl)			;
;		jr	z,$loc3			; found event
;		inc	hl			;
;		djnz	$loc2			; more....
;		ret				; not found
;	event found calc new window
;$loc3		inc	hl			;
;		ld	(evdsp_e),hl		; new end of window
;		ld	de,8			;
;		or	a			;
;		sbc	hl,de			; calc start of window
;		ld	(evdsp_s),hl		; save start
;		call	conv_ev			; conv events to display form
;		ld	a,LN1CL+36		; cursor on last ev
;		ld	(curcur),a		; new cursor pos
;		call	wrt_vrt1		; update display
;		ret				; back to main process

;***************************************************************************
;
;	WHEEL BACKWARD HANDLERS
;
;***************************************************************************

;	Top Level Wheel Backward State Handler

sr_whb_001	call	strip_whl		; flush further wheel events
		ld	a,(sr_status1)		; current status
; !!!!temp change to 7c should be fch for simul event handling!!!!
		and	07ch			; remove note and step flags
;	note buffer active ?
		bit	2,a			;
		jp	nz,sr_whb_002		; note buffer active
;	slide key held ?
		bit	3,a			;
		jp	nz,sr_whb_005		; slide held
;	move key held ?
		bit	4,a			;
		jp	nz,sr_whb_006		; move held
;	removed step test, now read keybank direct 31/8/87
;	step held ?
;		bit	5,a			;
;		jp	nz,sr_whb_003		; step held
;	enter held ?
		bit	6,a			;
		jp	nz,sr_whb_004		; enter held
;	simultaneous events active
		bit	7,a			;
		jp	nz,sr_whb_007		; simultaneous events
;	see if the step key held
		in	a,(keybk2)		; fetch key bank
		bit	stp#,a			; step held
		jp	z,sr_whb_003		; wheel forward step held
;	see if Tempo held
		ld	a,(sr_status2)		;
		bit	5,a			; test tempo held
		jp	nz,sr_tmp_dec		; go add dec tempo event

;	normal wheel forward event
		di				;
		call	decct			; dec curtim
		ei				;
		ld	a,(curtrk)		;
		call	ixpst			;
		call_bank	cmpsost,1		; at start of seq ?
		ret	nc			; okay to dec
		di				;
		call	incct			; inc back curtim
		ei				;
		ret				; back.... main process

;---------------------------------------------------------------------------
;	Wheel Backwards		Note buffer active, Step Held state
;---------------------------------------------------------------------------

sr_whb_002	ret				; back main at present

;	Step held state
sr_whb_003	ld	hl,curtim		; current time
		ld	de,(bar_len)		; current bar length
		ld	a,1			; the answer to sb_rslt
		call	sb_24_16		; calc new curtim
		push	af			; save flag
		call	get_sostim		; fetch sostim pointer
		ex	de,hl			;
		pop	af			;
		push	de			;
		jr	c,.loc0			; curtim < barlen, make sostim
		ld	hl,sb_rslt		;
		call	cmp_24			; see if less than sostim ?
.loc0		pop	hl			; fetch sostim pointer
		jr	z,.loc1			; -ve result
		jr	c,.loc1			; - ve result
		ld	hl,sb_rslt		; set curtim to result
.loc1		call	val2tim			; update curtim
		ret				; back to main process


;--------------------------------------------------------------------------
;	Wheel Backwards		Enter Held State
;--------------------------------------------------------------------------

sr_whb_004	ld	a,(sr_status2)		;
		bit	6,a			; see if first press
		jr	z,.loc0			; no so continue
		res	6,a			; clear first press
		ld	(sr_status2),a		;
		call	evt_find		; find event time
		jr	z,.loc0			; on event so continue
		call	set_evt			; set curtim = cevtim
		ret				; done....

.loc0		ld	hl,(curev)		;
		ld	a,(hl)			;
		cp	SOS			; at start seq ?
		ret	z			; then back to main process
		call	get_prev		; fetch prev event
		ld	(tmpev),de		; save new current event
		call	get_iet			; de = iet of new cur event
		ld	a,d			;
		or	e			;
		jp	z,sr_whb_007a		; simultaneous event
		ld	de,(tmpev)		; fetch new curev
		ld	(curev),de		;
		call	find_evt		; calc event time
		ld	hl,cevtim		;
		call	val2tim			; update curtim
		ret				; back to main process

;--------------------------------------------------------------------------
;	Wheel Backwards		Slide Held State
;
;	Causes the current event to move back in time.
;	If the time of the prev events iet = 0 then nothing happens
;	The routine will dec the value of curtim
;--------------------------------------------------------------------------

sr_whb_005	ld	hl,(curev)		;
		ld	a,(hl)			; event id
		cp	SOS			; curev = SOS
		ret	z			; yeah so back to main process
		call	get_prev		; pnt prev event
		ld	(tmpev),de		;save event pointer
		call	get_iet			; iet of prev
		push	af			; save sdu count
		ld	a,d			;
		or	e			;
		jr	nz,.loc1		; iet not 0
		pop	af			;
		call	sbeep			; error
		ret				; back to main process
;	iet of prev not = 0
.loc1		pop	af			;
		call	iet_dec			; dec iet of event
		or	a			;
		jr	z,.loc2			; no iet extender deleted
		call	new_curev		; adjust curev as ietexn gone
;	Adjust value of curtim
.loc2		di				;
		call	decct			; dec curtim
		ei				;
		call	attach			; attach cursor to curev
		ret				; back to main process

;--------------------------------------------------------------------------
;	Wheel Backwards		Move Key Held State
;
;	Causes the current event to move back in time
;	The prev events iet is dec'd and the current events iet inc'd
;	so that no time is added.
;	If the time of the current events iet becomes a 16 bit value
;	then a new time extender is inserted
;
;	If the prev events iet = 0 then a swap of events is made
;--------------------------------------------------------------------------

sr_whb_006	ld	hl,(curev)		;
		ld	a,(hl)			; curev event id
		cp	SOS			; start of seq/perf ?
		ret	z			; back to main process
		call	get_prev		; pnt to prev
		call	get_iet			; time of prev iet
		ld	a,d			;
		or	e			;
		jr	z,.loc2			; iet = 0, swap prev & curev
; 	iet not 0
		ld	de,(curev)		;
		ld	(tmpev),de		;
		call	get_iet			; iet of curev
		call	iet_inc			; inc curev iet
;	now perform dec of prev iet
		ld	hl,(curev)		;
		call	get_prev		; pnt to prev
		ld	(tmpev),de		;
		push	af			;
		call	get_iet			;
		pop	af			;
		call	iet_dec			; dec prev iet
		or	a			;
		jr	z,.loc1			; extender not removed
;	adjust curev pnt if extender removed
		call	new_curev		; adjust curev ietexn removed
;	now adjust curtim
.loc1		ld	ix,curtim		;
		ld	a,(ix+0)		;
		or	(ix+1)			;
		or	(ix+2)			;
		ret	z			; back to main
		di				;
		call	decct			; dec curtim
		ei				;
		call	attach			; attach cursor to curev
		ret				; back to main process
;	iet of prev = 0, so cannot move backwards
.loc2		call	sbeep			; error
		ret				; SWAP NOT ALLOWED
;
;	Following section dummied for now move doesn't allow event swap
;;	allowed to swap events
;		ld	(tmpev),hl		; save prev
;		ld	hl,(curev)		;
;		ld	(tmpev1),hl		; save curev
;		call	swp_ev			; swap prev and curev
;		ret	c			; couldn't swap
;		ld	hl,(tmpev)		;
;		ld	(curev),hl		; make curev
;		jp	sr_whb_006		; try move again

;-------------------------------------------------------------------------
;	Wheel Backwards		Simultaneous Events State
;-------------------------------------------------------------------------

sr_whb_007	ld	hl,(curev)		; current event
;		ld	a,SOS			;
;		cp	(hl)			; start seq/perf ?
;		ret	z			; yes.. so back to main

;		call	get_prev		; fetch prev event
;		call	get_iet			; prev iet
;		ld	a,d			;
;		or	e			;
;		jr	z,sr_whb_007a		; simulataneous events
;	the iet of prev event not 0
;		ld	ix,curtim		;
;		ld	a,(ix+0)		;
;		or	(ix+1)			;
;		or	(ix+2)			;
;		ret	z			; curtim = 0, back to main
;		di				;
;		call	decct			; dec curtim
;		ei				;
;		ret				; back to main process
;	Simultaneous events iet = 0
sr_whb_007a	ld	hl,(curev)		;
		call	get_prev		;
		ex	de,hl			;
		ld	(curev),hl		; new curev
;	New enter wheel simultaneous event handling
.loc1		ld	a,(evcnt)		;
		cp	8			;
		jr	z,.loc3			; equal to 8
		jr	c,.loc3			; less than 8
		ld	a,(curcur)		;
		cp	LN1CL+23		; at min position
		jr	z,.loc2			; equal see if at start evbuf?
		ret	c			; less than not allowed
		jr	.loc3			; treat as normal
;	here if equal to min cursor , see if can move window back
.loc2		ld	de,(evdsp_s)		; fetch window start
		dec	de			;
		ld	hl,evbuf		; start of event buffer
		or	a			;
		sbc	hl,de			; check
		jr	z,.loc2a		; equal
		ret	nc			; less than not allowed
;	here if display window can move backwards
.loc2a		ld	(evdsp_s),de		; save new start window
		ld	hl,(evdsp_e)		; fetch end
		dec	hl			;
		ld	(evdsp_e),hl		; save new end window
		call	conv_ev			; new window events to screen1
		call	wrt_vrt1		; update the display
		ret				; done
;	here for normal backward cursor move
.loc3		ld	a,(curcur)		;
		ld	b,2			;
		sub	b			; calc new cursor
		cp	LN1CL+23		; see if less than min ?
		ret	c			; done not allowed
		ld	(curcur),a		; save new cursor pos
		call	cwdis			; uopdate display cursor
		ret				; done.....

;	OLD HANDLING for Simul enter wheeling MAY REMOVE LATER 16/11/87
;		ld	a,(hl)			; fetch event id
;		call	find_ev			; event in display window ?
;		jr	c,$loc1			; no
;	event in window a = cursor position
;		ld	(curcur),a		; save cursor pos
;		call	cwdis			; uopdate cursor to display
;		ret				; back to main process
;	is event in the event buffer ?
;$loc1		ld	a,(evcnt)		;
;		cp	8			;
;		ret	z			; not in buffer..error
;		ret	c			;
;	more events to check at start of event buffer
;		ld	de,evbuf		; start of event buffer
;		ld	hl,(evdsp_s)		; start display window
;		or	a			; clear carry
;		sbc	hl,de			; count of events to search
;		ret	z			; error
;		ret	c			;
;	now find the new current event
;		ld	b,l			; count of events to search
;		ld	hl,evbuf		; start event buffer
;		ld	ix,(curev)		;
;		ld	a,(ix+0)		; event to find
;$loc2		cp	(hl)			;
;		jr	z,$loc3			; found event
;		inc	hl			; point next
;		djnz	$loc2			; more...
;		ret				; not found..back to main
;	found the new current event
;$loc3		ld	(evdsp_s),hl		; save start
;		ld	de,8			; offset
;		or	a			;
;		add	hl,de			;
;		ld	(evdsp_e),hl		; save end of window
;		call	conv_ev			; evenys in window to display
;		call	wrt_vrt1		; update display
;		ld	hl,(curev)		;
;		ld	a,(hl)			; fetch current event id
;		call	find_ev			; find its position
;		ld	(curcur),a		;
;		call	cwdis			; update cursor position
;		call	cursor_on		; turn cursor on
;		ret				; back to main process

;---------------------------------------------------------------------------
;	Routine to flush further WHINC and WHDEC events.
;---------------------------------------------------------------------------

strip_whl	call	getibev			; fetch event from in buff
		ret	c			; no more...
		ld	a,(hl)			; fetch event
		cp	WHINC			;
		jr	z,strip_whl		; flush wheel inc
		cp	WHDEC			;
		jr	z,strip_whl		; flush wheel dec
		call	ungibev			; other evnt back to buffer
		ret				; done

;---------------------------------------------------------------------------
;	Routine used by move and slide forward to handle inc of the
;	previous events time
;---------------------------------------------------------------------------

inc_prev	call	get_prev		; fetch previous event
		ld	(tmpev),de		;
		call	get_iet			; fetch iet of prev = de
		call	iet_inc			; inc prev's iet
		or	a			;
		jr	z,.loc1			; no sdu time extender added
;	if time extender then adjust curev pnt
		ld	hl,(curev)		;
		ld	a,(sdulen)		; length of 1 sdu
		ld	d,0			;
		ld	e,a			;
		add	hl,de			; calc new curev pnt
		ld	(curev),hl		; save it
.loc1		ret				; done inc of prev iet

;--------------------------------------------------------------------------
;	Calc new curev as ietexn removed as result of decrement
;	Used by move and slide backward functions
;--------------------------------------------------------------------------

new_curev	ld	hl,(curev)		;
		ld	a,(sdulen)		;
		ld	d,0			;
		ld	e,a			;
		or	a			; clear carry
		sbc	hl,de			; calc new curev
		ld	(curev),hl		; and save
		ret				;

;----------------------------------------------------------------------------
;	Used by move and slide operations
;
;	The routine will try and keep the user on the event selected for
;	moving or sliding if their are less than = 8 events active at that
;	time, if more than 8 then user will have to re-postion on the
;	event he wishes to move or slide.
;----------------------------------------------------------------------------

attach		ld	hl,(curev)		; fetch the event moved or slid
		push	hl			; save for now
		call	up_tim			; update time and mem value
		ld	a,(modeno)		;
		bit	2,a			; perf or seq ?
		jr	nz,.loc1		; perf
		call	scan_m			; scan all for seq
		jr	.loc2			;
.loc1		ld	a,(curtrk)		;
		call	ixpst			; point to state table
		call	scan_p			;

.loc2		ld	a,0			;
		ld	(state_cur),a		; cursor off for now
		call	upd_srdsp		; update event display etc
		ld	a,(evcnt)		; how many events on now ?
		cp	8			;
		jr	z,.loc3			; equal
		jr	c,.loc3			; less than
		pop	hl			;
		ld	a,1			;
		ld	(state_cur),a		; cursor on state
		ret				;
;	here to try and find the original event
.loc3		ld	de,(curev)		; save the new event
		pop	hl			; fetch orig event move/slide
		push	de			;
		push	hl			; save orig back to stack
		ld	a,(hl)			; curev id ,orig find it ?
		call	find_ev			; find cursor pos of event
		jr	c,.loc5			; not found
;	here if found orig event id
		pop	hl			; fetch curev of orig
		pop	de			;
		ld	(curev),hl		; save curev
		ld	(curcur),a		; save cursor pos from find_ev
		call	cwdis			; update cursor pos
;	here to restore and turn on cursor
.loc4		ld	a,1			;
		ld	(state_cur),a		; mark on state
		call	cursor_on		; turn cursor on
		ret				; done
;	here if orig event not found,  use the new
.loc5		pop	hl			;
		pop	hl			; new curev, from scanner work
		ld	(curev),hl		;
		jr	.loc4			; turn cursor on

;***************************************************************************
;
;	NOTE ON and NOTE OFF EVENT HANDLERS
;
;***************************************************************************

;---------------------------------------------------------------------------
;	Note On event handler invoked when a note on is fetched from
;	the input buffer
;---------------------------------------------------------------------------

sr_not_on	push	de			; save event pointer
		ld	a,(notcnt)		;
		or	a			;
		jp	nz,sr_not_003		; notes already received
		ld	a,(lncnt)		; fetch number of notes on
		cp	22			; see if 22 already
		jr	z,.loc1			; eight alllowed
		jr	c,.loc1			; eight allowed
		ld	b,a			;
		ld	a,30			;
		or	a			;
		sub	b			;
		ld	(maxcnt),a		; save max notes allowed
		jr	.loc2			;

.loc1		ld	a,8			;
		ld	(maxcnt),a		;

.loc2		ld	de,notbuf		; point to note buffer
		pop	hl			; fetch input event pointer
		push	hl			;
		inc	hl			; point to note number
		ld	bc,2			;
		ldir				; trans to notbuf
		ld	a,1			;
		ld	(notcnt),a		; set init note count
		ld	(balcnt),a		; set on/off balance count

sr_not_on1	ld	a,(curtrk)		;
		call	ixpst			; point to process state
		pop	hl			; point to input event
		ld	b,3			; set count
		call	putmobe			; send event to midi out
		ei				;
		call	dsp_not			; display note received
		ret				; back to main sr process
;	here if notes already in the buffer, add the new one in note order
sr_not_003
		ld	a,(notcnt)		;
		ld	hl,maxcnt		;
		cp	(hl)			; at max ?
		jr	nz,.loc3		; not at max so ad note
		call	sbeep			; error
		ld	a,(balcnt)		; fetch balcnt
		inc	a			;
		ld	(balcnt),a		; as will still have note off
		pop	de			;
		ret				; back to main sr process

.loc3		ld	a,(notcnt)		;
		ld	b,a			;
		pop	ix			; point to input note event
		push	ix			;
		ld	a,(ix+1)		; fetch note number
		ld	hl,notbuf		; point to note buffer
;	here to search the note buffer for the event
.loc4		cp	(hl)			; same note in buffer
		jr	z,sr_not_on3		; same note so delete
		jr	c,sr_not_006		; note buff id > so add here
		inc	hl			;
		inc	hl			;
		djnz	.loc4			; more..
;	here if note not found, add to the buffer
;	here to add note to the end
.loc5		ld	a,(notcnt)		;
		add	a,a			; each entry 2 bytes
		ld	d,0			;
		ld	e,a			;
		ld	hl,notbuf		;
		add	hl,de			; point to end note buff
sr_not_on2	pop	de			; point input event
		push	de			;
		inc	de			;
		ex	de,hl			;
		ld	bc,2			;
		ldir				; trans input event to notbuf
		ld	a,(notcnt)		;
		inc	a			;
		ld	(notcnt),a		; bump it
		ld	a,(balcnt)		;
		inc	a			;
		ld	(balcnt),a		; bump it
		jp	sr_not_on1		; sound new note and finish
;	here to insert note need to shift the others
sr_not_006	push	hl			; save point to where to insert
		ld	a,b			; fetch count of notes left
		add	a,a			; conve for 2 bytes per entry
		ld	c,a			;
		ld	b,0			;
		add	hl,bc			; point at end
		push	hl			;
		pop	de			;
		dec	hl			;
		inc	de			; point at src
		lddr				; trans data..shift up
		pop	hl			; point to whwere to insert
		jp	sr_not_on2		; add new note to notbuf
;	here if note already present, need to remove as same note = delete
sr_not_on3	dec	b			; count one less
		ld	a,b			;
		or	a			; check if zero
		jr	z,.loc6			; yep so no shift needed
		add	a,a			;
		ld	c,a			;
		ld	b,0			; count of events to end
		push	hl			;
		pop	de			;
		inc	hl			;
		inc	hl			; src
		ldir				; shift events down
.loc6		ld	a,(notcnt)		;
		dec	a			;
		ld	(notcnt),a		;
		ld	a,(balcnt)		; balance count
		inc	a			; adjust it
		ld	(balcnt),a		; save new
		pop	iy			; input event pointer
		ld	ix,mobev		; tmp buff for midi out event
		ld	(ix+0),MI_NOF		; midi note off
		ld	a,(iy+1)		; fetch note number
		ld	(ix+1),a		; save to mobev
		ld	a,(iy+2)		; fetch veloc
		ld	(ix+2),a		; save
		ld	a,(curtrk)		;
		call	ixpst			;
		ld	hl,mobev		;
		ld	b,3			; set event count
		call	putmobe			; send note off to midi port
		ei				;
		call	dsp_not			; update note display
		ret				; back to main
;--------------------------------------------------------------------------
;	Note Off Event received in main process
;--------------------------------------------------------------------------

sr_not_off
		ld	a,(balcnt)		;
		or	a			; balance count = 0 ?
		ret	z			; no notes on so discard

		dec	a			; check if bal count now = 0
		or	a			;
		ld	(balcnt),a		; uopdate count
		jr	z,.loc1			; now zero..note events to add
		ret				; back to main

;	here if balance count of on/off events = 0

;		push	de			; DONT THINK I NEED TO SAVE EV
.loc1		ld	a,(notcnt)		;
		or	a			;
		jp	nz,.loc4		; notes to add
;	 no notes to add, restore the display
		call	conv_ev			; re dsiplay note evnts in wind
		call	conv_cur		;
		ld	(curcur),a		; save curs pos
		push	af			; save curs type state
		call	wrt_vrt1		; update display
		pop	af			;
		jr	c,.loc2			; block curs type
		call	 cursor_l		;
		jr	.loc3			;
.loc2		call	cursor_b		; block curs
.loc3		call	cursor_on		;
		ret				; done

;	here if events to add to seq/perf
.loc4		call	ad_notes		; add the notes
		call	timb_set		; time back force call scan_m!
		ret				; back to main sr process

;****************************************************************************
;
;	Other Event Handlers
;
;****************************************************************************

;	Performance CTRL Key Press and Release handler

sr_prs_cky	ld	a,(sr_status1)		; fetch status
		bit	6,a			;
		jr	nz,proc_ckey		; enter held
		push	de			;
		in	a,(keybk2)		;
		bit	stp#,a			; step held
		jp	z,sr_cky_stp		; change step size
		pop	de			;
;	here to check if equivalent press or release event present
		ex	de,hl			;
		ld	a,(hl)			; fetch input event
		push	hl			; save pointer
		ld	hl,(curev)		;
		ld	b,(hl)			; fetch perf event id
		cp	b			; see if same ?
		jr	z,.loc1			; Yes so conv "ON" to "OFF"
		and	0fh			;
		add	a,0b0h			; see if equiv OFF event
		cp	b			;
		jr	nz,proc_ckey		; add "ON" event to perf
;	here to convert OFF to ON event in perf
		ld	a,b			;
		and	0fh			;
		add	a,0a0h			; make "ON" event
		jr	.loc2			; update perf and force scan
;	here to convert ON event to OFF event in perf
.loc1		ld	a,b			;
		and	0fh			;
		add	a,0b0h			; make OFF event
.loc2		ld	(hl),a			; save new event to perf
		pop	hl			; flush stack
		call	timb_set		; force scan
		ret				; done
;	here to process performance CTRL key press
proc_ckey	pop	hl			;
		ld	a,(hl)			; fetch Ctrl key
		jr	shrt_ev			; set up to add short event


;----------------------------------------------------------------------------
;	Tempo inc and dec, gate evnts and foot switch evnts
;----------------------------------------------------------------------------

sr_tmp_inc	ld	a,TEMINC		;
		jr	shrt_ev			; set up short evnt

sr_tmp_dec	ld	a,TEMDEC		;
		jr	shrt_ev			;

sr_gat_on	ld	a,GAT_ON		;
		jr	shrt_ev			;

sr_gat_of	ld	a,GAT_OF		;
		jr	shrt_ev			;

sr_fot_on	ld	a,CF_ON			;
		jr	shrt_ev			;

sr_fot_of	ld	a,CF_OF			;
		jr	shrt_ev			;

;	Set up of SHORT events
shrt_ev		ld	ix,othrbuf		;
		ld	(ix+0),a		;
		ld	(ix+1),0		;
		ld	(ix+2),0		;
		jp	common_ev		; go to common evnt add handler
;---------------------------------------------------------------------------
;	MIDI event handler
;---------------------------------------------------------------------------

sr_mid_ev	ex	de,hl			; point to evnt
		ld	de,othrbuf		;
		ld	bc,3			;
		ldir				; save evnt
		jp	common_ev		; go to common evnt handler

;---------------------------------------------------------------------------
;	CONFIG specifier handler
;---------------------------------------------------------------------------

sr_cnf_sp	ld	a,(sr_status1)		;
		bit	6,a			;
		ret	z			; enter not held
		ld	a,CNFSPE		;
		ld	ix,othrbuf		;
		ld	(ix+0),a		; save specifier
		ld	a,(curcnf)		; fetch current config
		ld	(ix+1),a		;
		ld	(ix+2),0		;
		jp	common_ev		;

;--------------------------------------------------------------------------
;	TEMPO specifier
;--------------------------------------------------------------------------

sr_tmp_sp	ld	a,TEMSPE		;
		ld	ix,othrbuf		;
		ld	(ix+0),a		;
		ld	a,(curtem)		; fetch tempo
		ld	(ix+1),a		;
		ld	(ix+2),0		;
		jp	common_ev		;

;--------------------------------------------------------------------------
;	Trigger Profile Handler
;
;	The routine does a check to see if the Trig Profile specifier
;	exists at the current time, if yes then it edits this, else
;	it creates a new specifier and adds to seq/perf
;--------------------------------------------------------------------------

sr_tp_hgh	equ	$			;
sr_tp_low	ld	a,(sr_status1)		;
		bit	6,a			; enter held ?
		ret	z			; no so done.....
		ex	de,hl			;
		push	hl			; save event type pointer
		ld	a,(evcnt)		;
		or	a			;
		jr	z,.loc2			; no tp events at this time add
		ld	a,(hl)			; fetch trig spec to find
		call	find_ev			; see if evnt present ?
		jr	c,.loc2			; no so add new one
;	here to find pointer to event in seq/perf
		pop	ix			; evnt pointer
		push	ix			;
		call	before			; see if at or before curev ?
		jr	nc,.loc1		; found it
		pop	ix			;
		push	ix			;
		call	after			; see if after curev
		jr	nc,.loc1		; found it
		pop	ix			;
		ret				; done... error
;	here if event already present, so edit it with new value
.loc1		pop	hl			;
		inc	hl			;
		ld	a,(hl)			; fetch new trig prof byte
		ld	hl,(tmpev)		; fetch perf event pointer
		inc	hl			;
		ld	(hl),a			; save new trig prof
		call	timb_set		; force a scan
		ret				; done edit....
;	here if event not present, add new one to perf
.loc2		pop	hl			;
		ld	de,othrbuf		;
		ld	bc,2			;
		ldir				; trans to buffer for add
		jr	common_ev		;
;--------------------------------------------------------------------------
;	Common Event handler for all events other than note events
;--------------------------------------------------------------------------

common_ev	ld	a,1			;
		ld	(type2),a		; set type to add
		call	get_endt		; determine end seq time
		call	ad_not1			; add event to seq/perf
		call	timb_set		; force a scan
		ret				; done new event add

;--------------------------------------------------------------------------
;	Routine to locate pointer to a trig profile event
;	Checks all time coincident events before and including the
;	current event (curev) for the event
;	In	ix	points to event to find
;	Out	(tmpev)	points to event in perf
;		C set if not found
;-------------------------------------------------------------------------

before		push	ix			;
		ld	hl,(curev)		;
		ld	a,(hl)			;
		cp	(ix+0)			; see if curev ?
		jr	z,.loc4			; yep so found
.loc1		ld	a,(hl)			;
		cp	SOS			; if SOS not found
		jr	z,.loc3			;
		call	get_prev		; fetch prev event
		ld	(tmpev),de		; save prev event
		call	get_iet			; fetch prev event time offset
		ld	a,d			;
		or	e			;
		jr	nz,.loc3		; not found, not time coincid
		pop	ix			;
		ld	hl,(tmpev)		;
		ld	a,(hl)			; fetch event to check
		cp	(ix+0)			;
		push	ix			;
		jr	nz,.loc1		; more.....
;	here if found trig prof event
.loc2		pop	ix			;
		or	a			; clear carry, found
		ret				;
;	here if event not found
.loc3		pop	ix			;
		scf				; not found
		ret				;
;	here if current event
.loc4		ld	(tmpev),hl		;
		jr	.loc2			; done... found

;--------------------------------------------------------------------------
;	Routine to locate pointer to a trig profile event
;	Checks all time coincident events after the
;	current event (curev) for the event
;	In	ix	points to event to find
;	Out	(tmpev)	points to event in perf
;		C set if not found
;-------------------------------------------------------------------------

after		push	ix			; save pointer event to find
		ld	de,(curev)		;
		ld	(tmpev),de		;
.loc1		ld	de,(tmpev)		; fetch event pointer
		call	get_iet			;
		push	af			; save sdu count
		ld	a,d			;
		or	e			;
		jr	nz,.loc3		; event not coincident..done
		pop	af			;
		ld	hl,(tmpev)		;
		call	get_nxt			; point to next event
		ld	(tmpev),hl		; save new ev point
		ld	a,(hl)			;
		cp	EOS			;
		jr	z,.loc3a		; not found..End seq
		pop	ix			;
		push	ix			;
		cp	(ix+0)			; see if found trig prof event
		jr	nz,.loc1		; more...
;	here if found trig prof event
.loc2		pop	ix			;
		or	a			;
		ret				; done found it
;	here if not found
.loc3		pop	af			;
.loc3a		pop	ix			;
		scf				; not found state
		ret				; done....

;***************************************************************************
;
;	FUNCTION KEY HANDLERS
;
;***************************************************************************

;---------------------------------------------------------------------------
;	Step Key Pressed
;---------------------------------------------------------------------------

sr_stp_prs	ld	a,(sr_status1)		; fetch status flags
		and	87h			; clear other held flags
		set	5,a			; set step held
		ld	(sr_status1),a		; save new state
		ret				; back to main
;
;	NOTE
;	Later must add logic to check if performance
;	ie: curtrk = 12 and enter pressed.
;	pressing step then becomes a change to the state of the step
;	trig profile
;
;--------------------------------------------------------------------------
;	Step Key Release
;--------------------------------------------------------------------------

sr_stp_rel	ld	a,(sr_status1)		; fetch status flags
		res	5,a			; clear step held
		ld	(sr_status1),a		;
		ret				; back to main

;--------------------------------------------------------------------------
;	Enter Key Held
;--------------------------------------------------------------------------

sr_ent_prs	ld	a,(sr_status1)		; fetch status
		and	87h			; remove other held flags
		set	6,a			; set enter held
		ld	(sr_status1),a		; save new state
		ld	a,(sr_status2)		;
		set	6,a			; set first press state
		ld	(sr_status2),a		; and save
		ret				;
;	here to make event time the current time
sr_ctm_upd	call	evt_find		; find evnt time
		jr	z,.loc1			; same so on event
		call	set_evt			; set the event time
		ld	e,1			; not on event
		ret				;
.loc1		ld	e,0			; on event
		ret				;

set_evt		ld	hl,cevtim		;
		di				;
		call	val2tim			; update curtim
		ei				;
		ret				; back to main

evt_find	call	find_evt		; find event time
		ld	hl,curtim		;
		ld	de,cevtim		;
		call	cmp_24			;
		ret				;

;---------------------------------------------------------------------------
;	Enter Key Release
;---------------------------------------------------------------------------

sr_ent_rel	ld	a,(sr_status1)		; fetch state
		res	6,a			; clear enter held state
		ld	(sr_status1),a		; save new state
		ld	a,(sr_status2)		;
		res	6,a			; clear first press state
		ld	(sr_status2),a		;
		ret				; back to main

;---------------------------------------------------------------------------
;	Slide Key Pressed
;---------------------------------------------------------------------------

sr_sld_prs	ld	a,(sr_status1)		; fetch state
		and	87h			; remove other held states
		set	3,a			; set slide held state
		ld	(sr_status1),a		; save new state
		jp	sr_ctm_upd		; update time

;--------------------------------------------------------------------------
;	Slide Key Release
;--------------------------------------------------------------------------

sr_sld_rel	ld	a,(sr_status1)		; fetch state
		res	3,a			; clear slide held state
		ld	(sr_status1),a		; save new state
		ret				; back to main

;-------------------------------------------------------------------------
;	Move Key Press
;-------------------------------------------------------------------------

sr_mov_prs	ld	a,(sr_status1)		; fetch state
		and	87h			; remove other held states
		set	4,a			; set move held
		ld	(sr_status1),a		;
		jp	sr_ctm_upd		; update curtim

;--------------------------------------------------------------------------
;	Move Key Release
;--------------------------------------------------------------------------

sr_mov_rel	ld	a,(sr_status1)		;
		res	4,a			; clear move held state
		ld	(sr_status1),a		; save new state
		ret				; back to main

;-------------------------------------------------------------------------
;	Tempo Key Pressed
;-------------------------------------------------------------------------

sr_tmp_prs	ld	a,(sr_status2)		;
		set	5,a			; set tempo held
		ld	(sr_status2),a		; save new status
		ld	a,(sr_status1)		; see if enter held ?
		bit	6,a			;
		jp	nz,sr_tmp_sp		; Load Tempo specifier
		ret				; done.....
;-------------------------------------------------------------------------
;	Tempo Key Released
;-------------------------------------------------------------------------

sr_tmp_rel	ld	a,(sr_status2)		;
		res	5,a			; clear tempo held
		ld	(sr_status2),a		; save new status
		ret				; done.....

;-------------------------------------------------------------------------
;	Delete Key Pressed
;
;	If the current time is not coincident with the current event
;	time then set time for the current event.
;
;	If current time and current event time are coincident then
;	delete the current event leaving time as is
;-------------------------------------------------------------------------

sr_del_prs	ld	a,(sr_status1)		;
		bit	6,a			; enter held ?
		jp	z,.loc0			; no so evnt delete
		ld	a,(curcur)		;
		ld	(tmpcur),a		;
		call_bank	do_delete,2		; ask if really wants seq /perf
		pop	hl			; flush stack
		jr	nc,.loc00		; delete not done
		ld	a,(modeno)		;
		bit	2,a			; seq or perf ?
		jr	z,.loc000		; back to Stop Rec entry
		jp_bank	psr_prc_001,2		; back to Performance SR
.loc00		jp_bank	sr_prc_009g,2		; user didn't want delete
.loc000		call_bank	dmpnb_m,1		; dump note buffers
		jp_bank	sr_prc_001,2		;
.loc0		ld	a,(modeno)		;
		bit	2,a			; check seq or perf
		jr	z,.loca			; seq
		call	stub?			; is perf less than 7
		ret	c			; yes so cannot delete
.loca		ld	hl,(curev)		;
		ld	a,(hl)			; fetch event id
		cp	SOS			;
		ret	z			; back main,cannot del SOS
		cp	EOS			;
		jr	z,.loc5			; cannot del end of seq/perf

		call	find_evt		; calc current event time
		ld	hl,curtim		; current time
		ld	de,cevtim		; current event time
		call	cmp_24			; see if coincident
		jr	z,.loc1			; same so remove event
;	here to make curtim = cevtim
		ld	hl,cevtim		;
		call	val2tim			; update curtim
		ret				; back to main
;	here to delete the current event
.loc1		ld	de,(curev)		;
		call	get_iet			; fetch iet of curev
		push	de			;
		ld	b,a			; save count of sdu's for ev
		ld	hl,(curev)		;
.loc2		push	bc			;
		push	hl			;
		pop	ix			;
		call_bank	delete_sdu,2		; remove sdu (Bank2)
		pop	bc
		djnz	.loc2			; more sdu's in event to del
		ld	hl,(curev)		;
		call	get_prev		; fetch prev evnt
		ld	(tmpev),de		;
		call	get_iet			; fetch prev iet
		pop	hl			; fetch deleted events iet
		add	hl,de			; add deleted events iet->prevs
		ex	de,hl			; new iet val to de
		call	iet_upd			; add new iet to prev
		ld	hl,(tmpev)		; fetch new curev was prev
		ld	(curev),hl		;
		call	timb_set		; force time backwards
		ret				; ensures scanner called

;	here if curev end of seq, position cursor on prev event
.loc5		ld	hl,(curev)		;
		call	get_prev		; fetch prev event
		ld	(curev),de		;
		call	find_evt		; fetch it's event time
		ld	hl,cevtim		;
		ld	de,curtim		;
		call	val2val			; make curtim = event time
		ret				;
;
;	here once deleted event now need to force a re-scan of the
;	re seq/perf by making a pseudo time change
;	ie: by creating a time difference between curtimb and curtim
;	by setting curtimb to a max
timb_set	ld	hl,curtimb		;
		ld	(hl),0ffh		;
		inc	hl			;
		ld	(hl),0ffh		;
		inc	hl			;
		ld	(hl),0feh		;
		ret				; back to main

;**************************************************************************
;
;	CONTROL KEY FUNCTIONS
;
;**************************************************************************

sr_cky_prs	push	de			; save input event pointer
		in	a,(keybk2)		;
		bit	stp#,a			; step pressed ?
		jp	z,sr_cky_stp		; step pressed
;	item commented out not required
;		ld	a,(sr_status1)		; fetch status
;		bit	5,a			; step held ?
;		jp	nz,sr_cky_stp		; handle step key + ctrl press
;	here if monitor of track requested
		pop	hl			; fetch input event
		push	hl			;
		ld	a,(hl)			;
		ld	b,CKEY_P		; ctrl key pressed
		sub	b			; remove offset to find track
		ld	b,a			;
		ld	a,(curtrk)		;
		cp	b			; monitor of re track ?
		jr	nz,.loc1		; no
;	monitor of re track not allowed, it's done automatically
		call	sbeep			; sound error sbeep
		pop	hl			;
		ret				; back to main
;	here to set monitor state for track requested
.loc1		ld	a,b			; restore track to monitor
		push	bc			;
		call	ixpst			; fetch its state table
		pop	bc			;
		bit	0,(ix+plfg.)		; fetch state, active ?
		jr	z,.loc2			; not run...so set run
		call_bank	fkill_p,1		; kill it !! (bank1)
		pop	hl			;
		ret				; done...

; !!! Note: Pete 22/9/87.  Only changes made here !!!
.loc2		ld	a,b			; fetch track key
		call	cledon			; led on
;
; Check for Thru seq - if so, ignore
		ld	a,(ix+sqno.)
		cp	0FFH			; Thru?
		jr	nz,.loc3		; Jump if not
		call	sbeep			; sound error sbeep
		pop	hl			;
		ret				; back to main
;
; Here to activate seq for monitoring
.loc3		call_bank	setact,1		; Set to active, null CP, etc
		ld	a,(curtp)		; fetch current trig profile
		bit	aln#,a			; align set ?
		jr	nz,.loc4		; align set
; here if align not set
		call_bank	rstn_p,1		; Restart process, no RQ
		pop	hl			;
		ret				;
; here if align set
.loc4		call_bank	lng2st,1		; set sostim to longest seq
		call_bank	scan_p,1		; do scan
		pop	hl			;
		ret				;

;--------------------------------------------------------------------------
;	Control Key pressed and Step Held state
;
;	Deals with the setting of step and note length size
;	as weel as the handling of "rest" and "note tie" functions
;--------------------------------------------------------------------------

sr_cky_stp	pop	hl			; fetch input event pointer
		ld	a,(hl)			; fetch event id
		cp	CKEY_P			;
		jr	z,sr_rst_prs		; rest key
		cp	CKEY_P+1			;
		jr	z,sr_tie_prs		; tie key
		cp	CKEY_P+10		;
		jr	z,sr_mul_stp1		; step multiply by 1.5
		cp	CKEY_P+11		;
		jr	z,sr_mul_stp2		; step multiply by 2
;	here if change to the base step value
		ld	b,CKEY_P+2		;
		sub	b			; calc step offset
		ld	e,a			;
		ld	d,0			;
		ld	hl,baseval		; point to step table
		add	hl,de			; point to key pressed entry
		ld	e,(hl)			; fetch step val in clocks
		ld	d,0			;
		ld	(base_stp),de		; set base step size
		call	sn_dsp			; update step/note and display
		ret				; back to main

baseval		defb	4,12,16,24,32,48,96,192

sr_mul_stp1	ld	a,(sr_status2)		;
		bit	0,a			; see if set
		jr	z,.loc1			; toggle it
		res	0,a			; reset
		jr	.loc2			;
.loc1		set	0,a			;
.loc2		ld	(sr_status2),a		; save new state
		call	sn_dsp			; update step/note and display
		ret				; back to main

sr_mul_stp2	ld	a,(sr_status2)		;
		bit	1,a			; see if set
		jr	z,.loc1			; toggle it
		res	1,a			; reset
		jr	.loc2			;
.loc1		set	1,a			;
.loc2		ld	(sr_status2),a		; save new state
		call	sn_dsp			; update step/note and display
		ret				; back to main

sr_rst_prs	call	get_endt		; calc end of seq perf time
		call	stp_add			; move forward by step size
		call	timb_set		;!!!force thru scan_m not run_m
		ret				; back to main

sr_tie_prs	ld	a,(sr_status2)		; fetch current state
		bit	4,a			; check if tie set
		jr	z,.loc1			; toggle it
		res	4,a			; clear tie
		ld	(sr_status2),a		; update
		ld	a,20h			; space
		jr	.loc2			; clear "T" on display
.loc1		set	4,a			; set tie active
		ld	(sr_status2),a		;
		ld	a,"T"			; TIE on
.loc2		ld	hl,screen1+79		; point to screen
		ld	(hl),a			; save to display "T" or space
		call	wrt_vrt1		; write to screen
		ret				; back to main

;***************************************************************************
;
;	NOTE ON and NOTE OFF event UTILITIES
;
;***************************************************************************

;--------------------------------------------------------------------------
;	Display any notes received to the display
;--------------------------------------------------------------------------

dsp_not		ld	a,LN1CL+23		; clear note field
		ld	b,16			; count
		call	clr_vrt1		;
		ld	a,LN2CL+23		;
		ld	b,16			;
		call	clr_vrt1		; clear octave filed

		ld	a,(notcnt)		;
		or	a			;
		jr	nz,.loc1		; notes to display
		ld	a,LN1CL+23		;
		ld	(curcur),a		;
		call	wrt_vrt1		; update the display
		ret				; done
;	here if notes to display
.loc1		ld	ix,screen1+23		;
		ld	iy,screen1+63		; point to virt screen1
		ld	a,(notcnt)		;
		ld	b,a			;
		ld	hl,notbuf		;
dsp_not1	ld	a,(hl)			;
		push	bc			; save count
		call	note_con		;
		ld	(ix+0),a		; save note name
		ld	(iy+0),c		; save octave name
		xor	a			;
		cp	b			;
		jr	z,.loc2			; finished this note
		ld	(ix+1),SHARP		; sharp needed

.loc2		inc	hl			;
		inc	hl			;
		inc	ix			;
		inc	ix			;
		inc	iy			;
		inc	iy			;
		pop	bc			; fetch count
		djnz	dsp_not1		; more....
;	here once all notes to virtual screen
		ld	a,LN1CL+23		;
		ld	(curcur),a		; save curs pos
		call	cursor_off		;
		call	wrt_vrt1		; update display
		ret				;
;--------------------------------------------------------------------------
;	Add Notes in the note buffer to the current seq/perf
;
;	If the tie function is set then it ties any notes that are
;	coincident with curev to the current time.
;	If the note exists in the buffer then note is lengthend.
;	The event in the note buffer is then discarded
;--------------------------------------------------------------------------

ad_notes	ld	a,0			;
		ld	(type2),a		; set adding note events
		call	get_endt		; determine end seq time
		ld	a,(sr_status2)		;
		bit	4,a			; check tie state
		jp	nz,ad_not7		; tie is set

;	see if at end of seq ?
ad_not1		ld	hl,(curev)		;
		ld	a,EOS			;
		cp	(hl)			;
		jp	nz,ad_not5		; not end of seq
;	here if current event is eos, assume no iet to add
		ld	(tmpnxt),hl		;
		call	not_add			; add notes to seq/perf
		ld	a,(type2)		; events being added
		or	a			;
		jp	nz,ad_not6a		; not notes so go
		ld	hl,(tmpnxt)		; point at eos event
		call	get_prev		; fetch prev
		ld	(tmpev),de		; save prev
		call	get_iet			; fetch iet, and no sdu's
		ld	hl,(stp_len)		; fetch step length
		add	hl,de			; calc new iet
		ex	de,hl			;
		call	iet_upd			; new iet
		ld	hl,curtim		;
		ld	de,(stp_len)		;
		ld	a,1			;
		call	ad_24_16		; calc new curtim
		ld	hl,ad_rslt		;
		di				;
		call	val2tim			; update curtim
		ei				;
		jp	ad_not6a		; done...

;	here if curev not eos, and tie not active
ad_not5		call	nep_curev		; make curev = nep
.loca		ld	hl,(tmpev)		;
		call	get_curev		; find real curev
		jr	z,.locb			;
		jr	c,.loca			; more
.locb		ld	hl,(tmpev)		;
		ld	(curev),hl		;
		ld	de,(curev)		;
		di				; FOR NOWWW 23/7/87
		call	get_iet			; iet and number of sdu's
		ld	hl,(curev)		;
		call	get_nxt			; fetch next event
		ld	(tmpnxt),hl		; save next event pointer
		call	find_evt		; calc current ev time
		ld	hl,curtim		;
		ld	de,cevtim		; current ev time
		call	cmp_24			; result = (curtim-cevtim)
;		jp	z,$loc8			; curtim < cevtim
		jp	c,.loc8			; = so just add new events
;	here if curtim > cevtim
.loc7		ld	de,(curev)		;
		ld	(tmpev),de		;
		call	get_iet			;
		ld	(tmpdif),de		; save iet
		ld	ix,result		; point to
		ld	e,(ix+0)		; fetch diff (curtim/cevtim
		ld	d,(ix+1)		;
		call	iet_upd			; add iet whichis less than old
		or	a			;
		jr	z,.loc7a		; iet extender not deleted !!
		ld	hl,(tmpnxt)		; fetch pointer to next
		ld	a,(sdulen)		;
		ld	e,a			;
		ld	d,0			;
		or	a			;
		sbc	hl,de			;
		ld	(tmpnxt),hl		; point to new next position
;	now calc iet for the last event to insert and save for now
.loc7a		ld	hl,(tmpdif)		;
		ld	ix,result		;
		ld	e,(ix+0)		;
		ld	d,(ix+1)		;
		or	a			;
		sbc	hl,de			; calc diff for last
		ld	(tmpdif),hl		; and save
		jr	.loc9			;
;	here if curtim = cevtim
.loc8		ld	de,0			;
		ld	(cevtim),de		;
		ld	a,0			;
		ld	(cevtim+2),a		; clear top byte
;	here to add in the notes to the sequence
.loc9		call	not_add			; add notes to the seq/perf
		ld	hl,(tmpnxt)		;
		call	get_prev		;
		ld	(tmpev),de		;
		call	get_iet			; fetch last ev addded iet
		push	af			; save sdu cnt
		ld	hl,(tmpdif)		;
		add	hl,de			; calc new iet value
		ex	de,hl			;
		call	iet_upd			; update iet value
		pop	af			;
		ld	a,(type2)		; fetch event type
		or	a			;
		jr	nz,ad_not6a		; not noter event so done..
;	Once notes added need to process stepping forward in time
;	by the current step size.
;	if endtim >= curtim + stplen then make new curtim = curtim + stplen
;	if endtim >  curtim + stplen then add diff to event before the eos
;	and make curtim = curtim + stplen
;
ad_not6		call	stp_add			; process curtim
ad_not6a	ld	a,(sr_status2)		;
		res	4,a			; clear tie
		ld	(sr_status2),a		; update status
		ld	a,20h			; space
		ld	hl,screen1+79		;
		ld	(hl),a			; clear tie marker
		ld	a,(type2)		; note or other data ?
		or	a			;
		jr	nz,.loco		; other data leave note count
		xor	a			;
		ld	(notcnt),a		; clear note count
		ld	(balcnt),a		; clear balance count
.loco		ret				; done...
;
;	Here if tie is on
ad_not7		call	tie_prc			; process notes to tie
		ld	a,(sr_status2)		;
		res	4,a			;
		ld	(sr_status2),a		; clear tie state
		ld	a,(notcnt)		; fetch note count
		or	a			;
		jp	z,ad_not6		; update end time
		jp	ad_not1			; notes to add, tie left some

;----------------------------------------------------------------------------
;	Routine to process tieing of note events
;	The logic currently searches from curev for note events that are
;	coincident ( iet = 0 away).These will all be tied to the
;	events in notbuf. If the note exists in seq and in notebuf
;	the note in seq is extended and the note in notbuf deleted
;
;	note:	later may add function to mark the last notes entered
;		and only tie these to new notes
;---------------------------------------------------------------------------

tie_prc		ld	hl,(curev)		;
		ld	a,SOS			; check if at start of seq
		cp	(hl)			;
		ret	z			; nothing to tie
		call	get_prev		; fetch prev event
		ld	(tmpev),de		;
		ex	de,hl			;
		ld	a,NOTE			; see if note
		cp	(hl)			;
		jr	nc,back2.loc2		; it's a note
		jr	back2			; see if prev evnt iet = 0 ?
back1		ld	a,SOS			;
		cp	(hl)			;
		ret	z			; nothing to tie
		ld	a,NOTE			;
		cp	(hl)			;
		jr	nc,back2.loc2		; it's a note

back2		call	get_prev		; fetch prev
		ld	(tmpev),de		; save event
		call	get_iet			;
		ld	a,d			;
		or	e			;
		ret	nz			; done no more coincident ev
;	here if iet to prev = 0 and current event not note
		ld	hl,(tmpev)		;
		jr	back1			; see if prev note
;	here if event is note event
.loc2		push	hl			; save event pointer
		ld	c,(hl)			; fetch note number
		ld	a,(notcnt)		;
		or	a			;
		jr	z,back3			; no notes left..don't search
		ld	ix,notbuf		; start of notes
		ld	b,a			;
		ld	a,c			; note id to find
.loc3		cp	(ix+0)			;
		jp	z,back4			; note found
		inc	ix			;
		inc	ix			;
		djnz	.loc3			; more..
;	here if note not in buffer , NLT = curtim - cevtim for note
back3		pop	hl			;
		push	hl			; save point to event
		ld	de,(curev)		; trans curev for present
		push	de			;
		ld	(curev),hl		;
		call	find_evt		; find event time
		pop	de			;
		ld	(curev),de		; save orig curev
		ld	hl,curtim		;
		ld	de,cevtim		;
		call	cmp_24			; calc note time for event
;	now add the NLT to the event
back2a		pop	ix			; point to event
		push	ix			;
		ld	a,0			;
		cp	(ix+2)			; test nlt at present
		jr	z,.loc7			; nlt = 0, may have NLTEXN ?
;	here if nlt has value. must be 8 bit at present
.loc6		ld	iy,result		;
		ld	e,(iy+0)		; fetch new nlt
		ld	d,(iy+1)		;
		ld	a,d			;
		or	a			;
		jp	nz,.loc9		; it's now 16 bit, needs NLTEXN
		ld	(ix+2),e		; save 8 bit nlt
		pop	hl			; point to ev
		jp	back2			; see if more..
;	here to check if event already has NLTEXN ?
.loc7		ld	a,(sdulen)		;
		ld	e,a			;
		ld	d,0			;
		add	ix,de			;
		ld	a,NLTEXN		;
		cp	(ix+0)			; nltexn present ?
		jr	nz,.loc8		; check if need to add extend
;	here if note extender already
		ld	iy,result		;
		ld	e,(iy+0)		; fetch nlt to add
		ld	d,(iy+1)		;
		xor	a			;
		or	d			; check if still 16 bit note ?
		jr	z,.loc7a		; now 8 bit ,remove nlt
		ld	(ix+1),e		;
		ld	(ix+2),d		; save new nlt to event
		pop	hl			;
		jp	back2			; see if more
;	here to remove the nlt extender note length now 8 bit
.loc7a		push	ix			;
		push	bc			;
		call_bank	delete_sdu,2		; remove the note extender
		pop	bc			;
		pop	hl			; now point at start of event
		ld	a,(sdulen)		;
		ld	e,a			;
		ld	d,0			;
		or	a			;
		sbc	hl,de			;
		push	hl			;
		pop	ix			; ix now points to start
		ld	de,(curev)		;
		ld	hl,(tmpev)		; see if processing current
		or	a			;
		sbc	hl,de			;
		jr	z,.loc7b		; on event so no adjustment
		jr	nc,.loc7b		; past event so no adjust
		ld	a,(sdulen)		;
		ld	l,a			;
		ld	h,0			;
		or	a			;
		ex	de,hl			;
		sbc	hl,de			; calc adjusted curev
		ld	(curev),hl		; save new value
.loc7b		ld	iy,result		; now save new 8 bit nlt
		ld	e,(iy+0)		;
		ld	(ix+2),e		;
		pop	hl			;
		jp	back2			; see if more ?
;
.loc8		jp	.loc6			; new iet 16 bit ?

;	here to add nltexn, but first see if curev wiil change
.loc9		ld	hl,(curev)		;
		pop	de			; fetch event point
		push	de			;
		or	a			;
		sbc	hl,de			;
		jr	z,.loc10		; processing curev so no chng
;	here if curev point will change
		ld	a,(sdulen)		;
		ld	l,a			;
		ld	h,0			;
		add	hl,de			;
		ld	(curev),hl		; new curev, after nlt added
;	here to add the note extender
.loc10		push	de			;
		pop	ix			;
		ld	(ix+2),0		; clear 8 bit nlt val
		ld	a,(sdulen)		;
		ld	l,a			;
		ld	h,0			;
		or	a			;
		add	hl,de			; point to insert nltexn
		push	ix			;
		push	hl			;
		pop	ix			;
		push	bc			;
		call_bank	insert_sdu,2		; (Bank2)
		pop	bc			;
		push	ix			;
		pop	hl			;
		pop	ix			;
		ld	(hl),NLTEXN		; add extender
		inc	hl			;
		ld	iy,result		; nlt to add
		ld	e,(iy+0)		; fetch nlt
		ld	d,(iy+1)		;
		ld	(hl),e			; save new nlt
		inc	hl			;
		ld	(hl),d			;
		pop	hl			;
		jp	back2			; more..
;	here if note in notbuf, first remove the note
;	here to turn the note off as already present
back4		push	ix			; save note buffer pointer
		push	bc			; save note count
		ld	iy,mobev		; point to midi note buffer
		ld	(iy+0),MI_NOF		; note off
		ld	a,(ix+0)		; fetch note number
		ld	(iy+1),a		;
		ld	a,(ix+1)		; fetch velocity
		ld	(iy+2),a		; save velocity
		ld	a,(curtrk)		;
		call	ixpst			; fetch process table
		ld	hl,mobev		;
		ld	b,3			;
		call	putmobe			; send note off to midi
		pop	bc			;
		pop	ix			;
		dec	b			;
		ld	a,b			; count of notes left
		or	a			;
		jr	z,back4a		; at end of list
		add	a,a			; each entry 2 bytes
		jr	back4a.loc11			; not at end
back4a		ld	a,(notcnt)		;
		dec	a			; count 1 less
		ld	(notcnt),a		;
		jr	.loc12			;
;	here if notes to shift down
.loc11		ld	c,a			;
		ld	b,0
		ld	a,(notcnt)		;
		dec	a			;
		ld	(notcnt),a		;
		push	ix			; save ev point
		pop	hl			;
		push	hl			;
		pop	de			;
		inc	hl			;
		inc	hl			;
		ldir				; shift notes down (notbuf)
;	here to calc the new note length, nlt = (curtim-cevtim) + stplen
.loc12		pop	hl			;
		push	hl			;
		ld	de,(curev)		; temp trans of curev
		push	de			;
		ld	(curev),hl		;
		call	find_evt		;
		pop	de			;
		ld	(curev),de		; save curev again orig val
		ld	hl,curtim		;
		ld	de,cevtim		;
		call	cmp_24			; calc diff
		ld	hl,result		; curtim-cevtim
		ld	a,1			; for trans
		ld	de,(not_len)		; length of note
		call	ad_24_16		; ad_rslt = result + not_len
		ld	hl,ad_rslt		;
		ld	de,result		;
		call	val2val			; transfer result..for common
		jp	back2a			; process... back to add nlt

;--------------------------------------------------------------------------
;	Routine to add the notes in the notbuf
;--------------------------------------------------------------------------

not_add		ld	a,(type2)		; fetch type handling
		or	a			;
		jr	z,not_ad0		; it's a note event
		call	othr_add		; add other types of event
		ret				; done......
not_ad0		ld	hl,(tmpnxt)		;
		ld	ix,notbuf		; point to start notes to add
		ld	a,(notcnt)		;
		ld	b,a			; count
		ld	de,(not_len)		; note length
not_ad1		call	sdu_ins			; make room for sdu

		ret	c			; no room
		ld	a,(sr_status1)		;
		bit	1,a			; see if long note
		jp	z,not_ad3		; not long note
;	here if long note to add
		call	sdu_ins			; make room for sdu in Seq/Perf
		ret	c			; no room
		ld	a,(sdulen)		;
		push	hl			; save pointer to insert point
		pop	iy			;
		push	iy			;
		add	a,a			; x 2
		push	bc			;
		ld	c,a			;
		ld	b,0			;
		add	iy,bc			; point to nxt
		pop	bc			;
		ld	(tmpnxt),iy		; save new nxt pointer
;	here to add the long note
		pop	iy			; fetch curev pointer
		ld	a,(ix+0)		; fetch note number
		ld	(iy+0),a		; and save
		ld	(iy+1),0		; iet = 0
		ld	(iy+2),0		; nlt = 0 as extender
		ld	a,(sdulen)		;
		cp	3			; compact seq/perf ?
		jr	z,.loc3			; compact so no velocity
		ld	a,(ix+1)		; fetch veloc
		ld	(iy+3),a		; save velocity
;	here to add 16 bit nlt value
.loc3		ld	a,(sdulen)		;
		ld	e,a			;
		ld	d,0			;
		add	iy,de			;
 		ld	(iy+0),NLTEXN		;
		ld	de,(not_len)		;
		ld	(iy+1),e		; save ls note extend
		ld	(iy+2),d		; save ms note extend
;	here to set for next iteration
not_ad2		inc	ix			;
		inc	ix			;
		ld	hl,(tmpnxt)		; point to whwre add data
		djnz	not_ad2a		; more..
		call	srmoboff		; turn off notes added
		xor	a			;
		ld	(notcnt),a		; clear not cnt
		ret				; done
not_ad2a	jp	not_ad1			; long jump for djnz above
;	here to add a short note no nltexn needed
not_ad3		push	hl			;
		pop	iy			;
		push	iy			;
		ld	a,(sdulen)		;
		ld	e,a			;
		ld	d,0			;
		add	iy,de			;
		ld	(tmpnxt),iy		; save point to add
		pop	iy			;
;	now add note data
		ld	a,(ix+0)		; fetch note number
		ld	(iy+0),a		; save
		ld	(iy+1),0		; iet = 0
		ld	de,(not_len)		; note length
		ld	(iy+2),e		; save note length
		ld	a,(sdulen)		;
		cp	3			; compact seq/perf ?
		jp	z,not_ad2		; velocity not needed
		ld	a,(ix+1)		; fetch velocity
		ld	(iy+3),a		; save velocity
		jp	not_ad2			; see if more....

;--------------------------------------------------------------------------
;	Routine to add an event other than a note event to Seq/Perf
;--------------------------------------------------------------------------

othr_add	ld	ix,(tmpnxt)		; next evnt
		call_bank	insert_sdu,2		; make room for event
		push	ix			;
		pop	de			; sdu to save to
		ld	hl,othrbuf		; point to event
		ld	bc,3			; count
		ldir				; add event to Seq/Perf
		ld	hl,(tmpnxt)		; now update pointer
		ld	a,(sdulen)		;
		ld	e,a			;
		ld	d,0			;
		add	hl,de			;
		ld	(tmpnxt),hl		; save new pointer nxt event
		ret				; done.....

;--------------------------------------------------------------------------
;	Routine called by not_add to make room for and sdu
;--------------------------------------------------------------------------

sdu_ins		push	ix			;
		push	hl			;
		pop	ix			;
		push	bc			;
		call_bank	insert_sdu,2		; make room for sdu (Bank2)
		pop	bc			;
		push	ix			;
		pop	hl			;
		pop	ix			;
		ret				;

;---------------------------------------------------------------------------
;	Routine to turn off the note events received for insertion
;	in a seq/perf, once these notes have been added to seq/perf
;---------------------------------------------------------------------------

srmoboff	ld	a,(notcnt)		; fetch count or notes
		or	a			;
		ret	z			; done
		ld	b,a			;
		ld	ix,mobev		; midi out event buffer
		ld	(ix+0),MI_NOF		; midi note off
		ld	iy,notbuf		; start of nopte buffer
.loc1		ld	a,(iy+0)		; fetch first note
		inc	iy			;
		inc	iy			;
		ld	(ix+1),a		; note code
		ld	(ix+2),0		; velocity
		call	gmputm			; outptut to midi
		djnz	.loc1			;
		ret				;

;------------------------------------------------------------------------
;	Output a 3 byte midi event to the midi output buffer
;------------------------------------------------------------------------

gmputm		push	bc			;
		push	ix			;
		push	iy			;
		ld	a,(curtrk)		; fetch re seq/perf
		call	ixpst			;
		ld	hl,mobev		; point to event to output
		ld	b,3			;
		call	putmobe			; send to midi out
;		ei				; COMMENTED OUT FOR NOW
		pop	iy			;
		pop	ix			;
		pop	bc			;
		ret				;

;---------------------------------------------------------------------------
;	Routine to handle stepping forward ( used by note and rest insertion)
;	If endtim >= curtim +stp_len then make curtim = curtim + stp_len
;	If endtim <  curtim + stp_len then add diff to event before end seq
;	and make curtim = curtim + stp_len
;---------------------------------------------------------------------------

stp_add		ld	hl,curtim		;
		ld	de,(stp_len)		;
		ld	a,1			; for trns
		call	ad_24_16		; answer in ad_rslt
		ld	hl,ad_rslt		;
		ld	de,endtim		;
		call	cmp_24			; check
		jr	z,.loc1			; = so make curtim + stplen
		jr	c,.loc1			;
;	here  if new curtim > endtim
		ld	hl,(tmpend)		; fetch end
		ld	a,(sdulen)		;
		ld	e,a			;
		ld	d,0			;
		inc	hl			; adjust for true end
		or	a			;
		sbc	hl,de			; calc EOS pointer
		call	get_prev		; fetch prev
		ld	(tmpev),de		;
		call	get_iet			;
		ld	ix,result		;
		ld	l,(ix+0)		; fetch result
		ld	h,(ix+1)		;
		or	a			;
		add	hl,de			; calc new iet for EOS -1 ev
		ex	de,hl			;
		call	iet_upd			; update the iet
;	here to update the current time
.loc1		ld	hl,ad_rslt		;
		di				;
		call	val2tim			; new curtim
		ei				;
		ret				;

;***************************************************************************
;
;	EVENT DISPLAY AND CURSOR HANDLING ROUTINES
;	FOR SEQ/PERF RECORD / EDIT.
;
;***************************************************************************

;---------------------------------------------------------------------------
;	Display any active events.
;	The routine will use the current time to determine any notes
;	that are on and any other events that are coincident with the
;	current time.
;	/NC/
;---------------------------------------------------------------------------

events_d	push	bc			;
		push	de			;
		push	hl			;
		push	ix			;
		push	iy			;

		xor	a			;
		ld	(evcnt),a		; reset event count
		ld	a,(lncnt)		; fetch note on count
		or	a			;
		jr	z,.loc1			; no notes on
		call	copy_n			; copy notes on to evbuf

.loc1		call	lisothr			; any other events active ?
		ld	a,(curtrk)		;
		call	ixpst			;
		ld	l,(ix+nep.)		; fetch nxt ev pnt
		ld	h,(ix+nep.+1)		;
		ld	a,EOS			;
		cp	(hl)			; is nxt end of seq/perf ?
		jr	nz,.loc2		; nope
;	here if end of seq/perf nxt event
		ld	de,net.			;
		push	ix			;
		pop	hl			;
		add	hl,de			;
		ld	de,curtim		;
		call	cmp_24			; see if curtim = eostim ?
		jr	nz,.loc2		; nope
;	here to add eos to list of displayed events
		ld	hl,(evend)		; end of list of events active
		ld	(hl),EOS		; add end of seq
		inc	hl			;
		ld	(evend),hl		; save new end
		ld	a,(evcnt)		;
		inc	a			;
		ld	(evcnt),a		;

.loc2		call	init_window		; init the display window 8max
		call	conv_ev			; active events to display form
		call	conv_cur		; calc cursor position
		push	af			; save curs
		ld	(curcur),a		; save cursor pos
		call	wrt_vrt1		; update display
		pop	af			;
		jr	c,.loc3			; block cursor
		call	cursor_l		; set line cursor
		jr	.loc4			;
.loc3		call	cursor_b		; set block curs
.loc4		ld	a,(evcnt)		;
		cp	2			;
		ld	hl,sr_status1		; point status
		jr	z,.loc5			; simultaneous events
		jr	nc,.loc5		;
		res	7,(hl)			; clear simultaneous events
		jr	.loc6			;

.loc5		set	7,(hl)			; set simultaneous state

.loc6		pop	iy			;
		pop	ix			;
		pop	hl			;
		pop	de			;
		pop	bc			;
		ret				;

;---------------------------------------------------------------------------
;	copy note events from note buffer to events buffer
;---------------------------------------------------------------------------

copy_n		ld	(evcnt),a		; set event count
		ld	c,a			;
		ld	b,0			;
		ld	hl,lnbuf		; notes on buffer
		ld	de,evbuf		;
		ldir				; transfer
		ret				;

;---------------------------------------------------------------------------
;	Routine to add events other than note events that are coincident
;	with (curtim). These events will be sorted in order with other
;	note events. Any notes already on have already been saved in
;	evbuf
;---------------------------------------------------------------------------

lisothr		xor	a			;
		ld	(not_fnd),a		; clear note found flag
		ld	a,(evcnt)		; number of note events
		ld	hl,evbuf		; point at events
		ld	e,a			;
		ld	d,0			;
		add	hl,de			;
		ld	(evend),hl		; point to current end
;	now set up reference time relative to the next event time
		ld	a,(curtrk)		;
		call	ixpst			; fetch process state
		ld	l,(ix+nep.)		; fetch next event pnt
		ld	h,(ix+nep.+1)		;
		ld	(tmpev),hl		; save ev pnt
		ld	de,net.			; nxt ev time
		add	ix,de			;
		push	ix			;
		pop	hl			;
		ld	de,sb_rslt		;
		call	val2val			; net. to sb_rslt

lisot1		ld	a,(evcnt)		;
		cp	0feh			; at max ?
		ret	z			; yep so done
		ld	hl,(tmpev)		;
		ld	a,(hl)			;
		cp	SOS			; start of seq ?
		ret	z			; yep so finished.....

		call	get_prev		; point to prev
		ld	(tmpev),de		; save new pointer
		call	get_iet			; fetch prev's iet
		ld	hl,sb_rslt		;
		ld	a,0			;
		call	sb_24_16		; calc offset of event
		ld	hl,curtim		;
		ld	de,sb_rslt		;
		call	cmp_24			; test if event tim = curtim
		jr	z,.loc1			; there =
		jr	c,lisot1		; more curtim < ev tim

;	here if curtim > ev tim
		ret				; done

.loc1		ld	hl,(tmpev)		;
		ld	a,(hl)			;
		cp	NOTE			;
		ld	b,a			;
		jr	c,.loc3			; it's a note..already have
;	here to add a non note event to event buffer
		ld	a,(evcnt)		;
		or	a			;
		jr	nz,.loc2		; already have some events
;	here if no evenmts yet
		ld	hl,evbuf		;
		ld	(hl),b			; save event id
		inc	hl			;
		ld	(evend),hl		;
		inc	a			; bump cnt events
		ld	(evcnt),a		; save new cnt
		ld	hl,evbuf		; star of buffer
		ld	(evst),hl		; save start
		jp	lisot1			; more....
;	here to add new events to list of events
.loc2		ld	a,(evcnt)		;
		ld	hl,lncnt		; count of notes
		cp	(hl)			; if same then initial state
		jr	z,.loc6			; process initial condition
.loc2a		ld	hl,(evend)		;
		ld	de,(evst)		;
		or	a			;
		sbc	hl,de			; calc
		push	hl			;
		pop	bc			;
		ld	hl,(evend)		; event to shift
		dec	hl			;
		ld	de,(evend)		;
		lddr				; make room for event
		ld	a,(evcnt)		;
		inc	a			;
		ld	(evcnt),a		; save new cnt
		ld	de,(evend)		;
		inc	de			;
		ld	(evend),de		; save new end point
		ld	hl,(tmpev)		; poin t event to add's id
		ld	a,(hl)			;
		ld	hl,(evst)		; spot to add event
		ld	(hl),a			; save event id
		jp	lisot1			; more....
;	here if on note , find the note
.loc3		ld	a,1			;
		ld	(not_fnd),a		; set note found
		ld	a,(evcnt)		; number of events
		or	a			;
		jp	z,lisot1		; more....
		push	bc			;
		ld	b,a			;
		pop	af			; a = event id to find
		ld	hl,(evend)		; find old evnt pnt
.loc4		dec	hl			;
		cp	(hl)			; eventmatch ?
		jr	z,.loc5			; found
		djnz	.loc4			; more...
.loc5		ld	(evst),hl		; point to event
		jp	lisot1			; more...
;	Here if notes present and processing the first non note event
.loc6		ld	a,(not_fnd)		; see if alredy found note ev
		or	a			;
		jr	nz,.loc2a		; yep so continue normal proc
		ld	hl,(tmpev)		;
		ld	a,(hl)			;
		ld	hl,(evend)		;
		ld	(evst),hl		; new event point!!!!!!!!28/11
		ld	(hl),a			; save non noye event
		inc	hl			;
		ld	(evend),hl		; save new pointer to last
		ld	a,(evcnt)		;
		inc	a			;
		ld	(evcnt),a		;
		jp	lisot1			; more....
;---------------------------------------------------------------------------
;	Set up the diplay window for the events to be displayed.
;	Only 8 events can be displayed at one time.
;	If more then 8 events then the last 8 are diplayed
;---------------------------------------------------------------------------

init_window	ld	a,(lock_wnd)		; is display window locked ?
		or	a			;
		ret	nz			; LOCKED so exit
		ld	a,(evcnt)		; events to display
		cp	8			;
		jr	z,.loc1			; eight
		jr	c,.loc2			; less than 8
;	here if eight or more to display
.loc1		ld	hl,(evend)		;
		ld	(evdsp_e),hl		; mark end of diplay window
		ld	de,8			;
		or	a			;
		sbc	hl,de			;
		ld	(evdsp_s),hl		; save start of window
		ret				;
;	here if less than 8
.loc2		ld	hl,(evend)		;
		ld	(evdsp_e),hl		; mark end
		ld	hl,evbuf		;
		ld	(evdsp_s),hl		; mark start
		ret				;

;----------------------------------------------------------------------------
;	Convert notes and other events to diplay format and transfer
;	to virtual screen 1. The start and end of the window for
;	display ( portion of evbuf) is marked by (evdsp_s and evdsp_e)
;----------------------------------------------------------------------------

conv_ev		ld	a,LN1CL+23		; start of note field
		ld	b,16			; count
		call	clr_vrt1		; clear note area
		ld	a,LN2CL+23		; start of octave field
		ld	b,16			;
		call	clr_vrt1		; clear octave area
		ld	a,(evcnt)		;
		or	a			;
		ret	z			; no events to display

		ld	ix,screen1 + 23		; name area
		ld	iy,screen1 + 63		; octave area
		ld	hl,(evdsp_s)		; start of events
conv_ev1	ld	a,(hl)			; fetch event id
		cp	NOTE			;
		jr	c,.loc1			; yes a note
		call	othr_con		; conv other event
		ld	(ix+0),b		; top part
		ld	(iy+0),c		; bottom part
		jr	.loc2			; done ..?
;	here if note event
.loc1		call	note_con		;
		ld	(ix+0),a		; save note name
		ld	(iy+0),c		; save octave
		xor	a			;
		cp	b			;
		jr	z,.loc2			; done ..?
		ld	(ix+1),SHARP		; save sharp to screen
;	here once event to virtual screen
.loc2		inc	hl			; point to nexy
		ld	de,(evdsp_e)		;
		or	a			;
		push	hl			;
		sbc	hl,de			;
		pop	hl			;
		ret	z			; done all displayed
;
		inc	ix			;
		inc	ix			;
		inc	iy			;
		inc	iy			;
		jp	conv_ev1		; more..

;---------------------------------------------------------------------------
;	Determine the cursor position for new event display
;	Out:	f	c set if block cursor
;---------------------------------------------------------------------------

conv_cur	equ	$

conv_c1		ld	a,(curtrk)		;
		call	ixpst			; point to state table
		ld	l,(ix+nep.)		; fetch next ev pointer
		ld	h,(ix+nep.+1)		;
		ld	a,EOS			; end of seq/perf
		cp	(hl)			; next ev EOS ?
		ld	(curev),hl		; make nep = curev
		jr	nz,.loc1		; not EOS
;	here if next event is EOS
		ld	de,net.			;
		add	ix,de			;
		push	ix			;
		pop	hl			; point to nxt ev time
		ld	de,curtim		;
		call	cmp_24			; test if =
		jr	z,.loca			; cursor to rest on eos
		jr	.loc1			; find event
;	next section can be removed if above jr $loc1 WORKS 13/11/87
		ld	a,(evcnt)		;
		cp	1			;
		jr	nz,.loc1		; eos not only event
		ld	hl,(curev)		; points at eos
		call	get_prev		;
		ld	(curev),de		; point to prev event
		ld	a,LN1CL+23		; cursor position
		ld	(curcur),a		;
		or	a			; line cursor
		ret				; done
;	here if cursor to rest on the EOS
.loca		ld	hl,(evdsp_e)		;
		ld	de,(evdsp_s)		;
		or	a			;
		sbc	hl,de			; calc count
		ld	a,1			;
		cp	l			; see if only eos
		jr	nz,.loca1		;
		ld	a,LN1CL+23		; set to rest on EOS as only ev
		jr	.loca2			;
.loca1		or	a			;
		add	hl,hl			; x 2 for cursor pos
		ex	de,hl			; count offste to EOS
		ld	hl,LN1CL+21		; point start display field
		add	hl,de			;
		ld	a,l			;
.loca2		ld	(curcur),a		;
		scf				; set block cursor
		ret				;
;	here if cursor not on EOS, search for nearest event < curtim
.loc1		call	nep_curev		;

;	here to search back thru events till find either event coincident
;	or one event past curtim value
.loc2		ld	hl,(curev)		;
		jr	.loc2b			; fetch prev event
.loc2a		ld	hl,(tmpev)		;
.loc2b		call	get_curev		; fetch current event
		jr	z,.loc4			; equal
		jr	c,.loc2a		; more....
;	here for cursor on location after event being processed
		ld	hl,(tmpev)		;
		ld	(curev),hl		; make current event
		ld	a,(evcnt)		; any events ?
		or	a			;
		jr	nz,.loc3		; yep
		ld	a,LN1CL+23		; set cursor for no events
		ld	(curcur),a		;
		or	a			; set line cursor
		ret				;

.loc3		ld	a,(hl)			; fetch id to search for
		call	find_ev			; search evbuf for event
		jr	nc,.loc3a		; event found
		call	find_sqev		; find event in seq
.loc3a		inc	a			; adjust cursor
		ld	(curcur),a		; set cursor position
		or	a			; set line cursor
		ret				;
;	here for cursor on event
.loc4		ld	hl,(tmpev)		;
		ld	(curev),hl		; make current event
		ld	a,(hl)			; fetch event id
		call	find_ev			; search evbuf for event
		ld	(curcur),a		; save cursor
		scf				; set block cursor
		ret
;--------------------------------------------------------------------------
;	Get the next event pointer from the process state table
;--------------------------------------------------------------------------

get_curev	call	get_prev		;
		ld	(tmpev),de		;
		call	get_iet			; fetch iet
		ld	hl,sb_rslt		;
		call	sb_24_16		; calc event time
		ld	hl,curtim		;
		ld	de,sb_rslt		;
		call	cmp_24			; test if ev time and curtim =
		ret				;

nep_curev	call	get_nep			; point to next event
		ld	de,net.			; nxt ev time
		add	ix,de			;
		push	ix			;
		pop	hl			;
		ld	de,sb_rslt		;
		call	val2val			;
		ret

get_nep		ld	a,(curtrk)		;
		call	ixpst			;
		ld	c,(ix+nep.)		; fetch nxt ev point
		ld	b,(ix+nep.+1)		;
		ld	(tmpev),bc		; save pointer
		ret				;

;--------------------------------------------------------------------------
;	Find the last event in the event buffer.
;	Searches seq from next event backwards, looking for the event.
;--------------------------------------------------------------------------

find_sqev	ld	a,(evcnt)		; number of events on
		dec	a			;
		ld	e,a			;
		ld	d,0			;
		ld	hl,evbuf		; start event active buffer
		add	hl,de			; calc offset to last event
		ld	a,(hl)			; fetch last event id
		push	af			; save event id
		call	get_nep			; fetch next event pointer
		ld	hl,(tmpev)		;
		pop	af			;
		cp	(hl)			; is nep event one we want ?
		jr	z,.loc2			; yep so got it
		push	af			; save event for search
.loc1		ld	hl,(tmpev)		;
		call	get_prev		; fetch prev event
		ex	de,hl			;
		ld	(tmpev),hl		; save new pointer
		pop	af			; fetch id
		cp	(hl)			; see if found event
		jr	z,.loc2			;
		push	af			; save id
		jr	.loc1			;
.loc2		ld	hl,(tmpev)		;
		ld	(curev),hl		;
		call	find_ev			; calc cursor position of event
		ret				;

;-------------------------------------------------------------------------
;	Backward search of display window of evbuf looking
;	for an event, and hence determining it's cursor position
;	on the display.
;	In:	a	= event id to find
;	Out:	a	= cursor pos of event on display
;		f	c set if event not found
;-------------------------------------------------------------------------

find_ev		ld	hl,(evdsp_e)		; end of display window
		ld	de,(evdsp_s)		; start of diplay window
		or	a			;
		sbc	hl,de			;
		ld	b,l			; count of events in window
		ld	hl,(evdsp_e)		; point to end
.loc1		dec	hl			;
		cp	(hl)			; event wanted ?
		jr	z,.loc2			; found event
		djnz	.loc1			; more....
		ld	a,LN1CL+24		; set cursor pos
		scf				; not found
		ret				;
;	here if event found
.loc2		ld	a,b			;
		dec	a			;
		add	a,a			; x by 2
		ld	b,LN1CL+23		; offset to start note display
		add	a,b			;
		or	a			; found status
		ret				;


;---------------------------------------------------------------------------
;	Routine to increment/decrement or add a new iet for an event
;
;	In:	(tmpev)	pointer to event to process
;		de	new value for events iet
;	The variable (type1) which is set by get_iet is used to determine
;	the type of event being processed. see "get_iet" for definition
;
;	Out:	f	c set if sdu extender added
;	/a,f,bc,de,hl,ix/
;---------------------------------------------------------------------------

iet_inc		ld	hl,0ffffh		; see if max
		or	a			;
		sbc	hl,de			;
		jr	z,iet_upd		; set at max, but no more
		inc	de			;
		jr	iet_upd			;

iet_dec		ld	a,d			;
		or	e			;
		jr	z,iet_upd		; can't be less than 0
		dec	de			;

iet_upd		push	de			; save new iet
		ld	ix,(tmpev)		; pointer to event
		ld	a,(type1)		; fetch event type to process
		cp	5			;
		jr	z,evtyp5		; ctrl key type event
		cp	6			;
		jr	z,evtyp6		; MI_PRG type with iet = 0
		cp	7			;
		jr	z,evtyp7		; MI_PRG type with IETEXN
		cp	4			;
		jr	z,evtyp3		; note event with IETEXN
		cp	3			;
		jr	z,evtyp3		; note event with IETEXN
;	here for note event (either typ1 or 2)
		xor	a			;
		or	d			; check if 16 bit iet
		jr	nz,.loc1		; it's now 16 bit
		pop	de			; fetch time
		ld	(ix+1),e		; save new 8 bit time
		xor	a			;
		ret				;
;	here if now 16 bit iet
.loc1		ld	(ix+1),0		; zero iet in note event
ev_ietad	call	pnt_ins			; point to iet extender
		call_bank	insert_sdu,2		; make room for IETEXN
		pop	de			; fetch 16 bit time
		call	set_iet			; form IETEXN
		ld	a,1			;
		ret				;
;	here for note event type's 3 and 4
evtyp3		xor	a			;
		or	d			; see if 16 bit iet
		jr	z,.loc1			; now 8 bit
		call	pnt_ins			; point to IETEXN
		pop	de			; fetch new time
		call	set_iet			; update it
		xor	a			;
		ret				;
;	here if now 8 bit iet for type 3 and 4
.loc1		pop	de			;
		ld	(ix+1),e		; new 8 bit iet
ev_ietsb	call	pnt_ins			; point to IETEXN to remove
		call_bank	delete_sdu,2		; remove ietexn
		ld	a,2			;
		ret				;
;	here for ctrl key type event
evtyp5		pop	de			;
		ld	(ix+1),e		; just update iet,always 16bit
		ld	(ix+2),d		;
		xor	a			;
		ret				;
;	here for MI_PRG type event, iet was = 0
evtyp6		ld	a,d			;
		or	e			;
		jr	nz,ev_ietad		; need ietexn, go to add
		pop	de			;
		xor	a			;
		ret				;
;	here for MI_PRG type event with ietexn, still need ?
evtyp7		ld	a,d			;
		or	e			;
		pop	de			;
		jr	z,ev_ietsb		; now iet = 0, remove ietexn
		push	de			;
		call	pnt_ins			; point to ietexn
		pop	de			;
		call	set_iet			; update new ietexn time
		xor	a			;
		ret				;
;	point to where ietexn resides
pnt_ins		ld	a,(type1)		; fetch event type
		cp	2			;
		jr	z,.loc1			; event with nltexn
		cp	4			;
		jr	z,.loc1			; event with nltexn
		ld	a,(sdulen)		; fetch sdu length
		jr	.loc2			;
.loc1		ld	a,(sdulen)		;
		add	a,a			; x by 2
.loc2		ld	e,a			;
		ld	d,0			;
		add	ix,de			;
		ret				;
;	update sdu with IETEXN, time for it in de
set_iet		ld	(ix+0),IETEXN		; id byte
		ld	(ix+1),e		;
		ld	(ix+2),d		;
		ret				;

;***************************************************************************
;
;	NOTE THE ROUTINE THAT PERFORMS EVENT SWAP FOR MOVE FUNCTIONS
;	HAS BEEN REMOVED AND CURRENTLY LIVES IN FILE "swpev.asm"
;
;**************************************************************************
;@@@@
;	INSERT FILE swpev.asm if EVER ADDED BACK swap function for move
;@@@@
;--------------------------------------------------------------------------
;	Determine the iet of the event pointed to by de
;	In:	de	points to event whose iet is required
;	Out:	de	iet of event
;		a	sdu count for event
;		(type1)	is the event type
;
;	Where type is
;	1 = note event single sdu
;	2 = note event with NLTEXN
;	3 = note event with IETEXN
;	4 = note event with NLTEXN and IETEXN
;	5 = short event (always with 16 bit iet)
;	6 = MI_PRG type event with iet = 0
;	7 = MI_PRG type event with iet not 0, and with IETEXN
;
;	/all/
;--------------------------------------------------------------------------

get_iet		push	de			;
		pop	ix			;
		ld	hl,iettab		;
		ld	a,(ix+0)		; fetch event id
		cp	NOTE			;
		jr	c,get_iet1		; a note
		call	groutev			;
		jp	(hl)			; go to handle event type
;	here for a note event
get_iet1	xor	a			;
		cp	(ix+1)			;
		jr	z,get_iet2		; iet = 0, may have extender
;	here for 8 bit iet
		ld	de,0			;
		ld	e,(ix+1)		; fetch iet
		push	de			; save events iet
		call	pnt_nxt			; point next sdu (ix)
		ld	a,NLTEXN		; check if next nlt extender
		cp	(ix+0)			;
		jr	nz,get_iet1a		; no so set to 1 sdu
		pop	de			; fetch iet
		ld	a,2			;
		ld	(type1),a		; save event type
		ret				; done note + nltexn
get_iet1a	pop	de			; fetch events iet
		ld	a,1			; 1 sdu
		ld	(type1),a		; save event type
		ret				;
;	here for possible 16 bit iet
get_iet2	call	pnt_nxt			; point to next sdu (ix)
		ld	a,IETEXN		;
		cp	(ix+0)			; ietexn ?
		jr	nz,get_iet4		; no so check if nltexn ?
;	here for 16 bit iet
get_iet3	ld	e,(ix+1)		; fetch iet
		ld	d,(ix+2)		;
		ld	a,3			; set event type
		ld	(type1),a		; and save it
		ld	a,2			; 2 sdu's
		ret
;	here to check if note length extender
get_iet4	ld	a,NLTEXN		;
		cp	(ix+0)			;
		jr	z,get_iet8		; yes..so check if nxt sdu iet
get_iet4a	ld	a,1			; set single sdu no extenders
		ld	(type1),a		; save event type
		ld	de,0			; set iet to 0
		ret				;
;	here for note event with NLTEXN, see if IETEXN, else iet = 0
get_iet8	call	pnt_nxt			; point next sdu (ix)
		ld	a,IETEXN		;
		cp	(ix+0)			;
		jr	nz,get_iet9		; no so iet = 0
		ld	e,(ix+1)		; fetch iet
		ld	d,(ix+2)		;
		ld	a,4			; set event type
		ld	(type1),a		; and save it
		ld	a,3			; 3 sdu's
		ret
;	here if note with NLTEXN , iet = 0
get_iet9	ld	de,0			; iet = 0
		ld	a,2			; set event type
		ld	(type1),a		;
		ld	a,2			; 2 sdu's
		ret				; note plus nltexn
;	here for CTRL key type events, that are 16 bit iet's, never have ietexn
get_ieta	ld	e,(ix+1)		; fetch the iet
		ld	d,(ix+2)		;
		ld	a,5			; set event type
		ld	(type1),a		; save type
		ld	a,1			;
		ret				;
;	here for MI_PRG type events,either have IETEXN, else iet = 0
get_ietb	call	pnt_nxt			; point to next sdu
		ld	a,IETEXN		;
		cp	(ix+0)			;
		jr	nz,get_ietc		; iet = 0
		ld	e,(ix+1)		; fetch iet from ietexn
		ld	d,(ix+2)		;
		ld	a,7			; set event type
		ld	(type1),a		;
		ld	a,2			;
		ret				;
;	here for MI_PRG type event with iet = 0
get_ietc	ld	de,0			;
		ld	a,6			; set event type
		ld	(type1),a		; save type
		ld	a,1			; set sdu length
		ret				;

iettab		defb	.lens+UNDTYP		; length
		defw	get_ieta		; ctrl key press
;
		defw	get_ieta		; ctrl key release
;
		defb	CF_ON			; ctrl foot on
		defw	get_ieta		;
;
		defb	CF_OF			; ctrl foot off
		defw	get_ieta		;
;
		defb	GAT_ON			; gate on
		defw	get_ieta		;
;
		defb	GAT_OF			; gate off
		defw	get_ieta		;
;
		defb	MI_PPR			; poly pressure
		defw	get_ietb		;
;
		defb	MI_CM			; ctrl mode event
		defw	get_ietb		;
;
		defb	LTPSPE			; trig prof spec
		defw	get_ietb		;
;
		defb	HTPSPE			; trig prof spec
		defw	get_ietb		;
;
		defb	TEMSPE			; tempo spec
		defw	get_ietb		;
;
		defb	CNFSPE			; config spec
		defw	get_ietb		;
;
		defb	TEMINC			; tempo inc
		defw	get_ieta		;
;
		defb	TEMDEC			; tempo dec
		defw	get_ieta		;
;
		defb	MI_CPR			; chan pressure
		defw	get_ietb		;
;
		defb	MI_PB			; pitch bend
		defw	get_ietb		;
;
		defb	MI_PRG			; Midi prog change
		defw	get_ietb		;
;
		defb	SOS			;
		defw	get_ieta		;
;
		defb	EOS			;
		defw	get_iet4a		; iet = 0

.lens		equ	($-iettab-5)/3
;--------------------------------------------------------------------------
;	Get the pointer to the previous event
;	In:	hl	points to current event
;	Out:	de	points to prev event
;		a	number of sdu's
;	/all/
;--------------------------------------------------------------------------

fet_prev	ex	de,hl			; this is bank2 interface
		call	get_prev		; fetch prev in hl
		ret				;

get_prev	push	hl			;
		ld	a,(sdulen)		;
		ld	d,0
		ld	e,a			;
		or	a			;
		sbc	hl,de			; back one sdu
		ld	a,IETEXN		;
		cp	(hl)			; test if iet extender?
		jr	z,.loc3			; yes now check if nltexn
;	here to check if nltexn, as not ietexn
		ld	a,NLTEXN
		cp	(hl)			;
		jr	z,.loc1			; note extender
;	not note extender or iet extender so mst be event
		ld	a,1			; 1 sdu
		ex	de,hl			;
		pop	hl			;
		ret				;
;	here if note extender
.loc1		or	a			;
		sbc	hl,de			;
		ex	de,hl			;
		pop	hl			;
		ld	a,2			; 2 sdu's
		ret				;
;	here if ietexn, now check if note extender ?
.loc3		or	a			;
		sbc	hl,de			;
		ld	a,NLTEXN		;
		cp	(hl)			;
		jr	z,.loc4			; note extender
;	here if isnt note extender
		ex	de,hl			;
		pop	hl			;
		ld	a,2			; 2 sdu's
		ret				;
;	here if event + nltexn + ietexn
.loc4		or	a			;
		sbc	hl,de			;
		ex	de,hl			;
		pop	hl			;
		ld	a,3			; 3 sdu's
		ret				;

;--------------------------------------------------------------------------
;	Get the pointer to the next event
;	In:	a	number of sdu's in curev
;		hl	points to curev
;	Out	hl	points to new event
;	/a,f,bc,de,hl/
;--------------------------------------------------------------------------

get_nxt		ld	b,a			;
		ld	a,(sdulen)		; length 1 sdu
		ld	c,a			;
		xor	a			;
.loc1		add	a,c			;
		djnz	.loc1			;
		ld	e,a			;
		ld	d,0			;
		or	a			;
		add	hl,de			; calc nxt pnt
		ret

;-------------------------------------------------------------------------
;	Calculate the current event time
;	In:	(curev) points to event to calc time for
;	Out:	(cevtim)	24 time value
;
;	The routine calculates the time relative to the first event
;	by successively adding iet values until at curev pnt.
;	/a,f,de,hl,ix/
;-------------------------------------------------------------------------

find_evt	ld	hl,(curev)		; fetch  event
find_evtm	push	hl			; save event pointer
		call	get_sostim		; fetch startseq time
		ld	de,ad_rslt		;
		call	val2val			; sostim -> ad_rslt
;	now fetch start of seq/perf
		ld	a,(curtrk)		;
		cp	12			; seq or perf, perf = 12
		jr	z,.loc1			;
		push	bc			;
		ld	a,(curseq)		;
		call_bank	get_seqi,2		; get seq index (Bank2)
		pop	bc			;
		jr	.loc2			;
.loc1		push	bc			;
		ld	a,(curseq)		;
		call_bank	get_peri,2		; get perf index (Bank2)
		pop	bc			;
.loc2		ld	e,(ix+0)		; fetch start point
		ld	d,(ix+1)		;
		ld	(tmpev),de		;

fevtma		equ	$
.loc3		pop	hl			;
		push	hl			; save event to find pointer
		or	a			;
		sbc	hl,de			;
		jr	z,.loc4			; got time for event
		ld	de,(tmpev)		;
		call	get_iet			; fetch iet for event at
		push	af			; save sdu count
		ld	hl,ad_rslt		;
		ld	a,0			; for no trans
		call	ad_24_16		; add iet to time accumulator
		ld	hl,(tmpev)		;
		pop	af			; fetch sdu count
		call	get_nxt			; fetch next event pointer
		ld	(tmpev),hl		; save temp ev
		ex	de,hl			;
		jr	.loc3			;
;	here if at event that wanted time of
.loc4		pop	hl			;
		ld	hl,ad_rslt		; fetch result
		ld	de,cevtim		;
		call	val2val			; save time in cevtim
		ret				;

find_evtma	push	hl			; save event to find
		jr	fevtma			; find events time

;--------------------------------------------------------------------------
;	Calculate the time to the end of sequence by using the next
;	event time as a reference and adding all subsequent iet times
;	up to the End of sequence
;	Out:	save result in (endtim)
;	/a,f,bc,hl,de,ix/
;--------------------------------------------------------------------------

get_endt	ld	a,(curtrk)		; fetch re track
		call	ixpst			; point to process state
		ld	l,(ix+nep.)		; fetch next ev pnt
		ld	h,(ix+nep.+1)		;
		ld	(tmpnxt),hl		; save the pointer
		ld	a,EOS			; end of seq/perf
		cp	(hl)			;
		jr	nz,.loca		; not last event
;	here if at EOS = nxt event
		ld	de,net.			;
		add	ix,de			; point to net time
		push	ix			;
		pop	hl			;
		ld	de,endtim		;
		call	val2val			; net to endtim
		ret				;
;	here to add subsequent iet values until reach EOS
.loca		ld	de,net.			;
		add	ix,de			;
		push	ix			;
		pop	hl			;
		ld	de,ad_rslt		;
		call	val2val			; net to ad_rslt
;	here to check next event type and process accordingly
get_end_001	equ	$
.loc1		ld	hl,(tmpnxt)		; point next event
		ld	a,(hl)			; fetch event id
		ex	de,hl			;
		cp	NOTE			; note event
		jr	c,get_end1		; it's a note
		ld	hl,gevtab		; valid events
		call	groutev			; check for vaild evemt
		jr	c,get_end_002		; not valid
		jp	(hl)			; process event
;	here if event not valid time
get_end_002	equ	$
.loc2		ld	hl,(tmpnxt)		;
		ld	d,0			;
		ld	a,(sdulen)		;
		ld	e,a			;
		add	hl,de			; point to next sdu
		ld	(tmpnxt),hl		; save next event
		jr	get_end_001		; process next
;	here if event has 8 bit time component
get_end1	ld	ix,(tmpnxt)		;
		ld	e,(ix+1)		; fetch time
		ld	d,0			;
get_end_003	equ	$
.loc3		ld	hl,ad_rslt		;
		xor	a			;
		call	ad_24_16		;
		jr	get_end_002		; next event
;	here to add a 16 bit iet time
get_end2	ld	ix,(tmpnxt)		;
		ld	e,(ix+1)		; fetch 16 bit iet
		ld	d,(ix+2)		;
		jr	get_end_003		;
;	here if end of sequence
get_end3	ld	hl,ad_rslt		; result
		ld	de,endtim		;
		call	val2val			; ad_rslt to endtim
		ld	de,(tmpnxt)		;
		ret				;

;	Valid event table , for time events
gevtab		defb	.lens+UNDTYP		;
		defw	get_end2		; ctrl key press
;
		defw	get_end2		; ctrl key release
;
		defb	IETEXN			; time extender
		defw	get_end2		;
;
		defb	CF_ON			; ctrl swithc on
		defw	get_end2		;
;
		defb	CF_OF			; ctrl switch off
		defw	get_end2		;
;
		defb	GAT_ON			; gate on
		defw	get_end2		;
;
		defb	GAT_OF			; gate off
		defw	get_end2		;
;
		defb	TEMINC			; tempo inc
		defw	get_end2		;
;
		defb	TEMDEC			;
		defw	get_end2		;
;
		defb	EOS			; end seq/perf
		defw	get_end3		;
;
		defb	SOS			; start of seq
		defw	get_end2		;
;
.lens		equ	($-gevtab-5)/3


;
;***************************************************************************
;
;	STEP AND NOTE LENGTH UTILITIES
;
;***************************************************************************
;
;---------------------------------------------------------------------------
;	Calculate STEP and NOTE size and write the current step size
;	to screen1.
;	The routine uses the following variables to calculate the step
;	and note length.
;	In:	base_stp	the base step size
;		perlen		the percentage note length (0-250%)
;		sr_status2	bit 0 = x base_stp by 1.5
;				bit 1 = x base_stp by 2
;
;	Out:	sr_status1	bit 0 = 1 for long step ( >256 )
;				bit 1 = 1 for long note ( >256 )
;
;		stp_len		the current step length ( 16 bits)
;		not_len		the current note length ( 16 bits)
;	/a,f/
;---------------------------------------------------------------------------

sn_dsp		push	bc			;
		push	de			;
		push	hl			;
		push	ix			;
;
		call	stp_calc		; calc step length
		call	nln_calc		; calc note length
		call	stp_dsp			; write step size to screen1
;
		pop	ix			;
		pop	hl			;
		pop	de			;
		pop	bc			;
		ret				;
;
;---------------------------------------------------------------------------
;	Calculate the step size using (base_stp) and (sr_status2)
;	to determine the step length (stp_len).
;
;	The routine also sets (sr_status1) bit 0 if the step size > 256
;	/a,f,de,hl/
;---------------------------------------------------------------------------

stp_calc	ld	hl,(base_stp)		;
		ld	(stp_len),hl		;
		ld	a,(sr_status2)		; fetch step multiplier
		and	03h			; just multiplier
		bit	0,a			; test if mult 1.5
		jr	z,.loc1			; no
;	here to mult by 1.5
		ld	de,(stp_len)		;
		add	hl,hl			; X 2
		add	hl,de			; X 3
		or	a			; clear carry
		rr	h			; divide by 2
		rr	l			;
		ld	(stp_len),hl		; save stp x 1.5
;	here to check if step X 2
.loc1		bit	1,a			; test if mult by 2
		jr	nz,.loc2		; yes
		jr	.loc3			; long step ?
;	here  to mult by 2
.loc2		ld	hl,(stp_len)		;
		or	a			; clear carry
		rl	l			; mult by 2
		rl	h			;
;	here to save step length and set long step state
.loc3		ld	(stp_len),hl		; save new step length
		xor	a			;
		or	h			;
		jr	z,.loc4			; short step
		ld	a,(sr_status1)		; fetch cur state
		set	0,a			; set long step
		ld	(sr_status1),a		; save new
		ret				;
;	here to set short step
.loc4		ld	a,(sr_status1)		;
		res	0,a			; clear long step
		ld	(sr_status1),a		; save new
		ret				;
;
;---------------------------------------------------------------------------
;	Convert the current step size into display form and write to
;	screen1 and then update the display
;	/a,f,bc,de,hl,ix/
;---------------------------------------------------------------------------

stp_dsp		ld	de,(stp_len)		; fetch step len
		ld	bc,6			; len of table entry
		ld	ix,stptab		; point to step table
		ld	a,18			; count of table entries
.loc1		ld	l,(ix+0)		; fetch val to compare
		ld	h,(ix+1)		;
		or	a			; clear carry
		sbc	hl,de			; test if table val match
		jr	z,.loc2			; yep
		add	ix,bc			; point to next entry
		dec	a			;
		jr	nz,.loc1		; more....
		or	a			;
		push	hl			;
		push	ix			;
		pop	hl			;
		sbc	hl,bc			;
		push	hl			;
		pop	ix			;
		pop	hl			;
;	here to fetch pointer to step string for current value
.loc2		inc	ix			;
		inc	ix			; now point at string
		push	ix			;
		pop	hl			;
		ld	a,LN2CL+08		; set curs pos
		ld	b,4			; char count
		call	vrt_str1		; copy to screen1
		call	wrt_vrt1		; screen1 to display
		ret				;
;	step size display table
stptab		defw	4
		defb	"1/24"
		defw	6
		defb	"1/16"
		defw	8
		defb	"1/12"
		defw	12
		defb	"1/8 "
		defw	16
		defb	"1/6 "
		defw	18
		defb	"3/16"
		defw	24
		defb	"1/4 "
		defw	32
		defb	"1/3 "
		defw	36
		defb	"3/8 "
		defw	48
		defb	"1/2 "
		defw	64
		defb	"2/3 "
		defw	72
		defb	"3/4 "
		defw	96
		defb	"1   "
		defw	144
		defb	"1.5 "
		defw	192
		defb	"2   "
		defw	288
		defb	"3   "
		defw	384
		defb	"4   "
		defw	576
		defb	"6   "
;
;---------------------------------------------------------------------------
;	Calculate the note length using (stp_len) and (perlen) to
;	determine the value of note length.
;
;	The routine will also set (sr_status1) bit 1 if long note ( >256 )
;
;	/a,f,bc,de,hl/
;---------------------------------------------------------------------------

nln_calc	ld	hl,(stp_len)		; step length value
		ld	a,(perlen)		; fetch percntage len for note
		dec	a			;
		push	hl			;
		pop	de			;
.loc1		add	hl,de			; mult note by % value
		dec	a			;
		jr	nz,.loc1		; more....
;	test if division needed
		xor	a			;
		or	h			;
		jr	nz,.loc5		; go and divide
		ld	a,l			;
		cp	150			; lessthan 1.5
		jr	z,.loc4			; = 1.5
		jr	nc,.loc5		; go and divide
		ld	hl,1			;
.loc3		ld	(not_len),hl		; save note length
		ld	a,(sr_status1)		;
		res	1,a			; short note
		ld	(sr_status1),a		; save new status
		ret				;
;	here if rounded to 2
.loc4		ld	hl,2			;
		jr	.loc3
;	here to perform divide
.loc5		ld	de,100			; conv to percentage
		call	divide			; hl quotient, de remaind
		ex	de,hl			; quotient to de
		ld	bc,50			;
		or	a			; clear carry
		sbc	hl,bc			;
		jr	c,.loc6			; remainder < 50
		inc	de			; round up quotient
.loc6		ex	de,hl			;
		xor	a			;
		or	h			; test if short note
		jr	z,.loc3			; yep so save
;	here if long note
		ld	(not_len),hl		; save new note length
		ld	a,(sr_status1)		;
		set	1,a			; set long note
		ld	(sr_status1),a		; save new status
		ret				;
;

;---------------------------------------------------------------------------
;	Routine to calculate the relative time  (curtim - sostim)
;
;	In	ix points to time absolute to calc from
;	Out	ix	points to reltim
;
;	/a,de,ix,f/
;---------------------------------------------------------------------------

get_reltim	ld	a,(curtrk)		; fetch current track
		push	ix			;
		call	ixpst			; fetch process pointer
		ld	de,sostim.		;
		add	ix,de			; point at sostim value
		push	ix			;
		pop	de			;
		pop	hl			; fetch curtim pointer
		call	subtra_24		; do 24 bit subtract
		ld	hl,result		; trans result to reltim
		ld	de,reltim		;
		call	val2val			;
		ld	ix,reltim		;
		ret				;

;--------------------------------------------------------------------------
;	Routine to fetch the pointer to sostim for the current track
;
;	Out	hl points to sostim
;	/af,de,ix,hl/
;--------------------------------------------------------------------------

get_sostim	ld	a,(curtrk)		;
		call	ixpst			;
		ld	de,sostim.		;
		add	ix,de			;
		push	ix			;
		pop	hl			;
		ret				;

;----------------------------------------------------------------------------
;
;	General replace mechanisms
;	---------------------------
;
;	The replace routines are used both for the replace of PUNCH-IN
;	data in Run Record mode as well as for cut and paste operations
;	on the same sequence or across different sequences
;----------------------------------------------------------------------------

;----------------------------------------------------------------------------
;	Routine to replace new data entered in run/record mode.
;	The routine is called after the user has requested that
;	a replace should be performed.
;
;	The routine is designed to process both Manual and Auto
;	(punch points set ) replace of sequence data
;
;----------------------------------------------------------------------------

do_replace	ld	hl,curtim		;
		ld	de,tmptim		;
		call	val2val			; save orig curtim for restore
		call	get_sostim		; fetch start seq time
		push	hl			; save sostim pointer

.loc1		ld	hl,scra_tim		; fetch relative scra tim
.loc2		pop	de			; fetch sostim pntr
		call	add_24			; do 24 bit add
		ld	hl,adreslt		;
		ld	de,scra_tim		;
		call	val2val			; update scra_tim value
;	here to see if replace data makes new seq longer in time ?
		ld	hl,(tmpend)		; old seq/perf end
		call	fet_evsp		; fetch start of old eos event
		ld	(old_end),hl		;
		call	find_evtm		; find old endtime
		ld	hl,cevtim		;
		ld	de,endtim		;
		call	val2val			; save old endtime
		ld	hl,(scra_end)		; new segments end
		call	fet_evsp		; point end segments event
		ld	(tmpev),hl		; save as temp
		ld	hl,scra_tim		;
		ld	de,ad_rslt		;
		call	val2val			; set offset time for search
		ld	hl,(tmpev)		; fetch end event of scra data
		ld	de,(tmpend)		;
		inc	de			;
		ld	(tmpev),de		; point to start of scra data
		call	find_evtma		; find new segment end time
		ld	hl,endtim		;
		ld	de,cevtim		;
		call	cmp_24			; see if new > old
		jr	nc,.loc3		; no, so perform insert replace
;	here for simple end replace, new greater than old
		call	end_repl		; perform end replace
		jr	.loc5			; now tidy up
;	here for insert replace
.loc3		call	in_repl			; perform insert replace
.loc5		call	up_seqp			; update tmpend and sdu count
		ld	hl,tmptim		;
		ld	de,curtim		;
		call	val2val			; restore original curtim
		ret				; done

;----------------------------------------------------------------------------
;	Routine to replace the new seq data overwriting the end of sequence
;	data ( old) with the new data with respect to the punch in time,
;	which may be  either manual or auto
;
;----------------------------------------------------------------------------

end_repl	call	newshift		; shift new seg to top free mem
		call	start_iet		; adjust start point iet
;	here to shift down new data
		ld	hl,(new_st)		;
		call	get_iet			;
		ld	hl,(new_st)		;
		call	get_nxt			; point to event after seg sos
		ex	de,hl			;
		ld	hl,(new_end)		;
		or	a			;
		sbc	hl,de			; calc count of events
		push	hl			;
		pop	bc			;
		ex	de,hl			; src point in hl
		ld	de,(ins_st)		; dest pointer
		ldir				; perform the copy down of seg
		ret				; done end replace

;----------------------------------------------------------------------------
;	Routine to replace the new seq data ,by performing an insertion
;	operation into the current seq data
;
;	The order of processing is as follows:-
;
;	1.	shift new seg to top of free area
;	2.	calc the punch out point and adjust the end segments iet
;	3.	calc the punch in points offset iet
;	4.	remove the old data between the punch points
;	5.	transfer new data to be inserted
;
;	In	assumes cevtim = end of replace segment time
;
;----------------------------------------------------------------------------

in_repl		call	newshift		; new data to top free mem
		ld	hl,cevtim		;
		call	fetins_end		; fetch end point and time
		jr	c,.loc3			; equal
		ld	(tmpdif),de		; save iet for now
		ld	hl,(new_end)		; eos of new seg
		call	fet_evsp		; point to actual event
		call	get_prev		;
		ld	(tmpev),de		;
		call	get_iet			; fetch the iet
		ld	hl,(tmpdif)		;
		add	hl,de			; calc new iet for end of seg
		ex	de,hl			; result in de
		ld	ix,(tmpend)		;
		push	ix			; save tmpend for now
		ld	ix,(new_end)		;
		ld	(tmpend),ix		;
		call	iet_upd			; update the iet
		or	a			;
		jr	z,.loc2			; no iet extender added
		ld	hl,(new_end)		;
		ld	a,(sdulen)		;
		ld	e,a			;
		ld	d,0			;
		or	a			;
		add	hl,de			; adjust new_end
		ld	(new_end),hl		;
;	here to restor tmpend
.loc2		pop	ix			;
		ld	(tmpend),ix		;
;	here to adjust the start segment iet
.loc3		ld	hl,(curev)		; fetch event end point
		ld	(ins_end),hl		; save it
		call	start_iet		; adjust event before punchin
		call	remov_seg		; remove old data from punch
		call	new_seg			; transfer new punch data
		ret				; done
;----------------------------------------------------------------------------
;	Routine called from Commands to Delete a section of a sequence
;
;	This will delete time and will also remove any events within that
;	section start and end time.
;	The routine checks for valid section markers set, if error then message
;-----------------------------------------------------------------------------

sec_delete	ld	a,(start_sec+2)		; section start set ?
		cp	0ffh			;
		jr	nz,.loc1		; yes..see if end set ?
.loc0		ld	e,1			; set error marker
		ret				;
;	here to check if end section set
.loc1		ld	a,(end_sec+2)		;
		cp	0ffh			;
		jr	z,.loc0			; not set
		ld	a,(modeno)		; seq or perf ?
		bit	2,a			;
		jr	z,.loc1a		; seq
		call	stub?			; see if less than 7 events
		ret	c			; cannot delete stub
;	now check not greater than endtim of seq/perf
.loc1a		call	get_endt		;
		call	get_sostim		;
		ld	de,end_sec		;
		call	add_24			; calc absolute time
		ld	hl,endtim		;
		ld	de,adreslt		; end sec time
		call	cmp_24			; see if less than end time ?
		jr	c,.loc0			; error less than illegal
;	Have valid start and end section, so can continue
		ld	hl,adreslt		;
		ld	de,endtim		;
		call	val2val			; save end sect absolute time
;	calc start section time
		call	get_sostim		;
		ld	de,start_sec		;
		call	add_24			;
		ld	hl,adreslt		;
		ld	de,tmptim		; save start sect absolute time
		call	val2val			;
;	here to calc anytime offset from end_sec to prev event
		ld	hl,endtim		;
		call	fetins_end		; fetch end time and ev pointer
		jr	c,.loc2			; equal to
		ld	(tmpdif),de		; save time offset
		jr	.loc3			;
;	here if time equal
.loc2		ld	de,0			;
		ld	(tmpdif),de		; save offset = 0
.loc3		ld	hl,(curev)		;
		ld	(ins_end),hl		; save end pointer
;	now find the start event
		ld	hl,tmptim		;
		call	fetins_str		; find start sect time offset
		jr	c,.loc4			; equal
		ld	e,(ix+0)		;
		ld	d,(ix+1)		;
		jr	.loc5			;
;	here if no diff between start sect and event
.loc4		ld	hl,(curev)		;
		call	get_prev		;
		ld	(tmpev),de		;
		call	get_iet			;
.loc5		ld	hl,(tmpdif)		; fetch end sect offset time
		add	hl,de			;
		ex	de,hl			;
		push	de			;
		ld	de,(tmpev)		;
		call	get_iet			;
		pop	de			;
		call	iet_upd			; update the iet
		or	a			;
		jr	z,.loc7			; no sdu added or removed
		cp	1			;
		jr	z,.loc6			; ietexn added
		call	sdu_removed		; adjust pointers
		jr	.loc7			;
.loc6		call	sdu_added		; adjust pointers
.loc7		ld	hl,(curev)		;
		ld	(ins_st),hl		;
		or	a			;
		ld	de,(ins_end)		;
		sbc	hl,de			;
		jr	nz,.loc8		; events to remove
		jr	.loc9
.loc8		call	remov_seg		; remove the sectionm data
		call	up_seqp			; uodate seq /perf pointers
.loc9		ld	hl,tmptim		;
		ld	de,curtim		;
		call	val2val			;
		call	timb_set		; forec scan
		ld	e,0			; set delete done status
		ret				;

;----------------------------------------------------------------------------
;	Routine to adjust the event before the point at which new
;	data is to added . It's event time is adjusted to conform with
;	the time to the next new event
;----------------------------------------------------------------------------

start_iet	ld	a,(curtrk)		;
		call	ixpst			;
		ld	hl,scra_tim		;
		call	fetins_str		; fetch insert start time
		jr	c,.loc2			; equal
		ld	l,(ix+0)		;
		ld	h,(ix+1)		; fetch difference
		ld	(tmpdif),hl		; save offset
		jr	.loc3			;
;	here if equal , no diff between cevtim and scar_tim
.loc2		ld	hl,(curev)		;
		call	get_prev		;
		ld	(tmpev),de		;
		call	get_iet			;
		ld	(tmpdif),de		; save diff time
;	here to add the new iet of last event befor new segment
.loc3		ld	de,(new_st)		;
		call	get_iet			; fetch segment sos iet
		ld	hl,(tmpdif)		;
		add	hl,de			; calc new offset
		ex	de,hl			;
		push	de			; save new iet time
		ld	de,(tmpev)		; fetch event to change
		call	get_iet			; fetch it's iet old
		ex	de,hl			; old value to hl
		pop	de			; fetch new time
		or	a			;
		sbc	hl,de			; test if new > old ?
		jr	c,.loc3a		; yes
;	here if new less than old
		call	iet_upd			; update the iet
		or	a			;
		jr	z,.loc4			; no iet removed
		call	sdu_removed		; sdu removed calc pointers
		jr	.loc4
.loc3a		call	iet_upd			; update the iet
		or	a			;
		jr	z,.loc4			; done no ietexn added
		call	sdu_added		; added ietexn ecalc pointers
;	here for update of ins_st
.loc4		ld	hl,(curev)		;
		ld	(ins_st),hl		;
		ret				;
;---------------------------------------------------------------------------
;	Fetch end of sectio or punch out time offset and event
;---------------------------------------------------------------------------

fetins_end	ld	de,curtim		;
		call	val2val			; set up curtim for scan
		call	per_scan		; perform a scan

		call	find_ins		; find event => insert time
		ret	c			; equal
;	here if at some point before next event, need to calc offset to add
		ld	hl,scnet		;
		ld	de,curtim		;
		call	cmp_24			; calc diff
		ld	ix,result		;
		ld	e,(ix+0)		; fetch diff
		ld	d,(ix+1)		;
		or	a			;
		ret				;

fetins_str	ld	de,curtim		;
		call	val2val			; prepare curtim for scan
		call	per_scan		; perform a scan
		call	find_ins		; find event at insert time
		ret	c			; equal
;	here if at some point before next event time
		ld	ix,result		;
		or	a			;
		ret				;

sdu_removed	ld	hl,(curev)		;
		ld	a,(sdulen)		;
		ld	e,a			;
		ld	d,0			;
		or	a			;
		sbc	hl,de			; calc new curev
		ld	(curev),hl		;
		ld	hl,(ins_end)		;
		or	a			;
		sbc	hl,de			;
		ld	(ins_end),hl		;
		ret				;

sdu_added	ld	hl,(curev)		;
		ld	a,(sdulen)		;
		ld	e,a			;
		ld	d,0			;
		or	a			;
		add	hl,de			; calc new curev
		ld	(curev),hl		;
		ld	hl,(ins_end)		;
		add	hl,de			;
		ld	(ins_end),hl		;
		ret				;

;----------------------------------------------------------------------------
;	Routine to perform a scan relative to the current time
;----------------------------------------------------------------------------

per_scan	xor	a			;
		ld	(lncnt),a		;
		push	ix			;
		ld	a,(curtrk)		;
		call	ixpst			;
		ld	l,(ix+sospt.)		;
		ld	h,(ix+sospt.+1)		;
		ld	(scnep),hl		; scnep = sospt
		ld	l,(ix+sostim.)		;
		ld	h,(ix+sostim.+1)	;
		ld	(scnet),hl		;
		ld	a,(ix+sostim.+2)	;
		ld	(scnet+2),a		; scnet = sostim
		call_bank	doscan,1		; do the scan
		call_bank	ininb_p,1		; clear note buffer
		ld	ix,scnep
		ld	e,(ix+0)		; fetch next event
		ld	d,(ix+1)		;
		ld	(curev),de		;
		ld	hl,scnet		;
		pop	ix			;
		ret				;
;----------------------------------------------------------------------------
;	Routine to move the new segment to be inserted to the top of free
;	memory.
;----------------------------------------------------------------------------

newshift	call	nxt_start		; start addr next seq/perf
		ld	a,(sdulen)		;
		add	a,a			;
		ld	e,a			;
		ld	d,0			;
		or	a			;
		sbc	hl,de			; calc new end for segment
		dec	hl			; make one less
		ld	(new_end),hl		;
		ld	de,(tmpend)		; old seq end
		inc	de			;
		ld	hl,(scra_end)		;
		inc	hl			;
		push	hl			; save source
		or	a			;
		sbc	hl,de			;
		push	hl			;
		pop	bc			; count of events to shift
		inc	bc			; adjust count
		pop	hl			; fetch source pointer
		ld	de,(new_end)		; destination
		lddr				; do the shift
		inc	de			;
		ld	(new_st),de		; save new start
		ld	hl,(new_end)		;
		dec	hl			;
		ld	(new_end),hl		; save new end
		ret				; done...
;----------------------------------------------------------------------------
;	Routine to place (insert) new segment data into the old seq
;----------------------------------------------------------------------------

new_seg		equ	$
		ld	de,(new_st)		;
		call	get_iet			;
		ld	hl,(new_st)		;
		call	get_nxt			;
		ld	(new_st),hl		; save new start past sos
		ld	a,(hl)			;
		cp	EOS			; at end already
		jr	z,.loc3			; nowt to do

.loc1		ld	ix,(ins_st)		; point to insert
		call_bank	insert_sdu,2		; make space for sdu
		ld	a,(sdulen)		;
		ld	c,a			;
		ld	b,0			;
		ex	de,hl			;
		ld	hl,(new_st)		; source pointer
		ldir				; copy 1 sdu to seq
		ld	(new_st),hl		; save new src
		ld	(ins_st),de		; save new dst
		ld	a,(hl)			; fetch next event type
		cp	EOS			; end of seq ?
		jr	nz,.loc1		; more
.loc3		ret				;

;---------------------------------------------------------------------------
;	Routine to update the new seq's tmpend, sdu count and free count
;---------------------------------------------------------------------------

up_seqp		ld	a,(curseq)		;
		call_bank	get_index,2		; fetch index to seq/perf
		ld	l,(ix+0)		; fetch start addr
		ld	h,(ix+1)		;
		ld	bc,0			; set start count
		ld	a,(sdulen)		;
		ld	e,a			;
		ld	d,0			;
.loc1		ld	a,(hl)			;
		cp	EOS			; end of seq ?
		jr	z,.loc3			; yep
		add	hl,de			;
		inc	bc			; bump count
		jr	.loc1			; more..
;	here once at end seq
.loc3		inc	bc			;
		ld	ix,(open_lenp)		;
		ld	(ix+0),c		; update header count, sdu's
		ld	(ix+1),b		;
		add	hl,de			; point after eos
		dec	hl			;
		ld	(tmpend),hl		; save new tmpend
;	now calc new free space count
		call	nxt_start		; get start addr next seq/perf
		ld	de,(tmpend)		;
		inc	de			;
		or	a			;
		sbc	hl,de			; calc free count in bytes
		ld	a,(sdulen)		;
		ld	e,a			;
		ld	d,0			;
		call	divide			; calc value in sdu's free
		ld	(sdu_free),hl		; save new free count
		ret				; done....
;----------------------------------------------------------------------------
;	Routine to remove old data between the punch points that is to
;	be replaced.The routine also makes an adjustment to the free count
;----------------------------------------------------------------------------

remov_seg	ld	hl,(ins_end)		; point to punch out event
		ld	de,(ins_st)		; point to punch in event
		or	a			;
		sbc	hl,de			; calc the diff
		ld	a,(sdulen)		;
		ld	e,a			;
		ld	d,0			;
		call	divide			; calc diff in sdu's
		ex	de,hl			; diff in de
		ld	hl,(sdu_free)		;
		or	a			;
		add	hl,de			; update free count
		ld	(sdu_free),hl		;
;
		ld	hl,(tmpend)		;
		inc	hl			;
		ld	de,(ins_end)		;
		or	a			;
		sbc	hl,de			; calc the count
		push	hl			;
		pop	bc			; count in bc
		ld	hl,(ins_end)		;
		ld	de,(ins_st)		;
		ldir				; copy seq data to be kept
		dec	de			;
		ld	(tmpend),de		; save new end
		ret				; done....
;----------------------------------------------------------------------------
;	Routine to search for the event equal to or greater than
;	the insertion time
;----------------------------------------------------------------------------

find_ins	ld	hl,scnet		; next event time
		ld	de,sb_rslt		;
		call	val2val			; copy time for calc
		ld	hl,(curev)		;
.loc1		call	get_prev		; fetch prev event
		ld	(tmpev),de		; update pointer
		call	get_iet			; fetch iet of prev
		ld	hl,sb_rslt		;
		xor	a			; for no transfer
		call	sb_24_16		; do subtract
		ld	hl,curtim		;
		ld	de,sb_rslt		; see if now less ?
		call	cmp_24			;
		jr	z,.loc2			; found event at insert time
		jr	nc,.loc4		; at point less than event
		ld	hl,(tmpev)		; check next
		ld	a,(hl)			;
		cp	SOS			; at start of seq ?
		jr	z,.loc4			; make prev
		jr	.loc1			; see if more...
;	here if event at insert time found... now seee if  any more?
.loc2		ld	hl,(tmpev)		;
		ld	a,(hl)			;
		cp	SOS			;
		jr	z,.loc3			; at SOS
		ld	(curev),hl		; make current
		call	get_prev		;
		ld	(tmpev),de		; save new event point
		call	get_iet			;
		ld	a,d			;
		or	e			;
		jr	nz,.loc3		; done now before insert time
		jr	.loc2			;
;	here for time coincident
.loc3		scf				; set carry
		ret				;
;	here for event not on insert time
.loc4		xor	a			;
		ret				;

;----------------------------------------------------------------------------
;	Routine to perform a 24 bit addition
;	Uses location adreslt as the accumulator
;----------------------------------------------------------------------------

add_24		push	bc			;
		push	ix			;
		push	iy			;
		push	de			;
		pop	iy			; swap to iy
		push	hl			;
		pop	ix			; swap to ix
		ld	bc,3			; count
		ld	de,adreslt		; accumulator
		ldir				; copy val > hl to accum
		ld	ix,adreslt		;
		ld	l,(ix+0)		;
		ld	h,(ix+1)		;
		ld	e,(iy+0)		;
		ld	d,(iy+1)		;
		add	hl,de			;
		ld	(ix+0),l		; save 1st part to accum
		ld	(ix+1),h		;
		ld	a,(ix+2)		; fetch top part for calc
		ld	b,(iy+2)		;
		adc	a,b			;
		ld	(ix+2),a		; save top part result to accum
		pop	iy			;
		pop	ix			;
		pop	bc			;
		ret				; done

;----------------------------------------------------------------------------
;	Utility used to calc pointer hl = hl + sdulen -1
;----------------------------------------------------------------------------

fet_evsp	inc	hl			;
		ld	a,(sdulen)		;
		ld	e,a			;
		ld	d,0			;
		or	a			;
		sbc	hl,de			;
		ret				;

;----------------------------------------------------------------------------
;	Get the addr of the next seq or performance
;----------------------------------------------------------------------------

nxt_start	ld	a,(curseq)		; fetch currently open seq/perf
		call_bank	get_nxtidx,2		; get next index
		jr	c,.loc1			; next is > max seq no
		ld	l,(ix+0)		; fetch addr
		ld	h,(ix+1)		;
		ret				;
.loc1		ld	hl,ends			; set to end
		ret				;
;----------------------------------------------------------------------------
;	Point to next sdu
;----------------------------------------------------------------------------

pnt_nxt		ld	a,(sdulen)		;
		ld	e,a			;
		ld	d,0			;
		add	ix,de			;
		ret				;

;----------------------------------------------------------------------------
;	Check that curtim not greater than end time
;	if so then set to end time
;----------------------------------------------------------------------------

chk_curtim	ld	hl,(tmpend)		;
		dec	hl			; point to eos
		dec	hl			;
		dec	hl			;
		call	find_evtm		; find eos time
		ld	hl,curtim		;
		ld	de,cevtim		; eos time
		call	cmp_24			;
		ret	z			; equal
		ret	c			; less than
		ld	hl,cevtim		;
		ld	de,curtim		;
		call	val2val			; update curtim
		ret				; done
