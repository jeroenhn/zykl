;
;****************************************************************************
;
;	GMVAL.EQU
;
;	General values for use in GM code
;
;****************************************************************************
;
;	Cursor position values for display and virtual screen
;
LN1CL			equ	80h	;line 1
;
LN2CL			equ	0c0h	; line 2
;
;	Option numbers for menu items
;
OPT1		equ	0
OPT2		equ	1
OPT3		equ	2
OPT4		equ	3
OPT5		equ	4
OPT6		equ	5
OPT7		equ	6
OPT8		equ	7
OPT9		equ	8
OPT10		equ	9
OPT11		equ	10
OPT12		equ	11
;
;	Config equates
;
c_trk1.		equ	0		; offset to configs track 1
c_trk2.		equ	8		; offset to configs track 2
c_trk3.		equ	16		; offset to configs track 3
c_trk4.		equ	24		; offset to configs track 4
c_trk5.		equ	32		; offset to configs track 5
c_trk6.		equ	40		; offset to configs track 6
c_trk7.		equ	48		; offset to configs track 7
c_trk8.		equ	56		; offset to configs track 8
c_trk9.		equ	64		; offset to configs track 9
c_trk10.	equ	72		; offset to configs track 10
c_trk11.	equ	80		; offset to configs track 11
c_trk12.	equ	88		; offset to configs track 12
;
c_tp1.		equ	96		; trig profile 1
c_tp2.		equ	97		; trig profile 2
c_tempo.	equ	98		; tempo
c_relq.		equ	99		; relative quantisation
c_rng1.		equ	100		; range 1 bottom note
c_rng2.		equ	101		; range 2 bottom note
c_rng3.		equ	102		; range 3 bottom note
c_rng4.		equ	103		; range 4 bottom note
c_rng5.		equ	104		; range 4 top note
c_of1.		equ	105		; range 1 octave offset
c_of2.		equ	106		; range 2 octave offset
c_of3.		equ	107		; range 3 octave offset
c_of4.		equ	108		; range 4 octave offset
c_nam.		equ	122		; config name
c_end.		equ	127		; config name end
;
;	Offsets into a configs Track Data
;
ct_seq.		equ	0		; seq number
ct_rmod.	equ	1		; seq run mode (repeat, etc..)
ct_dest.	equ	2		; seq destination
ct_mode.	equ	3		; midi mode (omni, poly etc...)
ct_prog.	equ	4		; midi prog number
ct_edst.	equ	5		; effect destination
ct_eprg.	equ	6		; effect prog number
;
;	Offsets into menu descriptor blocks
;
mn_pos.		equ	0		; option cursor position
mn_bck.		equ	1		; option backward index
mn_fwd.		equ	2		; option forward index
mn_prc.		equ	3		; option process to invoke on ENTER
;
;	Sequence and Performance Header Offstes
;
h_kn.		equ	0		; key note
h_ts.		equ	1		; time signature
h_ln.		equ	2		; number of sdu's (events)
h_typ.		equ	4		; type (compressed/uncompressed)
h_q.		equ	5		; quantisation
h_nam.		equ	10		; seq name
h_end.		equ	15		; status of seq
;
;	Numbers greater than 10 that use special chars to represent
;	them in only one character cell on the display
;
N10		equ	0
N11		equ	1
N12		equ	2
N13		equ	3
N14		equ	4
N15		equ	5
N16		equ	6
UP		equ	7
DOWN		equ	6
RGHT		equ	">"
LEFT		equ	"<"
SHARP		equ	"#"
;
;	Values for descriptor branch states
BRANCH		equ	1
RETURN		equ	0
;	Value for maximum free space 260 x 100 for seq/perf data
;	after SOS/EOS accounted for
MAXFREE		equ	260
;	Function key Event codes
;
;	Release
;
CMNDSR		equ	0e1h		; commands
GENR		equ	0e2h		; gen options
CNFG_OR		equ	0e3h		; config options
ASEQR		equ	0e4h		; assign seq
ADSTR		equ	0e5h		; assign dest
INFOR		equ	0e6h		; info
TUNER		equ	0e7h		; tune
DELR		equ	0e8h		; delete
SEQ_OR		equ	0e3h		; seq options (sr mode)
SLIDER		equ	0e4h		; slide (sr mode)
MOVER		equ	0e5h		; move (sr mode)
LGTHR		equ	0e6h		; length key (sr mode
VALR		equ	0e7h		; value key (sr mode)
;
;
;	Function key Event codes
;
;	Press
;
CMNDSP		equ	0d1h		; commands
GENP		equ	0d2h		; gen options
CNFG_OP		equ	0d3h		; config options
ASEQP		equ	0d4h		; assign seq
ADSTP		equ	0d5h		; assign dest
INFOP		equ	0d6h		; info
TUNEP		equ	0d7h		; tune
DELP		equ	0d8h		; delete
SEQ_OP		equ	0d3h		; seq options (sr mode)
SLIDEP		equ	0d4h		; slide (sr mode)
MOVEP		equ	0d5h		; move (sr mode)
LGTHP		equ	0d6h		; length key (sr mode
VALP		equ	0d7h		; value key (sr mode)

;
;
;	Various General Equates
;
NUMPER		equ	12		; number of performances
NUMSEQ		equ	99		; number of sequences
NUMCFG		equ	24		; number of configs
NUMTRK		equ	12		; number of tracks
CNFLEN		equ	128		; length of one config
NXTTRK		equ	8		; length of one track
PFHLEN		equ	16		; performance header length
PFILEN		equ	4		; performance index length
SQHLEN		equ	16		; sequence header length
SQILEN		equ	4		; sequence index length
OPENT		equ	5		; length of menu option descriptor
LNCNT		equ	40		; line display length
