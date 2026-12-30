;*****************************************************************************
;	MPS X1 Source Code		Copywright ZYKLUS Ltd 1987
;*****************************************************************************
;
;	Module:	GMRAM.ASM
;
;*****************************************************************************
;	GM	12/07/87
;*****************************************************************************


;
;	Global Defintions
;
; global	state_cur, mnuopt, mnupnt, screen1, screen2, curcur, curval
; global	sdulen, tmpseq, tmpend, tmpst, pnt_cnf
; global	notebuf, tmpnt, tmpcur, tmpdif, start_sec, end_sec
; global	quotient, remaind, divisor, result, numval, sdu_free
; global	num_bt, frc_bt, bar_len, base_stp, stp_len, not_len, not_fnd
; global	sr_status1, sr_status2, ad_rslt, sb_rslt, endtim, cur_iet
; global	prv_iet, tmpev, tmpev1, curev, tmpbuf, evcnt, evst, evend
; global	evdsp_s, evdsp_e, evbuf, cevtim, tmpnxt, notcnt, balcnt
; global	notbuf, othrbuf, tmpval, tmpval1, maxcnt, mobev, nxttim
; global	numcur, num_val, bt_res, jmpval, curtrk, endseq
; global	reltim, decival, des_val, tmplen, evnt_len
; global	tmptim, adreslt, old_end, ins_st, ins_end, new_st, new_end
; global	type1, type2, lock_wnd

; gmvram	section	gmram_S

	org	07d00h
state_cur	defs	1		; cursor status 0 = off
mnuopt		defs	1		; current menu option no
curcur		defs	1		; current cursor position
sdulen		defs	1		; length of sdu (3/4 compressed or not?
tmpseq		defs	1		; temp sequence no
sr_status1	defs	1		; stop record status 1
sr_status2	defs	1		; stop record status 2
notcnt		defs	1		; count of notes in note buffer
balcnt		defs	1		; count of note on / note off
tmpval		defs	1		; scratch ram 1
tmpval1		defs	1		; scratch ram 2
curtrk		defs	1		; current track number
maxcnt		defs	1		; max notes allowed
num_bt		defs	1		; current beat in bar
frc_bt		defs	1		; current fraction of beat
evcnt		defs	1		; count of events in evbuf
tmpcur		defs	1		; scratch for save of cursor position
curval		defs	1		; sr mode cursor value current
evnt_len	defs	1		; event length type (note len mod code)
type1		defs	1		; operation type
type2		defs	1		; operation type
not_fnd		defs	1		; used by lisothr = 1 if note ev found
lock_wnd	defs	1		; lock display buffer window, 1 = lock

	org	07d20h

bt_res		defs	2		; beat resolution
base_stp	defs	2		; base step before multiply(1.5 2 etc)
stp_len		defs	2		; length of one step in clocks
not_len		defs	2		; note length in clocks
mnupnt		defs	2		; pointer to current menu descriptor
endseq		defs	2		; temp end seq/perf marker for shifts
tmpend		defs	2		; seq/perf open end pointer for insert
tmpst		defs	2		; seq/perf temp start pointer
pnt_cnf		defs	2		; ???
cur_iet		defs	2		; current events iet
prv_iet		defs	2		; prev iet
tmpev		defs	2		; pointer to event (scratch)
tmpev1		defs	2		; pointer to event (scratch 2)
curev		defs	2		; current event pointer
evst		defs	2		; event buffer start
evend		defs	2		; event buffer end pointer
evdsp_s		defs	2		; event buffer window start
evdsp_e		defs	2		; event buffer window end
tmpnxt		defs	2		; temp next event (scratch)
jmpval		defs	2		; dispatcher temp area
sdu_free	defs	2		; number of sdu's left for open seq/prf
numcur		defs	2		; scratch, used by num_con
tmpnt		defs	2		; scratch pointer
tmpdif		defs	2		; scratch used by not_add code
old_end		defs	2		; used in replace
ins_st		defs	2		; start of insert point for replace
ins_end		defs	2		; end of insert point for replace
new_st		defs	2		; punch in segment start
new_end		defs	2		; punch in segment end
des_val		defs	2		; descriptor pointer

quotient	defs	3		; 24 bit value used by div_24
remaind		defs	3		; 24 bit value used by div_24
divisor		defs	3		; 24 bit value used by div_24
result		defs	3		; 24 bit value used by subtra_24
bar_len		defs	3		; length of a bar in clocks
ad_rslt		defs	3		; 24 bit value used by ad_24_16
sb_rslt		defs	3		; 24 bit value used by sb_24_16
endtim		defs	3		; time to end of open seq/perf
cevtim		defs	3		; current event time
reltim		defs	3		; relative time ( curtim - sostim )
nxttim		defs	3		; next event time
mobev		defs	3		; midi output event buffer
decival		defs	3		; 3 digit decimal value
tmptim		defs	3		; tmp store for curtim
adreslt		defs	3		; accumulator for add_24 routine
tmplen		defs	3		; temp note length
start_sec	defs	3		; section start time
end_sec		defs	3		; section end time

tmpbuf		defs	12		; scratch event buffer
numval		equ	$		;
num_val		defs	5		; used by 5 char ascii convertor

		org	07db0h
othrbuf		defs	4		; one event other data
notbuf		equ	$		;
notebuf		defs	16		; eight notes + velocity

evbuf		defs	100h		; active evnts for display

screen1		defs	80		; Virtual screen1 display image

screen2		defs	80		; Virtual screen2 display image
