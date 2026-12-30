;*****************************************************************************
;	MPS X1 Source Code.		Copyright ZYKLUS Ltd 1987
;*****************************************************************************
;
;	Module:	MESSAG
;
;*****************************************************************************
;	GM	19/05/87
;*****************************************************************************
;
;	Description
;
;	The module contains menu ,message and string structures required
;	for MPS dialogues.It also describes the various menu,s for the
;	various modes of the MPS.
;
;	Included also are a set of descriptors for the chaining of various
;	menu option strings relative to cursor position and a structure
;	for the chaining of a process action on ENTER key depression.
;
;****************************************************************************
;
;	Global Definitions
;

; global	spc_mnu_001, spc_mnu_004
; global	spc_mnu_005, spc_mnu_006, spc_mnu_007, spc_mnu_008
; global	spc_mnu_009, spc_mnu_010, spc_mnu_011, spc_mnu_012
; global	spc_mnu_013, spc_mnu_014, spc_mnu_015, spc_mnu_016
; global	spc_mnu_017, spc_mnu_004a
;
; global	spg_mnu_001, spg_mnu_002, spg_mnu_003, spg_mnu_004
; global	spg_mnu_004a
; global	spg_mnu_004c, spg_mnu_011a
; global	spg_mnu_009, spg_mnu_011, spg_mnu_012

; global	spg_mnu_013, spg_mnu_014, spg_mnu_015
;
; global	spf_mnu_002, spf_mnu_003, spf_mnu_004
; global	spf_mnu_005, spf_mnu_006, spf_mnu_007
; global	spf_mnu_010, spf_mnu_012, spf_mnu_016, spf_mnu_017
;
; global	spd_mnu_001, spd_mnu_002, spd_mnu_003, spd_mnu_004
; global	spd_mnu_005, spd_mnu_006, spd_mnu_007, spd_mnu_008
; global	spd_mnu_009, spd_mnu_003a, spd_mnu_003b
;
; global	sps_mnu_001, sps_mnu_004, sps_mnu_005
;
; global	sr_mnu_009, sr_mnu_010, src_mnu_001, src_mnu_001a
; global	src_mnu_001b, src_mnu_001c, sr_mnu_009a, sr_mnu_009b
; global	srg_mnu_001, srg_mnu_002, srg_mnu_016, sr_mnu_009b

;
; global	spc_des_001, spc_des_004
; global	spc_des_005, spc_des_006, spc_des_007a
; global	spc_des_008a
; global	spc_des_012
; global	spc_des_013, spc_des_014, spc_des_015, spc_des_016
; global	spc_des_017, spc_des_017a, spc_des_004a, spc_des_005a
;
; global	spg_des_001, spg_des_002, spg_des_003, spg_des_004
; global	spg_des_004a, spg_des_004c
; global	spg_des_011a
; global	spg_des_009, spg_des_011, spg_des_012
; global	spg_des_013, spg_des_014, spg_des_015, spg_des_011
;
; global	spf_des_002
; global	spf_des_006
;
; global	spd_des_003, spd_des_004
; global	spd_des_006, spd_des_007, spd_des_008
;
; global	sps_des_001, sps_des_004, sps_des_005
;
; global	src_des_001, src_des_001a, src_des_001b
; global	src_des_001c, srg_des_002, srg_des_001

;
; global	str_sp_001, str_sp_002, str_sp_004, str_sp_005
; global	str_sp_006a, str_sp_005a, str_sp_005b, str_sp_006b
; global	str_sp_006, str_sp_007, str_sp_008, str_sp_009a, str_sp_009b
; global	str_sp_007a, str_sp_007b
; global	str_sp_010, str_sp_011, str_sp_012, str_sp_013
; global	str_sp_013a, str_sp_013b
; global	str_sp_014, str_sp_016, str_sp_017
; global	str_sp_003, str_sp_018
; global	str_sp_019, str_sp_020
; global	str_sp_026
; global	str_sp_027, str_sp_028, str_sp_029, str_sp_030
; global	str_sp_031, str_sp_032, str_sp_033, str_sp_034
; global	str_sp_035, str_sp_036, str_sp_037, str_sp_038
; global	str_sp_039, str_sp_040, str_sp_041, str_sp_041a, str_sp_042
; global	str_sp_043, str_sp_044, str_sp_045, str_sp_046, str_sp_047
;
; global	str_sr_001, str_sr_002, str_sr_003
;

;**************************************************************************
;
;	External Definitions
;
;
;**************************************************************************

;	dummy externals
; extern	spc_prc_xxx, spd_prc_xxx, sps_prc_xxx, spg_prc_xxx
; extern	spf_prc_xxx

;	gmsp.asm	external definitions

; extern	spg_prc_dum, spc_prc_013
; extern	sp_exit, spc_prc_006, spc_prc_dum
; extern	spc_prc_001, spc_prc_004, spc_prc_005
; extern	spc_prc_005c, spc_prc_005d, spc_prc_005e, spc_prc_005f
; extern	spc_prc_017, spc_prc_017b, spc_prc_004a
; extern	spc_004a, spc_005a, spc_prc_005a, spc_prc_007a
; extern	spc_prc_007b, spc_prc_010, spc_prc_008a, spc_prc_009
; extern	spc_prc_008b, spc_prc_017a, spc_017
; extern	spc_prc_006a, spc_prc_006b, spc_prc_006c
; extern	spc_prc_007c, spc_prc_007d, spc_prc_007e

; extern	spg_prc_001a, spg_prc_001b, spg_prc_003, spg_prc_002
; extern	spg_prc_001, spg_prc_003a, spg_prc_003b
; extern	spg_prc_004, spg_prc_011
; extern	spg_prc_004a, spg_prc_004b, spg_prc_004c
; extern	spg_prc_004d, spg_prc_004e, spg_prc_004f
; extern	spg_prc_004g, spg_prc_004h
; extern	spg_prc_009a
; extern	spg_prc_009, spg_prc_009b
; extern	spg_prc_011a, spg_prc_011b, spg_prc_011c
; extern	spg_prc_011d, spg_prc_012a, spg_prc_012b
; extern	spg_prc_013a, spg_prc_013b, spg_prc_014a
; extern	spg_prc_014b, spg_prc_015a, spg_prc_015b, srg_prc_016

; extern	spd_prc_004, spd_prc_005d, spd_prc_005, spd_prc_006a
; extern	spd_prc_007, spd_prc_007a, spd_prc_007b, spd_prc_008a
; extern	spd_prc_009, spd_prc_003d, spd_prc_003a

; extern	sps_prc_002, sps_prc_003, sps_prc_004a, sps_prc_004b
; extern	sps_prc_005a, sps_prc_005b, sps_prc_005c, sps_prc_005d
; extern	sps_prc_005e,sps_prc_004c

; extern	spf_prc_002a, spf_prc_003, spf_prc_006a, spf_prc_007


;	gmsr.asm	external definitions

; extern	sr_prc_009f, sr_prc_009a, sr_prc_009b, sr_prc_009c
; extern	sr_prc_009d
; extern	src_prc_001, src_prc_001a, src_prc_001b, src_prc_001c
; extern	src_prc_001d, src_prc_001e
; extern	src_prc_002, src_prc_003, src_prc_004
; extern	src_prc_005, src_prc_006, src_prc_007, src_prc_008

; extern	srg_prc_002, srg_prc_001
;

;
;
;
;****************************************************************************
;
;	Menu Definitions (Stop Play Mode)
;
;	Stop Play Commands Menu 1
;
;****************************************************************************
;
spc_mnu_001	defb	LN2CL+03
		defb	.len_
		defb	"COPY  APPEND  DUMP  LOAD  FORMAT"
.len_		equ	$ - spc_mnu_001 - 2
;
spc_des_001	defb	LN2CL+03		;Option 1
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	spc_prc_006		;Copy Menu on enter
;
		defb	LN2CL+09		;Option 2
		defb	OPT1			;Backward option
		defb	OPT3			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spc_prc_013		;Append menu on enter
;
		defb	LN2CL+17		;Option 3
		defb	OPT2			;Backward option
		defb	OPT4			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spc_prc_004		;Dump menu on enter
;
		defb	LN2CL+23		;Option 4
		defb	OPT3			;Backward option
		defb	OPT5			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spc_prc_005		;Load menu on enter
;
		defb	LN2CL+29		;Option 5
		defb	OPT4			;Backward option
		defb	OPT5			;Forward option
		defw	spc_prc_017		;Format menu on enter
;
;	Stop Play Commands Menu 2
;
;spc_mnu_002	defb	LN2CL+00
;		defb	len$
;		defb	"<<<  QUANTISE  COMPACT  DECOMPACT   >>>"
;len$		equ	$ - spc_mnu_002 - 2
;
spc_des_002	defb	LN2CL+01			;Option 1
;		defb	0ffh			;Backward option
;		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
;		defw	spc_prc_001		;Stop Play Menu 1 on enter
;
;		defb	LN2CL+05			;Option 2
;		defb	OPT1			;Backward option
;		defb	OPT3			;Forward option
;		defb	BRANCH			;Transfer control indicator
;		defw	spc_prc_dum		;Quantise menu on enter
;
;		defb	LN2CL+15			;Option 3
;		defb	OPT2			;Backward option
;		defb	OPT4			;Forward option
;		defb	BRANCH			;Transfer control indicator
;		defw	spc_prc_dum		;Compact menu on enter
;
;		defb	LN2CL+24			;Option 4
;		defb	OPT3			;Backward option
;		defb	OPT5			;Forward option
;		defb	BRANCH			;Transfer control indicator
;		defw	spc_prc_dum		;De-Compact menu on enter
;
;		defb	LN2CL+37			;Option 5
;		defb	OPT4			;Backward option
;		defb	0ffh			;Forward option
;		defw	spc_prc_003		;Stop Play mnu 3 on enter
;
;
;	Stop Play Commands Menu 3
;
;spc_mnu_003	defb	LN2CL+00
;		defb	len$
;		defb	"<<<  DUMP  LOAD  FORMAT"
;len$		equ	$ - spc_mnu_003 - 2
;
;spc_des_003	defb	LN2CL+01			;Option 1
;		defb	0ffh			;Backward option
;		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
;		defw	spc_prc_002		;Stop Play Menu 2 on enter
;
;		defb	LN2CL+05			;Option 2
;		defb	OPT1			;Backward option
;		defb	OPT3			;Forward option
;		defb	BRANCH			;Transfer control indicator
;		defw	spc_prc_004		;Dump menu on enter
;
;		defb	LN2CL+11			;Option 3
;		defb	OPT2			;Backward option
;		defb	OPT4			;Forward option
;		defb	BRANCH			;Transfer control indicator
;		defw	spc_prc_005		;Load menu on enter
;
;		defb	LN2CL+17			;Option 4
;		defb	OPT3			;Backward option
;		defb	OPT4			;Forward option
;		defb	BRANCH			;Transfer control indicator
;		defw	spc_prc_017		;Format menu on enter
;
;	Stop Play Dump Command Menu
;
spc_mnu_004	defb	LN2CL+05
		defb	.len_
		defb	"Int>Cart  Int>MIDI  Cart>MIDI"
.len_		equ	$ - spc_mnu_004 - 2
;
spc_des_004	defb	LN2CL+05			;Option 1
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	spc_prc_004a		;Int>Cart dump on enter
;
		defb	LN2CL+15			;Option 2
		defb	OPT1			;Backward option
		defb	OPT3			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spc_prc_005e		;Int>MIDI dump on enter
;
		defb	LN2CL+25			;Option 3
		defb	OPT2			;Backward option
		defb	OPT3			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spc_prc_005f		;Cart>MIDI dump on enter
;
;	Stop Play Dump Command Warning
;
spc_mnu_004a	defb	LN2CL+00
		defb	.len_
		defb	"Do you wish to continue ? NO / YES"
.len_		equ	$ - spc_mnu_004a - 2
;
spc_des_004a	defb	LN2CL+27			;Option 1
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	sp_exit			; back stop play main
;
		defb	LN2CL+32			;Option 2
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spc_004a		;Copy INT>CART
;
;	Stop Play Load Command Warning
;
;
spc_des_005a	defb	LN2CL+27			;Option 1
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	sp_exit			; back stop play main
;
		defb	LN2CL+32			;Option 2
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spc_005a		;Copy CART>INT
;
;	Stop Play Load Command Menu
;
spc_mnu_005	defb	LN2CL+05
		defb	.len_
		defb	"Cart>Int  MIDI>Int  MIDI>Cart"
.len_		equ	$ - spc_mnu_005 - 2
;
spc_des_005	defb	LN2CL+05			;Option 1
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	spc_prc_005a		;Cart>Int load on enter
;
		defb	LN2CL+15			;Option 2
		defb	OPT1			;Backward option
		defb	OPT3			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spc_prc_005c		;MIDI>Int load on enter
;
		defb	LN2CL+25			;Option 3
		defb	OPT2			;Backward option
		defb	OPT3			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spc_prc_005d		;MIDI>Cart load on enter
;
;	Stop Play Copy Command Menu
;
spc_mnu_006	defb	LN2CL+00
		defb	.len_
		defb	"     Sequence  Config  Perf"
.len_		equ	$ - spc_mnu_006 - 2
;
spc_des_006	defb	LN2CL+05			;Option 1
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spc_prc_006a		;Sequence copy menu 1 on enter
;
		defb	LN2CL+15			;Option 2
		defb	OPT1			;Backward option
		defb	OPT3			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spc_prc_006b		;Config copy menu 1 on enter
;
		defb	LN2CL+23			;Option 3
		defb	OPT2			;Backward option
		defb	OPT3			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spc_prc_006c		;Perf copy menu 1 on enter
;
;	Stop Play Copy Select Source and Destination Command Menu
;
spc_mnu_007	defb	LN2CL+00
		defb	.len_
		defb	"     Int>Int  Int>Cart  Cart>Int    >>>"
.len_		equ	$ - spc_mnu_007 - 2
;
;	Select Sequence Source and Destination
;
spc_des_007a	defb	LN2CL+05			;Option 1
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spc_prc_007b		;copy Int>Int on enter
;
		defb	LN2CL+14			;Option 2
		defb	OPT1			;Backward option
		defb	OPT3			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spc_prc_007c		;copy Int>Cart on enter
;
		defb	LN2CL+24			;Option 3
		defb	OPT2			;Backward option
		defb	OPT4			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spc_prc_007d		;copy Cart>Int on enter
;
		defb	LN2CL+38			;Option 4
		defb	OPT3			;Backward option
		defb	0ffh			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spc_prc_008a		;Sequence copy menu 2
;
;	Stop Play Copy Select Source and Destination Command Menu 2
;
spc_mnu_008	defb	LN2CL+00
		defb	.len_
		defb	"<<<  Cart>Cart "
.len_		equ	$ - spc_mnu_008 - 2
;
;	Select Sequence Source and Destination Menu 2
;
spc_des_008a	defb	LN2CL+01			;Option 1
		defb	0ffh			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	spc_prc_007a		;Back to menu spc_prc_007a
;
		defb	LN2CL+05			;Option 2
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spc_prc_007e		;copy Cart>Cart on enter
;
;
;	Stop Play Copy Config Select Source and Destination Numbers
;
spc_mnu_009	defb	LN2CL+05
		defb	.len_
		defb	"Config      Name"
.len_		equ	$ - spc_mnu_009 - 2
;
;
;	Stop Play Copy Sequence Select Source and Destination Numbers
;
spc_mnu_010	defb	LN2CL+05
		defb	.len_
		defb	"Sequence    Name"
.len_		equ	$ - spc_mnu_010 - 2
;
;
;	Stop Play Copy Performance Select Source and Destination Numbers
;
spc_mnu_011	defb	LN2CL+02
		defb	.len_
		defb	"Performance    Name"
.len_		equ	$ - spc_mnu_011 - 2
;
;
;	Stop Play Merge Sequence Select Source and Destination Numbers
;
spc_mnu_012	defb	LN2CL+00
;		defb	len$
;		defb	"     Merge Seq    to Seq     "
;len$		equ	$ - spc_mnu_012 - 2
;
;
spc_des_012	defb	LN2CL+16			;Option 1
;		defb	0ffh			;Backward option
;		defb	0ffh			;Forward option
;		defb	BRANCH			;Transfer control
;		defw	spc_prc_xxx		;Select source Sequence
;
;		defb	LN2CL+26			;Option 2
;		defb	0ffh			;Backward option
;		defb	0ffh			;Forward option
;		defb	BRANCH			;Transfer control indicator
;		defw	spc_prc_xxx		;Select destination Sequence
;
;	Stop Play Append Sequence Select Source and Destination Numbers
;
spc_mnu_013	defb	LN2CL+00
;		defb	len$
;		defb	"     Append Seq    to Seq     "
;len$		equ	$ - spc_mnu_013 - 2
;
;
spc_des_013	defb	LN2CL+16			;Option 1
;		defb	0ffh			;Backward option
;		defb	0ffh			;Forward option
;		defb	BRANCH			;Transfer control
;		defw	spc_prc_xxx		;Select source Sequence
;
;		defb	LN2CL+26			;Option 2
;		defb	0ffh			;Backward option
;		defb	0ffh			;Forward option
;		defb	BRANCH			;Transfer control indicator
;		defw	spc_prc_xxx		;Select destination Sequence
;
;	Stop Play Compact Sequence
;
spc_mnu_014	defb	LN2CL+00
;		defb	len$
;		defb	" Delete Velocity Info from Seq     "
;len$		equ	$ - spc_mnu_014 - 2
;
;
spc_des_014	defb	LN2CL+32			;Option 1
;		defb	0ffh			;Backward option
;		defb	0ffh			;Forward option
;		defb	BRANCH			;Transfer control
;		defw	spc_prc_xxx		;Select Sequence to Compact
;
;	Stop Play De-Compact Sequence
;
spc_mnu_015	defb	LN2CL+00
;		defb	len$
;		defb	" Restore Velocity Info to Seq     "
;len$		equ	$ - spc_mnu_015 - 2
;
;
spc_des_015	defb	LN2CL+32			;Option 1
;		defb	0ffh			;Backward option
;		defb	0ffh			;Forward option
;		defb	BRANCH			;Transfer control
;		defw	spc_prc_xxx		;Select Sequence to De-Compact
;
;	Stop Play Transpose Sequence
;
spc_mnu_016	defb	LN1CL+00
;		defb	len$
;		defb	" TRANSPOSE Seq     Key Note     "
;len$		equ	$ - spc_mnu_016 - 2
;
;
spc_des_016	defb	LN1CL+16			;Option 1
;		defb	0ffh			;Backward option
;		defb	0ffh			;Forward option
;		defb	BRANCH			;Transfer control
;		defw	spc_prc_xxx		;Select Sequence to Transpose
;
;		defb	LN1CL+28			;Option 2
;		defb	0ffh			;Backward option
;		defb	0ffh			;Forward option
;		defb	BRANCH			;Transfer control
;		defw	spc_prc_xxx		;Select KNote for Transpose
;
;	Stop Play FORMAT Internal or Cartridge Memory Bank
;
spc_mnu_017	defb	LN2CL+05
		defb	.len_
		defb	"INTERNAL              CARTRIDGE"
.len_		equ	$ - spc_mnu_017 - 2
;
;
spc_des_017	defb	LN2CL+05			;Option 1
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	spc_prc_017a		;Select Internal format
;
		defb	LN2CL+27			;Option 2
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	spc_prc_017b		;Select Cartridge format

spc_des_017a	defb	LN2CL+26			;Option 1
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	sp_exit			; back stop play main
;
		defb	LN2CL+31			;Option 2
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spc_017			;FORMAT memory bank

;
;	Stop Play Quantise a Sequence
;
; !!!!!!!!!!!!!!!!!!!!!!!!! PETE TO ADVISE!!!!!!!!!!!!!!!!!!!!!!!!
;
;
;***************************************************************************
;
;	Stop Play General Options
;
;***************************************************************************
;
;	Stop Play General options menu 1
;
spg_mnu_001	defb	LN2CL+00
		defb	.len_
		defb	"  INT/CART   WRITE-PROTECT   CLOCK  >>>"
.len_		equ	$ - spg_mnu_001 - 2
;
spg_des_001	defb	LN2CL+02			;Option 1
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	spg_prc_001a		;Select INTERNAL on enter
;
		defb	LN2CL+06			;Option 2
		defb	OPT1			;Backward option
		defb	OPT3			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spg_prc_001b		;Select CART  on enter
;
		defb	LN2CL+13			;Option 3
		defb	OPT2			;Backward option
		defb	OPT4			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spg_prc_003		;Go to WRITE-PROTECT menu
;
		defb	LN2CL+29			;Option 4
		defb	OPT3			;Backward option
		defb	OPT5			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spg_prc_004		;CLOCK OPTIONS menu on enter
;
		defb	LN2CL+37			;Option 5
		defb	OPT4			;Backward option
		defb	0ffh			;Forward option
		defw	spg_prc_002		;GEN OPTS menu 2 on enter
;
;
;	Stop Play General options menu 2
;
spg_mnu_002	defb	LN2CL+00
		defb	.len_
		defb	"<<<  INPUT-OPTIONS"
.len_		equ	$ - spg_mnu_002 - 2
;
spg_des_002	defb	LN2CL+01			;Option 1
		defb	0ffh			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	spg_prc_001		;Back to GEN-OPTS menu 1
;
;		defb	LN2CL+05			;Option 2
;		defb	OPT1			;Backward option
;		defb	OPT3			;Forward option
;		defb	BRANCH			;Transfer control indicator
;		defw	spg_prc_011		;ANCILLARY settings
;
		defb	LN2CL+05			;Option 3
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spg_prc_011		;DATA-FILTER settings
;
;
;	Stop Play General options Write Protect
;
spg_mnu_003	defb	LN2CL+00
		defb	.len_
		defb	"  Set Write Protection  ON / OFF"
.len_		equ	$ - spg_mnu_003 - 2
;
spg_des_003	defb	LN2CL+24			;Option 1
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	spg_prc_003a		;Set Write Protect ON
;
		defb	LN2CL+29			;Option 2
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spg_prc_003b		;Set Write Protect OFF
;
;
;	Stop Play General options CLOCK
;
;
spg_mnu_004	defb	LN2CL+09
		defb	.len_
		defb	"INTERNAL  MIDI  EXT/SYNC"
.len_		equ	$ - spg_mnu_004 - 2
;
spg_des_004	defb	LN2CL+09		;Option 1
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	spg_prc_004a		;Set INTERNAL
;
		defb	LN2CL+19		;Option 2
		defb	OPT1			;Backward option
		defb	OPT3			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spg_prc_004b		;Set MIDI in clock
;
		defb	LN2CL+25		;Option 2
		defb	OPT2			;Backward option
		defb	OPT3			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spg_prc_004c		;Set EXTERNAL SYNC clock
;
;	Set Input Clock PPQN
;
spg_mnu_004a	defb	LN2CL+14
		defb	.len_
		defb	"24  48  96"
.len_		equ	$ - spg_mnu_004a - 2
;
spg_des_004a	defb	LN2CL+14		;Option 1
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	spg_prc_004d		;Set 24
;
		defb	LN2CL+18		;Option 2
		defb	OPT1			;Backward option
		defb	OPT3			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spg_prc_004e		;Set 48
;
		defb	LN2CL+22		;Option 2
		defb	OPT2			;Backward option
		defb	OPT3			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spg_prc_004f		;Set 96
;
;
;	Set MIDI Output clock ON / OFF
;
spg_mnu_004c	defb	LN2CL+07
		defb	.len_
		defb	"Bus   MIDI Output Clock  ON / OFF"
.len_		equ	$ - spg_mnu_004c - 2
;
spg_des_004c	defb	LN2CL+32		;Option 1
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	spg_prc_004g		;Clock output on
;
		defb	LN2CL+37		;Option 2
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spg_prc_004h		;Clock output off

;
;	Stop Play General options ANCILLARY I/O (RUN/STOP)
;
;spg_mnu_005	defb	LN2CL+00
;		defb	len$
;		defb	" RUN/STOP  +ve / -ve"
;len$		equ	$ - spg_mnu_005 - 2
;
;spg_des_005	defb	LN2CL+11			;Option 1
;		defb	OPT1			;Backward option
;		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
;		defw	spg_prc_005a		;Set RUN/STOP +ve
;
;		defb	LN2CL+17			;Option 2
;		defb	OPT1			;Backward option
;		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control indicator
;		defw	spg_prc_005b		;Set RUN/STOP -ve
;
;
;
;	Stop Play General options ANCILLARY I/O (ENTER)
;
;spg_mnu_006	defb	LN2CL+00
;		defb	len$
;		defb	" ENTER  +ve / -ve"
;len$		equ	$ - spg_mnu_006 - 2
;
;spg_des_006	defb	LN2CL+08			;Option 1
;		defb	OPT1			;Backward option
;		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
;		defw	spg_prc_006a		;Set ENTER +ve
;
;		defb	LN2CL+14			;Option 2
;		defb	OPT1			;Backward option
;		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control indicator
;		defw	spg_prc_006b		;Set ENTER -ve
;
;
;	Stop Play General options ANCILLARY I/O (CONTROL)
;
;spg_mnu_007	defb	LN2CL+00
;		defb	len$
;		defb	" CONTROL +ve / -ve"
;len$		equ	$ - spg_mnu_007 - 2
;
;spg_des_007	defb	LN2CL+09			;Option 1
;		defb	OPT1			;Backward option
;		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
;		defw	spg_prc_007a		;Set CONTROL +ve
;
;		defb	LN2CL+15			;Option 2
;		defb	OPT1			;Backward option
;		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control indicator
;		defw	spg_prc_007b		;Set CONTROL -ve
;
;
;	Stop Play General options (Internal Metronome on /off
;
spg_mnu_009	defb	LN2CL+05
		defb	.len_
		defb	"INTERNAL METRONOME  ON / OFF"
.len_		equ	$ - spg_mnu_009 - 2

spg_des_009	defb	LN2CL+25		;Option 1
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	spg_prc_009a		;Set METRONOME ON

		defb	LN2CL+31		;Option 2
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spg_prc_009b		;Set METRONOME OFF
;
;
;	Stop Play General options ANCILLARY I/O (GATE OUT)
;
;spg_mnu_010	defb	LN2CL+00
;		defb	len$
;		defb	" GATE  +ve / -ve"
;len$		equ	$ - spg_mnu_010 - 2
;
;spg_des_010	defb	LN2CL+07			;Option 1
;		defb	OPT1			;Backward option
;		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
;		defw	spg_prc_010a		;Set GATE +ve
;
;		defb	LN2CL+13			;Option 2
;		defb	OPT1			;Backward option
;		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control indicator
;		defw	spg_prc_010b		;Set GATE -ve
;
;
;	Stop Play General options DATA-FILTER (Set INPUT Channel)
;
spg_mnu_011	defb	LN2CL+00
		defb	.len_
		defb	" Set MIDI INPUT Channel OMNI  ON / OFF"
.len_		equ	$ - spg_mnu_011 - 2
;
spg_des_011	defb	LN2CL+30		;Option 1
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	spg_prc_011a		;set receive all channels
;
		defb	LN2CL+35		;Option 2
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spg_prc_011b		;go set channel to receive on
;
;	Stop Play General options DATA-FILTER (NOTE DATA)
;
spg_mnu_011a	defb	LN2CL+00
		defb	.len_
		defb	" NOTE DATA  IGNORE / ACCEPT ?"
.len_		equ	$ - spg_mnu_011a - 2
;
spg_des_011a	defb	LN2CL+12			;Option 1
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	spg_prc_011c		;ACCEPT NOTE DATA
;
		defb	LN2CL+21			;Option 2
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spg_prc_011d		;IGNORE NOTE DATA
;
;
;	Stop Play General options DATA-FILTER (MIDI PROG CHANGE)
;
spg_mnu_012	defb	LN2CL+00
		defb	.len_
		defb	" MIDI PROGRAM CHANGE  IGNORE / ACCEPT ?"
.len_		equ	$ - spg_mnu_012 - 2
;
spg_des_012	defb	LN2CL+22			;Option 1
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	spg_prc_012a		;ACCEPT MIDI PROG CHANGE
;
		defb	LN2CL+31			;Option 2
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spg_prc_012b		;IGNORE MIDI PROG CHANGE
;
;
;	Stop Play General options DATA-FILTER (PRESSURE CHANGE)
;
spg_mnu_013	defb	LN2CL+00
		defb	.len_
		defb	" PRESSURE DATA  IGNORE / ACCEPT ?"
.len_		equ	$ - spg_mnu_013 - 2
;
spg_des_013	defb	LN2CL+16		;Option 1
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	spg_prc_013a		;ACCEPT PRESSURE CHANGE
;
		defb	LN2CL+25		;Option 2
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spg_prc_013b		;IGNORE PRESSURE CHANGE
;
;
;	Stop Play General options DATA-FILTER (PITCH BEND)
;
spg_mnu_014	defb	LN2CL+00
		defb	.len_
		defb	" PITCH BEND  IGNORE / ACCEPT ?"
.len_		equ	$ - spg_mnu_014 - 2
;
spg_des_014	defb	LN2CL+13			;Option 1
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	spg_prc_014a		;ACCEPT PITCH BEND
;;
		defb	LN2CL+22			;Option 2
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spg_prc_014b		;IGNORE PITCH BEND
;
;
;	Stop Play General options DATA-FILTER (OTHER DATA)
;
spg_mnu_015	defb	LN2CL+00
		defb	.len_
		defb	" OTHER DATA  IGNORE / ACCEPT ?"
.len_		equ	$ - spg_mnu_015 - 2
;
spg_des_015	defb	LN2CL+13			;Option 1
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	spg_prc_015a		;ACCEPT OTHER DATA
;
		defb	LN2CL+22			;Option 2
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spg_prc_015b		;IGNORE OTHER DATA
;
srg_mnu_016	defb	LN1CL+04
		defb	.len_
		defb	"Set Note Length % of Step Size"
.len_		equ	$ - srg_mnu_016 - 2

;
;***************************************************************************
;
;	Stop Play CONFIG OPTIONS
;
;***************************************************************************
;
;	Config Options Set trigger Profile Active
;
spf_mnu_002	defb	LN2CL+04
		defb	.len_
		defb	"Set Trigger Profile Active?  N/Y"
.len_		equ	$ - spf_mnu_002 - 2

spf_des_002	defb	LN2CL+33		;Option 1
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	spf_prc_002a		;Go to set don't invoke
;;
		defb	LN2CL+35		;Option 2
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spf_prc_003		;Go to ALTER Trig Profile
;
;
;	Config Options Alter Trigger Profile
;
spf_mnu_003	defb	LN2CL+01
		defb	.len_
		defb	"Use TP Keys to Alter."
.len_		equ	$ - spf_mnu_003 - 2
;
;
;	Config Options Set CTRL Keys STARTUP state
;
spf_mnu_004	defb	LN1CL+00
		defb	.len_
		defb	"Press CTRL key to set its STARTUP state"
.len_		equ	$ - spf_mnu_004 - 2
;
;	Config Options Set CTRL Keys PITCH Trig Active
;
spf_mnu_005	defb	LN1CL+00
		defb	.len_
		defb	"Press CTRL key to set PITCH Trig state"
.len_		equ	$ - spf_mnu_005 - 2
;
;
;	Config Options Set TEMPO Active
;
spf_mnu_006	defb	LN2CL+00
		defb	.len_
		defb	"Set Tempo Active?  N/Y"
.len_		equ	$ - spf_mnu_006 - 2
;
spf_des_006	defb	LN2CL+19			;Option 1
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	spf_prc_006a		;Go to Set don't invoke
;;
		defb	LN2CL+21			;Option 2
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spf_prc_007		;Go to ALTER Tempo Setting
;
;
;	Config Options ALTER TEMPO Setting
;
spf_mnu_007	defb	LN2CL+10
		defb	.len_
		defb	"Select Tempo    "
.len_		equ	$ - spf_mnu_007 - 2
;
;
;	Config Options Set RELATIVE QUANTISATION
;
spf_mnu_010	defb	LN1CL+05
		defb	.len_
		defb	"Set Relative Quantisation"
.len_		equ	$ - spf_mnu_010 - 2
;

;
;
;	Config Options Set CTRL Rng () Start
;
spf_mnu_012	defb	LN2CL+10
		defb	.len_
		defb	"Set RNG     Start Note"
.len_		equ	$ - spf_mnu_012 - 2
;
;	Config option Set Rng 4 Top note
;
spf_mnu_016	defb	LN2CL+10
		defb	.len_
		defb	"Set RNG  4  Top Note"
.len_		equ	$ - spf_mnu_016 - 2
;
;	Config Options Set Range offset (for each range)
;
spf_mnu_017	defb	LN2CL+10
		defb	.len_
		defb	"Set RNG     Octave Offset "
.len_		equ	$ - spf_mnu_017 - 2
;
;
;***************************************************************************
;
;	Stop Play ASSIGN DESTINATION
;
;***************************************************************************
;
;	Main Assign Destination
;
spd_mnu_001	defb	LN1CL+00
		defb	.len_
		defb	"ASS DST:Press key below or ENTER to exit"
.len_		equ	$ - spd_mnu_001 - 2
;
;	Assign Destination to a CTRL Key
;
spd_mnu_002	defb	LN2CL+00
		defb	.len_
		defb	"Set Destination to     "
.len_		equ	$ - spd_mnu_002 - 2
;
;	Change Effect Options
;
spd_mnu_003	defb	LN2CL+00
		defb	.len_
		defb	"Set MIDI Effect Active  N/Y"
.len_		equ	$ - spd_mnu_003 - 2
;
spd_des_003	defb	LN2CL+24		;Option 1
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	spd_prc_003d		;go set Effect inactive
;
		defb	LN2CL+26		;Option 2
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spd_prc_003a		;Go to set effect destination
;
;	SET Effect Destination
;
spd_mnu_003a	defb	LN2CL+00
		defb	.len_
		defb	"Set MIDI Effect Destination    "
.len_		equ	$ - spd_mnu_003a - 2
;
;	Change Effect Program no
;
spd_mnu_003b	defb	LN2CL+00
		defb	.len_
		defb	"Set MIDI Effect Program     "
.len_		equ	$ - spd_mnu_003b - 2
;
;
;	Set MIDI Mode Active for CTRL Key Destination
;
spd_mnu_004	defb	LN2CL+00
		defb	.len_
		defb	"Set MIDI MODE Active  N/Y"
.len_		equ	$ - spd_mnu_004 - 2
;
spd_des_004	defb	LN2CL+22			;Option 1
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	spd_prc_005d		;go set midi mode inactive
;
		defb	LN2CL+24			;Option 2
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spd_prc_005		;Select MIDI MODE
;
;
;	Select MIDI MODE for CTRL Key Destination
;
spd_mnu_005	defb	LN2CL+00
		defb	.len_
		defb	"Select MIDI MODE    Omni          "
.len_		equ	$ - spd_mnu_005 - 2
;
;
;	Set LOCAL Mode Active for CTRL Key Destination
;
spd_mnu_006	defb	LN2CL+00
		defb	.len_
		defb	"Set Local Mode Active  N/Y"
.len_		equ	$ - spd_mnu_006 - 2
;
spd_des_006	defb	LN2CL+23			;Option 1
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	spd_prc_006a		;Go to Set local mode inactive
;
		defb	LN2CL+25			;Option 2
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spd_prc_007		;Select LOCAL MODE
;
;
;	Select LOCAL Mode for CTRL Key Destination
;
spd_mnu_007	defb	LN2CL+00
		defb	.len_
		defb	"Select Local Mode  ON/OFF"
.len_		equ	$ - spd_mnu_007 - 2
;
spd_des_007	defb	LN2CL+19			;Option 1
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	spd_prc_007a		;LOCAL Mode ON
;
		defb	LN2CL+22			;Option 2
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spd_prc_007b		;LOCAL Mode OFF
;
;	Set MIDI PROG Active for CTRL Key Destination
;
spd_mnu_008	defb	LN2CL+00
		defb	.len_
		defb	"Set MIDI PROGRAM Active  N/Y"
.len_		equ	$ - spd_mnu_008 - 2
;
spd_des_008	defb	LN2CL+25			;Option 1
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	spd_prc_008a		;set midi prog inactive
;
		defb	LN2CL+27			;Option 2
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spd_prc_009		;Select MIDI PROG
;
;
;	Select MIDI PROGRAM for CTRL Key Destination
;
spd_mnu_009	defb	LN2CL+00
		defb	.len_
		defb	"Select MIDI PROGRAM      "
.len_		equ	$ - spd_mnu_009 - 2
;
;
;***************************************************************************
;
;	Stop Play ASSIGN SEQUENCE
;
;***************************************************************************
;
;	Stop Play SEQUENCE ASSIGN Set assignment type
;
sps_mnu_001	defb	LN2CL+00
		defb	.len_
		defb	"   SINGLE-ASSIGN     ASSIGN-12-FREE"
.len_		equ	$ - sps_mnu_001 - 2
;
sps_des_001	defb	LN2CL+03			;Option 1
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	sps_prc_002		;SINGLE ASSIGN
;
		defb	LN2CL+21			;Option 2
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	sps_prc_003		;12 FREE ASSIGN
;
;
;	Stop Play SINGLE ASSIGN Set REPEAT MODE
;
sps_mnu_004	defb	LN2CL+00
		defb	.len_
		defb	"  REPEAT     SINGLE-SHOT    HOLD-AT-END "
.len_		equ	$ - sps_mnu_004 - 2
;
sps_des_004	defb	LN2CL+02			;Option 1
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	sps_prc_004a		;Set REPEAT MODE
;
		defb	LN2CL+13			;Option 2
		defb	OPT1			;Backward option
		defb	OPT3			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	sps_prc_004b		;Set SINGLE-SHOT Mode
;
		defb	LN2CL+28			;Option 3
		defb	OPT2			;Backward option
		defb	OPT3			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	sps_prc_004c		;Set HOLD-AT-END

;
;	Set INTERNAL/EXTERNAL Velocity ratio for seq
;
sps_mnu_005	defb	LN2CL+00
		defb	.len_
		defb	"   0/100  25/75  50/50  75/25  100/0"
.len_		equ	$ - sps_mnu_005 - 2
;
sps_des_005	defb	LN2CL+03			;Option 1
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	sps_prc_005a		;Set vel 0/100
;
		defb	LN2CL+10			;Option 2
		defb	OPT1			;Backward option
		defb	OPT3			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	sps_prc_005b		;Set vel 25/75
;
		defb	LN2CL+17			;Option 3
		defb	OPT2			;Backward option
		defb	OPT4			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	sps_prc_005c		;Set vel 50/50
;
		defb	LN2CL+24			;Option 4
		defb	OPT3			;Backward option
		defb	OPT5			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	sps_prc_005d		;Set vel 75/25
;
		defb	LN2CL+31			;Option 5
		defb	OPT4			;Backward option
		defb	OPT5			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	sps_prc_005e		;Set vel 100/0
;

;***************************************************************************
;
;	STOP RECORD EDIT MENU'S AND DESCRIPTORS
;
;**************************************************************************

;
;****************************************************************************
;
;	Menu Definitions (Stop Record Mode)
;
;	Stop Record Commands Menu 1
;
;****************************************************************************
;
src_mnu_001	defb	LN2CL+02
		defb	.len_
		defb	"PUNCH-IN  PUNCH-OUT  CANCEL-PUNCH  >>>"
.len_		equ	$ - src_mnu_001 - 2
;
src_des_001	defb	LN2CL+02		;Option 1
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	src_prc_002		;Set Punch in on enter
;
		defb	LN2CL+12		;Option 2
		defb	OPT1			;Backward option
		defb	OPT3			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	src_prc_003		;Set Punch out on enter
;
		defb	LN2CL+23		;Option 3
		defb	OPT2			;Backward option
		defb	OPT4			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	src_prc_004		;Cancel punch points on enter
;
		defb	LN2CL+38		;Option 4
		defb	OPT3			;Backward option
		defb	0ffh			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	src_prc_001a		;Next commands menu on enter
;
;****************************************************************************
;
;	Menu Definitions (Stop Record Mode)
;
;	Stop Record Commands Menu 1a
;
;****************************************************************************
;
src_mnu_001a	defb	LN2CL+00
		defb	.len_
		defb	"<< SET-START-SECTION  SET-END-SECTION >>"
.len_		equ	$ - src_mnu_001a - 2
;
src_des_001a	defb	LN2CL+00		;Option 1
		defb	0ffh			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	src_prc_001		;Menu 1 on enter
;
		defb	LN2CL+03		;Option 2
		defb	OPT1			;Backward option
		defb	OPT3			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	src_prc_005		;Start section on enter
;
		defb	LN2CL+22		;Option 3
		defb	OPT2			;Backward option
		defb	OPT4			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	src_prc_006		;End section on enter
;
		defb	LN2CL+39		;Option 4
		defb	OPT3			;Backward option
		defb	0ffh			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	src_prc_001b		;Next commands menu on enter
;
;****************************************************************************
;
;	Menu Definitions (Stop Record Mode)
;
;	Stop Record Commands Menu 1b
;
;****************************************************************************
;
src_mnu_001b	defb	LN2CL+00
		defb	.len_
		defb	"<<<  CANCEL-SECTION  DELETE-SECTION"
.len_		equ	$ - src_mnu_001b - 2
;
src_des_001b	defb	LN2CL+01		;Option 1
		defb	0ffh			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	src_prc_001a		;Menu 1a on enter
;
		defb	LN2CL+05		;Option 2
		defb	OPT1			;Backward option
		defb	OPT3			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	src_prc_007		;Cancel section on enter
;
		defb	LN2CL+21		;Option 3
		defb	OPT2			;Backward option
		defb	OPT3			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	src_prc_008		;Delete section on enter
;
;---------------------------------------------------------------------------
;	Replace Dialogue
;---------------------------------------------------------------------------

src_mnu_001c	defb	LN2CL+00
		defb	.len_
		defb	"Replace with New PUNCH-IN Data  Y / N"
.len_		equ	$ - src_mnu_001c - 2
;
src_des_001c	defb	LN2CL+32		;Option 1
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	src_prc_001d		;Do replace on enter
;
		defb	LN2CL+36		;Option 2
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	src_prc_001e		;DON'T Replace
;

;--------------------------------------------------------------------------
;	Stop Record Edit ( Sequence Options )
;--------------------------------------------------------------------------

sr_mnu_009	defb	LN1CL+13
		defb	.len_
		defb	"Set Time Sig"
.len_		equ	$ - sr_mnu_009 - 2
;
sr_mnu_009a	defb	LN1CL+13
		defb	.len_
		defb	"Set Keynote"
.len_		equ	$ - sr_mnu_009a - 2
;
sr_mnu_009b	defb	LN1CL+14
		defb	.len_
		defb	"Set Name"
.len_		equ	$ - sr_mnu_009b - 2
;
sr_mnu_010	defb	LN1CL+08
		defb	.len_
		defb	"Set Post Quantisation Value"
.len_		equ	$ - sr_mnu_010 - 2

;
srg_mnu_001	defb	LN2CL+00
		defb	.len_
		defb	"  NOTE-LENGTH   METRONOME   CLOCK   >>>"
.len_		equ	$ - srg_mnu_001 - 2
;
srg_des_001	defb	LN2CL+02			;Option 1
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	srg_prc_016		;Set note length
;
		defb	LN2CL+16		;Option 2
		defb	OPT1			;Backward option
		defb	OPT3			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spg_prc_009		;Internal Metronome setting
;
		defb	LN2CL+28		;Option 3
		defb	OPT2			;Backward option
		defb	OPT4			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spg_prc_004		;Set Clock options
;
		defb	LN2CL+37		;Option 4
		defb	OPT3			;Backward option
		defb	0ffh			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	srg_prc_002		;Stop Record genopts menu 2
;
;
;	Stop Record General options menu 2
;
srg_mnu_002	equ	spg_mnu_002		; same as stop play menu
;	defb	LN2CL+00
;		defb	len$
;		defb	"<<<  ANCILLARY IN/OUT   INPUT-OPTIONS"
;len$		equ	$ - srg_mnu_002 - 2
;
srg_des_002	defb	LN2CL+01			;Option 1
		defb	0ffh			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control
		defw	srg_prc_001		;Back to GEN-OPTS menu 1
;
;		defb	LN2CL+05			;Option 2
;		defb	OPT1			;Backward option
;		defb	OPT3			;Forward option
;		defb	BRANCH			;Transfer control indicator
;		defw	spg_prc_011		;ANCILLARY settings
;
		defb	LN2CL+05			;Option 3
		defb	OPT1			;Backward option
		defb	OPT2			;Forward option
;		defb	BRANCH			;Transfer control indicator
		defw	spg_prc_011		;DATA-FILTER settings

;
;***************************************************************************
;
;	Stop Play Display Strings
;
;***************************************************************************
;
str_sp_001	defb	LN1CL+14
		defb	.len_
		defb	"- Commands -"
.len_		equ	$ - str_sp_001 - 2
;
str_sp_002	defb	LN1CL+12
		defb	.len_
		defb	"DUMP COMMAND"
.len_		equ	$ - str_sp_002 - 2
;
str_sp_003	defb	LN1CL+12
		defb	.len_
		defb	"LOAD COMMAND"
.len_		equ	$ - str_sp_003 - 2
;
str_sp_004	defb	LN1CL+12
		defb	.len_
		defb	"COPY COMMAND"
.len_		equ	$ - str_sp_004 - 2
;
;
str_sp_005	defb	LN1CL+09
;		defb	len$
;		defb	"SEQUENCE COPY "
;len$		equ	$ - str_sp_005 - 2
;
;
str_sp_005a	defb	LN1CL+09
		defb	.len_
		defb	"SEQUENCE TO COPY "
.len_		equ	$ - str_sp_005a - 2
;
str_sp_005b	defb	LN1CL+09
		defb	.len_
		defb	"COPY TO SEQUENCE"
.len_		equ	$ - str_sp_005b - 2
;
str_sp_006	defb	LN1CL+10
;		defb	len$
;		defb	"CONFIG COPY "
;len$		equ	$ - str_sp_006 - 2
;
;
str_sp_006a	defb	LN1CL+10
		defb	.len_
		defb	"CONFIG TO COPY "
.len_		equ	$ - str_sp_006a - 2
;
;
str_sp_006b	defb	LN1CL+10
		defb	.len_
		defb	"COPY TO CONFIG"
.len_		equ	$ - str_sp_006b - 2
;
;
str_sp_007	defb	LN1CL+10
;		defb	len$
;		defb	"PERFORMANCE COPY "
.len_		equ	$ - str_sp_007 - 2
;
str_sp_007a	defb	LN1CL+10
		defb	.len_
		defb	"PERFORMANCE TO COPY"
.len_		equ	$ - str_sp_007a - 2
;
str_sp_007b	defb	LN1CL+10
		defb	.len_
		defb	"COPY TO PERFORMANCE"
.len_		equ	$ - str_sp_007b - 2
;
;
str_sp_008	defb	LN1CL+10
;		defb	len$
;		defb	"SEQUENCE MERGE"
;len$		equ	$ - str_sp_008 - 2
;
;
str_sp_009a	defb	LN1CL+10
		defb	.len_
		defb	"SEQUENCE TO APPEND"
.len_		equ	$ - str_sp_009a - 2
;
str_sp_009b	defb	LN1CL+10
		defb	.len_
		defb	"APPEND TO SEQUENCE"
.len_		equ	$ - str_sp_009b - 2
;
;
str_sp_010	defb	LN1CL+10
;		defb	len$
;		defb	"COMPACT COMMAND"
;len$		equ	$ - str_sp_010 - 2
;
;
str_sp_011	defb	LN1CL+10
;		defb	len$
;		defb	"DECOMPACT COMMAND"
;len$		equ	$ - str_sp_011 - 2
;
;
str_sp_012	defb	LN1CL+10
		defb	.len_
		defb	"- General Options -"
.len_		equ	$ - str_sp_012 - 2
;
;
str_sp_013	defb	LN1CL+11
		defb	.len_
		defb	"MEMORY CAN BE WRITTEN TO"
.len_		equ	$ - str_sp_013 - 2
;
;
str_sp_013a	defb	LN1CL+01
		defb	.len_
		defb	"INTERNAL"
.len_		equ	$ - str_sp_013a - 2
;
;
str_sp_013b	defb	LN1CL+01
		defb	.len_
		defb	"CARTRIDGE"
.len_		equ	$ - str_sp_013b - 2
;
;
str_sp_014	defb	LN1CL+11
		defb	.len_
		defb	"MEMORY IS PROTECTED     "
.len_		equ	$ - str_sp_014 - 2
;
;
str_sp_015	defb	LN1CL+09
		defb	.len_
		defb	"Ancillary I/O Setting"
.len_		equ	$ - str_sp_015 - 2
;
;
str_sp_016	defb	LN1CL+12
		defb	.len_
		defb	"Set Clock Source"
.len_		equ	$ - str_sp_016 - 2
;
;
str_sp_017	defb	LN1CL+11
		defb	.len_
		defb	"Input Clock PPQN"
.len_		equ	$ - str_sp_017 - 2
;
;
str_sp_018	defb	LN1CL+10
		defb	.len_
		defb	"Output Clock PPQN"
.len_		equ	$ - str_sp_018 - 2
;
;
str_sp_019	defb	LN1CL+10
		defb	.len_
		defb	"Input Option Setting"
.len_		equ	$ - str_sp_019 - 2
;
str_sp_020	defb	LN1CL+00
		defb	.len_
		defb	"C  : Edit :"
.len_		equ	$ - str_sp_020 - 2
;
str_sp_026	defb	LN1CL+11
		defb	.len_
		defb	" Internal/External Velocity"
.len_		equ	$ - str_sp_026 - 2
;
str_sp_027	defb	LN1CL+11
;		defb	len$
;		defb	" CTRL Group Split Points"
;len$		equ	$ - str_sp_027 - 2
;
str_sp_028	defb	LN1CL+11
;		defb	len$
;		defb	" Set a Config Name"
;len$		equ	$ - str_sp_028 - 2
;
str_sp_029	defb	LN1CL+04
		defb	.len_
		defb	" Press Key below or ENTER to exit  "
.len_		equ	$ - str_sp_029 - 2
;
str_sp_030	defb	LN1CL+09
		defb	.len_
		defb	"- Assign Destination -"
.len_		equ	$ - str_sp_030 - 2
;
str_sp_031	defb	LN2CL+25
		defb	.len_
		defb	"On Poly "
.len_		equ	$ - str_sp_031 - 2
;
str_sp_032	defb	LN2CL+25
		defb	.len_
		defb	"On Mono "
.len_		equ	$ - str_sp_032 - 2
;
str_sp_033	defb	LN2CL+25
		defb	.len_
		defb	"Off Poly"
.len_		equ	$ - str_sp_033 - 2
;
str_sp_034	defb	LN2CL+25
		defb	.len_
		defb	"Off Mono"
.len_		equ	$ - str_sp_034 - 2
;
str_sp_035	defb	LN1CL+05
		defb	.len_
		defb	"- Assign Sequence : Config    -"
.len_		equ	$ - str_sp_035 - 2
;
str_sp_036	defb	LN1CL+00
		defb	.len_
		defb	"ASS SQ: Press key below or ENTER to exit"
.len_		equ	$ - str_sp_036 - 2
;
str_sp_037	defb	LN1CL+00
		defb	.len_
		defb	"          Seq No  Name    Length"
.len_		equ	$ - str_sp_037 - 2
;
str_sp_038	defb	LN1CL+12
		defb	.len_
		defb	"- Repeat mode -"
.len_		equ	$ - str_sp_038 - 2
;
str_sp_039	defb	LN1CL+00
		defb	.len_
		defb	"DELETE: Press a key below , or CNFG key  "
.len_		equ	$ - str_sp_039 - 2
;
str_sp_040	defb	LN1CL+06
		defb	.len_
		defb	"Delete current Config ?"
.len_		equ	$ - str_sp_040 - 2
;
str_sp_041	defb	LN1CL+06
		defb	.len_
		defb	"Delete current Sequence ?"
.len_		equ	$ - str_sp_041 - 2
;
str_sp_041a	defb	LN1CL+04
		defb	.len_
		defb	"Delete current Performance ?"
.len_		equ	$ - str_sp_041a - 2
;
str_sp_042	defb	LN1CL+00
		defb	.len_
		defb	"Set  INTERNAL/EXTERNAL  Velocity Ratio"
.len_		equ	$ - str_sp_042 - 2
;
str_sp_043	defb	LN1CL+00
		defb	.len_
		defb	"REC/EDIT: Press key below to select seq "
.len_		equ	$ - str_sp_043 - 2
;
str_sp_044	defb	LN1CL+15
		defb	.len_
		defb	"- Format -"
.len_		equ	$ - str_sp_044 - 2
;
;
str_sp_045	defb	LN1CL+00
		defb	.len_
		defb	"Warning: Cartridge Memory Will Be Lost"
.len_		equ	$ - str_sp_045 - 2
;
str_sp_046	defb	LN1CL+00
		defb	.len_
		defb	"Warning: Internal Memory Will Be Lost"
.len_		equ	$ - str_sp_046 - 2
;
str_sp_047	defb	LN1CL+10
		defb	.len_
		defb	"Select Performance"
.len_		equ	$ - str_sp_047 - 2


;
str_sr_001	defb	LN1CL+00
		defb	.len_
		defb	"Seq    |Stp |Bar      |"
.len_		equ	$ - str_sr_001 - 2

str_sr_002	defb	LN2CL+00
		defb	.len_
		defb	"Mem    |    |Bt   :   |"
.len_		equ	$ - str_sr_002 - 2


str_sr_003	defb	LN1CL+00
		defb	.len_
		defb	"Warning:Old Data at PunchIn Will be Lost"
.len_		equ	$ - str_sr_003 - 2

;
;***************************************************************************
;
;	Stop Play Messages
;
;***************************************************************************
;
;	NOT USED REMOVE LATER 3/12/87

;msg_sp_001	defb	"Int>Cart"
;
;msg_sp_002	defb	"Int>MIDI"
;
;msg_sp_003	defb	"Cart>Int"
;
;msg_sp_004	defb	"Cart>Int"
;
;msg_sp_005	defb	"MIDI>Int"
;
;msg_sp_006	defb	"MIDI>Cart"
;
;msg_sp_007	defb	"Int>Int"
;
;msg_sp_008	defb	"Int>Cart"
;
;msg_sp_009	defb	"Cart>Int"
;
;msg_sp_010	defb	"Cart>Cart"
;
;msg_sp_011	defb	"Cart"
;
;msg_sp_012	defb	" Int"
;
;msg_sp_013	defb	"TUNE"
;
;msg_sp_014	defb	"ON"
;
