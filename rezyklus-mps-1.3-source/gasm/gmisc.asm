;*****************************************************************************
;	MPS X1 Source Code.		Copyright ZYKLUS Ltd 1987
;*****************************************************************************
;
;	Module:	GMISC
;
;*****************************************************************************
;	GM	19/05/87
;*****************************************************************************
;
;	Description
;
;	This module contains Bank 0 general utilities used by
;
;	Stop Play
;	Performance Stop Play
;	Stop Record Edit
;	Performance Stop Record Edit
;
;****************************************************************************
;
;	Global Definitions
;
;
; global	fp_dis, fp_dsp1, fp_dsp2, mnu_whlf, mnu_whlb, mnu_enter
; global	fet_mnup, fet_mprc, h_acon, note_con, othr_con, num_con
; global	divide, div_24, subtra_24, cmp_24, sb_24_16, tim2timb
; global	val2tim, tim2val, val2val, mem_vrt1, mem_dsp, mem_conv
; global	mem_free, fspace_i, tim_vrt1, tim_dsp, bar_dsp
; global	tim_calc_i, tim_calc, vrt_str1, vrt_str2, vrt_mes1, vrt_mes2
; global	wrt_vrt1, wrt_vrt2, clr_vrt1, clr_all1, clr_all2, clr_vrt2
; global	clr_all2, clr_s1l1, clr_s1l2, clr_s2l1, clr_s2l2
; global	init_mem, init_var, ixoffset, trn_hl_ix
; global	dspev, ad_24_16

;****************************************************************************
;
;	External Definitions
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
;
;
;	External Routines
;
; extern	cursor_b, cursor_l, cursor_p, cursor_off, cursor_on
; extern	disstr, dwdis, cwdis, wrglob, get_cnf, chn_con, get_seqi
; extern	get_peri, get_seqh, get_perh, calc_sdulen, format_w
; extern	get_reltim, get_sostim, bin2dec, close_seq, close_perf
;
;	gmram externals ( my vram)
;
; extern	state_cur, mnuopt, mnupnt, screen1, screen2, curcur, curval
; extern	sdulen, tmpseq, tmpend, tmpst, pnt_cnf
; extern	notebuf
; extern	quotient, remaind, divisor, result, numval, sdu_free
; extern	num_bt, frc_bt, bar_len, base_stp, stp_len, not_len
; extern	sr_status1, sr_status2, ad_rslt, sb_rslt, endtim, cur_iet
; extern	prv_iet, tmpev, tmpev1, curev, tmpbuf, evcnt, evst, evend
; extern	evdsp_s, evdsp_e, evbuf, cevtim, tmpnxt, notcnt, balcnt
; extern	notbuf, tmpval, tmpval1, maxnot, mobev, nxttim
; extern	numcur, num_val, bt_res, jmpval, endseq
; extern	reltim, decival
; extern	ldiv
; extern	selinl, selcart, wrsglob, chkcart, wrenn  ; Added PK 11/12/87
;
;	External message definitions
;
; extern	str_sp_031, str_sp_032, str_sp_033, str_sp_034
;
;	NVRAM definitions
;
pmasklen	equ	13*24		; 24 pitch masks eack 13 bytes

;	end of nvram

; extern	curcnf, cnfigs, sqhdrs, pfhdrs, sixtab, pixtab, ends
; extern	verif, seqs
; extern	curtim, curtimb
; extern	wrpkey, membnk, cksrce, icppqn, ocppqn, dfmsk, ancpmsk
; extern	mtctl, perlen, curtem, nxtem, nxcnf, curprf, curtp, mocctl
; extern	memima, pmasks, inchn, modeno
;
;	Note !!! these to be added to nvram!!!!!
;
; extern	curseq, open_lenp, open_state
;


CURBNK	=	1		; Bank 1


;
;---------------------------------------------------------------------------
;	Routine to display the current Config's sequence and channel
;	assignments
;
;	/NC/
;---------------------------------------------------------------------------

fp_dis		push	af			;
		push	bc			;
		push	de			;
		push	hl			;
		push	ix			;
		push	iy			;
;
		call	fp_dsp1			; seq & dest to screen1
;
;	Here to write the Config track assignments to the display
;
		call	cursor_off		; turn it off
		xor	a			;
		ld	(state_cur),a		; set cursor off state
		ld	hl,screen1+5		; point to dest data
		ld	b,LNCNT-5		; char count
		ld	a,LN1CL+05		; line 1 col 4
		call	disstr			; write to display
		ld	hl,screen1+45		; point to seq data
		ld	b,LNCNT-5		; char count
		ld	a,LN2CL+05		; line 2 col 4
		call	disstr			; write to display
;
		pop	iy			;
		pop	ix			;
		pop	hl			;
		pop	de			;
		pop	bc			;
		pop	af			;
		ret				;
;
;---------------------------------------------------------------------------
;	Routine to copy the current Config's sequence and channel
;	assignments to screen1 in display format
;
;	/NC/
;---------------------------------------------------------------------------

fp_dsp1		ld	a,(curcnf)		; fetch current cnfg no
		call_bank	get_cnf,2		; obtain it's address
		call	clr_all1		; clear screen1
		ld	hl,screen1+44		; point to line offset
		ld	d,NUMTRK		; number of tracks
.loc1_		ld	a,20h			; space
		ld	(hl),a			;
		inc	hl			;
		ld	a,(ix+ct_seq.)		; fetch seq no for track
		inc	a			; convert to user number
		and	7fh			; range 1-99
		call	h_acon			; convert to ascii
		ld	(hl),b			; ms of seq to screen
		inc	hl			;
		ld	(hl),c			; ls of seq to screen
		inc	hl			;
		ld	bc,NXTTRK		; offset 8 to next track
		add	ix,bc			; point to next track
		dec	d			;
		jr	nz,.loc1_		; back for next
;
;	Here to process the destinations
;
.loc2_		ld	a,(curcnf)		; fetch config no
		call_bank	get_cnf,2		;
		ld	hl,screen1+4		; point to line offset
		ld	b,NUMTRK		; number of tracks
.loc3_		ld	a,20h			; space
		ld	(hl),a			;
		inc	hl			;
		ld	a,(ix+ct_dest.)		; fetch destination
		push	hl			;
		push	bc			;
		call_bank	chn_con,2		; convert dstination
		pop	bc			;
		pop	hl			;
		ld	(hl),d			; bus no
		inc	hl			;
		ld	(hl),e			; chan no
		inc	hl			;
		ld	de,NXTTRK		; offset next track of 8
		add	ix,de			; point to next track
		dec	b			;
		jr	nz,.loc3_		; back for next
		ret				; done

;---------------------------------------------------------------------------
;	Routine to copy the current Config's sequence and channel
;	assignments to screen1 in display format
;	For screen2
;	/NC/
;---------------------------------------------------------------------------

fp_dsp2		ld	a,(curcnf)		; fetch current cnfg no
		call_bank	get_cnf,2		; obtain it's address
		call	clr_all2		; clear screen2
		ld	hl,screen2+44		; point to line offset
		ld	d,NUMTRK		; number of tracks
.loc1_		ld	a,20h			; space
		ld	(hl),a			;
		inc	hl			;
		ld	a,(ix+ct_seq.)		; fetch seq no for track
		inc	a			; convert to user number
		and	7fh			; range 1-99
		call	h_acon			; convert to ascii
		ld	(hl),b			; ms of seq to screen
		inc	hl			;
		ld	(hl),c			; ls of seq to screen
		inc	hl			;
		ld	bc,NXTTRK		; offset 8 to next track
		add	ix,bc			; point to next track
		dec	d			;
		jr	nz,.loc1_		; back for next
;
;	Here to process the destinations
;
.loc2_		ld	a,(curcnf)		; fetch config no
		call_bank	get_cnf,2		;
		ld	hl,screen2+4		; point to line offset
		ld	b,NUMTRK		; number of tracks
.loc3_		ld	a,20h			; space
		ld	(hl),a			;
		inc	hl			;
		ld	a,(ix+ct_dest.)		; fetch destination
		push	hl			;
		push	bc			;
		call_bank	chn_con,2		; convert dstination
		pop	bc			;
		pop	hl			;
		ld	(hl),d			; bus no
		inc	hl			;
		ld	(hl),e			; chan no
		inc	hl			;
		ld	de,NXTTRK		; offset next track of 8
		add	ix,de			; point to next track
		dec	b			;
		jr	nz,.loc3_		; back for next
		ret				; done


;***************************************************************************
;
;	MENU HANDLER UTILITIES
;
;***************************************************************************
;
;	Routine to decide on the action required for a forward wheel
;	when processing a menu.
;	The routine uses the following variables which reflect the
;	current menu state.
;
;	mnupnt		contains pointer to current menu descriptor
;	mnuopt		contains offset to the current option
;
;	In:		none
;
;	Out:		a	dispatch type , 0=branch, 1=call
;			f	C set
;			hl	process to invoke
;
;	/a,f,hl/
;---------------------------------------------------------------------------

mnu_whlf	push	bc			;
		push	de			;
		push	ix			;
		push	iy			;
;
		call	fet_mnup		; point to menu option
.loc2_		ld	a,(ix+mn_fwd.)		; fetch forward option index
		cp	0ffh			; test if process invoke?
		jr	z,.loc3_			; yes
;
;	here if no process, save the forward option number
;
		ld	(mnuopt),a		; save new option number
		call	fet_mnup		; fetch pointer to new opt
		ld	a,(ix+mn_pos.)		; fetch new cursor position
		ld	(curval),a		; save the cursor value
		call	cursor_p		; position cursor
		scf				; set no dispatch
		jr	.loc4_			; exit
;
;	here for process to invoke
;
.loc3_		call	fet_mprc		; fetch process to invoke?
;
.loc4_		pop	iy			;
		pop	ix			;
		pop	de			;
		pop	bc			;
		ret				;
;
;----------------------------------------------------------------------------
;	Routine to decide on the action required for a backward wheel
;	when processing a menu.
;	The routine uses the following variables which reflect the
;	current menu state.
;
;	mnupnt		contains pointer to current menu descriptor
;	mnuopt		contains offset to the current option
;
;	In:		none
;
;	Out:		a	dispatch type , 0=branch, 1=call
;			f	C set
;			hl	process to invoke
;
;	/a,f,hl/
;---------------------------------------------------------------------------

mnu_whlb	push	bc			;
		push	de			;
		push	ix			;
		push	iy			;
;
;
		call	fet_mnup		; point to menu option
.loc2_		ld	a,(ix+mn_bck.)		; fetch backward option index
		cp	0ffh			; test if process invoke?
		jr	z,.loc3_			; yes
;
;	here if no process, save the backward option number
;
		ld	(mnuopt),a		; save new option number
		call	fet_mnup		; fetch pointer new option
		ld	a,(ix+mn_pos.)		; fetch new cursor position
		ld	(curval),a		; save cursor value
		call	cursor_p		; position cursor
		scf				; set no dispatch
		jr	.loc4_			; exit
;
;	here for process to invoke
;
.loc3_		call	fet_mprc		; fetch process to invoke?
;
.loc4_		pop	iy			;
		pop	ix			;
		pop	de			;
		pop	bc			;
		ret				;
;
;----------------------------------------------------------------------------
;	Routine to decide on the action required when enter key is pressed
;	when processing a menu.
;	The routine uses the following variables which reflect the
;	current menu state.
;
;	mnupnt		contains pointer to current menu descriptor
;	mnuopt		contains offset to the current option
;
;	In:		none
;
;	Out:		a	dispatch type , 0=branch, 1=call
;			f	C set
;			hl	process to invoke
;
;	/a,f,hl/
;---------------------------------------------------------------------------

mnu_enter	push	bc			;
		push	de			;
		push	ix			;
		push	iy			;
;
		call	fet_mnup		; fetch menu descriptor pntr
		call	fet_mprc		; fetch process to invoke
;
.loc4_		pop	iy			;
		pop	ix			;
		pop	de			;
		pop	bc			;
		ret				;
;
;----------------------------------------------------------------------------
;	Routine to fetch the pointer to the current menu option for
;	the current descriptor.
;
;	/a,f,ix,de,bc/
;----------------------------------------------------------------------------

fet_mnup	ld	ix,(mnupnt)		; fetch current descriptor
		ld	a,(mnuopt)		; fetch current offset
		or	a			;
		jr	z,.loc2_			; have the pointer
		ld	b,a			;
		ld	de,OPENT		; option offset value 5
.loc1_		add	ix,de			;
		djnz	.loc1_			;
.loc2_		ret				;
;
;----------------------------------------------------------------------------
;	Routine to fetch process to invoke for the current menu option for
;	the current descriptor.
;
;	In:	ix	point to current option block
;
;	Out:	hl	process to invoke
;		a	branch type 1=branch, 0=call
;		f	C set if no dispatch
;
;	/a,f,de,hl/
;----------------------------------------------------------------------------
fet_mprc	ld	e,(ix+mn_prc.)		; ls of process
		ld	d,(ix+mn_prc.+1)	; ms of process
		ld	hl,0			;
		xor	a			; clear carry
		sbc	hl,de			; is process = 0
		ex	de,hl			;
		jr	z,.loc2_			; yes so no dispatch
;
		ld	a,1			; set branch type dispatch
;dummy for now	ld	a,(ix+mn_dsp.)		; fetch dispatch type
		scf				;
		ccf				; set dispatch required
		ret				;
;
.loc2_		scf				; no dispatch
		ret				;
;
;----------------------------------------------------------------------------
;	Routine to dispatch an event
;	The routine is called after a call to routev and decides on
;	whether to call or branch to the process pointed to by hl.
;	B reg bit 0 set on entry indicates a jmp is required.
;---------------------------------------------------------------------------

dspev		ld	(jmpval),hl		; save process to invoke
		bit	0,b			; jmp or call ?
		jr	z,.loc1			; It's a call dispatch
		pop	hl			; remove return for branch
		ld	hl,(jmpval)		;
		jp	bjp			; branch to new process
;	here for call
.loc1		call	bcall			; call brancher
dspret		ret				;

;
;***************************************************************************
;
;	GENERAL CONVERSION UTILITIES
;
;***************************************************************************
;
;---------------------------------------------------------------------------
;	Routine to convert hex < 100 to ascii decimal
;
;	In:	a	hex value to convert
;
;	Out:	b	ms ascii char
;		c	ls ascii char
;
;	/a,b,c/
;---------------------------------------------------------------------------

h_acon		push	de			;
		push	hl			;
		push	ix			;
		push	iy			;
;
		cp	0			;
		jr	nz,.loc			;
		ld	b,20h			;
		ld	c,"T"			; Thru seq
		jr	.loc1_
;
.loc		cp	100			; check range
		jr	c,.loc2_			; okay so do conversion
		ld	b,"9"			;
		ld	c,"9"			;
;
.loc1_		pop	iy			;
		pop	ix			;
		pop	hl			;
		pop	de			;
		ret				;
;
.loc2_		ld	bc,0			;
		ld	d,a			;
		bit	0,d			; check 1st bit
		jr	z,.loc3_			;
		inc	c			; update ls value
.loc3_		bit	1,d			; check 2nd bit
		jr	z,.loc3a_		;
		ld	a,c			;
		add	a,2			;
		ld	c,a			;
.loc3a_		bit	2,d			;
		jr	z,.loc4_			;
		ld	a,c			;
		add	a,4			;
		call	cartst			; chk if carry ?
		ld	c,a			;
.loc4_		bit	3,d			;
		jr	z,.loc5_			;
		ld	a,c			;
		add	a,8			;
		call	cartst			;
		ld	c,a			;
.loc5_		bit	4,d			;
		jr	z,.loc6_			;
		inc	b			;
		ld	a,c			;
		add	a,06			;
		call	cartst			;
		ld	c,a			;
.loc6_		bit	5,d			;
		jr	z,.loc8_			;
		ld	a,b			;
		add	a,3			;
		ld	b,a			;
		ld	a,c			;
		add	a,2			;
		call	cartst			;
		ld	c,a			;
.loc8_		bit	6,d			;
		jr	z,.loc9_			;
		ld	a,b			;
		add	a,6			;
		ld	b,a			;
		ld	a,c			;
		add	a,4			;
		call	cartst			;
		ld	c,a			;
.loc9_		ld	a,b			;
		add	a,"0"			; convert to ascii
		ld	b,a			;
		ld	a,c			;
		add	a,"0"			; convert to ascii
		ld	c,a			;
		jp	.loc1_			; exit... finished
;
cartst		cp	9			;
		jr	z,carts1		;
		jr	nc,carts2		;
carts1		ret				;
carts2		sub	0ah			;
		inc	b			;
		ret				;
;
;---------------------------------------------------------------------------
;	Routine to convert a MIDI note number into display format
;	In:	a	MIDI note code 0-127
;
;	Out:	a	note name in ascii (A-G)
;		b	0=no sharp 1=sharp required
;		c	octave number in ascii
;	/a,b,c,f/
;---------------------------------------------------------------------------

note_con	push	de			;
		push	hl			;
		push	ix			;
		push	iy			;
;
		ld	e,a			;
		ld	d,0			;
		push	de			;
		pop	ix			; index for tables
		ld	de,char			; point sharp required table
		push	ix			; save index offset
		add	ix,de			; point
		ld	b,(ix+0)		; fetch if sharp required
;
		pop	ix			;
		push	ix			;
		ld	de,octave		; point to octave number
		add	ix,de			;
		ld	c,(ix+0)		; fetch octave
		pop	ix			;
		ld	de,sharp		;
		add	ix,de			; point to note name
		ld	a,(ix+0)		; fetch note name
;
		pop	iy			;
		pop	ix			;
		pop	hl			;
		pop	de			;
		ret				;
;
;---------------------------------------------------------------------------
;	Tables used by note_con for converting MIDI note code into
;	display format
;---------------------------------------------------------------------------

sharp		defb	"CCDDEFFG"
		defb	"GAABCCDD"
		defb	"EFFGGAAB"
		defb	"CCDDEFFG"
		defb	"GAABCCDD"
		defb	"EFFGGAAB"
		defb	"CCDDEFFG"
		defb	"GAABCCDD"
		defb	"EFFGGAAB"
		defb	"CCDDEFFG"
		defb	"GAABCCDD"
		defb	"EFFGGAAB"
		defb	"CCDDEFFG"
		defb	"GAABCCDD"
		defb	"EFFGGAAB"
		defb	"CCDDEFFG"
;
octave		defb	"------------"
		defb	"------------"
		defb	"000000000000"
		defb	"111111111111"
		defb	"222222222222"
		defb	"333333333333"
		defb	"444444444444"
		defb	"555555555555"
		defb	"666666666666"
		defb	"777777777777"
		defb	"888888888888"
		defb	"999999999999"
;
char
		defb	0,1,0,1,0,0,1,0
		defb	1,0,1,0,0,1,0,1
		defb	0,0,1,0,1,0,1,0
		defb	0,1,0,1,0,0,1,0
		defb	1,0,1,0,0,1,0,1
		defb	0,0,1,0,1,0,1,0
		defb	0,1,0,1,0,0,1,0
		defb	1,0,1,0,0,1,0,1
		defb	0,0,1,0,1,0,1,0
		defb	0,1,0,1,0,0,1,0
		defb	1,0,1,0,0,1,0,1
		defb	0,0,1,0,1,0,1,0
		defb	0,1,0,1,0,0,1,0
		defb	1,0,1,0,0,1,0,1
		defb	0,0,1,0,1,0,1,0
		defb	0,1,0,1,0,0,1,0
;
;--------------------------------------------------------------------------
;	Routine to convert valid events other than notes into a
;	displayable form
;	In:	a	event id
;	Out:	b	top portion of display
;		c	bottom portion of display
;--------------------------------------------------------------------------

othr_con	push	de			;
		push	hl			;
		ld	hl,othrtab		; point to valid event table
		ld	b,othrend		; count of entries
		ld	de,3			; length of each entry

.loc1		cp	(hl)			; same as event
		jr	z,.loc2			; yes found
		or	a			;
		add	hl,de			; point to next entry
		djnz	.loc1			; more....
;	event not found
		ld	b,"?"			;
		ld	c," "			;
		jr	.loc3			; finished
;	here if event found
.loc2		inc	hl			;
		ld	b,(hl)			; fetch top part
		inc	hl			;
		ld	c,(hl)			; fetch bottom part
.loc3		pop	hl			;
		pop	de			;
		ret				;

;--------------------------------------------------------------------------
;	Table of non note event display forms
;--------------------------------------------------------------------------

othrtab		defb	CF_ON			;
		defb	DOWN, "f"		;
		defb	CF_OF			;
		defb	UP, "f"			;
		defb	GAT_ON			;
		defb	DOWN, "g"		;
		defb	GAT_OF			;
		defb	UP, "g"			;
		defb	MI_PPR			;
		defb	"*m"			;
		defb	CKEY_P			;
		defb	DOWN, "1"		;
		defb	CKEY_P+1		;
		defb	DOWN, "2"		;
		defb	CKEY_P+2		;
		defb	DOWN, "3"		;
		defb	CKEY_P+3		;
		defb	DOWN, "4"		;
		defb	CKEY_P+4		;
		defb	DOWN, "5"		;
		defb	CKEY_P+5		;
		defb	DOWN, "6"		;
		defb	CKEY_P+6		;
		defb	DOWN, "7"		;
		defb	CKEY_P+7		;
		defb	DOWN, "8"		;
		defb	CKEY_P+8		;
		defb	DOWN, "9"		;
		defb	CKEY_P+9		;
		defb	DOWN, N10		;
		defb	CKEY_P+10		;
		defb	DOWN, N11		;
		defb	CKEY_P+11		;
		defb	DOWN, N12		;
		defb	MI_CM			;
		defb	"*m"			;
		defb	CKEY_R			;
		defb	UP, "1"			;
		defb	CKEY_R+1		;
		defb	UP, "2"			;
		defb	CKEY_R+2		;
		defb	UP, "3"			;
		defb	CKEY_R+3		;
		defb	UP, "4"			;
		defb	CKEY_R+4		;
		defb	UP, "5"			;
		defb	CKEY_R+5		;
		defb	UP, "6"			;
		defb	CKEY_R+6		;
		defb	UP, "7"			;
		defb	CKEY_R+7		;
		defb	UP, "8"			;
		defb	CKEY_R+8		;
		defb	UP, "9"			;
		defb	CKEY_R+9		;
		defb	UP, N10			;
		defb	CKEY_R+10		;
		defb	UP, N11			;
		defb	CKEY_R+11		;
		defb	UP, N12			;
		defb	MI_PRG			;
		defb	"*m"			;
		defb	LTPSPE			;
		defb	"*p"			;
		defb	HTPSPE			;
		defb	"*p"			;
		defb	TEMSPE			;
		defb	"*t"			;
		defb	TEMINC			;
		defb	"+t"			;
		defb	TEMDEC			;
		defb	"-t"			;
		defb	CNFSPE			;
		defb	"*c"			;
		defb	MI_CPR			;
		defb	"*m"			;
		defb	MI_PB			;
		defb	"*m"			;
		defb	SOS			;
		defb	RGHT, " "		;
		defb	EOS			;
		defb	LEFT, " "		;

othrend		equ	( $ - othrtab) / 3

;---------------------------------------------------------------------------
;	Routine to convert a 16 bit number into a 5 char ascii dec format.
;	Leading zero's will be supressed.
;	The 5 char number string will be saved in vram at location "numval".
;	In:	hl	16 bit value to convert
;	/NC/
;---------------------------------------------------------------------------

num_con		push	af			;
		push	bc			;
		push	de			;
		push	hl			;
		push	ix			;
;
		ld	(numcur),hl		; save residue of 16 bit number
		ld	ix,numval		; point to area to save
		ld	a,30h			; "0"
		ld	b,5			;
.loc		ld	(ix+0),a		; init 5 chars to 00000
		inc	ix			;
		djnz	.loc			; more....
;
		ld	ix,numval		;
		ld	hl,(numcur)		;
		ld	a,h			;
		or	l			;
		jp	z,num_exit		; number is zero
;	Check if number > 10,000
		ld	hl,(numcur)		;
		ld	de,10000		;
		call	subtra			;
		jr	z,.loc1			; it is 10,000
		jr	c,.loc2			; it's less than 10,000
;	here to calc number of 10 thous
		call	tenthou			;
		jp	c,num_ret		; exact number of 10,000's
		jr	.loc2			; now check 1,000's
.loc1		ld	a,31h			; 10,000 exactly
		ld	(ix+0),a		;
		jp	num_ret			;
;	here to check thousands
.loc2		ld	hl,(numcur)		;
		ld	de,1000			;
		call	subtra			;
		jr	z,.loc3			; exactly 1000
		jr	c,.loc4			; it's less than 1,000
;	here to calc number of 1,000's
		call	thous			;
		jp	c,num_ret		; exact number of 1,000's
		jr	.loc4			; now check hundreds
;	 here if exactly 1,000
.loc3		ld	(ix+1),31h		;
		jp	num_ret			; done....
;	here to check hundreds
.loc4		ld	hl,(numcur)		;
		ld	de,100			;
		call	subtra			;
		jr	z,.loc5			; exactly 100
		jr	c,.loc6			; less than 100
;	here to calculate number of hundreds
		call	hunds			;
		jr	c,num_ret		; exact number 100's
		jr	.loc6			; do less than 100
;	here if exactly 100
.loc5		ld	(ix+2),31h		;
		jp	num_ret			;
;	here for less than 100
.loc6		ld	hl,(numcur)		;
		ld	a,l			;
		or	a			;
		jr	z,num_ret		; finished
		call	h_acon			; do less than 100 convert
		ld	(ix+3),b		; save tens
		ld	(ix+4),c		; save units
;	here to remove leading zero's
num_ret		ld	b,5			;
.loc7		ld	a,(ix+0)		; fetch ascii number
		cp	"0"			;
		jr	nz,num_exit		; finished leading zero
		ld	(ix+0),20h		; replace with space
		inc	ix			; next
		djnz	.loc7			; more....
;
num_exit	pop	ix			;
		pop	hl			;
		pop	de			;
		pop	bc			;
		pop	af			;
		ret				;
;
;---------------------------------------------------------------------------
;	Utility routines used by num_con
;---------------------------------------------------------------------------

tenthou		ld	hl,(numcur)
		ld	de,60000
		call	subtra
		jr	z,.loc1			; it's = 60,000
		jr	nc,.loc2		; it's > 60,000
		jr	.loc3			; it's < 60,000
; 	here if = 60,000
.loc1		ld	(ix+0),"6"		;
		scf				; finished status
		ret				;
;	here if > 60,000
.loc2		ld	(ix+0),"6"		;
		ld	(numcur),hl		; save residue
		scf				;
		ccf				; set more to status
		ret
;	here if less than 60,000 calc how many
.loc3		ld	hl,(numcur)		;
		ld	de,10000		;
		ld	a,0			;
.loc4		call	subtra			;
		jr	z,.loc7			; exact number of 10,000's
		jr	c,.loc5			; got number of 10,000's
		inc	a			;
		jr	.loc4			; more....
; 	here to calc the residue
.loc5		ld	b,a			; count of 10,000's
		ld	hl,0			;
.loc6		add	hl,de			;
		djnz	.loc6			;
		ex	de,hl			;
		ld	hl,(numcur)		; fetch residue
		call	subtra			; calc new residue
		ld	b,30h			;
		add	a,b			; convert num of 10,000's
		ld	(ix+0),a		; save number 10,000's
		ld	(numcur),hl		; save new residue
		scf				;
		ccf				;
		ret				;
;	here if number an exact number of 10,000's
.loc7		ld	b,30h
		add	a,b			; conv to ascii dec
		ld	(ix+0),a		; save
		scf				; finished status
		ret				;
;
;--------------------------------------------------------------------------
;	Calculate the number of thousands
;--------------------------------------------------------------------------

thous		ld	hl,(numcur)		;
		ld	de,1000			;
		inc	ix			;
		call	check			; do calc
		dec	ix			;
		ret				;
;-------------------------------------------------------------------------
;	Calculate the number of hundreds
;-------------------------------------------------------------------------

hunds		ld	hl,(numcur)		;
		ld	de,100			;
		inc	ix			;
		inc	ix			;
		call	check			; do calc
		dec	ix			;
		dec	ix			;
		ret				;
;--------------------------------------------------------------------------
;	16 bit subtract
;--------------------------------------------------------------------------

subtra		scf
		ccf
		sbc	hl,de
		ret
;--------------------------------------------------------------------------
;	Check called by thous and hunds does a division to determine
;	how many thous or hunds their are
;--------------------------------------------------------------------------

check		ld	a,0			;
.loc1		call	subtra			;
		jr	z,.loc2			; exact number
		jr	c,.loc3			; number of
		inc	a			;
		jr	.loc1			; more....
;	here if exact number
.loc2		ld	b,30h			;
		add	a,b			; convert to ascii number
		ld	(ix+0),a		;
		scf				;
		ret				;
;	here to calc the residue
.loc3		ld	b,a			; count of number of
		ld	hl,0			;
.loc4		add	hl,de			;
		djnz	.loc4			; more....
		ex	de,hl			;
		ld	hl,(numcur)		; fetch residue
		call	subtra			; calc new residue
		ld	b,30h			;
		add	a,b			; number of conv to ascii num
		ld	(numcur),hl		; save new residue
		ld	(ix+0),a		; save number of
		scf				;
		ccf				;
		ret				;
;
;---------------------------------------------------------------------------
;	Routine to divide two 16 bit numbers
;	In:	hl	dividend
;		de	divisor
;	Out:	hl	quotient
;		de	remainder
;	/de,hl/
;---------------------------------------------------------------------------

divide		push	af			;
		push	bc			;
		push	ix			;
		push	iy			;
;
.loc1		ld	c,l			;
		ld	a,h			;
		ld	hl,0			;
		ld	b,16			;
		or	a			; clr carry
;
.loc2		rl	c			;
		rla				;
		rl	l			;
		rl	h			;
		push	hl			;
		sbc	hl,de			;
		ccf				;
		jr	c,.loc3			;
		ex	(sp),hl			;
.loc3		inc	sp			;
		inc	sp			;
		djnz	.loc2			;
;	shift last carry into quotient
		ex	de,hl			;
		rl	c			;
		ld	l,c			;
		rla				;
		ld	h,a			;
		pop	iy			;
		pop	ix			;
		pop	bc			;
		pop	af			;
		ret				;
;
;---------------------------------------------------------------------------
;	Routine to divide two 24bit numbers
;	The result of the operation is saved in the following
;	3byte fields in vram
;	quotient	the result of the divide
;	remaind		the residue of the divide
;
;	In:	hl	pointer to dividend
;		de	pointer to divisor
;	both dividend and divisor are left uncorrupted
;	/a,f,hl,de/
;---------------------------------------------------------------------------

div_24		push	bc			;
		ex	de,hl
		ld	c,(hl)
		inc	hl
		ld	b,(hl)		; Divisor in bc
;
		ex	de,hl
		ld	e,(hl)
		inc	hl
		ld	d,(hl)
		inc	hl
		ld	l,(hl)		; Dividend in lde
;
		call	ldiv
		ld	(quotient),de
		ld	(remaind),hl
		xor	a
		ld	(quotient+2),a
		ld	(remaind+2),a
		pop	bc
		ret
;
;
;--------------------------------------------------------------------------
;	Routine to subtract two 24 bit numbers
;	the result of the subtract is placed in memory in "result"
;	In:	hl	points to accumulator value
;		de	points to value to subtract
;	/a,f,hl,de/
;--------------------------------------------------------------------------

subtra_24	push	bc			;
						;
		push	de			;
		ld	de,result		;
		ld	bc,3			;
		ldir				; transfer accumulator
;	accumulator value now in result memory field
						;
		pop	hl			;
		ld	e,(hl)			;
		inc	hl			;
		ld	d,(hl)			;
		inc	hl			;
		ld	b,(hl)			; bde is value to subtract
						;
		ld	hl,(result)		;
		or	a			;
		sbc	hl,de			;
		ld	(result),hl		;
						;
		ld	a,(result+2)		;
		sbc	a,b			;
		ld	(result+2),a		;
						;
		pop	bc			;
		ret				;
;
;-------------------------------------------------------------------------
;	Compare to 24 bit numbers
;	In:	hl points to accumulator value
;		de points to value to compare
;	Out:	(result) has 24 bit result
;		f	c set if -ve , z set if =
;-------------------------------------------------------------------------

cmp_24		call	subtra_24		;
		ret	c			; -ve
		ld	ix,result		;
		ld	a,(ix+0)		;
		or	(ix+1)			;
		or	(ix+2)			;
		ret				; z set if =

;--------------------------------------------------------------------------
;	Add a 16 bit number to a 24 bit number
;	In	hl	points to 24 bit value
;		de	value to add
;		a	= 0 if should use current ad_rslt value
;	Out	result of add in ad_rslt
;--------------------------------------------------------------------------

ad_24_16	push	bc			;
		or	a			;
		jr	z,.loca			;
						;
		ld	bc,3			;
		push	de			;
		ld	de,ad_rslt		;
		ldir				;
		pop	de			;
						;
.loca		ld	hl,(ad_rslt)		;
		add	hl,de			;
		ld	(ad_rslt),hl		;
		jr	nc,.loc2		;
						;
		ld	hl,ad_rslt+2		;
		inc	(hl)			;
						;
.loc2		pop	bc			;
		ret				;

;----------------------------------------------------------------------------
;	subtract a 16 bit value from a 24 bit value
;	spec as for ad_24_16
;	f	c set if -ve , z set if 0
;----------------------------------------------------------------------------

sb_24_16	push	bc			;
		or	a			;
		jr	z,.loca			;
						;
		ld	bc,3			;
		push	de			;
		ld	de,sb_rslt		;
		ldir				;
		pop	de			;
						;
.loca		ld	b,0			; 'Dummy' top byte
		ld	hl,(sb_rslt)		;
		or	a			; Reset carry
		sbc	hl,de			;
		ld	(sb_rslt),hl		;
						;
		ld	a,(sb_rslt+2)		;
		sbc	a,b			;
		ld	(sb_rslt+2),a		;
		jr	c,.locaa		; carry set
		or	l			;
		or	h			;
						;
.locaa		pop	bc			;
		ret				;

;-------------------------------------------------------------------------
;	3 byte copy utilities
;-------------------------------------------------------------------------

tim2timb	push	bc			;
		push	de			;
		push	hl			;

		ld	hl,curtim		;
		ld	de,curtimb		;
		ld	bc,3			;
		ldir				;

		pop	hl			;
		pop	de			;
		pop	bc			;
		ret				;

val2tim		push	bc			;
		push	de			;
		push	hl			;

		ld	de,curtim		;
		ld	bc,3			;
		ldir				;

		pop	hl			;
		pop	de			;
		pop	bc			;
		ret				;

tim2val		push	bc			;
		push	de			;
		push	hl			;

		ld	hl,curtim		;
		ld	bc,3			;
		ldir				;

		pop	hl			;
		pop	de			;
		pop	bc			;
		ret				;

val2val		push	bc			;
		push	de			;
		push	hl			;

		ld	bc,3			;
		ldir				;

		pop	hl			;
		pop	de			;
		pop	bc			;
		ret				;

;**************************************************************************
;
;	MEMORY FREE and BAR and BEAT Utilities
;
;**************************************************************************
;
;--------------------------------------------------------------------------
;	Routine to write the % of free memory to virtual screen1
;	/a,f/
;--------------------------------------------------------------------------

mem_vrt1	push	bc			;
		push	de			;
		push	hl			;
		push	ix			;
;
		call	mem_free		; calc memory free %
		call	mem_conv		; mem % to display form
		ld	(ix+44),b		; ms of % mem to screen1
		ld	(ix+45),c		; ls of % mem
		ld	(ix+46),"%"		;
;
		pop	ix			;
		pop	hl			;
		pop	de			;
		pop	bc			;
		ret				;
;
;---------------------------------------------------------------------------
;	Routine to write the % of free memory to the display
;	/a,f/
;---------------------------------------------------------------------------

mem_dsp		push	bc			;
		push	de			;
		push	hl			;
		push	ix			;
;
		call	mem_free		; calc memory free %
		call	mem_conv		; conv % to display form
		ld	a,(modeno)		; seq or perf ?
		bit	2,a			;
		jr	z,.loc1			; seq
		ld	a,LN1CL+09		; curs pos for perf
		jr	.loc2			;
.loc1		ld	a,LN2CL+04		; line 2 col 4
.loc2		call	cwdis			; position cursor
		ld	a,b			; ms of mem %
		call	dwdis			; to display
		ld	a,c			; ls ofmem %
		call	dwdis			; to display
;
		pop	ix			;
		pop	hl			;
		pop	de			;
		pop	bc			;
		ret				;
;
;--------------------------------------------------------------------------
;	Convert % memory free to display form
;--------------------------------------------------------------------------

mem_conv	ld	a,l			; fetch result
		call	h_acon			; conv to ascii dec
		ld	ix,screen1		;
		ld	a,"T"			;
		cp	c			;
		jr	nz,.loc1		; not zero
		ld	b,30h			; set zero
		ld	c,30h			;
.loc1		ret				;
;
;--------------------------------------------------------------------------
;	Routine to calc the % of memory free in a memory bank
;	uses MAXFREE equ 267 (val for mem bank if compacted and just SOS/EOS
;	for each seq and perf) divided by 100
;	Out:	l	contains result in binary
;--------------------------------------------------------------------------

mem_free	ld	hl,0			;
		ld	de,(sdu_free)		; fetch the free count
		ld	a,(sdulen)		; number of bytes per sdu
		ld	b,a			;
.loc1		add	hl,de			; turn into byte value
		djnz	.loc1			;
;	now have count of free bytes in memory bank in hl
		ld	de,MAXFREE		; max free value
		call	divide			; calc % mem left
		ret				; result in l
;
;--------------------------------------------------------------------------
;	Routine to initialise the free count for the current open
;	seq or performance. Called form stop record edit immediately after
;	opening of seq or perf
;	In:	a	0  for seq
;			1 for perf
;	/ all/
;--------------------------------------------------------------------------

fspace_i	or	a			; chk seq or perf
		jr	nz,.loc1		; it's a perf
		ld	a,(curseq)		; fetch opened seq
		call_bank	get_seqi,2		; point to it's index
		jr	.loc2			;
;	here if perf opened
.loc1		ld	a,(curseq)		;
		call_bank	get_peri,2		; fetch perf's index
;	here to calc total mem available for seq or perf
.loc2		call_bank	calc_sdulen,2		; max len returned in de
		ld	ix,(open_lenp)		; fetch pnt to current len seq
		ld	e,(ix+0)		; ls of sdu event count
		ld	d,(ix+1)		;
		or	a			; clear carry
		sbc	hl,de			; calc free space in sdu's
		dec	hl			;
		ld	(sdu_free),hl		; save free space count
		ret
;
;---------------------------------------------------------------------------
;	Routine to write time representation
;	Time is written in BAR ,BEAT and Frac of beat to the screen1
;	buffer area
;	In:	hl	points to 24 bit time to represent
;	/a,f,hl/
;---------------------------------------------------------------------------

tim_vrt1	push	bc			;
		push	de			;
		push	ix			;
;
		call	tim_calc		; calc bar,beat and frac
;	write bar number to screen1
		ld	a,LN1CL+17		; cursor pos
		ld	b,5			; char count
		ld	hl,num_val		; point to bar string
		call	vrt_str1		; copy to screen1
;	now convert number of beats
		ld	a,(num_bt)		;
		call	h_acon			; conv to ascii dec
		ld	ix,screen1		;
		ld	(ix+56),b		; save ms of beat
		ld	(ix+57),c		; save ls of beat
;	now count frac of beats
		ld	a,(frc_bt)		;
		inc	a			; conv to user units
		ld	hl,decival		;
		call	bin2dec			; binary to dec calc
		ld	hl,decival		;
		ld	a,(hl)			; fetch ls char
		ld	(ix+59),a		;
		inc	hl			;
		ld	a,(hl)			;
		ld	(ix+60),a		;
		inc	hl			;
		ld	a,(hl)			;
		ld	(ix+61),a		;
		pop	ix			;
		pop	de			;
		pop	bc			;
		ret				;

;
;---------------------------------------------------------------------------
;	Routine to write time representation
;	Time is written in BAR ,BEAT and Frac of beat to the DISPLAY
;	In:	de	points to 24 bit time to represent
;	/a,f,hl/
;---------------------------------------------------------------------------


tim_dsp		push	bc			;
		push	de			;
		push	ix			;
;
		ex	de,hl			; Time to hl
		call	tim_calc		; calc bar,beat and frac
;	write bar number to screen1
		ld	a,LN1CL+17		; cursor pos
		ld	b,5			; char count
		ld	hl,num_val		; point to bar string
		call	disstr			; copy to screen1
;	now convert number of beats
		ld	a,(num_bt)		;
		call	h_acon			; conv to ascii dec
		ld	a,(modeno)		;
		bit	2,a			; per or seq
		jr	z,.loc1			; seq
		ld	a,LN1CL+26		;
		jr	.loc2			;
.loc1		ld	a,LN2CL+16		; curs pos
.loc2		call	cwdis			; set cursor
		ld	a,b			; ms of beat
		call	dwdis			;
		ld	a,c			; ls of beat
		call	dwdis			;
;	no frac of beats done by run /record
		pop	ix			;
		pop	de			;
		pop	bc			;
		ret				;
;
;---------------------------------------------------------------------------
;	Routine to write time representation
;	Time is written in BAR form  to the DISPLAY
;	In:	hl	points to 24 bit time to represent
;	/a,f,hl/
;---------------------------------------------------------------------------

; DON'T THINK IT IS USED ??? (2/11/87)
bar_dsp		nop				;
;		push	bc			;
;		push	de			;
;		push	ix			;
;
;		call	tim_calc		; calc bar,beat and frac
;	write bar number to screen1
;		ld	a,LN1CL+16		; cursor pos
;		ld	b,5			; char count
;		ld	hl,num_val		; point to bar string
;		call	disstr			; copy to screen1
;
;		pop	ix			;
;		pop	de			;
;		pop	bc			;
		ret				;
;
;---------------------------------------------------------------------------
;	Initialise the parameters to be used for BAR and BEAT
;	calculation.
;	Assumes that (curseq) contains the number of the current
;	Record/Edit sequence.
;	In:	a	0 for seq
;			1 for perf
;---------------------------------------------------------------------------

tim_calc_i	or	a			; seq or perf
		jr	nz,.loc1		; perf
		ld	a,(curseq)		; fetch RE seq
		call_bank	get_seqh,2		; point to header data
		jr	.loc2			;
.loc1		ld	a,(curseq)		; fetch re perf
		call_bank	get_perh,2		; point to header data
.loc2		ld	a,(ix+h_ts.)		; fetch time signature
		and	07h			; denomimator only
		ld	de,0			;
		ld	e,a			;
		ld	hl,timtab		; time table for note res
		add	hl,de			; point to denom value
		ld	a,(hl)			;
		ld	(bt_res),a		; save beat res
		ld	a,(ix+h_ts.)		; time sig
		and	0f8h			; numerator only
		srl	a			; conv to integer value
		srl	a			;
		srl	a			;
		ld	b,a			; count for multiply
		ld	d,0			;
		ld	h,0			;
		ld	a,(bt_res)		;
		ld	e,a			; de = beat res
		ld	l,a			; hl = beat res
		xor	a			;
		cp	b			;
		jr	z,.loc4			; done...
.loc3		add	hl,de			; do multiply
		djnz	.loc3			; more...
;	here to save BAR LENGTH = beat res X number of beats
.loc4		ld	(bar_len),hl		; save bar length
		ret				;
;
timtab		defb	192,96,48,24
;
;-------------------------------------------------------------------------
;	Routine to convert a 24bit time into Bar number,Beat and frac
;	of beat
;	In:	hl	points to 24 bit time to convert
;	/a,f,de,hl/
;-------------------------------------------------------------------------

tim_calc	push	ix
		ld	ix,curtim		; point to curtim
		call_bank	get_reltim,1		; calc curtim - sostim
		push	ix			;
		pop	hl			;
		ld	de,bar_len		; point to length of 1 bar
		call	div_24			; calc number of bars
		ld	hl,(quotient)		; fetch quotient (<16 bits)
		inc	hl			; bar never 0 to user
		call	num_con			; conv bar to ascii dec
; bar in ascii saved in numval
		ld	hl,(remaind)		; fetch remainder of bar calc
		ld	de,(bt_res)		; number of clocks per beat
		call	divide			; 16 bit calc of beat number
		inc	hl			; adjust to user form
		ld	(num_bt),hl		; save num of beats
		ld	(frc_bt),de		; save frac of beat
;
		pop	ix			;
		ret				;
;
;***************************************************************************
;
;	VIRTUAL SCREEN and DISPLAY UTILITIES
;
;***************************************************************************
;
;---------------------------------------------------------------------------
;	String transfer to "screen1"
;
;	In:	a	cursor position
;		b	char count
;		hl	points to string to transfer
;
;	/a,b,hl/
;---------------------------------------------------------------------------

vrt_str1	push	de			;
		push	ix			;
		ld	ix,screen1		; point to destination
		call	ixoffset		; calc the offset
		call	trn_hl_ix		; transfer the string
		pop	ix			;
		pop	de			;
		ret				;
;
;
;---------------------------------------------------------------------------
;	String transfer to "screen2"
;
;	In:	a	cursor position
;		b	char count
;		hl	points to string to transfer
;
;	/a,b,hl/
;---------------------------------------------------------------------------

vrt_str2	push	de			;
		push	ix			;
		ld	ix,screen2		; point to destination
		call	ixoffset		; calc the offset
		call	trn_hl_ix		; transfer the string
		pop	ix			;
		pop	de			;
		ret				;
;
;
;---------------------------------------------------------------------------
;	Message transfer to "screen1"
;
;	In:	hl	points to message: 1byte:	cursor pos'n
;					   1byte:	Char count
;					   nbytes:	of the string
;
;	/hl/
;---------------------------------------------------------------------------

vrt_mes1	push	af			;
		push	bc			;
		ld	a,(hl)			; get cursor position
		inc	hl			;
		ld	b,(hl)			; get byte count
		inc	hl			;
		call	vrt_str1		; transfer the string
		pop	bc			;
		pop	af			;
		ret				;
;
;---------------------------------------------------------------------------
;	Message transfer to "screen2"
;
;	In:	hl	points to message: 1byte:	cursor pos'n
;					   1byte:	Char count
;					   nbytes:	of the string
;
;	/hl/
;---------------------------------------------------------------------------

vrt_mes2	push	af			;
		push	bc			;
		ld	a,(hl)			; get cursor position
		inc	hl			;
		ld	b,(hl)			; get byte count
		inc	hl			;
		call	vrt_str2		; transfer the string
		pop	bc			;
		pop	af			;
		ret				;
;
;---------------------------------------------------------------------------
;	Write Virtual Screen 1 to the Display
;
;	Transfers the data from "screen1" buffer to the display.
;	The position of the cursor and it's state ( On or OFF)
;	is maintained.
;
;	/NC/
;---------------------------------------------------------------------------

wrt_vrt1	push	af			; save regs
		push	bc			;
		push	hl			;
		call	cursor_off		; turn it off
		ld	a,LN1CL+00		; Line 1 col 0
		ld	b,LNCNT			; count for whole line
		ld	hl,screen1		; start line 1
		call	disstr			; trans to display
		ld	a,LN2CL+00		; line 2 col 0
		ld	b,LNCNT			; count for whole line
		ld	hl,screen1		;
		push	de			;
		ld	de,LNCNT		;
		add	hl,de			; point to start line 2 data
		pop	de			;
		call	disstr			; trans to display
;
		ld	a,(curcur)		; fetch cursor position
		call	cursor_p		; and set it
		ld	a,(state_cur)		; fetch if cursor on/off
		or	a			;
		jr	z,.loc1_			; it's off
		call	cursor_on		; turn back on
.loc1_		pop	hl			;
		pop	bc			;
		pop	af			;
		ret				;
;
;---------------------------------------------------------------------------
;	Write Virtual Screen 2 to the Display
;
;	Transfers the data from "screen1" buffer to the display.
;	The position of the cursor and it's state ( On or OFF)
;	is maintained.
;
;	/NC/
;---------------------------------------------------------------------------

wrt_vrt2	push	af			; save regs
		push	bc			;
		push	hl			;
		call	cursor_off		; turn it off
		ld	a,LN1CL+00		; Line 1 col 0
		ld	b,LNCNT			; count for whole line
		ld	hl,screen2		; start line 1
		call	disstr			; trans to display
		ld	a,LN2CL+00		; line 2 col 0
		ld	b,LNCNT			; count for whole line
		ld	hl,screen2		;
		push	de			;
		ld	de,LNCNT		;
		add	hl,de			; point to start line 2 data
		pop	de			;
		call	disstr			; trans to display
;
		ld	a,(curcur)		; fetch cursor position
		call	cursor_p		; and set it
		ld	a,(state_cur)		; fetch if cursor on/off
		or	a			;
		jr	z,.loc1_			; it's off
		call	cursor_on		; turn back on
.loc1_		pop	hl			;
		pop	bc			;
		pop	af			;
		ret				;
;
;---------------------------------------------------------------------------
;	Clear characters from virtual "screen1"
;
;	Replaces the number of characters specified with a SPACE
;	starting at the cursor position specified.
;
;	In:	a	Cursor position  80h-A7h, C0h-E7h
;		b	Char count
;
;	/a ,b/
;---------------------------------------------------------------------------

clr_vrt1	push	ix			;
		ld	ix,screen1		;
		call	ixoffset		; calc true start
		ld	a,20h			; "space"
.loc1_		ld	(ix+0),a		; write to screen buffer
		inc	ix			;
		djnz	.loc1_			; more....
		pop	ix			;
		ret				;
;
;---------------------------------------------------------------------------
;	Clear the whole of screen1
;
;	/NC/
;---------------------------------------------------------------------------

clr_all1	push	af			;
		push	bc			;
		ld	a,LN1CL+00		; cursor at start
		ld	b,80			; count for whole scrn buff
		call	clr_vrt1		; clear all
		pop	bc			;
		pop	af			;
		ret				;
;
;---------------------------------------------------------------------------
;	Clear characters from virtual "screen2"
;
;	Replaces the number of characters specified with a SPACE
;	starting at the cursor position specified.
;
;	In:	a	Cursor position  80h-A7h, C0h-E7h
;		b	Char count
;
;	/a ,b/
;---------------------------------------------------------------------------

clr_vrt2	push	ix			;
		ld	ix,screen2		;
		call	ixoffset		; calc true start
		ld	a,20h			; "space"
.loc1_		ld	(ix+0),a		; write to screen buffer
		inc	ix			;
		djnz	.loc1_			; more....
		pop	ix			;
		ret				;
;
;---------------------------------------------------------------------------
;	Clear the whole of screen2
;
;	/NC/
;---------------------------------------------------------------------------

clr_all2	push	af			;
		push	bc			;
		ld	a,LN1CL+00		; cursor at start
		ld	b,80			; count for whole scrn buff
		call	clr_vrt2		; clear all
		pop	bc			;
		pop	af			;
		ret				;
;
;---------------------------------------------------------------------------
;	Routines to clear either line1 or line2 of either of the
;	virtual screens (screen1 or screen2)
;---------------------------------------------------------------------------

clr_s1l1	ld	a,LN1CL+00		;
		ld	b,LNCNT			;
		call	clr_vrt1		; clear line 1
		ret

clr_s1l2	ld	a,LN2CL+00		;
		ld	b,LNCNT			;
		call	clr_vrt1		; clear line 2
		ret

clr_s2l1	ld	a,LN1CL+00		;
		ld	b,LNCNT			;
		call	clr_vrt2		; clear line 1
		ret

clr_s2l2	ld	a,LN2CL+00		;
		ld	b,LNCNT			;
		call	clr_vrt2		; clear line 2
		ret
;
;
;***************************************************************************
;
;	CONFIG, SEQUENCE and PERFORMANCE INITIALISATION
;
;***************************************************************************
;
;--------------------------------------------------------------------------
;	Routine to determine if memory initialisation is required
;
;	If internal memory then memory will be initialised if not formatted.
;
;	If cart selected but not formatted, switch back to internal.
;
;	PK 11/12/87: Substantial mods to this routine
;--------------------------------------------------------------------------

init_mem	xor	a
		ld	(memima),a		; Temporarily select internal,
		out	(memcon),a		;   (& write-disabled)
;
		ld	a,(membnk)		; Get internal value of membnk
		or	a			; Which is true bank?
		jr	z,.int			; If = 0 then internal
;
		call	chkcart			; cart present?
		jr	c,.int			; If not, select internal


; * Here to select cart memory if possible
.cart		call	selcart			; Full cart select
		call	verif?			; Verify OK?
		jr	nz,.int			; If not, select internal
;
		ld	a,(wrpkey)		;
		or	a			;
		ret	nz			; Return if protect set
		jr	.clos			; Go do seq/perf closed check


; * Here to select internal memory and initialise if not already formatted
.int		call	selinl			; Full internal select
		call	verif?			; Verify OK?
		jr	nz,.loc3		; Jump if not - must init
;
		ld	a,(wrpkey)		;
		or	a			;
		ret	nz			; Return if protect set
;
.clos		call	wrenn			; Wr-enable without wrpkey chk
		call	chkshut			; seq/perf closed ?
		ret


; here to init internal memory
; NB: PK 11/12/87.  Only resets wrpkey in SEMI-global block
.loc3		call	wrenn			; Wr-enable without wrpkey chk
		ld	hl,wrpkey
		xor	a			; Ensure Write-prot is off
		call	wrsglob
;
		call	init_var		; initialise global variables
		call_bank	format_w,2		; init cnfg,seq and cart mem
		ret				;


; * PK 11/12/87  Local subroutine to check verification in current bank.
;   Returns Z condition if verify OK

verif?		ld	a,(verif)
		cp	12h
		ret	nz
;
		ld	a,(verif+1)
		cp	34h
		ret


;---------------------------------------------------------------------------
;	Here to check if seq or performance is closed
;---------------------------------------------------------------------------

chkshut		ld	a,(open_state)		; fetch state
		or	a			;
		ret	z			; closed
		cp	1			;
		jr	nz,.loc1		; performance ?
		call_bank	close_seq,2		; close the open seq
		ret				;
.loc1		cp	2			; open performance ?
		ret	nz			; error
		call_bank	close_perf,2		; close the performance
		ret				;

;----------------------------------------------------------------------------
;	Initialise a Memory Banks Global Variables
;----------------------------------------------------------------------------

init_var	ld	hl,pmasks		; start of pitch mask table
		ld	bc,pmasklen		;
.loca		xor	a			;
		ld	(hl),a			;
		inc	hl			;
		dec	bc			;
		ld	a,b			;
		or	c			;
		jr	nz,.loca		; more pmask to int
		ld	de,0			;
		ld	(wrpkey),de		; write protect off
		ld	a,0			;
		ld	(membnk),a		; set internal
		ld	(cksrce),a		; set internal clk source
		ld	(open_state),a		; clear the open state
		ld	(mocctl),a		;
		ld	(inchn),a		;
		ld	a,24			;
		ld	(icppqn),a		; input clock ppqn
		ld	a,96			;
		ld	(ocppqn),a		; set out clock ppqn
		ld	de,0001h		;
		ld	(dfmsk),de		; general data filter (notes)
		ld	a,0			;
		ld	(ancpmsk),a		; ancillary polarity +ve all
		ld	a,1			; set internal metronome on
		ld	(mtctl),a		;
		ld	a,75			; 75 % note length
		ld	(perlen),a		;
		ld	a,120			; tempo
		ld	(curtem),a		; current tempo
		ld	(nxtem),a		; nxt tempo
		ld	a,0			;
		ld	(curcnf),a		; current config
		ld	a,1			;
		ld	(nxcnf),a		; next config
		ld	a,0			;
		ld	(curprf),a		; current performance
		ld	de,0004h		;
		ld	(curtp),de		; set trig prof all off
		ret				;
;
;***************************************************************************
;
;	GENERAL UTILITIES
;
;***************************************************************************
;
;---------------------------------------------------------------------------
;	Calculate an offset for ix
;
;	Given the base adress in ix and the offset to add in "a" reg
;	The routine converts a cursor position in display format
;	80h-A7h  C0h-E7h and adds it to ix
;
;	/a ,ix/
;---------------------------------------------------------------------------

ixoffset	push	bc			;
		push	de			;
		cp	LN2CL+00			; line2 ?
		jr	z,.loc1_			; yes
		jr	nc,.loc1_		; yes
		ld	c,80h			; convert line 1
		sub	c			;
		jr	.loc2_			; go to do ix add
;
.loc1_		ld	c,0c0h - 40		; line 2 offset
		sub	c			;
;
.loc2_		ld	d,0			;
		ld	e,a			;
		add	ix,de			; calc the offset
		pop	de			;
		pop	bc			;
		ret				;
;
;---------------------------------------------------------------------------
;	Transfer data from SOURCE hl to DEST ix
;
;	In:	hl	points to source data
;		ix	points to destination
;		 b	count of data to transfer
;
;	/hl,ix,b/
;---------------------------------------------------------------------------

trn_hl_ix	push	af			;
;
.loc1_		ld	a,(hl)			; fetch data
		inc	hl			;
		ld	(ix+0),a		; trans data
		inc	ix			;
		djnz	.loc1_			; more....
;
		pop	af			;
		ret				;
;
;---------------------------------------------------------------------------
;	Transfer data from SOURCE hl to DEST iy
;
;	In:	hl	points to source data
;		iy	points to destination
;		 b	count of data to transfer
;
;	/hl,iy,b/
;---------------------------------------------------------------------------

;trn_hl_iy	push	af			;
;
;loc1$		ld	a,(hl)			; fetch data
;		inc	hl			;
;		ld	(iy+0),a		; trans data
;		inc	iy			;
;		djnz	loc1$			; more....
;
;		pop	af			;
;		ret				;
;
;---------------------------------------------------------------------------
;	Transfer data from SOURCE hl to DEST de
;
;	In:	hl	points to source data
;		de	points to destination
;		 b	count of data to transfer
;
;	/hl,de,b/
;---------------------------------------------------------------------------

;trn_hl_de	push	af			;
;		push	bc
;
;		ld	c,b			;
;		ld	b,0			; count in bc
;		ldir				; transfer data
;
;		pop	bc			;
;		pop	af			;
;		ret				;
;
;---------------------------------------------------------------------------
;	Transfer data from SOURCE ix to DEST hl
;
;	In:	ix	points to source data
;		hl	points to destination
;		 b	count of data to transfer
;
;	/hl,ix,b/
;---------------------------------------------------------------------------

;trn_ix_hl	push	af			;
;
;loc1$		ld	a,(ix+0)		; fetch data
;		inc	ix			;
;		ld	(hl),a		; trans data
;		inc	hl			;
;		djnz	loc1$			; more....
;
;		pop	af			;
;		ret				;
;
;---------------------------------------------------------------------------
;	Transfer data from SOURCE iy to DEST hl
;
;	In:	iy	points to source data
;		hl	points to destination
;		 b	count of data to transfer
;
;	/hl,iy,b/
;---------------------------------------------------------------------------

;trn_iy_hl	push	af			;
;
;loc1$		ld	a,(iy+0)		; fetch data
;		inc	iy			;
;		ld	(hl),a		; trans data
;		inc	hl			;
;		djnz	loc1$			; more....
;
;		pop	af			;
;		ret				;
;
