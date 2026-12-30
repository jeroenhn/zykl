;******************************************************************************
; MPS Source Code.  				Copyright ZYKLUS Ltd 1987
;******************************************************************************
;
; Module: PMISC
;
; PK misc routines (includes general-purpose hardware rtns & misc utilities)
;
;******************************************************************************
; PRK  22/5/87.  Module properly started
;******************************************************************************


; extern	vram, pstabs, mstabs, ivtab, intret, hldtab, oldtab, ontab
; extern	fltab, cytab, rngtab, roftab, lnbuf, nfbufs, inbuf, prfbuf
; extern	mobufs, evbufi, evbufg, evbufp, evbufr, evbufx, tnofbuf
; extern	strbuf, vars, modeno, mtabptr, ievlen, ievcnt, ibfre, ibadd
; extern	ibrem, icsf, iccnt, tc1, curtim, curtimb, moccnt, rqlev, rqcnt
; extern	btsiz, bsizcnt, mtocnt, flocnt, nbeats, btcnt
; extern	beepcnt, whsf, whcnt, whact, memima, ancoima, crsima
; extern	pbfre, pbadd, pbrem, nheld, grpno, ktrig, styp, realnfg
; extern	cnfptr, varslen, stktop
; extern	procno., pupfg., sqno., sqtyp., sospt., knote., rmode., dschn.
; extern	dsmst., velrat., plfg., state., uffg., nep., net., snep., snet.
; extern	ncp., tnote., nbmsb., nbfre., nbfrl., nbfen., nbprv., nbrem.
; extern	cptab., pit., pot.
; extern	mobfre., tisfg., mobadd., mobrem., siod., sioc.
; extern	sflcnt, cupfg, running

; extern	nvram, globlk, membnk, cksrce, icppqn, ocppqn, mocctl, dfmsk
; extern	ancpmsk, mtctl, perlen, globlen, verif, wrpkey, curtem
; extern	nxtem, curcnf, nxcnf, curprf, curtp, sixtab, pixtab, sqhdrs
; extern	pfhdrs, cnfigs, seqs
; extern	Ctp., Ctem., Crq., Crng., Cnam.

; extern	getibev

; global	chkcart, selinl, selcart, selbnk1, selbnk2, wrglob, wrsglob
; global	wren, wrenn, wrprot, ctrans
; global	setwhsf, ancout, clrtrig, poldis, cwdis, dwdis, clrdis
; global	disstr, dismes, cledon, cledfl, cledof, setcled, tpleds, alleds
; global	cursor_p, cursor_l, cursor_b, cursor_off, cursor_on
; global	swait, lwait, routev, nroutev, groutev
; global	sdiv, ldiv, bin2dec, ixpst, dischr
; global	sbeep, lbeep, cledofl, bjp, bcall
; global	hev_d, hev_b1c, hev_b1j, do12, do13, rstpu_p
; global	cdismes, wtenter, filz, filz3


;------------------------------------------------------------------------------
; Fill next 2/3 bytes with zeroes, moving hl forward by 3
;------------------------------------------------------------------------------

filz3	ld	(hl),0
filz	inc	hl
	ld	(hl),0		; IET = 0
	inc	hl
	ld	(hl),0		; NLT = 0
	inc	hl
	ret


;------------------------------------------------------------------------------
; Reset punch points for 1 proc
;
; These reset the pit & pot to the off state ( = FFxxxxH ).
;
; /N/
;------------------------------------------------------------------------------

rstpu_p	ld	(ix+pit.+2),0FFH
	ld	(ix+pot.+2),0FFH
	ret


;------------------------------------------------------------------------------
; Multiple process handlers
;
; These take the single-process routine pointed to by hl and execute it for
; 12 or 13 processes.
;
; In:	hl pointing to routine to execute for multiple processes
;
; Note:
;
; 1. Only the a, c & iy registers are passed unchanged to the embedded process.
; 2. The embedded routine must not alter ix.
;
; /af, b, de/
;------------------------------------------------------------------------------

do13	ld	b,13
	jr	do12.com
;
do12	ld	b,12
.com	push	ix
	ld	ix,pstabs
;
.loop	push	bc
	push	hl
	ld	de,.ret		; Addr (below) to return to after routine
	push	de
	jp	(hl)
;
.ret	pop	hl
	pop	bc
	ld	de,PSTLEN
	add	ix,de
	djnz	.loop
;
	pop	ix
	ret


;------------------------------------------------------------------------------
; General purpose code translator
;
; This takes as input a single byte code & a pointer to a translation table.
; It searches for the input code in the table & if found returns the
; corresponding code as output.  If not found it sets carry.
;
; In:	a	Input code
;	hl	Pointer to translation table.
;		First byte is length of table (no of entries).
;		Remainder of table is input & output codes alternately.
;
; Out:	a	Output code
;	Carry set if input code not found
;
; /af, b, hl/
;------------------------------------------------------------------------------

ctrans	ld	b,(hl)		; Get search count (no of entries)
	inc	hl

;
.loop	cp	(hl)
	jr	z,.found
	inc	hl
	inc	hl
	djnz	.loop		; Loop till found or count runs out


; * Input code not found

	scf
	ret


; * Input code found

.found	inc	hl
	ld	a,(hl)		; Get output code
	or	a		; NC return
	ret


;------------------------------------------------------------------------------
; General event router
;
; This event router looks at bit 6 of the first byte of the table to establish
; whether special Ckey event handlers are present.  It then jumps to routev or
; nroutev accordingly.
;
; Full table format:
;
; len/type: B	bits 0 - 5: Number of entries in discrete part of table
;		bit 6 = 1 if the table has no special Ckey handlers
;		bit 7 = 1 if table is "undescripted" (ie 3 byte entries)
;
; ........ If bit 6 reset then:
;
; ckeyp:    W	Pointer to special handler rtn for all Ctrl Key press
;		events.  Set to 0000H if no special handler.
; (descr:   B	Descriptor for ckeyp handler)
;
; ckeyr:    W 	Pointer to special handler rtn for all Ckey release
;		events.  Set to 0000H if no special handler.
; (descr:   B	Descriptor for ckeyr handler)
;
; ........ then 3 or 4 byte discrete blocks for rest of table:
;
; code :    B	Input code to search for
; hdlr:     W   Address of handler routine
; (descr:   B	Descriptor byte)
;
;
; When present the descriptors can have one of 4 values:
;
;	B1C  equ  0  ; Call to bank 1
;	B1J  equ  1  ; Jump to bank 1
;	B2C  equ  2  ; Call to bank 2
;	B2J  equ  3  ; Jump to bank 2
;
;
; In:	de pointing to event
;	hl pointing to router table
;
; Out:	C if not found, else NC and:
;	hl pointing to handler
;	b holding descriptor byte if descripted table
;
; /af, bc, hl/
;------------------------------------------------------------------------------

groutev	bit	6,(hl)
	jr	nz,nroutev	; If no special Ckey handlers, go to nroutev,

; ... if there are special Ckey handlers, drop thru to routev

;------------------------------------------------------------------------------
; Event router - version when special Ckey handlers are present
;
; /af, bc, hl/
;------------------------------------------------------------------------------

routev	push	de
	call	pmx1		; Compression subroutine: see below


; * Check for Ckey events (does fast bypass for most non-Ckey events)

	ld	a,c		; Get search char
	cp	CKEY_P
	jr	c,.nck		; If < CKEY_P, not a Ckey event
	cp	CKEY_R + 12
	jr	nc,.nck		; If >= CKEY_R + 12, not a Ckey event
;
	cp	CKEY_P + 12
	jr	c,fnd		; If < CKEY_P + 12, it's a Ckey press
	cp	CKEY_R
	jr	c,.nck		; If < CKEY_R, not a Ckey event


; * Here if it's a Ckey release event

	add	hl,de
	dec	hl
	jr	fnd


; * Here if not a Ckey event

.nck	add	hl,de
	add	hl,de
	dec	hl		; hl now pointing to first discrete entry
	jr	re20


;------------------------------------------------------------------------------
; Event router - "no Ckey handler" version
;
; This event router is similar to routev, but does not support special Ckey
; event handlers.  The table format is a length/type byte followed by 3 or
; 4 byte entries as above.
;
; /af, bc, hl/
;------------------------------------------------------------------------------

nroutev	push	de
	call	pmx1		; Compression subroutine: see below
	inc	hl
;
re20	ld	a,b
	or	a
	jr	z,nfnd		; If table length = 0, return "not found"
	ld	a,c		; Search char to c
;
.loop	cp	(hl)
	jr	z,fnd
	add	hl,de
	djnz	.loop


; * Not found

nfnd	pop	de
	scf
	ret


; * Found

fnd	inc	hl
	call	get3		; Get handler addr (hl) & descriptor byte (b)
;
; If address = 0, treat as not found
	ld	a,h
	or	l
	jr	z,nfnd		; If address = 0000H, treat as not found
;
	pop	de
	or	a
	ret


;-------------- LOCAL SUBROUTINE -----------------
; Compression subroutine
; Out: c is search char, b is table length, de is entry length (3 or 4)
; /af, b, de/

pmx1	ld	a,(de)
	ld	c,a		; Search char to c
;
	ld	a,(hl)		; Get table length/type byte
	ld	de,4		; Default entry length
	bit	7,a		; Descripted table?
	jr	z,.L10		; Jump if so
	ld	de,3		; If undescripted, entry length := 3
;
.L10	and	00111111B	; Reset top 2 bits
	ld	b,a		; True table length to b
	ret


;-------------- LOCAL SUBROUTINE -----------------
; * Get handler address (hl) & descriptor byte (b)
;   /b, de, hl/

get3	ld	e,(hl)
	inc	hl
	ld	d,(hl)
	inc	hl
	ld	b,(hl)		; Descriptor byte to b
	ex	de,hl
	ret


;------------------------------------------------------------------------------
; Event handler for descripted tables
;
; This uses groutev to pick up the address of the handler routine for an event,
; then uses the descriptor byte to do a banked jump or call to the routine.
;
; NB: This routine should always be CALLED.  If a jump is reqd, this handles
;     clearing of the return address.
;
; In:	de pointing to event
;	hl pointing to router table
;	c holding current bank (1 or 2).  If calling hev_d from bank 0, this
;	  simply forces a bank 1 or 2 selection on exit.  It can be ignored
;   	  if the exit bank is unimportant.
;
; Out:	C condition if event not found in router table
;
; /af, bc, hl/
;------------------------------------------------------------------------------

hev_d	push	bc
	bit	7,(hl)		; Check that table IS descripted type
	jr	nz,.nfnd	; If undescr. type, treat event as not found
;
	call	groutev
	jr	c,.nfnd		; Jump if not found


; * Here if event found in table

	ld	a,b
	pop	bc
	ld	b,a		; Handler descriptor now in b, current bnk in c
;
	bit	0,b		; CALL or JUMP?
	jr	z,.call
;
; JUMP
	pop	af		; Clear hev_gen ret addr from stack
	jr	bjp
;
; CALL
.call	call	bcall
	or	a		; NC return
	ret


; * Here if event not found in table (or wrong table type)

.nfnd	pop	bc
	scf
	ret


;------------------------------------------------------------------------------
; Event handler: Bank 1 call
;
; This event handler is used in the special case where all found events are to
; be handled by a bank 1 call.  NB: BANK 1 IS LEFT INVOKED ON RETURN.
;
; In:	de pointing to event
;	hl pointing to router table
;
; Out:	C condition if event not found in router table
;
;
; /af, bc, hl/
;------------------------------------------------------------------------------

hev_b1c	call	groutev
	ret	c
;
	call	selbnk1
	ld	bc,.ret
	push	bc		; Force return via this rtn
	jp	(hl)		; Go handle event


; * Here on return from handler

.ret	or	a		; NC condition
	ret


;------------------------------------------------------------------------------
; Event handler: Bank 1 jump
;
; This event handler is used in the special case where all found events are to
; be handled by a bank 1 jump.  NB: THIS ROUTINE SHOULD ALWAYS BE CALLED.
;
; In:	de pointing to event
;	hl pointing to router table
;
; /af, bc, hl/
;------------------------------------------------------------------------------

hev_b1j	call	groutev
	ret	c
;
	call	selbnk1
	pop	af		; Clear return address
	jp	(hl)		; Go handle event


;------------------------------------------------------------------------------
; Bank jumper
;
; This is used to jump to a routine when a bank switch is (or may be) required.
;
; NB: bjp itself must be jumped to, not called
;
; In:	hl holding address of routine to jump to
;	b holding bank to jump to (1 or 2)
;
;  /bc/ (Going to routine)
;------------------------------------------------------------------------------

bjp	bit	1,b		; Which bank to go to?
	jr	nz,.L2		; Jump if bank 2
;
	call	selbnk1
	jp	(hl)
;
.L2	call	selbnk2
	jp	(hl)


;------------------------------------------------------------------------------
; Bank caller
;
; This is used to call a routine when a bank switch is (or may be) required.
;
; NB: bcall itself must be called, not jumped to
;
; In:	hl holding address of routine to jump to
;	b holding bank to call (1 or 2)
;	c holding bank number to return to - ie current bank (1 or 2)
;
;  /bc/ (Going to AND from routine)
;------------------------------------------------------------------------------

bcall	push	bc		; Keep return bank (c)
	bit	1,b		; Which bank are we going to?
	jr	nz,.L2		; Jump if bank 2
;
	call	selbnk1
	jr	.go
;
.L2	call	selbnk2
;
.go	ld	bc,.ret		; Come back to second part of bcall on return
	push	bc		;   from routine
	jp	(hl)


; * Second part: here on return from the called routine

.ret	pop	bc		; Recover the bank no to return to (c)
	bit	1,c
	jr	nz,.r2		; Jump if returning to bank 2
;
	call	selbnk1
	ret
;
.r2	call	selbnk2
	ret


;------------------------------------------------------------------------------
; Select PROM bank 1
;
; On exit this routine has no effect on NVRAM bank selection or write enabling.
;
; /N/ 						*** DI removed 2/9/87 ***
;------------------------------------------------------------------------------

selbnk1	push	af
;
	ld	a,(memima)	; Image of memcon port
	and	11111011B	; Select bank 1
	call	outmem		; Output to memcon & update memima
;
	pop	af
	ret


;------------------------------------------------------------------------------
; Select PROM bank 2
;
; On exit this routine has no effect on NVRAM bank selection or write enabling.
;
; /N/ 						*** DI removed 2/9/87 ***
;------------------------------------------------------------------------------

selbnk2	push	af
;
	ld	a,(memima)	; Image of memcon port
	or	00000100B	; Select bank 2
	call	outmem		; Output to memcon & update memima
;
	pop	af
	ret


;------------------------------------------------------------------------------
; Check that a cartridge is present
;
; Out: NC if cart present, C if not
;
; 						*** DI removed 2/9/87 ***
;------------------------------------------------------------------------------

chkcart	in	a,(pioad)
	bit	2,a		; CARTPRES' line
	jr	nz,.abs		; If high, cart is absent
;
	or	a		; Cart present: NC state
	ret
;
.abs	scf			; Cart absent: C state
	ret


;------------------------------------------------------------------------------
; Select internal NVRAM bank, updating membnk
;
; As membnk is a global variable it gets updated in internal & cart memory.
; On exit this routine has no effect on PROM bank selection or write enabling.
;
; Ints: DI only
;
; /N/
;------------------------------------------------------------------------------

selinl	di
	push	af
	push	hl
;
	ld	hl,membnk
	xor	a		; membnk = 0 for internal
	call	wrglob		; Update it in int & cart
;
	ld	a,(memima)	; Image of memcon port
	res	1,a		; Select internal
	call	outmem		; Output to memcon & update memima
;
	ld	a,(ontab+3)	; Get LED on table entry
	set	crt#,a		; Switch off cart LED
	ld	(ontab+3),a
	out	(ledbk3),a
;
	pop	hl
	pop	af
	ret


;------------------------------------------------------------------------------
; Select cartridge NVRAM bank, updating membnk
;
; Before calling this routine a check for the presence of a cartridge should
; have been done - no check is done here!
;
; As membnk is a global variable it gets updated in internal & cart memory.
; On exit this routine has no effect on PROM bank selection or write enabling.
;
; Ints: DI only
;
; /N/
;------------------------------------------------------------------------------

selcart	di
	push	af
	push	hl
;
	ld	hl,membnk
	ld	a,1		; membnk = 1 for cart
	call	wrglob		; Update it in int & cart
;
	ld	a,(memima)	; Image of memcon port
	set	1,a		; Select cart
	call	outmem		; Output to memcon & update memima
;
	ld	a,(ontab+3)	; Get LED on table entry
	res	crt#,a		; Switch on cart LED
	ld	(ontab+3),a
	out	(ledbk3),a
;
	pop	hl
	pop	af
	ret


;------------------------------------------------------------------------------
; Write a byte to global block
;
; By definition the global block is an area in NVRAM which should be
; identically maintained in internal & cart memory.  This routine updates
; both banks and should be used for all writes to the global block.
; The entry state of the memcon port is restored on exit using memima.
; Note that this ignores the state of wrpkey: writing to the global block is
; allowed even when NVRAM is write-protected.
;
; In:	a	Value to write
;	hl	Address to write to
;
; Ints:	DI only
;
; /f/
;------------------------------------------------------------------------------

wrglob	di			; Ensure an int doesn't read wrong bank
	push	bc
	ld	b,a
;
	ld	a,(memima)	; Image of memcon port
	or	00000011B	; Select cart, write-enabled
	out	(memcon),a
	ld	(hl),b		; Write byte to cart memory
;
	res	1,a		; Select internal, write-enabled
	out	(memcon),a
	ld	(hl),b
;
	ld	a,(memima)
	out	(memcon),a	; Restore entry state of memcon port
	ld	a,b		; Restore a reg.
	pop	bc
	ret


;------------------------------------------------------------------------------
; Write a byte to semi-global block
;
; The semi-global block is an area in NVRAM which applies to all seqs/configs/
; perfs, but may be different in int & cart memory.  This routine ensures that
; a controlled write is done & that the state of the memcon port is restored
; on exit using memima.
; Note that this ignores the state of wrpkey: writing to the semi-global block
; is allowed even when NVRAM is write-protected.
;
; In	a	Value to write
;	hl	Address to write to
;
; /f/ 						*** DI removed 2/9/87 ***
;------------------------------------------------------------------------------

wrsglob	push	bc
	ld	b,a
;
	ld	a,(memima)	; Image of memcon port
	or	00000001B	; Write-enable current bank
	out	(memcon),a
	ld	(hl),b		; Write byte to current bank
;
	ld	a,(memima)
	out	(memcon),a	; Restore entry state of memcon port
	ld	a,b		; Restore a reg.
	pop	bc
	ret


;------------------------------------------------------------------------------
; Write-enable NVRAM
;
; This enables the write line to the current NVRAM bank (internal or cart) and
; updates the image of the memcon port (memima).
;
; If NVRAM is write-protected, this displays an error message & returns a C
; state without enabling write.
;
; Out:	C set if NVRAM write-protected
;
; /f, bc, de, hl/ if write-protected, else /f/      *** DI removed 2/9/87 ***
;------------------------------------------------------------------------------

wren	push	af
;
	ld	a,(wrpkey)
	or	a		; Write-protected?
	jr	nz,.wp		; Jump if so
;
	call	wrenn		; Do write-enable
	pop	af
	or	a		; NC condition
	ret


; * Here if write-protected

.wp	call	lbeep
	ld	hl,.wpmes	; "Memory write-protected"
	call	cdismes
;
	call	wtenter		; Wait for ENTER key press
	call	clrdis		; Clear display again
;
	pop	af
	scf
	ret


; * Message line 1

.wpmes	defb	DLIN1		; Cursor pos'n - line 1
	defb	.len
	defb	"Memory is write protected"
.len	equ	$ - .wpmes - 2


;------------------------------------------------------------------------------
; Write-enable NVRAM without write-protect check
; /N/
;------------------------------------------------------------------------------

wrenn	push	af
;
	ld	a,(memima)
	set	0,a		; Enable write bit
	call	outmem		; Output to memcon & update memima
;
	pop	af
	ret


;------------------------------------------------------------------------------
; Write-protect NVRAM
;
; This disables the write line to the current NVRAM bank (internal or cart) and
; updates the image of the memcon port.
;
; /N/ 						*** DI removed 2/9/87 ***
;------------------------------------------------------------------------------

wrprot	push	af
;
	ld	a,(memima)
	res	0,a		; Disable write bit
	call	outmem		; Output to memcon & update memima
;
	pop	af
	ret


;------------------------------------------------------------------------------
; Compression subroutine
;------------------------------------------------------------------------------

; * Output to memcon & update memima

outmem	out	(memcon),a
	ld	(memima),a
	ret


;------------------------------------------------------------------------------
; Wait for ENTER key press
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

wtenter	call	getibev
	jr	c,wtenter	; Loop till some event available
;
	ld	a,(evbufg)
	cp	ENT_P		; Is event an ENTER press?
	jr	nz,wtenter	; Loop if not
;
	ret


;------------------------------------------------------------------------------
; Set wheel scaling factor
;
; This sets the wheel scaling factor (whsf) to the supplied value and
; initialises the pulse countdown (whcnt).   The wheel produces 50 pulses per
; rev, so a scaling factor of 5 (for example) would result in 10 'significant
; pulses' per rev.
;
; In:	a	Scaling factor ( 1 - 255 )
;
; /N/
;------------------------------------------------------------------------------

setwhsf	ld	(whsf),a
	ld	(whcnt),a
	ret


;------------------------------------------------------------------------------
; Ancillary outputter routine
;
; This is used for outputting gate & metronome events to the ancillary port.
; It updates the ancillary output image & applies polarity inversion as reqd.
; Note that trigger clear is always set high by this routine.
;
; Calling sequence example:	ld	a,(ancoima)
;				set	gat#,a		; Gate ON
;				call	ancout
;
; In:	a	New value to output (pre-inversion)
;
; /af, b, hl/					*** DI removed 2/9/87 ***
;------------------------------------------------------------------------------

ancout	ld	(ancoima),a	; Update ancillary output image (pre-inversion)
	ld	hl,ancpmsk	; Ancillary polarity mask
	xor	(hl)		; Apply mask to invert other bits as reqd
	and	11100000B	; Only bits 5-7 are O/P so mask out others
	set 	trc#,a		; Ensure trigger clear is high
	out	(piobd),a	; Output new value
	ret


;------------------------------------------------------------------------------
; Clear trigger latch
;
; This clears the H/W trigger latch by glitching the trigger-clear signal low.
; It does not affect the anc O/P image (ancoima).
;
; /N/						*** DI removed 2/9/87 ***
;------------------------------------------------------------------------------

clrtrig	push	af
	push	bc
;
	ld	a,(ancpmsk)
	ld	b,a
	ld	a,(ancoima)	; Ancillary O/P image (pre polarity mask)
	xor	b		; Apply O/P pol mask
;
	res	trc#,a		; Trigger Clear to low
	out	(piobd),a
	set	trc#,a		; Trigger Clear back to high (default state)
	out	(piobd),a
;
	pop	bc
	pop	af
	ret


;------------------------------------------------------------------------------
; Short beep routine
;
; This switches on the buzzer for a period equal to SBEEP x 16.4 mS.
; The switch off is handled by the poller interrupt (polint).
;
; /N/
;------------------------------------------------------------------------------

sbeep	push	af
	xor	a
	out	(buzzer),a	; Bit 0 low switches on buzzer
;
	ld	a,SBEEP
	ld	(beepcnt),a	; Start down-count
;
	pop	af
	ret


;------------------------------------------------------------------------------
; Long beep routine
;
; This switches on the buzzer for a period equal to LBEEP x 16.4 mS.
; The switch off is handled by the poller interrupt (polint).
;
; /N/
;------------------------------------------------------------------------------

lbeep	push	af
	xor	a
	out	(buzzer),a	; Bit 0 low switches on buzzer
;
	ld	a,LBEEP
	ld	(beepcnt),a	; Start down-count
;
	pop	af
	ret


;------------------------------------------------------------------------------
; Poll display till not busy
; /f/
;------------------------------------------------------------------------------

poldis	push	bc
;
.L10	ld	c,dis_c
	in	b,(c)
	bit	7,b		; Busy ?
	jr	nz,.L10		; Loop till it isn't
;
	pop	bc
	ret


;------------------------------------------------------------------------------
; Write byte to display control port
; In:	 a  Byte to write
; /f/
;------------------------------------------------------------------------------

cursor_p:			; This is also entry point for Graham's
				;   cursor-position routine

cwdis	call	poldis
	out	(dis_c),a
	ret


;------------------------------------------------------------------------------
; Write byte to display data port
; In:	 a  Byte to write
; /f/
;------------------------------------------------------------------------------

dwdis	call	poldis
	out	(dis_d),a
	ret


;------------------------------------------------------------------------------
; Clear display
; /f/
;------------------------------------------------------------------------------

clrdis	push	af
	ld	a,1		; Clear command
	call	cwdis
	pop	af
	ret


;------------------------------------------------------------------------------
; Character display routine.
;
; This displays a single char at the specified cursor pos'n
;
; In:	a   Cursor Position: line 1 is 80H - A7H
;			     line 2 is C0H - E7H
;	c   Character
;
; /af/
;------------------------------------------------------------------------------

dischr	call	cwdis		; Position cursor
	ld	a,c
	call	dwdis		; Write char to display
	ret


;------------------------------------------------------------------------------
; String display routine.
;
; The string format consists of a cursor pos'n, a char count and the string
; itself.  This routine requires the cursor pos'n & char count to be passed
; in registers.
;
; In:	a   Cursor Position: line 1 is 80H - A7H
;			     line 2 is C0H - E7H
;			     If a = 0, previous pos'n cursor position used
;	b   Char Count
;	hl  Pointer to string
;
; /af, b, hl/
;------------------------------------------------------------------------------

disstr	or	a
	call	nz,cwdis		; Position cursor
;
.L10	ld	a,(hl)
	call	dwdis
	inc	hl
	djnz	.L10
	ret


;------------------------------------------------------------------------------
; Message display routines.
;
; These are similar to disstr but expect the string as a complete message with
; the cursor pos'n & char count included.  The pos'n & count reside in memory
; preceding the string itself.
;
; In:	hl  Pointer to complete message: 1 byte:   Cursor pos'n
;					 1 byte:   Char count
;					 n bytes:  String
;
; /af, b, hl/
;------------------------------------------------------------------------------

; * New entry point 10/11/87: Clear display & display message

cdismes	call	clrdis		; ... drop through


; * Normal entry point

dismes	ld	a,(hl)		; Get cursor pos'n
	inc	hl
	ld	b,(hl)		; Get byte count
	inc	hl
	call	disstr
	ret


;------------------------------------------------------------------------------
; Dedicated display routines
;
; /af/
;------------------------------------------------------------------------------

; * 'Switch on line cursor' - this is actually cursor on, blink off

cursor_l	ld	a,00001110B	; Display on, cursor on, blink off
		ld	(crsima),a	; Update cursor image
		jr	cwdis


; * 'Switch on block cursor' - this is actually cursor off, blink on

cursor_b	ld	a,00001101B	; Display on, cursor off, blink on
		ld	(crsima),a	; Update cursor image
		jr	cwdis


; * 'Switch off cursor' - this is actually cursor and blink off

cursor_off	ld	a,00001100B	; Display on, cursor off, blink off
		jr	cwdis


; * Switch on cursor - use previous cursor type

cursor_on	ld	a,(crsima)
		jr	cwdis


;------------------------------------------------------------------------------
; Switch a Control Key LED on
;
; In:	a	Process number, 0 - 11
;
; /af, bc, hl/
;------------------------------------------------------------------------------

cledon	cp	12
	ret	nc		; No action if procno > 11
;
	cp	8
	jr	nc,.hi		; Jump if high bank
;
	ld	hl,ontab
	ld	c,ledbk0
	inc	a
	jr	.L20
;
.hi	ld	hl,ontab+1
	ld	c,ledbk1
	sub	7
;
.L20	ld	b,a		; b is shift count
	ld	a,7FH		; Bit 7 low ( = on )
;
.loop	rlca			; Shift the on bit as reqd
	djnz	.loop
;
	and	(hl)		; Negative-OR with leds on already
	ld	(hl),a		; Update ontab entry
	out	(c),a		; Output to leds
	ret


;------------------------------------------------------------------------------
; Switch a Control Key LED to flash
;
; Note: This assumes that the current led state is off.  If it might be on,
;	call cledofl instead.
;
; In:	a	Process number, 0 - 11
;
; /af, b, hl/
;------------------------------------------------------------------------------

cledfl	cp	12
	ret	nc		; No action if procno > 11
;
	cp	8
	jr	nc,.hi		; Jump if high bank
;
	ld	hl,fltab
	inc	a
	jr	.L20
;
.hi	ld	hl,fltab+1
	sub	7
;
.L20	ld	b,a		; b is shift count
	ld	a,7FH		; Bit 7 low ( = flash )
;
.L30	rlca			; Shift the flash bit as reqd
	djnz	.L30
;
	and	(hl)		; Negative-OR with leds flashing already
	ld	(hl),a		; Update fltab entry
	ret


;------------------------------------------------------------------------------
; Switch a Control Key LED off
;
; In:	a	Process number, 0 - 11
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

cledof	cp	12
	ret	nc		; No action if procno > 11
;
	cp	8
	jr	nc,.hi
;
	ld	de,ontab
	ld	hl,fltab
	ld	c,ledbk0
	inc	a
	jr	.L20
;
.hi	ld	de,ontab+1
	ld	hl,fltab+1
	ld	c,ledbk1
	sub	7
;
.L20	ld	b,a		; b is shift count
	ld	a,80H		; Bit 7 high ( = off )
;
.L30	rlca			; Shift the off bit as reqd
	djnz	.L30
;
	ld	b,a
	or	(hl)		; Negative-AND with flash table entry
	ld	(hl),a		; Update flash table
;
	ld	a,(de)
	or	b		; Negative-AND with on table entry
	ld	(de),a		; Update on table entry
;
	out	(c),a		; Output to leds (Note: any flashing are
				;   switched off here)
	ret


;------------------------------------------------------------------------------
; Switch a Control Key LED off then flash
;
; Note: This is used to change a LED state from ON to flash.
;
; In:	a	Process number, 0 - 11
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

cledofl push	af
	call	cledof
	pop	af
	call	cledfl
	ret


;------------------------------------------------------------------------------
; Set Control Key LED for current state
;
; This uses ix+plfg and ix+state to set the LED for the current process to
; on, flashing or off.
;
; In:	ix pointing to base of current PST
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

setcled	ld	a,(ix+state.)
	or	a		; Process active ?
	jr	z,.L20		; Jump if not
;
	ld	a,(ix+procno.)
	call	cledon		; Process IS active, so switch led on
	ret
;
.L20	ld	a,(ix+procno.)
	call	cledof		; Process NOT active, so first switch led off
	bit	0,(ix+plfg.)	; Is process pending ?
	ret	z		; Return if not
;
	ld	a,(ix+procno.)
	call	cledfl		; Process is pending, so set led to flash
	ret


;------------------------------------------------------------------------------
; Set all 12 Control Key LEDs for current states
;
; This calls setcled (see above) for procs 0 - 11.
;
; /af, bc, de, hl, ix/
;------------------------------------------------------------------------------

setcl_m	ld	hl,setcled
	jp	do12


;------------------------------------------------------------------------------
; Set Trigger Profile LEDs
;
; This routine makes the TP LEDs conform to curtp.
;
; /af, b/
;------------------------------------------------------------------------------

tpleds:

; * Low TP byte

	ld	a,(curtp)
	cpl			; TP bits are 1 for active, LEDs are 0
	ld	(ontab+2),a
	out	(ledbk2),a


; * High TP byte - must preserve state of Cart, R/S & Perf LEDs

	ld	a,(ontab+3)
	or	00011111B	; Mask off TP bits & preserve top 3 bits
	ld	b,a
;
	ld	a,(curtp+1)
	cpl
	or	11100000B	; Mask off top 3 bits
	and	b		; Merge TP bits with top 3
;
	ld	(ontab+3),a
	out	(ledbk3),a
	ret


;------------------------------------------------------------------------------
; Set all LEDs for current state
;
; /af, bc, de, hl, ix/
;------------------------------------------------------------------------------

alleds:

; * Switch off all LEDs & put all ontab/fltab entries to off

	ld	a,0FFH
	out	(ledbk0),a
	out	(ledbk1),a
	out	(ledbk2),a
	out	(ledbk3),a
;
	ld	hl,ontab
	ld	b,8		; 8 entries in ontab + fltab
;
.off	ld	(hl),a
	inc	hl
	djnz	.off


; * Set Cart, R/S & Perf LEDs

	ld	a,(membnk)	; 0 = inl,  1 = cart
	cpl			; Invert: Low if cart, other bits high
	ld	b,a
;
	ld	a,(modeno)	; Pick up Perf & R/S state from modeno
	cpl			; Invert: Low if active
	rrca			; R/S bit out to carry
	rl	b		; Merge: Cart & R/S bits
;
	rrca
	rrca			; Perf bit out to carry
	rl	b		; Merge: Cart, R/S & Perf in bits 2 - 0
;
	ld	a,b
	rrca
	rrca
	rrca			; Cart, R/S & Perf in bits 7 - 5
;
	ld	(ontab+3),a
	out	(ledbk3),a


; * Set R/E or Play LED, and all Ckey LEDs

	ld	a,7FH		; Value for Play LED on
;
	ld	hl,modeno
	bit	1,(hl)		; Is it a Play mode?
	jr	z,.L20		; Jump if so
;
	rrca			; Shift for R/E on, Play off
;
.L20	ld	(ontab+1),a
	out	(ledbk1),a


; * Set Ckey, TP, and Tempo or Config LEDs unless its SR or RR mode

	ld	a,(modeno)
	bit	1,a
	jr	z,.L40		; Jump if not a record mode
	bit	2,a
	ret	z		; Return only if SR or RR
;
.L40	call	setcl_m		; Set 12 Ckey LEDs according to proc states
	call	tpleds		; Set TP LEDs to conform with curtp
;
	ld	hl,fltab+1
	res	tem#,(hl)	; Default: set tempo LED to flash
	ld	a,(whact)	; Wheel assignment: 0 = tempo, 1 = config
	or	a
	ret	z		; Finished if assignment is tempo
;
	set	tem#,(hl)
	res	cnf#,(hl)	; Set cnf to flash
	ret


;------------------------------------------------------------------------------
; Short wait routine
; In:	b   Time in units of appr 250 uS  (Max appr = 64 mS)
; /f/
;------------------------------------------------------------------------------

swait	push	bc
.L10	ld	c,62		;
.L20	dec	c		; Note: Inner loop is 16 t states = 4 uS
	jr	nz,.L20
	djnz	.L10
	pop	bc
	ret


;------------------------------------------------------------------------------
; Long wait routine
; In:	b   Time in units of appr 50 mS  (Max appr = 13 S)
; /f/
;------------------------------------------------------------------------------

lwait	push	bc
	push	hl
.L10	ld	hl,7692
.L20	dec	hl		; Note: Inner loop is 26 t states = 6.5 uS
	ld	a,h
	or	l
	jr	nz,.L20
	djnz	.L10
	pop	hl
	pop	bc
	ret


;------------------------------------------------------------------------------
; Short divide (15/8 bit)
;
; NB: This can only be used when the quotient will be 8-bit.   Also, if the
;     divisor is >80H this does an approx divide (1 bit of precision lost).
;
; In:	d	8-bit divisor
;	hl	15-bit dividend
;
; Out:	l	8-bit quotient (Rounded up if reqd)
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

sdiv	ld	c,0
	bit	7,d
	jr	z,.L5
	srl	d		; If divisor >= 80H, divide it by 2 ...
	inc	c		; ... and flag this in c
;
.L5	ld	e,0
	ld	b,8		; Loop count


; * Main divide loop

.loop	add	hl,hl
	or	a
	sbc	hl,de		; (hl is always even here)
	jr	c,.L20
	inc	l
	djnz	.loop
	jr	.L80
;
.L20	add	hl,de
	djnz	.loop


; * Handle remainder: round up if reqd

.L80	ld	a,d
	srl	a
	cp	h		; Divisor/2 - remainder
	jr	nc,.L90
	inc	l		; If rem > div/2, round up the quotient


; * Handle divisor > 80H case

.L90	bit	0,c		; Was divisor >= 80H?
	ret	z		; Return if not
	srl	l		; If so, divide quotient by 2
	ret


;------------------------------------------------------------------------------
; 'Long' divide: 24/15 bit
;
; NB: This can only be used when the quotient will be 16-bit.
;
; In:	bc	15-bit divisor
;	lde	24-bit dividend
;
; Out:	de	Quotient (16-bit)
;	hl	Remainder
;
; /af, de, hl/
;------------------------------------------------------------------------------

ldiv	ld	h,0		; 32-bit dividend now in hlde
	ld	a,10H		; 16 iterations
;
.loop	add	hl,hl
	ex	de,hl
	add	hl,hl
	ex	de,hl		; 32-bit dividend now shifted left
	jr	nc,.L10
	inc	l		; Carry from de to hl (l is always even here)
;
.L10	or	a		; Reset carry
	sbc	hl,bc		; Subtract divisor
	inc	e		; Set lowest quotient bit (e always even here)
	jr	nc,.nx		; Jump if no carry in subtract
;
	dec	e		; Reset lowest quotient bit
	add	hl,bc		; There was carry in subtract, so restore hl
;
.nx	dec	a
	jr	nz,.loop
;
	ret


;------------------------------------------------------------------------------
; 8 bit binary to ASCII decimal conversion
;
; For numbers less than 100 this replaces the hundreds digit with a space.
; The tens digit is always displayed - as a zero in the equivalent case.
;
; In:	a	Binary number
;	hl	Pointer to 3 byte free buffer
;
; Out:	hl	Pointer to top (LS) digit of 3 byte ASCII result
;
; /af, bc, hl/
;------------------------------------------------------------------------------

bin2dec:

; * Handle hundreds digit explicitly

	ld	c,100
	ld	(hl)," "
	sub	c
	jr	c,.L10
	ld	(hl),"1"
	sub	c
	jr	c,.L10
	ld	(hl),"2"
	sub	c


; * Tens digit

.L10	add	a,c		; Add 100 to restore +ve value
	ld	c,10
	ld	b,"0"-1		; Start 1 less than ASCII 0
;
.L20	inc	b
	sub	c
	jr	nc,.L20
;
	add	a,c		; Add 10 to restore +ve value
	inc	hl
	ld	(hl),b		; Store 2nd digit


; * Units digit

	add	a,"0"		; Offset units from ASCII 0
	inc	hl
	ld	(hl),a
	ret


;------------------------------------------------------------------------------
; Point ix at base of PST
;
; In:	a	Process No, 0 - 12
;
; Out:	ix pointing to base of PST
;
; /af, bc, ix/
;------------------------------------------------------------------------------

ixpst	ld	ix,pstabs	; Base of all PSTs
	rrca
	ld	c,a
	and	7
	ld	b,a
;
	ld	a,c
	and	80H
	ld	c,a
;
	add	ix,bc
	ret
