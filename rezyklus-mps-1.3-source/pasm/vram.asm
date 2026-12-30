;******************************************************************************
; MPS Source Code.  				Copyright ZYKLUS Ltd 1987
;******************************************************************************
;
; Module: VRAM
;
; Definitions for volatile RAM area (6000H - 7FFFH).
;
; Note: Offset values are distinguished by termination with *.  These are
;       generally used in ix + xx or iy + xx format.
;
;******************************************************************************
; PRK  12/4/87.  Initial conversion from Spectrum version
;******************************************************************************


; global	vram, pstabs, mstabs, ivtab, intret, hldtab, oldtab, ontab
; global	fltab, cytab, rngtab, roftab, qtab, nontab
; global	lnbuf, olimbuf, nfbufs, inbuf, prfbuf
; global	mobufs, evbufi, evbufg, evbufp, evbufr, evbufx, tnofbuf
; global	strbuf, vars, modeno, mtabptr, ievlen, ievcnt, ibfre, ibadd
; global	ibrem, icsf, iccnt, tc1, curtim, curtimb, curtimc, moccnt
; global	rqlev, rqcnt, btsiz, bsizcnt, mtocnt, flocnt, nbeats, btcnt
; global	beepcnt, whsf, whcnt, whact, memima, ancoima, crsima
; global	pbfre, pbadd, pbrem, nheld, grpno, ktrig, styp, realnfg
; global	cnfptr, varslen, stktop

; global	procno., pupfg., sqno., sqtyp., sospt., knote., rmode., dschn.
; global	dsmst., velrat., cpdis., qptr., plfg., state., uffg.
; global	nep., net., sostim., snep., snet., sstim.
; global	ncp., tnote., nbmsb., nbfre., nbfrl., nbfen., nbprv., nbrem.
; global	cptab., mutfg., pit., pot., sqdur.
; global 	mobfre., tisfg., mobadd., mobrem., siod., sioc.

; global	redyfg, sflcnt, cupfg, kbnkno, lncnt, scnep, scnet, delta
; global	tmpcp, msta, mstb, mstc, mstd, btfg, running, curtimq
; global	olimcnt, noncnt, rstfg, punfgs, scrafg, lep, let, nonadr
; global	scra_len, scra_end, scra_tim, dfocnt, dfofg
; global	entfre, tmpdur, lngest, tmpptr, actid, locatfg
; global	prfpst, sxfg, sxcnt, sxbuf, sxredy, sxchn
; global	timout, csum, pakno, blkadr, badblks, reeosfg
; global	curprg, tmpprg


	org	6000H

vram	equ	$

;------------------------------------------------------------------------------
; Tables
; Warning: Tables should not overlap a XX00H boundary
;------------------------------------------------------------------------------

pstabs	defs	600H	; 12 x Process State Tables, each 80H long
prfpst	defs	80H	; Performance PST

mstabs	equ	$	; MOB state tables
msta	defs	8
mstb	defs	8
mstc	defs	8
mstd	defs	8
			;
ivtab	defs	2CH	; Interrupt vector table
intret	equ	$	; 3-byte int return point loaded up at end of ivtab
; 1 free byte here


	org	66D0H
hldtab	defs	10H	; Notes-held table.  8 bytes note nos + 8 bytes vel.
			;
oldtab	defs	07H	; Old key & anc input states (prior to new poll)
			;   Note: Anc value (oldtab+6) is PRE polarity mask
ontab	defs	04H	; LED on table: 	bits = 0 for ON
fltab	defs	04H	; Flashing LEDs table:	bits = 0 for flash
			;
cytab	defs	05H	; Table of Cycle Proc Nos (1 general + 4 group)
			;
rngtab	defs	05H	; Table of bottom notes of 4 ranges plus top note of
			;   top range. (This is a copy of current config data)
roftab	defs	04H	; Table of pitch offsets for 4 ranges (Ditto)
	defs	03H	; free


	org	6700H
qtab	defs	24H	; Quantisation counter table.  12 x 3-byte entries in
			;   form:  count/level/flag
nontab	defs	60H	; Notes-on tab used in RR modes.  16 x 6-byte entries
			;   in form:  nno(1)/seq event ptr(2)/non time(3)
	defs	1CH	; free

;------------------------------------------------------------------------------
; Buffers
; Warning: Buffers should not overlap a XX00H boundary
;------------------------------------------------------------------------------

	org	67A0H
lnbuf	defs	20H	; List-notes buffer (used by scanner to list notes on)
olimbuf	defs	20H	; Old image buffer (used by scanner - previous aural
			;   image)
evbufi	defs	03H	; Temp event buffer used by input interrupt
evbufg	defs	03H	; Temp event buffer used by getibev
evbufp	defs	03H	; Temp event buffer used by poller interrupt, polint
evbufr	defs	03H	; Temp event buffer used by runner, etc
evbufx	defs	03H	; Temp event buffer used elsewhere
			;
tnofbuf	defs	06H	; Temp note-off buffer used during transfer to NFBs
			;
strbuf	defs	08H	; 8-char display string buffer
	defs	3	; free

	org	6800H
nfbufs	defs	0D00H	; 13 x Note-off Buffers, each 100H long
inbuf	defs	100H	; Input Buffer: MIDI/Key/Wheel/Anc events.
prfbuf	defs	100H	; Perf Buffer: MIDI/CKey/Tempo/Config/Anc events.
mobufs	defs	400H	; 4 x MIDI Output Buffers, each 100H long
			;
; (7B00H)		;
sxbuf	defs	100H	; System Exclusive message buffer (256 bytes)
			; NB: THIS MUST START ON XX00H BOUNDARY.

;------------------------------------------------------------------------------
; PK Variables area
;------------------------------------------------------------------------------

	org	7C00H
vars	equ	$


; * General

modeno	defs	1	; Current mode no.  Bit 0:  0 = stopped, 1 = run
			;			1:  0 = play, 1 = rec/edit
			;			2:  0 = norm, 1 = perf
			; Vals: 0-SP, 1-RP, 2-SR, 3-RR,
			;	4-PSP, 5-PRP, 6-PSR, 7-PRR
			;
mtabptr	defs	2	; Pointer to current key/ancillary mask table


; * Buffer control variables: ib/pb/lnbuf etc

ibfre	defs	1	; Input buffer freespace count
ibadd	defs	2	; Input buffer Add address
ibrem	defs	2	; Input buffer Remove address
			;
pbfre	defs	1	; Perf buffer freespace count
pbadd	defs	2	; Perf buffer Add address
pbrem	defs	2	; Perf buffer Remove address
			;
lncnt	defs	1	; Count of lnbuf notes
olimcnt	defs	1	; Count of olimbuf notes


; * MIDI input variables

ievlen	defs	1	; Length of MIDI event being built up on input interrpt
ievcnt	defs	1	; Count-up to evlen


; * Clock & related variables

icsf	defs	1	; Master Clock / Input Clock scaling factor: [1] 2 4
iccnt 	defs	1	; Countdown of MC ints since last IC int
tc1	defs	1	; Image of CTC Ch1 time constant
			;
running	defs	1	; Flag.  Set to 1 to enable Master Clock, 0 to halt
curtim	defs	3	; Current Time (inced by clock interrupt)
curtimb	defs	3	; Background Current Time (used by Graham in SR mode)
curtimc	defs	3	; Current Time used by locater/MSP logic
curtimq	defs	3	; Quantised Current Time
			;
bsizcnt	defs	1	; Beat size count (beat fraction countdown from btsz)
btsiz	defs	1	; Beat size (Depends on TS den: 48 [96] 192)
btfg	defs	1	; Beat flag: Tells b/g code that a beat has occured
btcnt	defs	1	; Countdown of bts in bar used by met & flash handler
nbeats	defs	1	; No of beats in bar (Depends on TS num: 1 - 32 [4])
			;
moccnt	defs	1	; MIDI O/P Clock countdown from 4 (24 ppqn = 96ppqn/4)
			;
rqcnt	defs	1	; Rel quant counter
rqlev	defs	1	; Current rel quant level in clock pulses
			;
sflcnt	defs	1	; Countdown used in stopped modes
			;
mtocnt	defs	1	; Metronome pulse on-time countdown (@ 96 ppqn)
flocnt	defs	1	; LED flash on-time countdown (ditto)
			;
beepcnt	defs	1	; Countdown from BEEPLEN.  Dec'd on each poll.  Beep
			;   is switched off when beepcnt reaches 0.


; * Wheel variables

whsf	defs	1	; Wheel scaling factor
whcnt	defs	1	; Wheel count (pre scaling factor)
whact	defs	1	; Action to occur on wheel movement.
			; Vals 0-7F cause WHINC & WHDEC events to be put in
			;   the ib and decoded as follows:
			;   	0 : Inc/Dec tempo
			;   	1 : Inc/DEc config number
			; Vals 80-FF are used to attach routines directly to
			;   interrupt.  eg 80H to attach the clocker.

; * Port images

memima	defs	1	; Image of memcon port
ancoima	defs	1	; Image of ancillary port (output value)
crsima	defs	1	; Cursor image for display control port


; * RP mode variables

realnfg	defs	1	; Re-align flag: Set when TP align switched on, etc.
			;   This forces re-alignment on next ractiv call.
			;   The silent runner is inhibited while realnfg = 1.
nheld	defs	1	; Number of entries in Held-table
			; ... ( = No of notes currently held on kbd)
grpno	defs	1	; Group No which current Ckey event belongs to. (0 - 3)
ktrig	defs	1	; Flag saying that this event is start of a note-packet
tmpcp	defs	2	; Temp storage for Cpitch + velocity
styp	defs	1	; Param. passed to Stepper indicating calling event:
			; ... ('C' = Ckey, 'M' = MIDI In, 'A' = Ancillary)
			;
cupfg	defs	1	; Config update request flag


; * RR mode variables

delta	defs	2	; Difference time used in recorder & scanner
			;
rstfg	defs	1	; Flag saying that all procs to be restarted when
			;   recording starts on free seq, etc.
punfgs	defs	1	; Punch-point flags.  Bit 0 means "punch-points set"
			;		      Bit 0 means "p-pts enabled"
scrafg	defs	1	; Flag saying that recording is taking place on the
			;   scratch seq
			;
lep	defs	2	; Last event pointer (on RE seq)
let	defs	3	; Last event time (ditto)
			;
noncnt	defs	1	; Count of nontab entries
nonadr	defs	2	; Temp store for addr of note event in seq data

scra_len  defs	2	; Length of scratch seq
scra_end  defs	2	; Address of end of scratch seq
scra_tim defs	3	; Start-time of scratch seq

dfocnt	defs	1	; Display flash on-time count
dfofg	defs	1	; Display flash off flag

entfre	defs	2	; RR entry value of sdu_free

tmpdur	defs	3	; Temp store for 24-bit duration

lngest	defs	1	; Proc no (0 - 11) of longest seq

tmpptr	defs	2	; Temp pointer (mainly in do12 multiple proc loops)


; * Performance variables

actid	defs	1	; Action identifier used by PRR mode for
			;   tempo/config events
locatfg	defs	1	; "Locate in progress" flag


; * MIDI dump/load variables

sxfg	defs	1	; Sysex Flag: set to enable receipt of sysex messages
sxcnt	defs	1	; Sysex message running byte count
sxredy	defs	1	; Flag saying that sysex message has been rcvd
sxchn	defs	1	; Sysex channel (0 - 7F)
			;
timout	defs	1	; Timeout countdown dec'd by polint (n x 16.4 mS).
csum	defs	1	; MIDI dump/load checksum
pakno	defs	1	; MIDI dump/load packet number (0 - 127)
blkadr	defs	2	; NVRAM block address for dump/load packet
badblks	defs	1	; Count of bad blocks during load (unrecognised NAKs)


; * Misc

redyfg	defs	1	; Ready-state flag.  Causes curtim reset (rsttim) on
			;   first process activation.
			;
cnfptr	defs	2	; Pointer to base of current config
			;
kbnkno	defs	1	; Key bank no (temp used in poller int)
			;
scnep	defs	2	; Next event pointer used by scanner
scnet	defs	3	; Next event time used by scanner
reeosfg	defs	1	; Scanner flag: set if scan reaches EOS on RE proc
			;
curprg	defs	1	; Current MIDI prog no in SR or PSR.
tmpprg	defs	1	; Temp prog number used during scan


varslen	equ	$-vars


;------------------------------------------------------------------------------
; GM Workspace area
;------------------------------------------------------------------------------

	org	7D00H	; 280H available to Graham (to 7F7FH).


;------------------------------------------------------------------------------
; Stack
;------------------------------------------------------------------------------

stktop	equ	8000H


;------------------------------------------------------------------------------
; Process State Tables: offset values.
; Column between ; ; is no of bytes reqd by variable.
;-----------------------------------------------------------------------------

; * General

procno.	equ	00H	;  1 ; Number of PST.  (Here for easy reference.)
pupfg.	equ	01H	;  1 ; Process update request flag
;		02H-07H	;  6 ; free


; * Semi-permanent values: Config/Seq dependent

sqno.	equ	08H	;  1 ; Assigned sequence number
sqtyp.	equ	09H	;  1 ; Assd seq type.  ( = 1 if compacted )
sospt.	equ	0AH	;  2 ; Pointer to start of seq
knote.	equ	0CH	;  1 ; Keynote
rmode.	equ	0DH	;  1 ; Assd repeat mode
dschn.	equ	0EH	;  1 ; Destination MIDI Channel
dsmst.	equ	0FH	;  1 ; Dest MIDI O/P State Tbl. (Holds LSB of MST addr)
velrat.	equ	10H	;  1 ; Velocity ratio (Int/Ext)  0 = 0/100, 1 = 25/75,
			;    ;	 	      2 = 50/50, 3 = 75/25, 4 = 100/0
cpdis.	equ	11H	;  1 ; Cpitch disabled flag (= 1 for disabled)
qptr.	equ	12H	;  1 ; LSB of pointer to qtab entry
; 		13H-17H ;  5 ; free


; * Current state

sqdur.	equ	18H	;  3 ; Sequence duration in clock pulses
;		19H-1FH ;  5 ; free
			;    ;
plfg.	equ	20H	;  1 ; Post-latch Control Key flag. 1 = Active/Pending.
state.	equ	21H	;  1 ; Process State.  Bit 0: Running   | Only set
			;    ;		           1: Stepping  |   one at a
			;    ;		           2: Holding   |     time.
uffg.	equ	22H	;  1 ; "Unfrozen" flag. 0: Proc is frzn till Ckey prssd
			;    ;	    	        1: CP tab & state can be updatd
mutfg.	equ	23H	;  1 ; "Muted" flag. Set to 1 to mute process temp'ly
			;    ;   while still running/stepping/etc.
;		24H-25H ;  2 ; free
			;    ;
nep.	equ	26H	;  2 ; Pointer to next event in seq
net.	equ	28H	;  3 ; Time of next event in seq
sostim.	equ	2BH	;  3 ; Start of seq time
			;    ;
snep.	equ	2EH	;  2 ; Silent run: pointer to next event in seq
snet.	equ	30H	;  3 ; Silent run: time of next event in seq
sstim.	equ	33H	;  3 ; Silent run: start of seq time
			;    ;
ncp.	equ	36H	;  1 ; Number of entries in control pitch table
tnote.	equ	37H	;  1 ; Current transposition note (Abs MIDI note no)
;
pit.	equ	38H	;  3 ; Punch-in time (= FFXXXXH if punch pnts disabled)
pot.	equ	3BH	;  3 ; Punch-out time ( = FFXXXXH if pot disabled)
			;    ;
;		3EH-3FH	;  2 ; free


; * Note-Off Buffer (NFB) Control.  Each NFB is 100H long on XX00H bdy.

nbmsb.	equ	40H	;  1 ; MSB of NFB address
nbfre.	equ	41H	;  1 ; Freespace count
nbfrl.  equ	42H	;  1 ; Pointer to NFB free-list
nbfen. 	equ	43H	;  1 ; Pointer to end of free-list in NFB
nbprv.	equ	44H	;  1 ; Pointer to prev-inserted event. (Speeds up sort)
nbrem.	equ	45H	;  1 ; NFB Remove pointer
;		46H-4FH ; 10 ; free


; * Tables

cptab.	equ	50H	; 16 ; Control Pitch table.  8 pitch entries, 8 veloc.
			;    ; NB: THIS MUST START ON A 10H BOUNDARY.
;		60H-7FH	; 32 ; free


;------------------------------------------------------------------------------
; MIDI Output State Tables: offset values.
; Column between ; ; is no of bytes reqd by variable.
;-----------------------------------------------------------------------------

; WARNING: The order of entries here is important.  Do not change without
;	   checking all MOB handling routines (notably txbyt & moblim)

mobfre.	equ	00H	;  1 ; MOB freespace count
mobrem.	equ	01H	;  2 ; MOB Remove address
mobadd.	equ	03H	;  2 ; MOB Add address
tisfg.	equ	05H	;  1 ; Tx Ints Suspended flag.  ( = 1 if Tx suspended )
siod.	equ	06H	;  1 ; SIO data port address for this O/P
sioc.	equ	07H	;  1 ; SIO control port address for this O/P
