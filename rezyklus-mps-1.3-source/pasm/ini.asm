;******************************************************************************
; MPS Source Code.  				Copyright ZYKLUS Ltd 1987
;******************************************************************************
;
; Module: INI
;
; Inititialisation code.
;
;******************************************************************************
; PRK  5/5/87.  Started out from CODE.ASM
;******************************************************************************


CURBNK	=	1	; default bank


; extern	vram, mstabs, ivtab, intret, hldtab, oldtab, ontab
; extern	fltab, cytab, rngtab, roftab, lnbuf, nfbufs, inbuf, prfbuf
; extern	mobufs, evbufi, evbufg, evbufp, evbufr, evbufx, tnofbuf
; extern	strbuf, vars, modeno, mtabptr, ievlen, ievcnt, ibfre, ibadd
; extern	ibrem, icsf, iccnt, tc1, curtim, curtimb, moccnt, rqlev, rqcnt
; extern	btsiz, bsizcnt, mtocnt, flocnt, nbeats, btcnt
; extern	beepcnt, whsf, whcnt, whact, memima, ancoima, crsima
; extern	pbfre, pbadd, pbrem, nheld, grpno, ktrig, styp
; extern	cnfptr, varslen, stktop
; extern	procno., pupfg., sqno., sqtyp., sospt., knote., rmode., dschn.
; extern	dsmst., velrat., plfg., state., uffg., nep., net., snep., snet.
; extern	ncp., tnote., nbmsb., nbfre., nbfrl., nbfen., nbprv., nbrem.
; extern	cptab., pit., pot., sostim., qptr.
; extern	mobfre., tisfg., mobadd., mobrem., siod., sioc.
; extern	sflcnt, qtab

; extern	nvram, globlk, membnk, cksrce, icppqn, ocppqn, mocctl, dfmsk
; extern	ancpmsk, mtctl, perlen, globlen, verif, wrpkey, curtem
; extern	nxtem, curcnf, nxcnf, curprf, curtp, sixtab, pixtab, sqhdrs
; extern	pfhdrs, cnfigs, seqs
; extern	Ctp., Ctem., Crq., Crng., Cnam.

; extern	spmsk, lwait, alleds, go_sp, cwdis, ctrans, ancout, clrtrig
; extern	fract96, ignore, rxint, rxeint, txaint, txbint, txcint, txdint
; extern	synint, mcint, polint, wcint, selbnk1, getblkp, gethdrp
; extern	do12, do13, rstpu_p
; extern	init_mem

; extern	urk		; !BANK!

; global	start, iniib, inipb, ininb_p, ini13ps, vernum


;------------------------------------------------------------------------------
; Power-On/Reset
;------------------------------------------------------------------------------

start:

; * Misc

	di			; Ensure ints are disabled
;
	ld	a,38H		; Do a quick display reset to prevent ...
	out	(dis_c),a	; ... bus contention
;
	ld	a,0FFH
	out	(buzzer),a	; Switch the damn buzzer off
;
	ld	sp,stktop	; Init stack before subroutine calls
;
	im	2		; Interrupt mode 2
	ld	a,high (ivtab)	; Load MSB of interrupt vector table address
	ld	i,a		; Put in CPU interrupt reg


; * Check for & handle Emergency Format

	in	a,(keybk0)
	cp	11101010B	; Ckeys 1, 3 & 5 (and ONLY them) held ?
	jr	nz,.L20		; Jump if not
;
; Do Emergency Format
	ld	a,00000001B	; Internal, write enabled
	out	(memcon),a
;
	xor	a
	ld	(verif),a	; Corrupt the verification (normally 12H)
	ld	(membnk),a	; Force to internal memory


; * Wait 1/2 second

.L20	ld	b,0AH
	call	lwait		; Wait approx 10 x 50mS


; * Init display & Z80 peripherals

	call	inidis		; Init display
	call	iniperi		; Init peripheral chips: SIO/CTC/PIO


; * Clear VRAM
;   NB: This can't be a subroutine as it overwrites ret'n address

	ld	hl,vram
	ld	a,high (nvram)	; MSB of NVRAM: stop on reaching it
;
.loop	ld	(hl),0
	inc	hl
	cp	h		; Reached nvram yet?
	jr	nz,.loop	; Loop if not


; * NVRAM: Int/Cart selection & possible initialisation

	call	init_mem	; Graham's routine to check/init NVRAM
				; On exit, memcon port & memima reflect
				;   membnk/wrprot

; * VRAM init

	call	initabs		; Init all tables
	call	inibufs		; Init all buffers


; * Misc init: This is the place for anything I can't think of a place for
;   - eg init variables, pointers, port images, etc.  Also clears Trig input.

	call	inimisc


; * Universal restart, etc

	call_bank	urk,1		; Note: ensures PROM bank 1 selected on return
;
	ld	hl,rstpu_p
	call	do13		; Reset punch points on all 13 procs


; * Do a pseudo mode transition into SP mode

	jp	go_sp		; Go to sp mode


;------------------------------------------------------------------------------
; Version number
;------------------------------------------------------------------------------

	org	63H
vernum	defb	"1.3"		; Max 3 chars: the NMI entry follows at 66H


;------------------------------------------------------------------------------
; Non-maskable Interrupt jumps to here: occurs on power-down
;------------------------------------------------------------------------------

	org 	66H
nmiact  xor	a
	out	(memcon),a	; Select internal memory, write-protected
	halt


;------------------------------------------------------------------------------
; Init display
; /af/
;------------------------------------------------------------------------------

inidis	ld	a,38H		; Reset & init to 8-bit operation, 2-line
	call	cwdis		; Write to display control port
	call	cwdis		; Send twice to ensure reset
;
	ld	a,06H		; Entry mode: Cursor increment, no shift
	call	cwdis
;
	ld	a,0DH		; Display ON, cursor OFF, flash ON
	call	cwdis
	ld	a,01H		; Clear display
	call	cwdis
	ret


;------------------------------------------------------------------------------
; Init Z80 peripheral chips: SIO/CTC/PIO
; /af, bc, hl/
;------------------------------------------------------------------------------

iniperi	ld	hl,iptabs
;
.L10	ld	a,(hl)		; IO address of peripheral control port
	or	a		; Is it zero ? (Used to mark end of table.)
	ret	z		; If so, return
;
	ld	c,a		; Control port address to c
	inc	hl
	ld	b,(hl)		; Byte count
	inc	hl
	otir			; Output one table
	jr	.L10		; Loop till all tables done


;------------------------------------------------------------------------------
; Init tables for Z80 periphs (4 SIO + 4 CTC + 2 PIO)
;
; Format: 1 byte:  Address of peripheral control port
;	  1 byte:  Count of bytes to send
;	  n bytes: Data
;------------------------------------------------------------------------------

iptabs:

; * SIO 1, Chan A.  (MIDI Input + Output Bus A)

	defb	sio1ac		; Control port address
	defb	9		; Byte count
;
	defb	00011000B	; Channel reset
;
	defb	14H		; Point to WR4
	defb	11000100B	; x64 clock, 1 stop bit
;
	defb	13H		; Point to WR3
	defb	11000001B	; 8 bit Rx, Rx enable
;
	defb	15H		; Point to WR5
	defb	01101000B	; 8 bit Tx, Tx enable
;
	defb	11H		; Point to WR1
	defb	00011010B	; Enable Rx & Tx ints, disable Ext ints.


; * SIO 1, Chan B.  (MIDI Output Bus B)

	defb	sio1bc		; Control port address
	defb	11		; Byte count
;
	defb	00011000B	; Channel reset
;
	defb	14H		; Point to WR4
	defb	11000100B	; x64 clock, 1 stop bit
;
	defb	13H		; Point to WR3
	defb	11000000B	; 8 bit Rx, Rx disable
;
	defb	15H		; Point to WR5
	defb	01101000B	; 8 bit Tx, Tx enable
;
	defb	12H		; Point to WR2
	defb	low (ivtab+00H)	; Interrupt vector (00H offset in vector table)
;
	defb	11H		; Point to WR1
	defb	00000110B	; Enable Tx ints, disable Rx & Ext ints, ...
				; ... status affects vector


; * SIO 2, Chan A.  (MIDI Output Bus C)

	defb	sio2ac		; Control port address
	defb	9		; Byte count
;
	defb	00011000B	; Channel reset
;
	defb	14H		; Point to WR4
	defb	11000100B	; x64 clock, 1 stop bit
;
	defb	13H		; Point to WR3
	defb	11000000B	; 8 bit Rx, Rx disable
;
	defb	15H		; Point to WR5
	defb	01101000B	; 8 bit Tx, Tx enable
;
	defb	11H		; Point to WR1
	defb	00000010B	; Enable Tx ints, disable Rx & Ext ints.


; * SIO 2, Chan B.  (MIDI Output Bus D)

	defb	sio2bc		; Control port address
	defb	11		; Byte count
;
	defb	00011000B	; Channel reset
;
	defb	14H		; Point to WR4
	defb	11000100B	; x64 clock, 1 stop bit
;
	defb	13H		; Point to WR3
	defb	11000000B	; 8 bit Rx, Rx disable
;
	defb	15H		; Point to WR5
	defb	01101000B	; 8 bit Tx, Tx enable
;
	defb	12H		; Point to WR2
	defb	low (ivtab+10H)	; Interrupt vector (10H offset in vector table)
;
	defb	11H		; Point to WR1
	defb	00000110B	; Enable Tx ints, disable Rx & Ext ints, ...
				; ... status affects vector


; * CTC Channel 0 (Sync In)

	defb	ctc0		; Control port address
	defb	2		; Byte count
	defb 	C_DCR		; Dis ints, counter, reset
	defb	low (ivtab+20H)	; Interrupt vector (20H offset in vector table)


; *  CTC Channel 1 (Master Clock)

	defb	ctc1		; Control port address
	defb	1		; Byte count
	defb 	C_DTR		; Dis ints, timer/256, reset


; * CTC Channel 2 (Sync output scaling)

	defb	ctc2		; Control port address
	defb	1		; Byte count
	defb 	C_DCR		; Dis ints, counter, reset


; * CTC Channel 3 (Polling clock for keys & ancillary input)

	defb	ctc3		; Control port address
	defb	1		; Byte count
	defb 	C_DTR		; Dis ints, timer/256, reset


; * PIO Channel A (Encoder & CARTPRES signals)

	defb	pioac		; Control port address
	defb	5		; Byte count
;
	defb	low (ivtab+28H)	; Interrupt vector (28H offset in vector table)
	defb	11001111B	; Set mode 3
	defb	00000111B	; Bits 0 - 2 are input, others unused
	defb	10110111B	; Int ctl word - ints enabled
	defb	11111100B	; Mask - int ena on bits 0 & 1
				; !! NB !! Not on bit 3 (cartpres)


; * PIO Channel B (Ancillary signals)

	defb	piobc		; Control port address
	defb	3		; Byte count
;
	defb	11001111B	; Set mode 3
	defb	00011111B	; Bits 0 - 4 are input, 5 - 7 output
	defb	00000011B	; Int cntl word - ints disabled


; * End marker for periph init tables

	defb	0


;------------------------------------------------------------------------------
; Initialise tables
;
; This initialises the tables listed below.  All other tables get initialised
; elsewhere (eg range tables in setcnf) or don't require initialisation
; (eg hldtab).
;
;------------------------------------------------------------------------------

initabs	call	iniivt		; Init Interrupt Vector Table
	call	ini13ps		; Init 13 Process State Tables
	call	ini4mst		; Init 4 MIDI O/P State Tables
	call	inioldt		; Init oldtab to current key & anc state
 	ret


;------------------------------------------------------------------------------
; Initialise Interrupt Vector Table
;------------------------------------------------------------------------------

iniivt	ld	hl,defivt	; Default ivt in PROM
	ld	de,ivtab	; Destination in RAM
	ld	bc,ivtlen	; Byte count
	ldir
	ret


; * Default Vector Table
;   --------------------

; * SIO 1 ( Offset = 00H )

defivt	defw	txbint		; Tx interrupt, MIDI bus B
	defw	ignore		; Ignore external/status interrupts
	defw	ignore		; No Rx on this channel
	defw	ignore		; Ditto for error Rx
;
	defw	txaint		; Tx interrupt, MIDI bus A
	defw	ignore		; Ignore external/status interrupts
	defw	rxint		; MIDI Rx interrupt, all OK
	defw	rxeint		; 'Special Receive' (error) condition


; * SIO 2 ( Offset = 10H )

	defw	txdint		; Tx interrupt, MIDI bus D
	defw	ignore		; Ignore external/status interrupts
	defw	ignore		; No Rx on this channel
	defw	ignore		; Ditto for error Rx
;
	defw	txcint		; Tx interrupt, MIDI bus C
	defw	ignore		; Ignore external/status interrupts
	defw	ignore		; No Rx on this channel
	defw	ignore		; Ditto for error Rx


; * CTC ( Offset = 20H )

	defw	synint		; Sync input counter interrupt
	defw	mcint		; Master clock timer interrupt
	defw	ignore		; Chan 2 drives Sync O/P directly
	defw	polint		; Key & Ancillary polling interrupt


; * PIO ( Offset = 28H )

	defw	wcint		; Ch A : Wheel & CARTPRES interrupt
	defw	ignore		; Note: Chan B is polled only


; * Interrupt return point ( Offset = 2CH)

	defb	0FBH		; ei
	defw	04DEDH		; reti


ivtlen	equ	$-defivt


;------------------------------------------------------------------------------
; Init all 13 PSTs
;
; This inserts the PST number and LSB of qtab pointer into all PSTs.  All
; other initialisation is done by urk.
;
; /af, b, de, ix/
;------------------------------------------------------------------------------

ini13ps	xor	a		; Start numbering at 0
	ld	hl,.rtn
	jp	do13		; Do $rtn for all 13 procs
;
.rtn	ld	(ix+procno.),a
	push	af
	ld	e,a
	add	a,a		; x2
	add	a,e		; x3
	ld	e,low (qtab)		; LSB of start of qtab
	add	a,e
	ld	(ix+qptr.),a	; LSB of qtab pointer
	pop	af
	inc	a
	ret


;------------------------------------------------------------------------------
; Init all 4 MOB state tables
;
; /af, b, de, iy/
;------------------------------------------------------------------------------

ini4mst	ld	iy,mstabs
	ld	de,MSTLEN
	ld	a,high (mobufs)		; MSB of lowest MOB
	ld	b,4


; * Set freecount, TIS flag & pointers

.loop	ld	(iy+mobfre.),MOBLEN
	ld	(iy+tisfg.),1		; Set so that MOB is kicked on 1st Tx
;
	ld	(iy+mobadd.),0
	ld	(iy+mobrem.),0
	ld	(iy+mobadd.+1),a
	ld	(iy+mobrem.+1),a	; Point mobadd & mobrem at base of MOB
;
	inc	a			; Point to next MOB
	add	iy,de			; Point to next MST
	djnz	.loop


; * Put sio data & control addresses in MSTs

	ld	iy,mstabs
	ld	(iy+siod.),sio1ad
	ld	(iy+sioc.),sio1ac
;
	ld	iy,mstabs+8
	ld	(iy+siod.),sio1bd
	ld	(iy+sioc.),sio1bc
;
	ld	iy,mstabs+10H
	ld	(iy+siod.),sio2ad
	ld	(iy+sioc.),sio2ac
;
	ld	iy,mstabs+18H
	ld	(iy+siod.),sio2bd
	ld	(iy+sioc.),sio2bc
;
	ret


;------------------------------------------------------------------------------
; Init oldtab
;
; This inits oldtab to the current state of all keys & and ancillary inputs.
; Note that the anc entry is PRE inversion mask and always has the trig bit
; reset.
;
; /af, b, hl/
;------------------------------------------------------------------------------

inioldt:

; * Init 6 key bank entries

	ld	hl,oldtab
	ld	c,keybk0
	ld	b,6

;
.loop	in	a,(c)
	ld	(hl),a
	inc	hl
	inc	c
	inc	c		; Key banks addresses spaced by 2
	djnz	.loop


; * Init ancillary port entry

	in	a,(piobd)
	and	00000111B	; Mask out the Trig, O/P & unused bits
	ld	(hl),a
	ret


;------------------------------------------------------------------------------
; Initialise Buffers
;------------------------------------------------------------------------------

inibufs	call	iniib		; Init input buffer
	call	inipb		; Init perf buffer
	call	ini13nb		; Init all 13 Note buffers
	ret


;------------------------------------------------------------------------------
; Initialise (or re-initialise) Input Buffer
;
; This routine should be called at power-up and any time the input buffer is
; to be flushed.
; It is designed to be called at points where ints might be disabled, so it
; does a DI (for safety) but leaves the calling code to do the EI.
;
; /af, hl/
;------------------------------------------------------------------------------

iniib	di
;
	ld	hl,inbuf		; Start of input buffer
	ld	(ibadd),hl
	ld	(ibrem),hl		; Init pointers
;
	ld	a,IBLEN
	ld	(ibfre),a		; Init freespace count
	ret


;------------------------------------------------------------------------------
; Initialise (or re-initialise) Perf Buffer
;
; This routine should be called at power-up and any time the perf buffer is
; to be flushed.
; It is designed to be called at points where ints might be disabled, so it
; does a DI (for safety) but leaves the calling code to do the EI.
;
; /af, hl/
;------------------------------------------------------------------------------

inipb	di
;
	ld	hl,prfbuf		; Start of perf buffer
	ld	(pbadd),hl
	ld	(pbrem),hl		; Init pointers
;
	ld	a,PBLEN
	ld	(pbfre),a		; Init freespace count
	ret


;------------------------------------------------------------------------------
; Init all 13 Note Buffers
;
; This initialises all 13 NBs, setting up the link structure.
; Warning: Be very careful when calling this routine that all notes have been
; switched off or that a list has been kept of the currently-on notes.  (ie
; beware the dreaded MIDI drone!)
;
; /af, bc, de, hl, ix/
;------------------------------------------------------------------------------

ini13nb	ld	hl,ininb_p
	jp	do13		; Do ininb for all 13 procs


;------------------------------------------------------------------------------
; Init single NB
;
; In: 	ix pointing to base of PST
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

ininb_p:

; * Init pointers & variables

	ld	d,(ix+procno.)
	ld	e,0
	ld	hl,nfbufs
	add	hl,de
	ld	(ix+nbmsb.),h
;
	ld	(ix+nbfre.),NBIFRE
	ld	(ix+nbfrl.),0
	ld	(ix+nbfen.),NBIFEN
	ld	(ix+nbrem.),NBIREM
	ld	(ix+nbprv.),NBIREM


; * Set up links

	ld	b,20H
	ld	l,0
	ld	a,8
	ld	c,8
;
.loop	ld	(hl),a
	ld	l,a
	add	a,c
	djnz	.loop


; * Set up dummy event

	ld	l,NBIREM
	inc	l
	ld	(hl),0FFH
	inc	l
	ld	(hl),0FFH
	inc	l
	ld	(hl),0FFH
;
	ret


;------------------------------------------------------------------------------
; Init misc variables, pointers, ancillary, etc
;------------------------------------------------------------------------------

inimisc	ld	a,00001110B	; Set cursor image to line type
	ld	(crsima),a
;
	xor	a
	call	ancout		; Init the met & gate outputs + image
;
	call	clrtrig
	ret
