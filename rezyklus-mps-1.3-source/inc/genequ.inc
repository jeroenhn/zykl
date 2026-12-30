;******************************************************************************
; MPS Source Code.  				Copyright ZYKLUS Ltd 1987
;******************************************************************************
;
; Module: GENEQU
;
; This file does not hold all equates - those associated with particular
; program modules or RAM areas are in the modules concerned.  See NVRAM.ASM
; and VRAM.ASM in particular.
;
;******************************************************************************
; PRK  9/4/87.  Initial conversion from Spectrum version
;******************************************************************************

;------------------------------------------------------------------------------
; Event ID constants
;------------------------------------------------------------------------------

; Note: The "Use" column shows if code is used in the ib (i), the pb (p), Seq
;	data (S) or Perf data (P).
;
;	The number after 'i' or 'p' is the length of the event as returned by
;	getibev or getpbev.  This is normally the same as the event length in
;	the ib/pb, the only exception being tempo & low TP specifiers which
;	go through a shift (see SWNOTES).
;
;	An 'e' after S or P indicates that the event will normally require an
;	IET extender when used in Seq/Perf data (where applicable).
;

; Name		Hex	  Use	  Description
; ----		---	  ----	  -----------

NOTE	equ	80H 	;     SP ; All codes < 80H used for note event.


MI_NOF	equ	80H	; ip3	 ; MIDI note-off event
;
RSF_ON	equ	81H	; i 1	 ; Run/Stop footswitch ON event
RSF_OF	equ	82H	; i 1	 ; Run/Stop footswitch OFF event
ENF_ON	equ	83H	; i 1	 ; Enter footswitch ON event
ENF_OF	equ	84H	; i 1	 ; Enter footswitch OFF event
CF_ON	equ	85H	; ip1  P ; Control footswitch ON event
CF_OF	equ	86H	; ip1  P ; Control footswitch OFF event
TRIG	equ	87H	; i 1	 ; Trigger event
; free		88H	;	 ;
GAT_ON	equ	89H	;     S	 ; Gate ON event
GAT_OF	equ	8AH	;     S	 ; Gate OFF event
; free 		8BH-8DH	;	 ;
IETEXN	equ	8EH	;     SP ; IET extender (Dummy event: adds time to IET)
NLTEXN	equ	8FH	;     SP ; NLT extender (Dummy event: adds time to NLT)
				 ; ... can only follow a note event


MI_NON	equ	90H	; ip3	 ; MIDI note-on event
;
PLY_P	equ	91H	; i 1	 ; Play key PRESS
PLY_R	equ	92H	; i 1	 ; Play key RELEASE
RE_P	equ	93H	; i 1 	 ; Rec/Edit key PRESS
RE_R	equ	94H	; i 1	 ; Rec/Edit key RELEASE
PRF_P	equ	95H	; i 1	 ; Perf key PRESS
PRF_R	equ	96H	; i 1	 ; Perf key RELEASE
;
RS_P	equ	97H	; i 1 	 ; Run/Stop key PRESS
RS_R	equ	98H	; i 1	 ; Run/Stop key RELEASE
TEM_P	equ	99H	; i 1	 ; Tempo key PRESS
TEM_R	equ	9AH	; i 1	 ; Tempo key RELEASE
CNF_P	equ	9BH	; i 1	 ; Config key PRESS
CNF_R	equ	9CH	; i 1	 ; Config key RELEASE
ENT_P	equ	9DH	; i 1	 ; Enter key PRESS
ENT_R	equ	9EH	; i 1	 ; Enter key RELEASE
; free		9FH	;	 ;


MI_PPR	equ	0A0H	; ip3 SPe; MIDI poly-pressure event
;
CKEY_P	equ	0A1H	; ip1  P ; A1H - ACH: CKey 1 - 12 PRESS events
CKEY_ON	equ	0A1H	;  p1  P ; A1H - ACH: Represent Ckey On events in perf
;
WHINC	equ	0ADH	; i 1 	 ; Wheel increment (unassigned)
WHDEC	equ	0AEH	; i 1 	 ; Wheel decrement (unassigned)
; free		0AFH 	;	 ;


MI_CM	equ	0B0H	; ip3 SPe; MIDI controller or mode event
;
CKEY_R	equ	0B1H	; ip1  P ; B1H - BCH: CKey 1 - 12 RELEASE events
CKEY_OF	equ	0B1H	;  p1  P ; B1H - BCH: Represent Ckey Off events in perf
; free		BDH-BFH	;	 ;


MI_PRG	equ	0C0H	; ip2 SPe; MIDI program event
;
TEMINC	equ	0C1H	;  p1  P ; Tempo incrementor
TEMDEC 	equ	0C2H	;  p1  P ; Tempo decrementor
;
CNFSPE	equ	0C3H	;  p2  Pe; Config specifier
TEMSPE	equ	0C4H	;  p2  Pe; Tempo specifier  *
;
LTPSPE	equ	0C5H	; ip2  Pe; Trigger Profile low-byte specifier  *
HTPSPE	equ	0C6H	; ip2  Pe; Trigger Profile high-byte specifier
; free		C7H-CFH	; 	 ;

; * Note: These 2 specifiers undergo a shift when passing through the ib/pb.


MI_CPR	equ	0D0H	; ip2 SPe; MIDI channel-pressure event
;
FKEY_P	equ	0D1H	; i 1	 ; D1H - D8H: Function Key 1 - 8 PRESS events
; free		D9H-DFH	;	 ;


MI_PB	equ	0E0H	; ip3 SPe; MIDI pitch-bend event
;
FKEY_R	equ	0E1H	; i 1	 ; E1H - E8H: Function Key 1 - 8 RELEASE events
; free		E9H-ECH ;	 ;
CARTNP	equ	0EDH	;	 ; Cart not present (Warning: int to b/g code)
SOS	equ	0EEH	;    SP	 ; Start of sequence/perf
EOS	equ	0EFH	;    SP	 ; End of sequence/perf

; F0 to FF reserved for MIDI system events
MI_SX	equ	0F0H	; i n	 ; MIDI system exclusive
MI_SNGP	equ	0F2H	; i 3    ; MIDI song pointer
MI_EOX	equ	0F7H	; i -	 ; MIDI end of exclusive
MI_CK	equ	0F8H	; -	 ; MIDI clock event (gets redirected before ib)
MI_STRT	equ	0FAH	; i 1	 ; MIDI start command
MI_CONT	equ	0FBH	; i 1	 ; MIDI continue command
MI_STOP	equ	0FCH	; i 1	 ; MIDI stop command


; * Function keys: individual equates

CMD_P	equ	0D1H
GOP_P	equ	0D2H
COP_P	equ	0D3H
ASQ_P	equ	0D4H
ADS_P	equ	0D5H
INF_P	equ	0D6H
TUN_P	equ	0D7H
DEL_P	equ	0D8H
;
SOP_P	equ	0D3H
SLI_P	equ	0D4H
MOV_P	equ	0D5H
LEN_P	equ	0D6H
VAL_P	equ	0D7H

SOP_R	equ	0E3H
SLI_R	equ	0E4H
MOV_R	equ	0E5H
LEN_R	equ	0E6H
VAL_R	equ	0E7H


;------------------------------------------------------------------------------
; Misc constants
;------------------------------------------------------------------------------

; * Sysex/MIDI Dump ID byte values

UNID	equ	7EH	; Universal ID, non real-time
ZYKID	equ	34H	; Zyklus ID
COMCHN	equ	7FH	; Common sysex channel (applies to all units)
;
ACK	equ	7FH	; Reply codes
NAK	equ	7EH
CANCEL	equ	7DH
WAIT	equ	7CH
;
BLKLEN	equ	50H	; NVRAM block length for 1 packet
WC	equ	0FFH	; Wildcard used in sysex string compares
;
T_2S	equ	134	; Timeout value approx 2 S (actually 2.2 S for safety)
T_66mS	equ	4	; Timeout value approx 66 mS.  This is time reqd to Tx
			;   1 data packet (41 mS) + approx 20 mS timeout
T_INH	equ	0FFH	; Inhibit timeout


; * Router table type equates

UNDTYP	equ	80H	; Set bit 7 if undescripted type (3 byte entries)
NCKTYP	equ	40H	; Set bit 6 if no special Ckey handlers


; * Display equates

DLIN1	equ	080H	; Command to position cursor at start of line 1
DLIN2	equ	0C0H	; Command to position cursor at start of line 2
BLOCK	equ	0FFH	; Code for 'block' character


; * Limit values

MAXSEQ	equ	98	; Maximum sequence number    (Internal numbering)
MAXPRF	equ	11	; Maximum performance number (   "         "    )
MAXCNF	equ	23	; Maximum config number	     (   "         "    )

MINTEM	equ	40	; Minimum Tempo
MINTC1	equ	39	; Min value of Master Clock TC
MAXTC1	equ	244	; Max value of Master Clock TC

MOBWARN	equ	128	; MOB warning level (1/2 full).  NON events get delayed
			;   when MOB freespace gets down to this level.
MOBCRIT	equ	32	; MOB critical level.  NOF events get delayed when MOB
			;   freespace gets down to this level.
MAXDENS	equ	40	; Maximum note-on density allowed on one process
			;  (ie No of NB entries x No of Cpitches)
MINFRE	equ	16	; Minimum permitted NVRAM freespace in SDUs
RRMAXN	equ	16	; Max number of notes on allowed in RR modes


; * On-times for metronome pulses and LED + display flashing (@ 96 ppqn)

MTO_L	equ	2	; Met long time:  first beat of bar
MTO_S	equ	1	; Met short time: other beats
FLO_L	equ	8	; LED flash long time
FLO_S	equ	2	; LED flash short time
DFO	equ	36	; Display flash on-time


; * Buffers

PSTLEN	equ	80H	; Length of one Process State Table
MSTLEN	equ	08H	; Length of one MIDI Output State Table

IBLEN	equ	0FFH	; Usable length of Input Buffer
PBLEN	equ	0FFH	; Usable length of Perf Buffer

MOBLEN	equ	0FFH	; Usable length of MIDI Output Buffers

NBIFRE	equ	01EH	; Initial free slots in Note-Off buffers
NBIFEN	equ	0F0H	; Initial buffer offset for end of free-list
NBIREM	equ	0F8H	; Initial buffer offset for Remove pointer


; * Mode Number (modeno) values

SPLAY	equ	0	; Note: This isn't called SP (means Stack Ptr!)
RP	equ	1
SR	equ	2
RR	equ	3
PSP	equ	4
PRP	equ	5
PSR	equ	6
PRR	equ	7


; * Descriptor values for routev tables

B1C	equ	0
B1J	equ	1
B2C	equ	2
B2J	equ	3


; * CTC Control Word values

C_DCFR	equ 	01000111B	; Dis ints, counter, TC follows, reset
C_DCR	equ	01000011B	; Dis ints, counter, no TC, reset
C_ECFR	equ 	11000111B	; En ints, counter, TC follows, reset
C_EC	equ	11000001B	; En ints, counter, no TC or reset

C_DTFR	equ	00100111B	; Dis ints, timer/256, TC follows, reset
C_DTR	equ	00100011B	; Dis ints, timer/256, no TC, reset
C_ETFR	equ 	10100111B	; En ints, timer/256, TC follows, reset
C_ETF	equ	10100101B	; En ints, timer/256, TC follows, no reset
C_ET	equ	10100001B	; En ints, timer/256, no TC or reset


; * Other

SBEEP	equ	4	; Short beep length in units of 16.4mS.
LBEEP	equ	32	; Long beep length in units of 16.4 mS.
DEFVEL	equ	64	; Default velocity
TEMCF	equ	9766	; Tempo/tc1 conversion factor
LOCRES	equ	24	; Locater resolution in clock pulses


;------------------------------------------------------------------------------
; I/O Addresses
;------------------------------------------------------------------------------

; * Memory Control

memcon	equ	01H	; Bit 0: NVRAM write enable.  0 = Prot, 1 = Enabled
			;     1: NVRAM bank select.  0 = Internal, 1 = Cart
			;     2: PROM bank select. 0 = Z7, 1 = Z8.  (This
			;        ... banks the 27128s at addr 2000H - 5FFFH.)


; * Z80 Serial I/O Chips

sio1ad	equ	21H	; SIO No 1, Chan A, data	     	MIDI Bus 'A'
sio1ac	equ	25H	; SIO No 1, Chan A, control
sio1bd	equ	23H	; SIO No 1, Chan B, data		MIDI Bus 'B'
sio1bc	equ	27H	; SIO No 1, Chan B, control

sio2ad	equ	41H	; SIO No 2, Chan A, data		MIDI Bus 'C'
sio2ac	equ	45H	; SIO No 2, Chan A, control
sio2bd	equ	43H	; SIO No 2, Chan B, data		MIDI Bus 'D'
sio2bc	equ	47H	; SIO No 2, Chan B, control


; * Z80 Counter-Timer Chip

ctc0	equ	61H	; CTC Chan 0.  Sync Input counter
ctc1	equ	63H	; CTC Chan 1.  Master Clock timer
ctc2	equ	65H	; CTC Chan 2.  Sync Output counter
ctc3	equ	67H	; CTC Chan 3.  Key polling timer


; * Z80 Parallel I/O Chip

; PORT A: Wheel & CartPres
pioad	equ	81H	; PIO Port A, data
pioac	equ	85H	; PIO Port A, control
;
; Port A is interrupt-driven:  Bit 0: Encoder, clockwise pulses
;    				   1: Encoder, anticlockwise pulses
;	    			   2: = 0 if cartridge present,
;				      = 1 if not present

; PORT B: Ancillary signals
piobd	equ	83H	; PIO Port B, data
piobc	equ	87H	; PIO Port B, control
;
; Port B is polled:  Bit 0: Footswitch/Gate input: 'Run/Stop'
;			 1: Footswitch/Gate input: 'Enter'
;			 2: Footswitch/Gate input: 'Control'
;			 3: Not used. (Avail for 4th F/G input if reqd)
;			 4: Trigger In.  Latches high when trigger rcvd.
;			 5: Gate Output.
;			 6: Metronome Output
;			 7: Trigger Clear.  Normally high.  Do L-H to clear
;			      the Trigger In latch.


; * Display

dis_c	equ	0C1H	; Display control port
dis_d	equ	0C3H	; Display data port


; * LED Banks & Buzzer

ledbk0	equ	0A1H	; Control Keys 1 - 8
			;
ledbk1	equ	0A3H	; Bits 0 - 3: Control Keys 9 - 12
			; 4: Tempo  5: Config  6: Rec/Edit  7: Play
			;
ledbk2	equ	0A5H	; Trigger Profile Keys, lower byte
			;
ledbk3	equ	0A7H	; Bits 0 - 4: TP Keys, upper byte
			; 5: Perf  6: Run/Stop  7: 'Cart' LED

buzzer	equ	0ABH	; Set bit 0 := 0 to sound buzzer.


; * Key Banks

keybk0	equ	0E1H	; Definition same as ledbk0
			;
keybk1	equ	0E3H	; Definition same as ledbk1
			;
keybk2	equ	0E5H	; Definition same as ledbk2
			;
keybk3  equ	0E7H	; Definition same as ledbk3, except bit 7 not used
			;
keybk4	equ	0E9H	; Function Keys:
			; 0: Commands  1: Gen-Options  2: Seq-Opts/Config-Opts
			; 3: Slide/Ass-Seq  4: Move/Ass-Dest  5: Length/Info
			; 6: Val/Tune  7: Delete
			;
keybk5	equ	0EBH	; Bit 0: Enter


; Note: See BIT.EQU file for LED & Key bit definitions.
