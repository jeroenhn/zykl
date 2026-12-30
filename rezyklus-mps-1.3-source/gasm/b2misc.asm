;*****************************************************************************
;	MPS X1 Source Code.		Copyright ZYKLUS Ltd 1987
;*****************************************************************************
;
;	Module:	B2MISC.ASM
;
;*****************************************************************************
;	GM	19/05/87
;*****************************************************************************
;
;	Description
;
;	This module contains Bank 2 general utilities used by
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
; global	insert_sdu, delete_sdu, get_cnf, get_seqh, get_perh
; global	get_seqi, get_peri, get_ctrk, get_sqnam, get_cfnam, get_pfnam
; global	get_nxtidx, get_index, get_head, get_curcnf
; global	sq_inc, sq_dec, sq_inc1, sq_dec1, cf_inc, cf_dec, pf_inc
; global	dst_inc, dst_dec, midi_mde, chn_con, format_w, pf_dec
; global	intcfg_m, intcfg_s, iseqh_m, iseqh_s, iperh_m, iperh_s
; global	iseq_dat, init_idx, build_i, do_delete
; global	delete_seq, delete_perf, delete_cfg, open_seq, close_seq
; global	open_perf, close_perf, mov_per_ups, mov_seq_ups
; global	mov_seq_dns, mov_per_dns, num_sdu, mov_sdu_upm, mov_sdu_ups
; global	mov_sdu_dnm, mov_sdu_dns, compact, calc_sdulen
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

;	extern	memcon, sio1ad, sio1ac, sio1bd, sio1bc, sio2ad, sio2ac
;	extern	sio2bd, sio2bc, ctc0, ctc1, ctc2, ctc3, pioad, pioac, piobd
;	extern	piobc, dis_c, dis_d, ledbk0, ledbk1, ledbk2, ledbk3, buzzer
;	extern	keybk0, keybk1, keybk2, keybk3, keybk4, keybk5
;
;
;	External Routines
;
; extern	cursor_b, cursor_l, cursor_p, cursor_off, cursor_on
; extern	disstr, dwdis, cwdis, wrglob, divide, disful, clr_all2
; extern	vrt_mes2, wrt_vrt2, getibev
;
;	gmram externals ( my vram)
;
; extern	state_cur, mnuopt, mnupnt, screen1, screen2, curcur
; extern	sdulen, tmpseq, tmpend, tmpst, pnt_cnf
; extern	notebuf
; extern	quotient, remaind, divisor, result, numval, sdu_free
; extern	num_bt, frc_bt, bar_len, base_stp, stp_len, not_len
; extern	sr_status1, sr_status2, ad_rslt, sb_rslt, endtim, cur_iet
; extern	prv_iet, tmpev, tmpev1, curev, tmpbuf, evcnt, evst, evend
; extern	evdsp_s, evdsp_e, evbuf, cevtim, tmpnxt, notcnt, balcnt
; extern	notbuf, tmpval, tmpval1, maxnot, mobev, nxttim
; extern	numcur, num_val, bt_res, jmpval, endseq
;
;	External message definitions
;
; extern	str_sp_031, str_sp_032, str_sp_033, str_sp_034, str_sp_041
; extern	str_sp_041a
;
;	NVRAM definitions
;

;	end of nvram

; extern	curcnf, cnfigs, sqhdrs, pfhdrs, sixtab, pixtab, ends
; extern	verif, seqs
; extern	curtim, curtimb
; extern	wrpkey, membnk, cksrce, icppqn, ocppqn, dfmsk, ancpmsk
; extern	mtctl, perlen, curtem, nxtem, nxcnf, curprf, curtp
; extern	memima, modeno
;
;	Note !!! these to be added to nvram!!!!!
;
; extern	curseq, open_lenp, open_state
;


CURBNK	=	2		; bank 2
;----------------------------------------------------------------------------
;	Routine to fetch Current Configs start address
;
;	Out	ix	start of current config
;----------------------------------------------------------------------------

get_curcnf	ld	a,(curcnf)		; fetch current config
		call	get_cnf			; fetch start pointer
		ret				;

;----------------------------------------------------------------------------
;	Routine to fetch a config's start address
;
;	In:	a	config number [1-23]
;
;	Out	ix	start of the config
;
;	/a,ix/
;----------------------------------------------------------------------------

get_cnf		push	bc			;
		push	de			;
;
		ld	ix,cnfigs		; point to 1st config
		or	a			;
		jr	z,.loc2_			; cngf 0 ..so have start
		ld	de,CNFLEN		; config length 128
		ld	b,a			;
.loc1_		add	ix,de			; calc the offset
		djnz	.loc1_			;
;
.loc2_		pop	de			;
		pop	bc			;
		ret				;
;
;----------------------------------------------------------------------------
;	Routine to obtain pointer to a sequences header
;
;	In:	a	sequence number in internal units
;
;	Out:	ix	points to that seq's header
;
;	/a,ix/
;---------------------------------------------------------------------------

get_seqh	push	bc			;
		push	de			;
		push	hl			;
		push	iy			;
;
		ld	ix,sqhdrs		; start of sequence headers
		or	a			;
		jr	z,.loc2_			; if seq 0 then have pointer
		ld	b,a			;
		ld	de,SQHLEN		; header length
.loc1_		add	ix,de			;
		djnz	.loc1_			;
;
.loc2_		pop	iy			;
		pop	hl			;
		pop	de			;
		pop	bc			;
		ret				;
;
;----------------------------------------------------------------------------
;	Routine to obtain pointer to a performances header
;
;	In:	a	performance number in internal units
;
;	Out:	ix	points to that perf's header
;
;	/a,ix/
;---------------------------------------------------------------------------

get_perh	push	bc			;
		push	de			;
		push	hl			;
		push	iy			;
;
		ld	ix,pfhdrs		; start of performance headers
		or	a			;
		jr	z,.loc2_			; if seq 0 then have pointer
		ld	b,a			;
		ld	de,PFHLEN		; header length
.loc1_		add	ix,de			;
		djnz	.loc1_			;
;
.loc2_		pop	iy			;
		pop	hl			;
		pop	de			;
		pop	bc			;
		ret				;
;
;
;----------------------------------------------------------------------------
;	Routine to obtain pointer to a sequences index
;
;	In:	a	sequence number in internal units
;
;	Out:	ix	points to that seq's index
;
;	/a,ix/
;---------------------------------------------------------------------------

get_seqi	push	bc			;
		push	de			;
		push	hl			;
		push	iy			;
;
		ld	ix,sixtab		; start of sequence indices
		or	a			;
		jr	z,.loc2_			; if seq 0 then have pointer
		ld	b,a			;
		ld	de,SQILEN		; index length 4
.loc1_		add	ix,de			;
		djnz	.loc1_			;
;
.loc2_		pop	iy			;
		pop	hl			;
		pop	de			;
		pop	bc			;
		ret				;
;
;----------------------------------------------------------------------------
;	Routine to obtain pointer to a performances index
;
;	In:	a	performance number in internal units
;
;	Out:	ix	points to that perf's index
;
;	/a,ix/
;---------------------------------------------------------------------------

get_peri	push	bc			;
		push	de			;
		push	hl			;
		push	iy			;
;
		ld	ix,pixtab		; start of performance index
		or	a			;
		jr	z,.loc2_			; if seq 0 then have pointer
		ld	b,a			;
		ld	de,PFILEN		; index length 4
.loc1_		add	ix,de			;
		djnz	.loc1_			;
;
.loc2_		pop	iy			;
		pop	hl			;
		pop	de			;
		pop	bc			;
		ret				;
;---------------------------------------------------------------------------
;	Routine to get the next index for seq or perf
;	In	a = seq or perf , modeno tells which
;	Out	ix	points to the index
;		C set if last seq
;--------------------------------------------------------------------------

get_nxtidx	push	af			; save seq/perf no
		ld	a,(modeno)		;
		bit	2,a			; seq or perf
		jr	nz,.loc4		;
		pop	af			;
		cp	NUMSEQ-1		; max seq ?
		jr	z,.loc1			; yes so at end
		inc	a			; next seq
		call	get_seqi		;
		or	a			;
		ret				;
.loc1		scf				; last seq status
		ret				;
;	here for performances
.loc4		pop	af			;
		cp	NUMPER-1		; max perf ?
		jr	z,.loc5			; yes so point 1st seq
		inc	a			;
		call	get_peri		; get perf index
		or	a			;
		ret				;
.loc5		ld	ix,sixtab		; point 1st seq
		or	a			;
		ret				;

;--------------------------------------------------------------------------
;	Routine to fetch seq or perf index
;	In	a = seq or perf , modeno tells which
;	Out	ix	points to the index
;-------------------------------------------------------------------------

get_index	push	af			; save seq/perf no
		ld	a,(modeno)		; seq or perf ?
		bit	2,a			;
		jr	nz,.loc1		; perf
		pop	af			;
		call	get_seqi		;
		ret				;
.loc1		pop	af			;
		call	get_peri		;
		ret				;
;--------------------------------------------------------------------------
;	Routine to fetch seq or perf header
;	In	a = seq or perf , modeno tells which
;	Out	ix	points to the header
;-------------------------------------------------------------------------

get_head	push	af			; save seq/perf no
		ld	a,(modeno)		; seq or perf ?
		bit	2,a			;
		jr	nz,.loc1		; perf
		pop	af			;
		call	get_seqh		;
		ret				;
.loc1		pop	af			;
		call	get_perh		;
		ret				;

;
;---------------------------------------------------------------------------
;	Calculate the pointer to the start of a particluar track
;	for the current config
;	In:	a	track to locate
;	Out:	ix	points to the track for current congig
;	/ix/
;---------------------------------------------------------------------------

get_ctrk	push	af			;
		push	de			;
;
		sla	a			; mult track no by 8
		sla	a			;
		sla	a			;
		ld	d,0			;
		ld	e,a			;
		ld	a,(curcnf)		; current config
		call	get_cnf			;
		add	ix,de			; point to start current cnfig
;
		pop	de			;
		pop	af			;
		ret				;
;
;---------------------------------------------------------------------------
;	Fetch the Name of a particluar Performance
;	In:	a	perf no
;	Out:	hl	points to name
;	/a,hl/
;---------------------------------------------------------------------------


get_pfnam	push	bc			;
		push	de			;
		push	ix			;
;
		call	get_perh		; point to perf header
		jr	get_sq01		; go use common code
;---------------------------------------------------------------------------
;	Fetch the Name of a particluar Sequence
;	In:	a	Seq no
;	Out:	hl	points to name
;	/a,hl/
;---------------------------------------------------------------------------


get_sqnam	push	bc			;
		push	de			;
		push	ix			;
;
		call	get_seqh		; point to seq header
get_sq01	equ	$
.loc1		push	ix			;
		pop	hl			;
		ld	de,h_nam.		;
		add	hl,de			;
.loc4		pop	ix			;
		pop	de			;
		pop	bc			;
		ret				;
;
;
;---------------------------------------------------------------------------
;	Fetch the Name of a particluar Config
;	In:	a	config no
;	Out:	hl	points to name
;	/a,hl/
;---------------------------------------------------------------------------


get_cfnam	push	bc			;
		push	de			;
		push	ix			;
;
		call	get_cnf			; point to config
.loc1		push	ix			;
		pop	hl			;
		ld	de,c_nam.		;
		add	hl,de			;
		jr	.loc4			; exit finished
.loc4		pop	ix			;
		pop	de			;
		pop	bc			;
		ret				;
;
;
;
;***************************************************************************
;
;	SEQUENCE CONFIG DEST etc value inc and dec routines
;
;***************************************************************************
;
;---------------------------------------------------------------------------
;	Routine to INC the temp seq number contained in (tmpseq)
;	The routine handles wrapping of seq number.
;	/a/
;---------------------------------------------------------------------------

sq_inc		ld	a,(tmpseq)		;
		inc	a			;
		cp	NUMSEQ			;
		jr	nz,.loc1		; not last
		ld	a,0ffh			; set to thru
.loc1		ld	(tmpseq),a		; update
		ret

sq_inc1		ld	a,(tmpval)		;
		inc	a			;
		cp	NUMSEQ			;
		jr	nz,.loc1		; not last
		xor	a			;
.loc1		ld	(tmpval),a		; update
		ret

pf_inc		ld	a,(tmpval)		;
		inc	a			;
		cp	NUMPER			;
		jr	nz,.loc1		; not last
		xor	a			;
.loc1		ld	(tmpval),a		; update
		ret

pf_dec		ld	a,(tmpval)		;
		cp	0			;
		jr	nz,.L01		; not last
		ld	a,NUMPER - 1		; set to last perf
		jr	.L02
.L01		dec	a			;
.L02		ld	(tmpval),a		; update
		ret

;
;---------------------------------------------------------------------------
;	Routine to DEC the temp seq number contained in (tmpseq)
;	The routine handles wrapping of seq number.
;	/a/
;---------------------------------------------------------------------------

sq_dec		ld	a,(tmpseq)		;
		dec	a			;
		cp	0feh			;
		jr	nz,.loc1		; not last
		ld	a,NUMSEQ - 1		; set to last seq
.loc1		ld	(tmpseq),a		; update
		ret

sq_dec1		ld	a,(tmpval)		;
		cp	0			;
		jr	nz,.L01		; not last
		ld	a,NUMSEQ - 1		; set to last seq
		jr	.L02
.L01		dec	a			;
.L02		ld	(tmpval),a		; update
		ret
;---------------------------------------------------------------------------
;	Config inc and dec utilities
;---------------------------------------------------------------------------


cf_inc		ld	a,(tmpval)		;
		inc	a			;
		cp	NUMCFG			;
		jr	nz,.loc1		; not last
		xor	a			;
.loc1		ld	(tmpval),a		; update
		ret

cf_dec		ld	a,(tmpval)		;
		cp	0			;
		jr	nz,.L01		; not last
		ld	a,NUMCFG -1		; set to last config
		jr	.L02
.L01		dec	a			;
.L02		ld	(tmpval),a		; update
		ret

;
;
;---------------------------------------------------------------------------
;	Routine to INC the temp dest number contained in (tmpseq)
;	The routine handles wrapping of destination channel.
;	/a/
;---------------------------------------------------------------------------

dst_inc		ld	a,(tmpseq)		;
		inc	a			;
		and	3fh			; bottom 5 bits only
.loc1		ld	(tmpseq),a		; update
		ret
;
;---------------------------------------------------------------------------
;	Routine to DEC the temp dest number contained in (tmpseq)
;	The routine handles wrapping of destination number.
;	/a/
;---------------------------------------------------------------------------

dst_dec		ld	a,(tmpseq)		;
		dec	a			;
		and	03fh			; bottom  5 bits only
.loc1		ld	(tmpseq),a		; update
		ret

;
;---------------------------------------------------------------------------
;	Calculate the Midi Mode msg given the mid mode number
;	In	a	midi mode number
;	Out	hl	points to midi mode msg for that number
;	/a,hl/
;---------------------------------------------------------------------------

midi_mde	push	bc			;
		push	de			;
;
		ld	hl,midi_lst		; point to mode msg's
		or	a			;
		jr	z,.loc2			; finished
		ld	b,a			;
		ld	de,0			;
		ld	e,2			; word offset
.loc1		add	hl,de			; calc offset fo mode number
		djnz	.loc1			; more...
;
.loc2		ld	e,(hl)			; fetch actual pointer to msg
		inc	hl			;
		ld	d,(hl)			;
		ex	de,hl			;
		pop	de			;
		pop	bc			;
		ret				;
;	midi mode message list table
midi_lst	defw	str_sp_031		; on Poly
		defw	str_sp_032		; On Mono
		defw	str_sp_033		; Off Poly
		defw	str_sp_034		; Off Mono
;
;
;----------------------------------------------------------------------------
;	Routine to convert a channel & bus destination specifier
;	into a diplayable form
;
;	In:	a	destination specifier
;
;	Out:	d	bus in ascii
;		e	channel in ascii
;
;	/a,b,c/
;----------------------------------------------------------------------------

chn_con		push	hl			;
		push	af			;
		and	30h			; extract bus data
		srl	a			;
		srl	a			;
		srl	a			;
		srl	a			;
		add	a,41h			; conv to ascii
		ld	d,a			;
		pop	af			;
		and	0fh			;
		ld	b,0			;
		ld	c,a			;
		ld	hl,chntab		; point to chn no table
		add	hl,bc			; add chn no offset
		ld	e,(hl)			;
		pop	hl			;
		ret				;
;
chntab		defb	"123456789"		;
		defb	N10,N11,N12,N13,N14	;
		defb	N15,N16			;
;
;
;***************************************************************************
;
;	CONFIG, SEQUENCE and PERFORMANCE INITIALISATION
;
;***************************************************************************
;
;--------------------------------------------------------------------------
;	Routine to initialise a whole memory bank.
;
;	The routine is called from "format" if the user confirms
;	that he wishes to initialise the whole of a memory bank
;
;	/NC/
;---------------------------------------------------------------------------

format_w	push	af			;
;
		call	intcfg_m		; init all configs
		call	iseqh_m			; init all seq headers
		call	iperh_m			; init all per headers
		call	iseq_dat		; init all seq & perf data
		call	init_idx		; init seq & perf index tables
;
		ld	a,12h			; 1st part magic no
		ld	(verif),a		; save it
		ld	a,34h			; 2nd part magic number
		ld	(verif+1),a		; save it
;
		pop	af			;
		ret				;
;
;----------------------------------------------------------------------------
;	Routine to initialise all configs.
;	Used either for initialisation or when either internal
;	or cartridge formatting is requested
;	/NC/
;----------------------------------------------------------------------------

intcfg_m	push	af			;
		push	bc			;
;
		xor	a			; set 1st config no
		ld	b,NUMCFG		; number of configs
.loc1		call	intcfg_s		; init a config
		inc	a			; bump config no
		djnz	.loc1			; more....
;
		pop	bc			;
		pop	af			;
		ret				;
;
;---------------------------------------------------------------------------
;	Routine to initialise a single config
;	Used either for initialise or delete operations
;	In:	a	config no to init
;	/NC/
;---------------------------------------------------------------------------

intcfg_s	push	af			;
		push	bc			;
		push	de			;
		push	hl			;
		push	ix			;
;
		call	get_cnf			; get pointer to a config
		push	ix			;
		pop	de			;
		ld	a,NUMTRK		; number of tracks
.loc1		ld	bc,c_trk2.		; length of a track's data
		ld	hl,cfg_def		; start of trk default data
		ldir				; copy to track area
		dec	a			;
		jr	nz,.loc1		; all done....
;
;	now copy rest of default config data
;
		ld	hl,cfg_def+c_trk2.	; point to rest config data
		ld	bc,cfg_defe-c_trk2.	; count for rest of data
		ldir				; copy to config
;
		pop	ix			;
		pop	hl			;
		pop	de			;
		pop	bc			;
		pop	af			;
		ret				;
;
;	Default CONFIG data
;	The track data has to be copied for each track
;
cfg_def		defb	0ffh,20h,0,0,0,0,0,0	; track data, thru mode,vel5050
		defb	05			; tp1 restart+rel quant on
		defb	00			; tp2 all off
		defb	00			; don't invoke tempo
		defb	24			; Rel Quant clocks
		defb	0			; range 0 bottom note
		defb	48			; range 1 bottom note
		defb	60			; range 2 bottom note
		defb	72			; range 3 bottom note
		defb	127			; range 3 top note
		defb	0			; range 0 offset
		defb	0			; range 1 offset
		defb	0			; range 2 offset
		defb	0			; range 3 offset
		defb	0			; Config msg dest (A1)
		defb	0			; Config start up msg1 (00)
		defb	0			; Config start up msg2 (00)
		defs	10,0FFh			; Un-used
		defb	"NONAME"		; Config name
;
cfg_defe	equ	$ - cfg_def		; length of config default
;
;----------------------------------------------------------------------------
;	Routine to initialise all of the sequence header tables
;	Builds a seq header for every sequence in a memory bank
;	/NC/
;----------------------------------------------------------------------------

iseqh_m		push	af			;
		push	bc			;
;
		xor	a			; set to 1st seq no
		ld	b,NUMSEQ		; number of seqs
.loc1		call	iseqh_s			; initialise a seq header
		inc	a			; bump seq no
		djnz	.loc1			; more....
;
		pop	bc			;
		pop	af			;
		ret				;
;
;----------------------------------------------------------------------------
;	Routine to initialise all of the performance header tables
;	Builds a perf header for every performance in a memory bank
;	/NC/
;----------------------------------------------------------------------------

iperh_m		push	af			;
		push	bc			;
;
		xor	a			; set to 1st perf no
		ld	b,NUMPER		; number of perf's
.loc1		call	iperh_s			; initialise a perf header
		inc	a			; bump per no
		djnz	.loc1			; more....
;
		pop	bc			;
		pop	af			;
		ret				;
;
;----------------------------------------------------------------------------
;	Routine to initialise a particular seq's header
;	Builds a default header for the sequence requested
;	In:	a	seq no
;	/NC/
;----------------------------------------------------------------------------

iseqh_s		push	af			;
		push	bc			;
		push	de			;
		push	hl			;
		push	ix			;
;
		call	get_seqh		; fetch pointer to seq header
		push	ix			;
		pop	de			;
		ld	hl,hdr_def		; default header template
		ld	bc,hdr_defe		; length of header
		ldir				; transfer it
;
		pop	ix			;
		pop	hl			;
		pop	de			;
		pop	bc			;
		pop	af			;
		ret				;
;
;----------------------------------------------------------------------------
;	Routine to initialise a particular perf's header
;	Builds a default header for the performance requested
;	In:	a	perf no
;	/NC/
;----------------------------------------------------------------------------

iperh_s		push	af			;
		push	bc			;
		push	de			;
		push	hl			;
		push	ix			;
;
		call	get_perh		; fetch pointer to perf header
		push	ix			;
		pop	de			;
		ld	hl,hdr_def		; default header template
		ld	bc,hdr_defe		; length of header
		ldir				; transfer it
;
		pop	ix			;
		pop	hl			;
		pop	de			;
		pop	bc			;
		pop	af			;
		ret				;
;
;	Default seq and perf header template
;
hdr_def		defb	60			; Keynote middle C
		defb	19h			; Time sig 4/4
		defw	2			; Seq length in SDU's
		defb	0			; Seq not compact
		defb	1			; default quant level
		defs	4,0FFh			; Un-used
		defb	"NONAME"		; Seq name
hdr_defe	equ	$ -hdr_def		; length of header template
;
;---------------------------------------------------------------------------
;	Routine to write SOS and EOS templates for each seq and perf
;	in a memory bank.
;	/NC/
;---------------------------------------------------------------------------

iseq_dat	push	af			;
		push	bc			;
		push	de			;
		push	hl			;
;
		xor	a			;
		ld	de,seqs			; start of seq $ perf data
.loc1		ld	hl,tmplt		; SOS/EOS template
		ld	bc,tmplte		; length of template
		ldir				; copy a template
		inc	a			;
		cp	NUMSEQ + NUMPER		; done all seq's & perf's ?
		jr	nz,.loc1		; more....
;
		pop	hl			;
		pop	de			;
		pop	bc			;
		pop	af			;
		ret				;
;
tmplt		defb	SOS,0,0,0		; start sdu
		defb	EOS,0,0,0		; end sdu
tmplte		equ	$ - tmplt		; length
;
;---------------------------------------------------------------------------
;	Routine to build initial seq and perf index tables
;	Called if initialise of a memory bank requested.
;	/NC/
;---------------------------------------------------------------------------

init_idx	push	af			;
		push	bc			;
		push	de			;
		push	hl			;
		push	ix			;
;
;	first build the performance index table
;
		ld	b,NUMPER		; no of perfs
		ld	hl,seqs			; star of seq & perf data
		ld	ix,pixtab		; start of performance index
		call	build_i			; build perf's index table
;
;	now build the sequence index table
;
		ld	ix,sixtab		; start sequence index table
		ld	b,NUMSEQ		; number of seq's
		call	build_i			; build seq's index table
;
		pop	ix			;
		pop	hl			;
		pop	de			;
		pop	bc			;
		pop	af			;
		ret				;
;
;----------------------------------------------------------------------------
;	 Build an index table for a number of seq's or performances
;	In:	ix	points to first data address to write
;		hl	points to the index template
;		b	count of number of entries
;	/ix,hl,b,a,de/
;---------------------------------------------------------------------------

build_i		ld	de,7			; offset to last byte of EOS
.loc1		ld	a,l			;
		ld	(ix+0),a		; save lsb start addr
		inc	ix			;
		ld	a,h			;
		ld	(ix+0),a		; save msb star addr
		inc	ix			;
		add	hl,de			; end pointer
		ld	a,l			; save lsb end addr
		ld	(ix+0),a		;
		inc	ix			;
		ld	a,h			;
		ld	(ix+0),a		; save msb end addr
		inc	ix			;
		inc	hl			;
		djnz	.loc1			; more....
;
		ret				;
;
;***************************************************************************
;
;	SEQUENCE and PERFORMANCE and CONFIG DELETE UTILITIES
;
;***************************************************************************
;
;---------------------------------------------------------------------------
;	Routine to perform a delete of a SEQ or PERF depending on (modeno)
;	The user is asked whether he wishes to continue with the delete
;	Pressing ENTER will do the delete, Pressing RE will not
;
;	Out	C set if delete performed
;---------------------------------------------------------------------------

do_delete	call	clr_all2		; clear screen
		ld	a,(modeno)		; seq or perf ?
		bit	2,a			;
		jr	nz,.loc1		; delete perf ?
;	here for delete of seq ?
		ld	hl,str_sp_041		; delete seq msg
		jr	.loc2			;
;	here for delete perf ?
.loc1		ld	hl,str_sp_041a		; delete perf msg
.loc2		call	vrt_mes2		;
		ld	hl,del_msg		;
		call	vrt_mes2		; delete msg
		xor	a			;
		ld	(state_cur),a		; cursor off
		call	wrt_vrt2		; update display
;
.loc3		call	getibev			; fetch event
		jr	c,.loc3			; wait for event
		ld	a,(hl)			; fetch event
		cp	ENT_P			;
		jr	z,.loc4			; do delete
		cp	RE_P			;
		jr	nz,.loc3		;
;	here if user decided no delete
		or	a			; set no delete
		ret				; done...
;	here if delete requested
.loc4		ld	a,(modeno)		; delete seq or perf ?
		bit	2,a			; test...
		jr	z,.loc5			; delete seq
		ld	a,(curprf)		; fetch current performance
		call	delete_perf		; do delete
		scf				; set delete done
		ret				;
;	here to delete current seq
.loc5		ld	a,(curseq)		;
		call	delete_seq		; do seq delete
		scf				; set delete done
		ret				;

;	delete message
del_msg		defb	LN2CL+00		; cursor pos
		defb	.lens			;
		defb	"Press ENTER to Delete, RE to Continue"
.lens		equ	$-del_msg-2		;

;---------------------------------------------------------------------------
;	Delete the requested sequence
;	In:	a	seq to delete
;	/a,bc,de,hl,ix/
;---------------------------------------------------------------------------
delete_seq	call	open_seq		; open sequence to delete
		ret	c			; write protected !!!!
		call	res_len			; reset the length
		ld	a,(curseq)		;
		call	get_seqi		; fetch start of index entry
		ld	e,(ix+0)		; ls of start addr
		ld	d,(ix+1)		; ms of start addr
		ld	hl,tmplt		; SOS/EOS template
		ld	bc,tmplte		; count
		ldir				;
		call	close_seq		; close the seq, NOW FREE
		ret				;
;
;---------------------------------------------------------------------------
;	Delete the requested performance
;	In:	a	perf to delete
;	/a,bc,de,hl,ix/
;---------------------------------------------------------------------------
delete_perf	call	open_perf		; open performance to delete
		ret	c			; write protected
		call	res_len			; reset the length
		ld	a,(curseq)		;
		call	get_peri		; fetch start of index entry
		ld	e,(ix+0)		; ls of start addr
		ld	d,(ix+1)		; ms of start addr
		ld	hl,tmplt		; SOS/EOS template
		ld	bc,tmplte		; count
		ldir				;
		call	close_perf		; close the perf, NOW FREE
		ret				;

res_len		ld	de,2			; default length
		ld	ix,(open_lenp)		;
		ld	(ix+0),e		;
		ld	(ix+1),d		;
		ret				;
;
;---------------------------------------------------------------------------
;	Delete the requested Configuration
;	In:	a	config to delete
;	/a,bc,de,hl,ix/
;---------------------------------------------------------------------------

delete_cfg	call	intcfg_s		; initialise a config
		ret				;
;
;***************************************************************************
;
;	SEQUENCE and PERFORMANCE OPEN and CLOSE UTILITIES
;
;***************************************************************************
;
;---------------------------------------------------------------------------
;	Open a Sequence
;	The routine controls the opening of a particular sequence
;	for edit operations.
;	The routine will shift all sequences greater than the current
;	sequence up to the top of memory.
;	The sequence to be opened will remain with it's current
;	start and end pointers as were.
;	The area from the open sequences end to the start of the next
;	sequence is available for the insertion of new data to the sequence.
;
;	The following items will be saved in NON VOLATILE ram data area
;
;	open_state	0 = closed (all seqs and perfs)
;			1 = sequence open
;			2 = performance open
;
;	open_lenp	pointer to the length of the opened sequence
;			or performance (ie: length in its header)
;
;	curseq		the number of the opened seq or perf
;
;	Note
;	----
;	The seq/perf header length pointed to by (open_lenp) will be
;	amended for each event addition or deletion to the open seq/perf.
;
;	The end pointer for the open sequence is not maintained in the
;	seq/perf index table as amendments are made.The recovery of the
;	new end pointer is left for close_seq and close_perf to perform.
;
;	In:	a	number of sequence to open
;	Out:	f	C set if couldn't open
;	/a/
;---------------------------------------------------------------------------

open_seq	push	bc			;
		push	de			;
		push	hl			;
		push	ix			;
		push	iy			;
;
		push	af			;
		ld	a,(wrpkey)		; write protected ?
		or	a			;
		jr	nz,.loc1a		; protected
		call	close_chk		; check seq or perf not open
		pop	af			; fetch seq to open
		ld	(curseq),a		; save open seq no
		call	get_seqi		; fetch index entry
		ld	e,(ix+2)		; fetch poiter to EOS
		ld	d,(ix+3)		;
		ld	(tmpend),de		; save it
		ld	a,(curseq)		;
		call	get_seqh		; fetch index to seq header
		ld	de,h_ln.		; offset to count of SDU's
		add	ix,de			; pointer to open seq sdu cnt
		ld	(open_lenp),ix		; save the pointer
		ld	a,1			; set seq open state
		ld	(open_state),a		; set the lock
;
		ld	a,NUMSEQ - 1		; set seq 98
.loc1		call	mov_seq_ups		; move sequences up in memory
		ld	b,a			;
		dec	b			;
		ld	a,(curseq)		; open seq no
		cp	NUMSEQ-1		; seq 98 ?
		jr	z,.loc2			; done
		cp	b			; shift complete ?
		jr	z,.loc2			; yes....finished
		ld	a,b			;
		jr	.loc1			; more....
;
.loc1a		pop	af			;
		scf				;
		jr	.loc2a			;
.loc2		xor	a			;
.loc2a		pop	iy			;
		pop	ix			;
		pop	hl			;
		pop	de			;
		pop	bc			;
		ret				;
;
;----------------------------------------------------------------------------
;	Open a Performance
;	See descriptionfor open_seq as this works in the same manor.
;	Except a Performance can only be opened after all seq's and then
;	the next performance and all above have been shifted up in
;	memory.
;
;	In:	a	perf to be opened
;	/a/
;----------------------------------------------------------------------------

open_perf	push	bc			;
		push	de			;
		push	hl			;
		push	ix			;
		push	iy			;
;
		push	af			; save perf to open
		ld	a,(wrpkey)		; write protected ?
		or	a			;
		jr	nz,.loc1a		; protected
		call	close_chk		; check seq or perf not open
		pop	af			; fetch perf to open
		ld	(curseq),a		;
		call	get_peri		; fetch index entry
		ld	e,(ix+2)		; fetch poiter to EOS
		ld	d,(ix+3)		;
		ld	(tmpend),de		; save it
;
		ld	a,(curseq)
		call	get_perh		; fetch index to perf header
		ld	de,h_ln.		; offset to count of SDU's
		add	ix,de			; pointer to open perf sdu cnt
		ld	(open_lenp),ix		; save the pointer
		ld	a,2			; set perf open state
		ld	(open_state),a		; set the lock
;
;	first move all seqs up in memory
;
		ld	a,NUMSEQ - 1		; set seq 98
.loc1		call	mov_seq_ups		; move sequences up in memory
		dec	a			;
		jr	nz,.loc1		; more....
		call	mov_seq_ups		; move seq no 0 up
;
;	now move performances
;
		ld	a,NUMPER - 1		; set perf 11 to start
.loc2		call	mov_per_ups		; move perf
		ld	b,a			;
		dec	b			;
		ld	a,(curseq)		; fetch open perf
		cp	NUMPER-1		; perf 11
		jr	z,.loc3			; done
		cp	b			;
		jr	z,.loc3			; ....finished
		ld	a,b			;
		jr	.loc2			; more....
;
.loc1a		pop	af			;
		scf				;
		jr	.loc2a			;
.loc3		xor	a			;
.loc2a		pop	iy			;
		pop	ix			;
		pop	hl			;
		pop	de			;
		pop	bc			;
		ret				;
;
;----------------------------------------------------------------------------
;	Routine to check if seq or performance is open
;	called from open_seq or open_perf
;	If seq or perf is open then it is closed
;	/a,f/
;----------------------------------------------------------------------------

close_chk	ld	a,(open_state)		; fetch current state
		or	a			;
		ret	z			; closed
		cp	1			;
		jr	nz,.loc1		; perf open
		call	close_seq		; close the current open seq
		ret				;
.loc1		call	close_perf		; close the current open perf
		ret				;

;---------------------------------------------------------------------------
;	Close a Sequence
;	The routine will shift all sequences greater than the
;	current sequence down in memory. Hence closing the free
;	area between the end of the currently open seq and the
;	start of the next seq.
;	Before performing the shift down the routine will first
;	calculate the new end address of the open sequence.
;	/a/
;---------------------------------------------------------------------------

close_seq	push	bc			;
		push	de			;
		push	hl			;
		push	ix			;
		push	iy			;
;
		ld	a,(open_state)		; Check if closed already ?
		or	a			;
		jp	z,.loc4			; yes so don't try and close
		ld	ix,(open_lenp)		; fetch pointer to seq's length
		ld	e,(ix+0)		; fetch ls of count
		ld	d,(ix+1)		; fetch ms of count
		push	de			;
		pop	hl			;
		ld	a,(curseq)		; open seq no
		call	get_seqh		; get seq header pointer
		call	compact			; is seq compressed ?
		jr	c,.loc1			; yes it is
;
;	not compact so multiply by 4
;
		add	hl,hl			; by 2
		add	hl,hl			; by 4
		jr	.loc2			;
;
;	here if compact so multiply by 3
;
.loc1		add	hl,de			; by 2
		add	hl,de			; by 3
;
.loc2		dec	hl			; point to true end
		ld	a,(curseq)		;
		call	get_seqi		; get open seq index
		ld	e,(ix+0)		; fetch start ls addr
		ld	d,(ix+1)		; fetch start ms addr
		add	hl,de			; calc new end
		ld	(ix+2),l		; save ls of new end
		ld	(ix+3),h		; save ms of new end
;
;	here to copy down the sequences
;
		ld	a,(curseq)		;
		cp	NUMSEQ-1		;
		jr	z,.loc4			; if seq 98 open then done
.loc3		inc	a			; next seq is 1st to move down
		call	mov_seq_dns		; move seq's down
		cp	NUMSEQ-1		;
		jr	nz,.loc3		; more....
;
;	shift down complete
;
.loc4		xor	a			;
		ld	(open_state),a		; set closed state
;
		pop	iy			;
		pop	ix			;
		pop	hl			;
		pop	de			;
		pop	bc			;
		ret				;
;
;----------------------------------------------------------------------------
;	Close a Performance
;	See the description for closing a as it works in the same manor.
;	Except that after shifting all performance data the whole of
;	sequence data has to be shifted.
;	/a/
;----------------------------------------------------------------------------

close_perf	push	bc			;
		push	de			;
		push	hl			;
		push	ix			;
		push	iy			;
;
		ld	ix,(open_lenp)		; fetch perf's length
		ld	e,(ix+0)		; fetch ls of count
		ld	d,(ix+1)		; fetch ms of count
		push	de			;
		pop	hl			;
		ld	a,(curseq)		; open perf no
		call	get_perh		; get perf header pointer
		call	compact			; is perf compressed ?
		jr	c,.loc1			; yes it is
;
;	not compact so multiply by 4
;
		add	hl,hl			; by 2
		add	hl,hl			; by 4
		jr	.loc2			;
;
;	here if compact so multiply by 3
;
.loc1		add	hl,de			; by 2
		add	hl,de			; by 3

;
.loc2		dec	hl			; point to true end
		ld	a,(curseq)		;
		call	get_peri		; get index for open perf
		ld	e,(ix+0)		; fetch start ls addr
		ld	d,(ix+1)		; fetch start ms addr
		add	hl,de			; calc new end
		ld	(ix+2),l		; save ls of new end
		ld	(ix+3),h		; save ms of new end
;	here to copy down performances
		ld	a,(curseq)		;
		cp	NUMPER-1		; see if max perf , then done
		jr	z,.loc3a		; just close seq's above
.loc3		inc	a			; next perf is first to copy
		call	mov_per_dns		; move a performance down
		cp	NUMPER-1		;
		jr	nz,.loc3		; more....
;	here to copy down sequences
.loc3a		xor	a			; set seq 0
.loc4		call	mov_seq_dns		; move seq down in memory
		inc	a			;
		cp	NUMSEQ			;
		jr	nz,.loc4		; more....
;	shift down is complete
		xor	a			;
		ld	(open_state),a		; set closed
;
		pop	iy			;
		pop	ix			;
		pop	hl			;
		pop	de			;
		pop	bc			;
		ret				;
;
;--------------------------------------------------------------------------
;	byte of the EOS marker up in memory.
;
;	A check is made of free space count before attempting the operation
;	If no room then an error state will be returned.
;
;	In:	ix	point to start of first event to move (ix preserved)
;	    (tmpend)	contains end of the last event to move (last byte EOS)
;
;	Out:	ix	preserved	(tmpend) contains new end pointer
;		f	C set if memory full
;	/a,f/
;---------------------------------------------------------------------------

insert_sdu	push	bc			;
		push	de			;
		push	ix			;
;
		pop	hl			;
		push	ix			;
		push	hl			;
;	calc if memory full
		ld	bc,(sdu_free)		; fetch free count
		dec	bc			;
		ld	a,b			;
		or	c			; test if free space zero
		jr	z,.loc3			; yes...exit error (full)
		ld	(sdu_free),bc		; save new free count
;	update number of events (in seq or perf)
		ld	ix,(open_lenp)		; point to open length header
		ld	c,(ix+0)		; fetch sdu event count
		ld	b,(ix+1)		;
		inc	bc			;
		ld	(ix+0),c		; save new count
		ld	(ix+1),b		;
;	calc number of sdu's to move
		ex	de,hl			; start point now in de
		ld	hl,(tmpend)		; end pointer
		call	num_sdu			; calc number of sdu's (bc)
		push	bc			; save count
		ld	a,(sdulen)		; length of 1 sdu
		ld	b,a			;
		ld	de,(tmpend)		;
.loc1		inc	de			; calc new end
		djnz	.loc1			;
		ld	hl,(tmpend)		; fetch source pointer
		ld	(tmpend),de		; save new end pointer
		pop	bc			; count for transfer
		call	mov_sdu_upm		; shift up sdu's
;
		or	a			; clear carry
.loc2		pop	hl			;
		pop	ix			;
		pop	de			;
		pop	bc			;
		ret				;
;
.loc3		jp_bank	disful,1		; memory full restart
		scf				; set error status mem full
		jr	.loc3			;
;
;---------------------------------------------------------------------------
;	Routine to delete an sdu
;	The routine deletes an event in the current sequence or performance
;	by shifting data down in memory from the start of the current event
;	thru to last byte of the EOS marker up in memory.The current event
;	pointed to by hl is overwritten.
;
;	A check is made of header count before attempting the operation
;	If only SOS/EOS left an error state will be returned.
;
;	In:	ix	point to start of event to delete (ix preserved)
;	    (tmpend)	contains end of the last event to move (last byte EOS)
;
;	Out:	ix	preserved	(tmpend) contains new end pointer
;		f	C set if no data to delete
;	/a,f/
;---------------------------------------------------------------------------

delete_sdu	push	bc			;
		push	de			;
		push	ix			;
;
		pop	hl			;
		push	ix			;
		push	hl			;
;	chk if seq or perf only contains (SOS/EOS) ie no data to delete
		ld	ix,(open_lenp)		; point to open header len val
		ld	c,(ix+0)		; fetch ls of count
		ld	b,(ix+1)		;
		ld	a,b			;
		or	a			; test
		jr	nz,.loc1		; data in seq/perf
		ld	a,2			;
		cp	c			;
		jr	z,.loc4			; error no data to delete
;	here to adjust the free space count
.loc1		ld	bc,(sdu_free)		; fetch free count
		inc	bc			;
		ld	(sdu_free),bc		; save new free count
;	calc number of sdu's to move down
		ex	de,hl			; start point in de
		ld	hl,(tmpend)		; end pointer
		call	num_sdu			; calc num sdu's (bc)
		dec	bc			; make one less
		pop	hl			;
		push	hl			; start point
		push	bc			; save count
;	now calc source and dest for move down
		ld	a,(sdulen)		; length of 1 sdu
		ld	b,a			;
		push	hl			;
		pop	de			; start pointer
.loc2		inc	de			;
		djnz	.loc2			;
		ex	de,hl			; src hl,dest de
		pop	bc			; count
		call	mov_sdu_dnm		; shift down sdu's
		dec	de			;
		ld	(tmpend),de		; save new end pointer
;	here to adjust the event length of seq/perf
		ld	ix,(open_lenp)		;
		ld	c,(ix+0)		;
		ld	b,(ix+1)		;
		dec	bc			;
		ld	(ix+0),c		; save new count of sdu's
		ld	(ix+1),b		;
;
		or	a			; clear carry
.loc3		pop	hl			;
		pop	ix			;
		pop	de			;
		pop	bc			;
		ret				;
;	hereif no data to delete
.loc4		scf				; set error state
		jr	.loc3			; exit
;

;--------------------------------------------------------------------------
;	Routine to move one sequence up in memory
;	It uses the start index of the next seq to determine where
;	to move to
;	In:	a	seq no of seq to move
;	/all/
;--------------------------------------------------------------------------

mov_seq_ups	push	af			;
		ld	(tmpseq),a		; save seq no where moving
		call	get_seqh		; point ix to seq header
		call	compact			; sequence compact
		ld	(sdulen),a		; save sdu length for event
;
		ld	a,(tmpseq)		;
		cp	NUMSEQ - 1		; seq 98 ?
		jr	nz,.loc1		; no
		ld	hl,ends			; end of seqs data for seq 98
		ld	(endseq),hl		; save temp end point
		ld	hl,curseq		;
		cp	(hl)			; see if max seq = last seq
		jr	nz,.loc2		; no so continue shift
		jr	.loc4			; no shift needed
;	here to calculate end pointer for seq's other than 98
.loc1		inc	a			;
		call	get_seqi		; fetch index for next seq
		ld	l,(ix+0)		; ls of nxt start
		ld	h,(ix+1)		; ms of nxt start
		dec	hl			; make current seq's new end
		ld	(endseq),hl		; save temp end
;	here to calculate the sdu events count fo a seq
.loc2		call	fet_seqlen		; set up seq length
		ld	(tmpst),bc		; save start pointer for trans
		push	hl			;
		pop	bc			; sdu count now in bc
		ld	hl,(tmpst)		; source pointer
		ld	de,(endseq)		; destination pointer
		ld	(ix+2),e		; update index ls end
		ld	(ix+3),d		; update index ms end
		call	mov_sdu_upm		; move seq up by events
		inc	de			; new start for seq
		ld	(ix+0),e		; update index ls start
		ld	(ix+1),d		; update index ms start
;
.loc3		pop	af			;
		ret				;
;
.loc4		call	fet_seqlen		; find sdu len
		jr	.loc3			; done

fet_seqlen	ld	a,(tmpseq)		;
		call	get_seqi		; fetch current seq's index
		call	calc_sdulen		; calc sdu events count
		ret				;
;--------------------------------------------------------------------------
;	Routine to move one performance up in memory
;	It uses the start index of the next perf to determine where
;	to move to
;	In:	a	perf no of perf to move
;	/all/
;--------------------------------------------------------------------------

mov_per_ups	push	af			;
		ld	(tmpseq),a		; save perf no where moving
		call	get_perh		; point ix to perf header
		call	compact			; performance compact
		ld	(sdulen),a		; save sdu length for event
;
		ld	a,(tmpseq)		;
		cp	NUMPER - 1		; perf 11 ?
		jr	nz,.loc1		; no
;	here to calc end pointer for perf 11 from seq 0 start index
		xor	a			;
		call	get_seqi		; fetch seq index
		ld	l,(ix+0)		; start ls
		ld	h,(ix+1)		; start ms
		dec	hl			; convert tocurrent perf end
		ld	(endseq),hl		; save temp end point
		ld	a,(curseq)		;
		cp	NUMPER-1		; see if max seq = last seq
		jr	nz,.loc2		; no so continue shift
		jr	.loc4			; no shift needed
;	here to calculate end pointer for perf's  0 - 10
.loc1		inc	a			;
		call	get_peri		; fetch index for next perf
		ld	l,(ix+0)		; ls of nxt start
		ld	h,(ix+1)		; ms of nxt start
		dec	hl			; make current perf's new end
		ld	(endseq),hl		; save temp end
;	here to calculate the sdu events count fo a perf
.loc2		call	fet_perlen		; get length of perf
		ld	(tmpst),bc		; save start pointer for trans
		push	hl			;
		pop	bc			; sdu count now in bc
		ld	hl,(tmpst)		; source pointer
		ld	de,(endseq)		; destination pointer
		ld	(ix+2),e		; update index ls end
		ld	(ix+3),d		; update index ms end
		call	mov_sdu_upm		; move perf up by events
		inc	de			; new start for perf
		ld	(ix+0),e		; update index ls start
		ld	(ix+1),d		; update index ms start
;
.loc3		pop	af			;
		ret				;
;
.loc4		call	fet_perlen		; get perf length
		jr	.loc3			;

fet_perlen	ld	a,(tmpseq)		;
		call	get_peri		; fetch current perf's index
		call	calc_sdulen		; calc sdu events count
		ret				; done

;---------------------------------------------------------------------------
;	Routine to move a sequence down in memory
;	The routine will use the end address of the prev seq to
;	determine it's new start addr.
;	Seq 0 uses the end addr of perf 11 for this calculation
; 	In:	a	seq no of seq to  move
;	/all/
;---------------------------------------------------------------------------

mov_seq_dns	push	af			;
		ld	(tmpseq),a		; save current seq
		call	get_seqh		; point ix to seq header
		call	compact			; sequence compact ?
		ld	(sdulen),a		; save event sdu length
;
		ld	a,(tmpseq)		;
		cp	0			; seq 0 ?
		jr	nz,.loc1		; no
		ld	a,NUMPER - 1		; set perf 11
		call	get_peri		; fetch perf index
		ld	l,(ix+2)		; ls of end addr
		ld	h,(ix+3)		; ms of end addr
		inc	hl			; conv to new start
		ld	(endseq),hl		; save destination addr
		jr	.loc2			;
;	here for seq's other than seq 0
.loc1		dec	a			;
		call	get_seqi		; prev seq index
		ld	l,(ix+2)		; ls of end addr
		ld	h,(ix+3)		; ms of end addr
		inc	hl			; conv to new start
		ld	(endseq),hl		; save new start (destination)
;	here to calculate the sdu count
.loc2		ld	a,(tmpseq)		;
		call	get_seqi		; fetch current seq index
		call	calc_sdulen		; number events in seq
		ld	(tmpst),de		; save start point for trans
		push	hl			;
		pop	bc			; event count in bc
		ld	hl,(tmpst)		; source pointer
		ld	de,(endseq)		; dest pointer
		ld	(ix+0),e		; save ls new start
		ld	(ix+1),d		; save ms new start
		call	mov_sdu_dnm		; move seq down by events
		dec	de			; new end of seq
		ld	(ix+2),e		; update ls end
		ld	(ix+3),d		; update ms end
;
		pop	af			;
		ret				;
;---------------------------------------------------------------------------
;	Routine to move a performance down in memory
;	Uses the previous performance end addr to determine the
;	new start for the current performance
;	In:	a	perf no to move
;	/all except a/
;---------------------------------------------------------------------------

mov_per_dns	push	af			;
		ld	(tmpseq),a		; save current perf
		call	get_perh		; get index to perf
		call	compact			; perf compact ?
		ld	(sdulen),a		; save sdu length
;	here to calculate start pointer
		ld	a,(tmpseq)		;
		dec	a			; prev perf
		call	get_peri		; get index to prev perf
		ld	l,(ix+2)		; ls of end addr
		ld	h,(ix+3)		; ms of end addr
		inc	hl			; conv to current perf start
		ld	(endseq),hl		; save destination addr
;	here to calculate the sdu event count
		ld	a,(tmpseq)		;
		call	get_peri		; get current perf index
		call	calc_sdulen		; calculate sdu length
		ld	(tmpst),de		; save start point fo trans
		push	hl			;
		pop	bc			; sdu event count in bc
		ld	hl,(tmpst)		; source pointer
		ld	de,(endseq)		; destination pointer
		ld	(ix+0),e		; save ls new start
		ld	(ix+1),d		; save ms new start
		call	mov_sdu_dnm		; move seq down in sdu events
		dec	de			; new end seq addr
		ld	(ix+2),e		; save ls new end
		ld	(ix+3),d		; save ms new end
;
		pop	af			;
		ret				;
;
;--------------------------------------------------------------------------
;	Routine to calculate the number of sdu's
;
;	In:	hl	= end of segment
;		de	= start of segment
;	Out:	bc	= number of sdu's
;--------------------------------------------------------------------------

num_sdu		inc	hl			; conv for scope end
		or	a			;
		sbc	hl,de			;
		ld	de,0			;
		ld	a,(sdulen)		; fetch length of 1 sdu
		ld	e,a			;
		call	divide			; hl = result
		push	hl			;
		pop	bc			;
		ret				;
;
;---------------------------------------------------------------------------
;	Move a number of sdu events up in memory
;
;	In:	hl	source
;		de	destination
;		bc	count of events
;	Out:	hl	source - count
;		de	dest - count
;		bc	0
;	/a,bc,de,hl/
;---------------------------------------------------------------------------

mov_sdu_upm	call	mov_sdu_ups		; move single sdu event
		xor	a			;
		dec	bc			;
		cp	b			;
		jr	nz,mov_sdu_upm		; more....
		cp	c			;
		jr	nz,mov_sdu_upm		; more....
		ret				;
;
;---------------------------------------------------------------------------
;	Move a single event in up memory
;	Uses loc sdulen for the length of an event
;	In:	hl	source
;		de	destination
;	/a,hl,de/
;---------------------------------------------------------------------------

mov_sdu_ups	push	bc			;
		ld	bc,0			;
		ld	a,(sdulen)		; fetch length of event
		ld	c,a			;
		lddr				; shift event up
		pop	bc			;
		ret				;
;
;---------------------------------------------------------------------------
;	Move a number of sdu events down in memory
;
;	In:	hl	source
;		de	destination
;		bc	count of events
;	Out:	hl	source + count
;		de	dest + count
;		bc	0
;	/a,bc,de,hl/
;---------------------------------------------------------------------------

mov_sdu_dnm	call	mov_sdu_dns		; move single sdu event
		xor	a			;
		dec	bc			;
		cp	b			;
		jr	nz,mov_sdu_dnm		; more....
		cp	c			;
		jr	nz,mov_sdu_dnm		; more....
		ret				;
;
;---------------------------------------------------------------------------
;	Move a single event down in memory
;	Uses loc sdulen for the length of an event
;	In:	hl	source
;		de	destination
;	/a,hl,de/
;---------------------------------------------------------------------------

mov_sdu_dns	push	bc			;
		ld	bc,0			;
		ld	a,(sdulen)		; fetch length of event
		ld	c,a			;
		ldir				; shift event down
		pop	bc			;
		ret				;
;
;----------------------------------------------------------------------------
;	Routine to check if a seq or perf is compressed
;	In:	ix	points to header to check
;
;	Out	a	length of an event in this seq
;		f	C set if compressed
;	/a/
;----------------------------------------------------------------------------

compact		ld	a,(ix+h_typ.)		; fetch type
		bit	0,a			; and test it
		jr	nz,.loc1		; compressed
		ld	a,4			; not compressed
		scf				;
		ccf				;
		ret				;
;	here for compressed
.loc1		ld	a,3			; compressed event length
		scf				;
		ret				;
;
;----------------------------------------------------------------------------
;	Calculate the number of sdu events in a seq/perf
;	Using it's index table start and end addr's
;
;	In:	ix	seq/perf index to use
;
;	Out:	de	start of data addr
;		bc	end of data addr
;		hl	count of events
;	NOTE	assumes that sdulen has already been set
;	/bc,de,hl/
;----------------------------------------------------------------------------

calc_sdulen	push	af			;
		ld	l,(ix+2)		; fetch end ls addr
		ld	h,(ix+3)		; fetch end ms addr
		push	hl			;
		inc	hl			; conv for scope end
		ld	e,(ix+0)		; fetch start ls addr
		ld	d,(ix+1)		; fetch start ms addr
		push	de			; save start
		xor	a			;
		sbc	hl,de			; calc event count
		ld	de,0004			;
		call	divide			; quotient in hl (count)
		pop	de			; fetch start addr
		pop	bc			; fetch end addr
		pop	af			;
		ret				;
;
;
