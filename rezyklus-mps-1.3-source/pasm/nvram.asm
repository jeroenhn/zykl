;******************************************************************************
; MPS Source Code.  				Copyright ZYKLUS Ltd 1987
;******************************************************************************
;
; Module: NVRAM
;
; Non-volatile RAM definitions
;
; Note: Default values shown in [] brackets.
;
;******************************************************************************
; PRK  9/4/87.  Initial conversion from Spectrum version
;******************************************************************************


; global	nvram, globlk, membnk, cksrce, icppqn, ocppqn, mocctl, dfmsk
; global	ancpmsk, mtctl, perlen, globlen, verif, wrpkey, curtem
; global	nxtem, curcnf, nxcnf, curprf, curtp, sixtab, pixtab, sqhdrs
; global	pfhdrs, cnfigs, pmasks, seqs
; global	curseq, open_lenp, open_state
; global	Ctp., Ctem., Crq., Crng., Cnam.
; global	inchn, ends


	org	8000H

nvram	equ	$


; * Global NV variables
; NOTE: This area should always be identical in Int & Cart memory, so that
;	values are truly global but can be read quickly without a bank
;	switch.  To achieve this, the values in the internal bank should always
;	be written into the cartridge on power-up and all other writes to this
;	area (under GEN OPTIONS) should be done in both banks.

globlk	equ	$

membnk	defs	1	; Memory-bank flag.  [0] = Internal, 1 = Cartridge
;
cksrce	defs	1	; Clock source.  [0] = Internal, 1 = MIDI, 2 = Sync
icppqn	defs	1	; Input clock ppqn: [24]  48  96
ocppqn	defs	1	; Output clock ppqn: 1 2 3 4 6 8 12 24 32 48 [96]
mocctl	defs	1	; MIDI O/P Clock control byte.  Bits set to enable MOC
			;   on each MIDI bus (bit 0 for bus I, etc).
	defs	3	; free

	org	8008H
dfmsk	defs	2	; MIDI data filter mask.  Bits := 1 to pass data
			; 		     (See BIT.EQU for bit definitions)
inchn	defs	1	; Input channel number.  Bits 0 - 3 are channel
			;			 Bit 7 = 1 for omni OFF
	defs	1	; free
			;
ancpmsk	defs	1	; Polarity mask for ancil. signals. Bits = [0] for +ve.
			; 		     (See BIT.EQU for bit definitions)
mtctl	defs	1	; Metronome control byte.  Set bits to enable metronome
			; 	bit 0: Internal met [1], bit 1: Ext met [1]
	defs	2	; free

	org	8010H
perlen	defs	1	; Note % length in step entry: 0% - 250% [50%]
	defs	6 	; free

globlen	equ	$-globlk	; Length of global block


; * Semi-global block
; This area applies to all Seqs/Configs/Perfs, but may be different in Int
; and Cart banks

	org	8018H
verif	defs	2	; Holds magic number (1234H) if NV RAM has been init'd
wrpkey	defs	2	; Write-protect key.  WP is on if <> 0.  [0]
; Graham's recovery data here ?
curseq		defs	1	; number of open seq or perf
open_state	defs	1	; 0 = seq/perf closed, 1 = open seq, 2 open prf
open_lenp	defs	2	; Pointer to length of open seq/perf

	org	8020H
curtem	defs	1	; Current tempo:      	40 - 255  [120]
nxtem	defs	1	; Next tempo:    	40 - 255  [120]
curcnf	defs	1	; Current config:	 1 - 24   [1]
nxcnf	defs	1	; Next config:     	 1 - 24   [2]
curprf	defs	1	; Current performance:	 1 - 12   [1]
	defs	3	; free

	org	8028H
curtp	defs	2	; Current trigger profile.  Bits = 1 if on.
			; Default is all off except RESTART & RQ [0005H]
	defs	6	; free


; * Sequence Index Table

	org	8030H
sixtab	defs	396	; 99 entries, each 4 bytes long.  (Seq nos 1 - 99)
			; ... Lower word is Start address
			; ... Upper word is End address


; * Performance Index Table

	org	81BCH
pixtab	defs	48	; 12 entries, each 4 bytes long.  (Perf nos 1 - 12)
			; ... Structure same as Seq Index Table


; * Sequence Headers

	org	81ECH
sqhdrs	defs	1584	; 99 entries, each 16 bytes long.  (Seq nos 1 - 99)
;
; Structure of each header:
;
;  	Bytes	0	Keynote	(C24 - B127)  [C60]
;		1	Time Signature. Denominator: bits 0 - 2 (2,4, or 8)
;					Numerator:   bits 3 - 7 (1 - 32) [4/4]
;			True num & den are binary value + 1
;		2 & 3	Sequence length in SDUs
;		4	Bit 0 is seq type. [0] = Uncompacted, 1 = Compacted
;			... other bits free
;		5       Quantisation level in clock pulses (post quant)
;			  Values: [1] 2 4 6 8 12 16 24
;		6 - 9   free
;		10 - 15 Sequence Name (6 chars)  ["free"]


; * Performance Headers

	org	881CH
pfhdrs	defs	192	; 12 entries, each 16 bytes long.  (Perf nos 1 - 12)
			; ... Structure same as Sequence Headers


; * Configs

	org	88DCH
cnfigs	defs	3072	; 24 entries, each 128 bytes long.  (Config nos 1 - 24)
;
; Structure of each config:
;
;  	Bytes	0 - 95	  Position Data: 12 x 8 byte blocks - see below
;

Ctp.	equ	96	; Trigger Profile:
;			     	... bit 0	Restart      		[1]
;			            	1	Align			[0]
;				    	2  	Relative Quantisation	[1]
;				    	3  	Ext Trig		[0]
;				    	4  	Step			[0]
;				    	5  	New Pitch Trig		[0]
;				    	6	Cycle			[0]
;				    	7  	Transpose		[0]
;
;		97	            	0	Override		[0]
;				    	1	Build			[0]
;				    	2 	Group			[0]
;				    	3  	Exclusive		[0]
;				    	4  	Momentary		[0]
;				    	5 & 6	free			[0]
;				   	7	Invoke bit  		[0]
;

Ctem.	equ	98	; Tempo.
;			  Don't invoke val = 0, default = [0].
;

Crq.	equ	99	; Relative Quantisation level in clock pulses
;			  Values: [24] 48.
;
;			  RQ level is always invoked on config change.
;

Crng.	equ	100	; 100-103  Ranges: Bottom notes of ranges 0 - 3.
;			  Defaults are [C0, C48, C60 & C72] respectively.
;
;		104	  Top note of range 3.  [Default is G127]
;
;	        105-108   Range offsets for ranges 0 - 3.
;			  Options are -60, -48, -36, etc to +60.
;			  Default is [0] for all.
;
;			  Ranges are always invoked on config change.
;

;		109-121   13 free bytes
;

Cnam.	equ	122   	; 122-127   Config name (6 chars).  ["free"]
;			  Bit 7 of byte 127 is used to flag that Config has
;			  been used.  [0] = Unused, 1 = Used.
;
;


; Structure of 8-byte Position Data blocks:
;
; Params (mostly assoc with "Assign Seq")
; ---------------------------------------
;
;	Bytes	0	bits 0 - 6: Sequence No.  Default is thru seq (No FF).
;
;		1	bits 0 & 1: rmode.  [0] = repeat, 1 = single shot
;					    2 = hold at end.
;			bits 2 & 3: Control Key startup state.  Bit 2 is
;				      state [0].  Bit 3 is the Invoke Bit [0].
;		        bits 4 - 6: Velocity ratio (Int/Ext)  0 = 0/100,
;				      1 = 25/75, [2] = 50/50, 3 = 75/25,
;				      4 = 100/0
;			bit 7:	Set = 1 for Cpitch disable [0]
;
; Destination & message data (assoc with "Assign Dest")
; -----------------------------------------------------
;
;		2	Main destination.  bits 0 - 3: Channel No [1]
;				      	   bits 4 & 5: Output Bus [A]
;				      	   bits 6 & 7: free
;
;		3 & 4 	Main destination messages.
;			Byte 3:
;			  bits 0 & 1: MIDI mode: 00 = Omni on, poly
;						 01 = Omni on, mono
;						 10 = Omni off, poly
;						 11 = Omni off, mono
;			  bit 2: Invoke bit for MIDI mode messages
;			  bit 3: Unused
;			  bits 4 & 5: Local. bit 4 = [0] for Off, 1 for On
;					     bit 5 is Invoke Bit [0]
;			Byte 4: MIDI Program Change.  bits 0 - 6 are Prog No.
;						      bit 7 is Invoke Bit
;
;		5	Effect destination.  bits 0 - 3: Channel No [1]
;			  	             bits 4 & 5: Output Bus [A]
;				             bits 6 & 7: free
;
;		6	Effect destination message.
;			MIDI Program Change.  bits 0 - 6 are Prog No.
;					      bit 7 is Invoke Bit
;
; Pitch mask control
; ------------------
;
;		7	Bits 0 - 4: pmask number (0 - 24)
;			Bits 5 & 6: masking technique:	00 = ignore
;							01 = mask out
;							10 = force pitch up
;							11 = force pitch down


; * Pitch masks

	org	94DCH
pmasks	equ	$		; 24 pitch masks, each 13 bytes long


; * Sequences & Performances
;   The 99 seqs and 24 perfs are stored in this area.  (The perfs actually
;   precede the seqs.)   For definition of sequence data types see 'Event
;   Identifiers' section in the software notes.

	org	9614H
seqs	equ	$


ends	equ	0FFF8H		; End of seq area.  TEMP - should be FFF8H
