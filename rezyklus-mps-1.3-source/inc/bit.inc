;******************************************************************************
; MPS Source Code.  				Copyright ZYKLUS Ltd 1987
;******************************************************************************
;
; Module: BIT.EQU
;
; Bit Definition Equates File
;
; Note: Bit defn's have to be in an equates file because they cannot be
;	referenced as externals
;
;******************************************************************************
; PRK  28/4/87.  Started
;******************************************************************************


;------------------------------------------------------------------------------
; Bit Definitions: Data Filter Mask (lower byte)
; Default states in []
;------------------------------------------------------------------------------

not#	equ	0	; Note On/Off  [1]
prs#	equ	1	; Pressure (Poly or Channel)  [0]
; ctl#	equ	2	; Controller changes [0]   !!! Included with oth# !!!
prg#	equ	3	; MIDI Program change  [0]
pb#	equ	4	; Pitch-bend [0]
oth#	equ	5	; All other data except Sys Excl [0]
			; ( = Mode messages + Sys Common & Sys RT)


;------------------------------------------------------------------------------
; Bit Definitions: Ancillary port
;------------------------------------------------------------------------------

rsf#	equ	0	; IN: Run/Stop footswitch
entf#	equ	1	; IN: Enter footswitch
ctlf#	equ	2	; IN: Control footswitch
;		3	; unused
trg#	equ	4	; IN: Trigger (Latches high when trigger rcvd)
gat#	equ	5	; OUT: Gate
met#	equ	6	; OUT: Metronome
trc#	equ	7	; OUT: Trigger clear.  Normally high.  Do L-H to
;				clear the Trigger In latch


;------------------------------------------------------------------------------
; Bit Definitions: Switches / LEDs / Trigger Profile / Etc
;------------------------------------------------------------------------------

; * Bank 1

tem#	equ	4	; Tempo
cnf#	equ	5	; Config
re#	equ	6	; Rec/Edit
ply#	equ	7	; Play


; * Bank 2 (Lower TP Byte)

rst#	equ	0	; Restart
aln#	equ	1	; Align
rq#	equ	2	; Relative Quantisation
ext#	equ	3	; Ext Trig
stp#	equ	4	; Step
npt#	equ	5	; New Pitch Trig
cyc#	equ	6	; Cycle
trn#	equ	7	; Transpose


; * Bank 3 (Upper TP Byte, etc)

ovr#	equ	0	; Override
bld#	equ	1	; Build
grp#	equ	2	; Group
exl#	equ	3	; Exclusive
mom#	equ	4	; Momentary
;
prf#	equ	5	; Performance
rs#	equ	6	; Run/Stop
crt#	equ	7	; 'Cart' LED


; * Bank 4 (Function Keys)

cmd#	equ	0	; Commands
gop#	equ	1	; Gen Options
cop#	equ	2	; Config Options	Function in PLAY modes
asq#	equ	3	; Assign Seq		Ditto
ads#	equ	4	; Assign Dest		Ditto
inf#	equ	5	; Info			Ditto
tun#	equ	6	; Tune			Ditto
del#	equ	7	; Delete
;
sop#	equ	2	; Seq Options     	Function in REC/EDIT modes
sli#	equ	3	; Slide			Ditto
mov#	equ	4	; Move			Ditto
len#	equ	5	; Length		Ditto
val#	equ	6	; Value			Ditto


; * Bank 5

buz#	equ	0	; Buzzer
ent#	equ	0	; Enter
