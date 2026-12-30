;==============================================================================
; ReZyklus 1.3 for the Zyklus MPS - top-level build file (sjasmplus)
;
; Produces the three EPROM images:
;
;   common.bin  8 KB   CPU 0000-1FFF   ini int pmain tc pmisc gmain gmisc
;   bank1.bin  16 KB   CPU 2000-5FFF   act rrec run nb pmisc1 perf srprc
;   bank2.bin  16 KB   CPU 2000-5FFF   srfunc spfunc b2misc messag pmisc2
;
; RAM (no output):  vram 6000-7CFF, gmram 7D00-7F7F, nvram 8000-FFF7
;                   (battery-backed NVRAM; sequence data from 9614h)
;
; Build:   make            (or: sjasmplus --outprefix=build/ build.asm)
;
; Unused EPROM space is filled with FFh, as on a blank EPROM.
;==============================================================================

	DEVICE	NOSLOT64K

	OPT	--syntax=a		; multi-instruction separator is ",," so "sub a,b" means SUB B

	INCLUDE	"inc/genequ.inc"
	INCLUDE	"inc/bit.inc"
	INCLUDE	"inc/gmval.inc"
	INCLUDE	"inc/bnk.mac"

;------------------------------------------------------------------------------
; Common EPROM: 0000-1FFF (always mapped)
;------------------------------------------------------------------------------
	ORG	0000h
	BLOCK	2000h, 0FFh		; blank EPROM
	ORG	0000h
	INCLUDE	"pasm/ini.asm"
	INCLUDE	"pasm/int.asm"
	INCLUDE	"pasm/pmain.asm"
	INCLUDE	"pasm/tc.asm"
	INCLUDE	"pasm/pmisc.asm"
	INCLUDE	"gasm/gmain.asm"
	INCLUDE	"gasm/gmisc.asm"
common_end:
	ASSERT	common_end <= 2000h	; common code overflowed its EPROM
	SAVEBIN	"common.bin", 0000h, 2000h

;------------------------------------------------------------------------------
; Bank 1 EPROM: 2000-5FFF
;------------------------------------------------------------------------------
	ORG	2000h
	BLOCK	4000h, 0FFh
	ORG	2000h
	INCLUDE	"pasm/act.asm"
	INCLUDE	"pasm/rrec.asm"
	INCLUDE	"pasm/run.asm"
	INCLUDE	"pasm/nb.asm"
	INCLUDE	"pasm/pmisc1.asm"
	INCLUDE	"pasm/perf.asm"
	INCLUDE	"gasm/srprc.asm"
bank1_end:
	ASSERT	bank1_end <= 6000h	; bank 1 overflowed its EPROM
	SAVEBIN	"bank1.bin", 2000h, 4000h

;------------------------------------------------------------------------------
; Bank 2 EPROM: 2000-5FFF (same CPU window as bank 1)
;------------------------------------------------------------------------------
	ORG	2000h
	BLOCK	4000h, 0FFh
	ORG	2000h
	INCLUDE	"gasm/srfunc.asm"
	INCLUDE	"gasm/spfunc.asm"
	INCLUDE	"gasm/b2misc.asm"
	INCLUDE	"gasm/messag.asm"
	INCLUDE	"pasm/pmisc2.asm"
bank2_end:
	ASSERT	bank2_end <= 6000h	; bank 2 overflowed its EPROM
	SAVEBIN	"bank2.bin", 2000h, 4000h

;------------------------------------------------------------------------------
; RAM layouts (absolute ORGs inside each file; no output)
;------------------------------------------------------------------------------
	INCLUDE	"pasm/vram.asm"
	INCLUDE	"gasm/gmram.asm"
	INCLUDE	"pasm/nvram.asm"
