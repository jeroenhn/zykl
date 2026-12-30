;******************************************************************************
; MPS Source Code.  				Copyright ZYKLUS Ltd 1987
;******************************************************************************
;
; Module: PMISC2
;
; PK misc routines for PROM bank 2
;
;******************************************************************************
; PRK  10/11/87.  Module properly started
;******************************************************************************


CURBNK	=	2


; extern	evbufg, mstd
; extern	sxbuf, sxfg, sxcnt, sxbuf, sxredy, sxchn
; extern	timout, csum, pakno, blkadr, badblks
; extern	nheld, evbufx, hldtab
; extern	plfg., state.

; extern	nvram, inchn

; extern	getibev, putmob, putmob1, clrdis, dismes, cdismes
; extern	wren, wrprot, lbeep, ixpst, setcled, do12, putmobe
; extern	vernum, disstr, defdis

; extern	cartnp, fkill_m, addhld, hldof_p, dwent		; !BANK!

; global	midump, miload
; global	cg0, cg1, cg2
; global	tun_ini, tun_ckp, tun_non, tun_kill
; global	info


;**********************  SECTION 1: DUMP/LOAD ROUTINES  ***********************

;------------------------------------------------------------------------------
; Top level dump routine
;------------------------------------------------------------------------------

midump	call	inisx		; Init sysex control variables
	call	dmes1		; "Waiting for dump request" etc
;
	call	wtsdump		; Wait to start dump (dump request or ENTER)
	ret	c		; Abort dump if PLAY pressed
	call	dmes4		; Else display "Dump in progress"


; * Send header & get reply

.hdr	call	txhdr		; Transmit dump header
;
	ld	a,T_2S		; Set 2 second timeout
	call	getrply
	ret	c		; Abort dump if PLAY pressed
;
	or	a		; Reply code = 0 (ACK or timeout)?
	jr	z,.paks		; Jump if so - start sending packets
	cp	NAK
	jr	z,.hdr		; If reply is NAK, loop to send dump hdr again
;
; Only other reply code is CANCEL so display message & return
	jp	dmes2		; "Dump aborted" message, then re-boot


; * Send packets

.paks	xor	a
	ld	(pakno),a	; Packet number (cycles 0 - 127)
	ld	hl,nvram
	ld	(blkadr),hl	; First block: base of NVRAM
;
.loop	call	txpak		; Transmit 1 packet
;
	ld	a,T_66mS	; Set 66 mS timeout 41mS Tx + 20mS wait
	call	getrply
	ret	c		; Abort dump if PLAY pressed
;
	or	a		; Reply code = 0 (ACK or timeout)?
	jr	z,.nx		; Jump if so
	cp	NAK
	jr	z,.loop		; If reply is NAK, loop to send same pak again
;
; Only other reply code is CANCEL so display message & return
	jp	dmes2		; "Dump aborted" message, then re-boot
;
; Next packet & NVRAM block
.nx	call	bumppb		; Bump pakno & blkadr
	jr	nc,.loop	; Keep looping till wrap past FFFFH


; * Here when dump finished

	jp	dmes3		; "Dump completed", then re-boot


;------------------------------------------------------------------------------
; Top level load routine
;------------------------------------------------------------------------------

miload	call	inisx		; Init sysex control variables
	call	lmes1		; "Ready for load" etc
;
	call	wtsload		; Wait to start load (valid header rcvd)
	ret	c		; Abort load if PLAY pressed
	call	lmes4		; Else display "Load in progress"


; * Set up to start receiving packets

	xor	a
	ld	(badblks),a	; Bad NVRAM blocks count
	ld	(pakno),a	; Packet number (cycles 0 - 127)
	ld	hl,nvram
	ld	(blkadr),hl	; First block: base of NVRAM
;
	call	wren		; Write-enable NVRAM
	ret	c		; Return if write-protected


; * Packet receive loop

.loop	call	wtpak		; Wait till packet rcvd on valid channel
	jp	c,0000H		; Re-boot if PLAY pressed
;
.sav	call	getpak		; Transfer pak to NVRAM & reply ACK or NAK
	ld	a,(blkadr+1)	; Upper byte of block address
	and	10000000B	; Bit 7 set (ie wrapped past FFFFH) ?
	jr	nz,.loop	; Loop till wrapped


; * Here when load finished

	call	wrprot		; Write-protect NVRAM
	ld	a,(badblks)
	or	a		; Any bad NVRAM blocks?
	jp	z,lmes3		; "Load completed...", then re-boot
	jp	lmes5		; "WARNING: Errors ... ", then re-boot


;------------------------------------------------------------------------------
; Bump pakno (+ 1) & blkadr (+ BLKLEN)
;
; Out:	C condition if blkadr wraps past FFFFH
;
; /af, de, hl/
;------------------------------------------------------------------------------

bumppb	ld	a,(pakno)
	inc	a
	and	01111111B	; Reset bit 7 to cycle 0 - 127
	ld	(pakno),a
;
	ld	hl,(blkadr)
	ld	de,BLKLEN	; Length of NVRAM block in bytes
	add	hl,de		; Move up to next block
	ld	(blkadr),hl
	ret


;------------------------------------------------------------------------------
; Init sysex variables for dump/load
;------------------------------------------------------------------------------

inisx	di
	xor	a
	ld	(sxcnt),a	; Sysex buffer count
	ld	(sxredy),a	; No sysex message ready
;
	ld	a,1
	ld	(sxfg),a	; Enable sysex receive
;
	ld	a,COMCHN	; Default sysex channel is common channel
	ld	(sxchn),a
;
	ei
	ret


;------------------------------------------------------------------------------
; Wait to start dump (Dump req rcvd or ENTER pressed)
;
; Out:	NC if all clear to proceed
;	C if dump cancelled by pressing PLAY key
;------------------------------------------------------------------------------

wtsdump	ld	a,(sxredy)
	or	a		; Sysex message ready?
	jr	z,.L40		; Jump if not


; * Here if sysex message rcvd: check it out

	ld	de,dpreq@	; Dump request string
	call	cmpmes		; Compare with rcvd message
	jr	c,.L40		; Jump if invalid channel
	ret	z		; NC return if valid dump request


; * Check input buffer for key presses

.L40	call	tstkys		; Test for PLAY or ENTER press
	ret	c		; C return if PLAY press
	ret	z		; NC return if ENTER press
	jr	wtsdump		; Loop back if neither


;------------------------------------------------------------------------------
; Wait to start load
;
; Control remains in this routine until either a valid header is received or
; the load is aborted by pressing PLAY.  Dump requests can be sent repeatedly
; by pressing ENTER.
;
; Out:	NC if valid header rcvd - all clear to proceed
;	C if load cancelled by pressing PLAY key
;
;------------------------------------------------------------------------------

wtsload	ld	a,(sxredy)
	or	a		; Sysex message ready?
	jr	z,.L40		; Jump if not


; * Here if sysex message rcvd: check it out

	ld	de,dphdr@	; Dump header string
	call	cmpmes		; Compare with rcvd message

; The result of the comparison is not acted on: any dump header is accepted.
; To reject a bad header, replace the four NOPs with:
;	jr	c,.L40		; Jump if invalid channel
;	jr	nz,.L30		; Jump if some other mismatch

	nop
	nop
	nop
	nop

	call	txack		; Valid header, so acknowledge
	ret
;
.L30	call	lmes2		; "Invalid header data - try again"
	call	txcancl


; * Check input buffer for key presses

.L40	call	tstkys		; Test for PLAY or ENTER press
	jr	c,.abort	; Jump if PLAY
	call	z,txdreq	; If ENTER, transmit dump request
	jr	wtsload		; Loop back


; * Here if load aborted by pressing PLAY

.abort	call	txcancl		; Transmit cancel message
	scf			; C return for abort
	ret


;------------------------------------------------------------------------------
; Wait till packet rcvd on valid channel or PLAY pressed
;
; Control remains in this routine until either a data packet is received on a
; valid channel or the load is aborted by pressing PLAY.
;
; Out:	NC if packet rcvd
;	C if load cancelled by pressing PLAY key
;
;------------------------------------------------------------------------------

wtpak	ld	a,(sxredy)
	or	a		; Sysex message ready?
	jr	z,.L40		; Jump if not


; * Here if sysex message rcvd: check it out

	ld	de,pak@		; First 4 bytes of packet
	call	cmpmes		; Compare with rcvd message
	jr	c,.L40		; Jump if invalid channel
	ret	z		; NC return if valid packet
;
	call	txnak		; If not a packet, send NAK & keep waiting


; * Check for PLAY pressed

.L40	call	tstkys		; Test for PLAY press
	jr	nc,wtpak 	; Loop if not


; * Here if load aborted by pressing PLAY

.abort	call	txcancl		; Transmit cancel message
	scf			; C return for abort
	ret


;------------------------------------------------------------------------------
; Get reply
;
; This looks for a handshaking reply (ACK/NAK/CANCEL/WAIT) to a transmitted
; message, returning reply codes as shown below.
; NB: THIS IGNORES THE PACKET NUMBERS EMBEDDED IN REPLIES.
;
; In:	a holding timeout value (2S or 33mS)
;
; Out:	C if dump cancelled by pressing PLAY key, else NC and:
; 	a holding reply code:	0  = timeout or ACK
;				7E = NAK
;				7D = CANCEL
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

getrply	ld	(timout),a	; Start timeout countdown


; * Go round this loop till reply / timeout / PLAY pressed

.loop	ld	a,(sxredy)
	or	a		; Sysex message ready?
	jr	z,.L40		; Jump if not


; * Here if sysex message rcvd: check it out

	ld	de,hshk@	; "Shell" of reply
	call	cmpmes		; Compare with rcvd message
	jr	c,.L40		; Jump if invalid channel
	jr	nz,.L40		; Jump if some other mismatch


; * Message is valid: decode it

	ld	a,(sxbuf+3)	; Get message type byte
	cp	WAIT		; WAIT command?
	jr	nz,.L30		; Jump if not
;
; Here if WAIT
	ld	a,T_INH
	ld	(timout),a	; Inhibit timout
	jr	.L40
;
; Here for all other commands
.L30	cp	NAK
	ret	z
	cp	CANCEL
	ret	z
;
	cp	ACK
	jr	nz,.L40		; Jump if not ACK, NAK, WAIT or CANCEL
;
	xor	a		; It's ACK, so NC return with reply code 0
	ret


; * Here after reply handling

.L40	call	tstkys		; Test for PLAY key press
	ret	c		; C return if so
;
	ld	a,(timout)
	or	a		; Timeout?
	ret	z		; If so, NC return with reply code = 0
;
	jr	.loop


;------------------------------------------------------------------------------
; Test for ENTER or PLAY key presses
;
; Note: PLAY takes priority since it is used to cancel dump/load.  Calling code
; 	should always check for it first.
;
; Out:	C condition if PLAY pressed
; 	Z condition if ENTER pressed
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

tstkys	call	getibev
	jr	c,.nok		; Jump if no events
;
	ld	a,(hl)
	cp	PLY_P		; PLAY press?
	jr	z,.ply		; Jump if so
	cp	ENT_P		; Enter press?
	ret	z		; If so, return NC & Z
;
; (Note: This is the only cartnp test in dump/load logic)
	cp	CARTNP		; Cartridge removed (& cart selected) ?
	jr	nz,.nok		; Jump if OK
	jp_bank	cartnp,1	; Not OK: Warning message then restart
;
.nok	or	0FFH		; Neither key pressed: NC & NZ return
	ret
;
.ply	scf			; PLAY pressed: return C
	ret


;------------------------------------------------------------------------------
; Compare message
;
; This is used to check received sysex messages.  It first checks / adapts the
; channel number by calling chkchn then does a string compare against the
; check string pointed to by de.  The value FFH can be inserted in the check
; string as a wildcard: there is no conflict as the sysex message cannot
; include this value.
;
; In:	de pointing to check string (starts with length byte)
;
; Out:	C condition if invalid channel, else NC and
;	Z condition if full match
;	(ie on return do:  jr c,bad_chn_match
;			   jr z,good_match )
;
; /af, b, de, hl/
;------------------------------------------------------------------------------

cmpmes	di
	call	chkchn		; Check / adapt to rcvd channel
	jr	c,.ich		; Jump if invalid channel
;
	ld	a,(de)
	or	a
	jr	z,.ne		; Treat as not equal if zero length (error)
;
	ld	b,a		; Char count
	inc	de		; de now pointing at 1st char of string
	ld	hl,sxbuf
;
.loop	ld	a,(de)
	cp	0FFH		; Wildcard?
	jr	z,.nx		; If so, go on to next char
;
	cp	(hl)
	jr	nz,.ne		; Not equal
;
.nx	inc	hl
	inc	de
	djnz	.loop


; * Exit points.  These set return conditions and reset sxredy to stop same
;   string being examined again.
;
; Good match
.eq	and	00H		; Z condition
	jr	.com
;
; Here if channels match, but not strings
.ne	or	0FFH		; NZ condition
	jr	.com
;
; * Here if invalid channel
.ich	scf
.com	ld	a,0		; !!! NOT xor !!!
	ld	(sxredy),a
	ei
	ret


;------------------------------------------------------------------------------
; Search strings
;
; Rcvd MIDI messages are checked against these using routine cmpmes.  Note
; that WC (= FFH) is a wildcard.
;------------------------------------------------------------------------------

; * Dump Request

dpreq@	defb	.len
	defb	0F0H, 7EH, WC, 3, 0, 0, 0F7H	; (Wildcard on channel number)
.len	equ	$ - dpreq@ - 1


; * Dump Header.  This mimics a real sample header but is here used as an ID
;   check to ensure an MPS file is being downloaded.  The data from mpshdr
;   onwards is also used by the header transmit routine.

dphdr@	defb	mpshdr.len
	defb	0F0H, 7EH, WC		; (Wildcard on channel number)
mpshdr	defb	1, 0, 0, 10H, 0, 0, 1, 17H, 40H, 1, 1, 2, 0, 3, 4, 0, 0
	defb	0F7H
.len	equ	$ - dphdr@ - 1


; * Handshaking.  This is used to check the 'shell' of the handshaking
;   commands.  The core of the messages require individual decoding.

hshk@	defb	.len
	defb	0F0H, 7EH, WC, WC, WC, 0F7H
.len	equ	$ - hshk@ - 1


; * Data packet.  This only checks the first 4 bytes of the packet

pak@	defb	.len
	defb	0F0H, 7EH, WC, 02	; (Wildcard on channel number)
.len	equ	$ - pak@ - 1


;------------------------------------------------------------------------------
; Check rcvd channel number
;
; This is used to determine whether a sysex dump message applies to this MPS.
; It compares the channel number of the received message with the selected MPS
; channel number (inchn), returning a C condition if the message should be
; ignored.  The "pass" cases are:
;
; 1. inchn is omni (bit 7 = 0).  Can receive on any channel.
; 2. Rcvd channel number = inchn number.
; 3. Rcvd channel number = common channel, COMCHN (7FH)
;
; This routine also stores the rcvd channel number in sxchn.  On receipt of a
; message which has a valid channel number, the MPS adapts to this channel
; number, using it in all subsequent transmissions during the dump/load
; (though obviously inchn isn't altered in NVRAM.)  Note that the MPS starts by
; defaulting to the common channel (7FH) and will use this for the first
; message in cases where the MPS initiates transmission, thereafter adapting
; to whatever channel it receives a reply on.
;
; Out: 	C condition if invalid channel, else NC and:
; 	sxchn holding rcvd channel number
;
; /af, hl/
;------------------------------------------------------------------------------

chkchn	ld	hl,sxbuf+2	; hl now pointing to chan byte in sysex mess.
;
	ld	a,(inchn)
	bit	7,a		; Omni rx selected?
	jr	z,.pass		; Jump if so
;
	and	00001111B	; Isolate channel nybble from inchn
	cp	(hl)		; Same as rcvd channel?
	jr	z,.pass		; Jump if so
;
	ld	a,(hl)
	cp	COMCHN		; Rcvd channel = common channel?
	jr	z,.pass		; Jump if so
;
; Here to "fail" channel number
	scf
	ret
;
; Here to "pass" channel number
.pass	ld	a,(hl)		; Get rcvd channel number
	ld	(sxchn),a	; Update sysex chan to use for tx
	or	a
	ret


;------------------------------------------------------------------------------
; Get a packet
;
; This is called when a packet has been rcvd on a valid channel.  The preamble
; has also been checked.  This has 3 stages:
;
; 1. Compare rcvd packet number with pakno.  If equal, proceed.
;    If rcvd packet number <> pakno, assume the other end has failed to
;    recognise a NAK.  In this case, move up to next NVRAM block, flagging that
;    a bad block error has probably occured: ie bump pakno, blkadr & badblks.
;
; 2. Transfer the packet into NVRAM compressing each 3 x 7 bit chunk into 2
;    NVRAM bytes.
;
; 3. Compare checksums.  If they match, bump pakno & blkadr and send ACK.
;    If not, send a NAK & leave pakno & blkadr unchanged.
;
; Ints:	These are disabled throughout this routine.  This is less than 5 mS, so
;	the reply will get back to the other end well within the 20mS timeout
; 	period.
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

getpak	di

; * Stage 1: Compare paknos & handle if different

	ld	hl,sxbuf+4	; hl pointing to pakno byte in packet mess.
	ld	a,(pakno)
	cp	(hl)		; pakno = rcvd pak number?
	jr	z,.L20		; Jump if so
;
; Packet numbers don't match: bump pakno, blkadr & badblks
	call	bumppb		; Bump pakno & blkadr
	ld	hl,badblks
	inc	(hl)


; * Stage 2: Transfer packet to NVRAM

.L20	ld	hl,sxbuf+5	; Source addr
	ld	de,(blkadr)	; Dest'n addr
	ld	b,BLKLEN/2	; Loop count
;
.loop	push	bc
	ld	b,(hl)		; (Basically MSB)
	inc	l
	ld	a,(hl)		; (Basically LSB)
	inc	l
	ld	c,(hl)		; Note: Only bits 5 & 6 of a are significant
	inc	l
;
	sla	c		; Throw away top bit of c
	sla	c 		; Move 1 bit from c to carry
	rl	a		; Shift into a throwing away bit 7 of a
	sla	c		; Move other bit from c to carry
	rl	a		; Shift into a & move top bit of a to carry
	rl	b		; Result now in a (LS) & b (MS)
;
	ld	(de),a
	inc	de
	ld	a,b
	ld	(de),a		; Data transferred to NVRAM
	inc	de
;
	pop	bc		; Get loop count
	djnz	.loop


; * Stage 3: Compare checksums & reply.

	ld	hl,sxbuf+1	; csum starts with 2nd byte
	xor	a		; csum starts from 0
	ld	b,124		; Byte count for csum calculation
;
.cloop	xor	(hl)
	inc	l
	djnz	.cloop
;
; Note: hl pointing at rcvd csum
	cp	(hl)		; Calculated csum = rcvd csum?
	jr	nz,.nak		; If not, NAK reply
;
; Good Packet
	call	txack		; Send ACK
	call	bumppb		; Bump pakno & blkadr
	ret
;
; Bad Packet
.nak	call	txnak		; Send NAK
	ret


;------------------------------------------------------------------------------
; Transmit 1 packet
;
; This sends a block of 80 NVRAM bytes, picking up 2 at a time and converting
; them to 3 x 7-bit format for sending in sysex message.  Note that the last
; block will wrap past FFFFH, sending a few bytes from the start of PROM - this
; shouldn't cause any problem at present, but might if address FFFFH is later
; used for bank switching.
;
; In:	blkadr holding start address of NVRAM block
;	pakno holding current packet number
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

txpak	call	txpre		; Send  F0 7E cc, set up iy & start csum
	ld	a,2
	call	tx1_cs		; Send byte, updating checksum
	ld	a,(pakno)	; Current packet number
	call	tx1_cs		; Send byte, updating checksum
;
	ld	hl,(blkadr)	; NVRAM block start address
	ld	b,BLKLEN/2	; Loop count for 1 packet
;
.loop	ld	d,(hl)
	inc	hl
	ld	a,(hl)
	ld	e,0		; ade now ready for shift & send
;
	call	.ss		; Shift regs & send a 7-bit value
	call	.ss		; (Reg usage: easier to call 3 times than loop)
	call	.ss
	inc	hl
	djnz	.loop


; * Here to terminate packet

	ld	a,(csum)
	and	01111111B	; Reset bit 7  (Shouldn't be set anyway!)
	call	putmob1
	ld	a,MI_EOX	; End exclusive (F7)
	call	putmob1
	ei
	ret


; -----	 LOCAL SUBROUTINE: shift & send	 -----
; Turns 2 NVRAM bytes into 3 x 7-bit values, left justified
; /af, c, de/

.ss	srl	a
	rr	d
	rr	e
;
	call	tx1_cs		; Send byte, updating checksum ( /af, c/ )
	ld	a,d
	ld	d,e
	ret


;------------------------------------------------------------------------------
; Add 1 byte to checksum & transmit it
;
; In:	a holding byte to transmit
;	iy pointing to mstd
;
; Ints:	DI + EI
;
; /af, c/
;------------------------------------------------------------------------------

tx1_cs	push	hl
	ld	c,a
	ld	hl,csum
	xor	(hl)
	ld	(hl),a
	ld	a,c
	call	putmob1
	pop	hl
	ei
	ret


;------------------------------------------------------------------------------
; Misc transmit routines
;------------------------------------------------------------------------------

; * Transmit dump request

txdreq	call	txpre		; Send  F0 7E cc  and set up iy
	ld	hl,.req		; Remainder of request
	ld	b,4		; Byte count
	call	putmob
	ei
	ret
;
.req	defb	3, 0, 0, 0F7H


; * Handshake message transmitters.

txack	ld	e,ACK		; Key byte
	jr	txcancl.com		; Jump to common handshake Tx code
;
txnak	ld	e,NAK		; Key byte
	jr	txcancl.com		; Jump to common handshake Tx code
;
txcancl	ld	e,CANCEL	; Key byte
	jr	.com		; Jump to common handshake Tx code
;
; !!! 	txwait	ld	e,WAIT		; Key byte
;
.com	call	txpre		; Send  F0 7E cc  and set up iy & csum
	ld	a,e
	call	putmob1		; Send key byte
	ld	a,(pakno)	; Current packet number
	call	putmob1
	ld	a,0F7H
	call	putmob1
	ei
	ret


; * Transmit dump header

txhdr	call	txpre		; Send  F0 7E cc  and set up iy & csum
	ld	hl,mpshdr	; Special MPS ID header (mimics dump hader)
	ld	b,12H		; Byte count
	call	putmob
	ei
	ret


; * Common Subroutine: Transmit dump/load preamble (F0 7E cc), setting iy and
;   handling checksum.
;   /af, c, hl, iy/

txpre	ld	iy,mstd		; MST for MIDI output D
	ld	a,MI_SX		; Start exclusive (F0)
	call	putmob1
;
	ld	a,UNID		; Universal ID (7E)
	ld	(csum),a	; Start checksum with this value
	call	putmob1
	ld	a,(sxchn)	; sysex channel
	call	tx1_cs		; Send byte, updating checksum
	ret


;------------------------------------------------------------------------------
; Display message handlers for dump & load
;------------------------------------------------------------------------------

; ----- Dump Message 1 -----

dmes1	ld	hl,.dmes11
	call	cdismes		; Clear & display message
  	ld	hl,.dmes12
	call	dismes
	ret
;
.dmes11	defb	DLIN1
	defb	.len1
	defb	"Ready to dump. Set up external device"
.len1	equ	$ - .dmes11 - 2
;
.dmes12	defb	DLIN2
	defb	.len2
	defb	"Press ENTER to start"
.len2	equ	$ - .dmes12 - 2


; ----- Dump Message 4 -----

dmes4	ld	hl,.dmes41
	jp	dplay		; Display this message & "Press PLAY to abort"
;
.dmes41	defb	DLIN1
	defb	.len
	defb	"Dump in progress"
.len	equ	$ - .dmes41 - 2


; ----- Dump Message 2 -----

dmes2	call	lbeep		; Error beep
	ld	hl,.dmes21
	call	cdismes		; Clear & display top line message
	jp_bank	dwent,1		; Display & wait for ENTER to re-boot
;
.dmes21	defb	DLIN1
	defb	.len
	defb	"Dump aborted by external device"
.len	equ	$ - .dmes21 - 2


; ----- Dump Message 3 -----

dmes3	ld	hl,.dmes31
	call	cdismes		; Clear & display top line message
	jp_bank	dwent,1		; Display & wait for ENTER to re-boot
;
.dmes31	defb	DLIN1
	defb	.len
	defb	"Dump completed"
.len	equ	$ - .dmes31 - 2


; ----- Load Message 1 -----

lmes1	ld	hl,.lmes11
	call	cdismes		; Clear & display message
  	ld	hl,.lmes12
	call	dismes
	ret
;
.lmes11	defb	DLIN1
	defb	.len1
	defb	"Ready to load.  Set up external device"
.len1	equ	$ - .lmes11 - 2
;
.lmes12	defb	DLIN2
	defb	.len2
	defb	"Press ENTER to start"
.len2	equ	$ - .lmes12 - 2


; ----- Load Message 2 -----
;
lmes2	call	lbeep		; Error beep
	ld	hl,.lmes21
	call	cdismes
	ret
;
.lmes21	defb	DLIN1
	defb	.len
	defb	"Invalid data - try again"
.len	equ	$ - .lmes21 - 2


; ----- Load Message 4 -----

lmes4	ld	hl,.lmes41
	jp	dplay		; Display this message & "Press PLAY to abort"
;
.lmes41	defb	DLIN1
	defb	.len
	defb	"Load in progress"
.len	equ	$ - .lmes41 - 2


; ----- Load Message 3 -----
; Displayed after load if badblks = 0
lmes3	ld	hl,.lmes31
	call	cdismes		; Clear & display top line message
	jp_bank	dwent,1		; Display & wait for ENTER to re-boot
;
.lmes31	defb	DLIN1
	defb	.len
	defb	"Load completed"
.len	equ	$ - .lmes31 - 2


; ----- Load Message 5 -----
; Displayed after load if badblks > 0
;
lmes5	call	lbeep		; Error beep
	ld	hl,.lmes51
	call	cdismes		; Clear & display top line message
	jp_bank	dwent,1		; Display & wait for ENTER to re-boot
;
.lmes51	defb	DLIN1
	defb	.len
	defb	"WARNING: Error(s) in loaded data"
.len	equ	$ - .lmes51 - 2


; * Common Code: Display top line (message pointed to by hl) and tell user (in
;   line 2) to use PLAY key to abort dump/load.

dplay	call	cdismes		; Clear & display top line message
	ld	hl,.pmes	; PLAY key message
	call	dismes
	ret
;
.pmes	defb	DLIN2		; Display line 2
	defb	.len
	defb	"Press PLAY to abort"
.len	equ	$ - .pmes - 2


;**********************  SECTION 2: SPECIAL CHAR SETS  ************************

; * Common set: numbers "10" - "15"

cg0	defb	40H		; CG RAM addr for first char
	defb	30H		; Byte count: 6 chars x 8 rows
;
	defb	00010111B
	defb	00010101B
	defb	00010101B
	defb	00010101B
	defb	00010101B
	defb	00010101B
	defb	00010111B
	defb	0
;
	defb	00010010B
	defb	00010010B
	defb	00010010B
	defb	00010010B
	defb	00010010B
	defb	00010010B
	defb	00010010B
	defb	0
;
	defb	00010111B
	defb	00010101B
	defb	00010001B
	defb	00010010B
	defb	00010100B
	defb	00010100B
	defb	00010111B
	defb	0
;
	defb	00010111B
	defb	00010001B
	defb	00010001B
	defb	00010110B
	defb	00010001B
	defb	00010001B
	defb	00010111B
	defb	0
;
	defb	00010001B
	defb	00010011B
	defb	00010101B
	defb	00010111B
	defb	00010001B
	defb	00010001B
	defb	00010001B
	defb	0
;
	defb	00010111B
	defb	00010100B
	defb	00010100B
	defb	00010111B
	defb	00010001B
	defb	00010001B
	defb	00010111B
	defb	0


; * Char "16"

cg1	defb	70H		; CG RAM addr for 6th char
	defb	08H		; Byte count: 1 chars x 8 rows
;
	defb	00010111B
	defb	00010100B
	defb	00010100B
	defb	00010111B
	defb	00010101B
	defb	00010101B
	defb	00010111B
	defb	0


; * Up & Down Arrows (used in SR & PSR)

cg2	defb	70H		; CG RAM addr for 6th char
	defb	10H		; Byte count: 2 chars x 8 rows
;
	defb	00000100B
	defb	00000100B
	defb	00000100B
	defb	00000100B
	defb	00010101B
	defb	00001110B
	defb	00000100B
	defb	0
;
	defb	00000100B
	defb	00001110B
	defb	00010101B
	defb	00000100B
	defb	00000100B
	defb	00000100B
	defb	00000100B
	defb	0


;**********************  SECTION 3: TUNE SUBROUTINES  *************************

;------------------------------------------------------------------------------
; Init tune variables & display
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

tun_ini	call_bank	fkill_m,1	; Switch off all procs & Ckey LEDs
	call	zheld		; nheld := 0


; * Display Tune message in lower line of display

	ld	hl,.tmes	; "Instrument Tune Function"
	call	dismes
	ret
;
.tmes	defb	DLIN2+5		; Start to right of tempo/config field
	defb	.len
	defb	"      Instrument Tune Function     "
.len	equ	$ - .tmes - 2


;------------------------------------------------------------------------------
; Ckey Press handler for Tune function
;
; In:	evbufg holding Ckey ID code & de pointing to it
;------------------------------------------------------------------------------

tun_ckp	call	off_m		; Switch note off (all procs)
;
	ld	a,(evbufg)	; Get ID byte
	sub	CKEY_P		; Turn into process number 0 - 11
	call	ixpst		; Set up ix pointing to PST
;
	ld	a,(ix+plfg.)
	xor	1		; Toggle plfg
	ld	(ix+plfg.),a
	ld	(ix+state.),a	; State := plfg
	call	setcled
;
	call	on_m		; Switch note on (all procs)
	ret


;------------------------------------------------------------------------------
; Note-on event handler for Tune function
;
; For all tune-active dests, this dumps any notes currently in the held table
; and replaces with the new note (to give monophonic behaviour).
;
; In:	evbufg holding NON event & de pointing to it
;------------------------------------------------------------------------------

tun_non	call	off_m		; Switch off current note (all procs)
;
	call	zheld		; nheld := 0
	call_bank	addhld,1	; Add new note (from evbufg)
;
	call	on_m		; Switch on new note (all procs)
	ret


;------------------------------------------------------------------------------
; Switch off current held-table note for all procs.
; Also used as entry point (tun_kill) when exiting TUNE function.
;------------------------------------------------------------------------------

tun_kill:
	call	off_m
	call	zheld
	ret

off_m	ld	hl,.off		; Switch off any note(s) in held table ...
	jp	do12		; ... for all tune-active procs


; * Executed for procs 0 - 11

.off	bit	0,(ix+plfg.)	; Process tune-active?
	ret	z		; If not, ignore proc
;
	call_bank	hldof_p,1	; Switch note off
	ret


;------------------------------------------------------------------------------
; Switch on current held-table note for all procs
;------------------------------------------------------------------------------

on_m	ld	a,(nheld)
	or	a
	ret	z		; Return if no notes held
;
	ld	hl,evbufx
	ld	(hl),MI_NON
;
	ld	a,(hldtab)
	inc	l
	ld	(hl),a		; Note-no from held-table to evbufx
;
	ld	a,(hldtab+8)
	inc	l
	ld	(hl),a		; Velocity from held-table to evbufx
;
	ld	hl,.on		; Send NON event ...
	jp	do12		; ... for all tune-active procs


; * Executed for procs 0 - 11

.on	bit	0,(ix+plfg.)	; Process tune-active?
	ret	z		; If not, ignore proc
;
	ld	hl,evbufx
	ld	b,3
	call	putmobe		; Send NON event to dest for this proc
	ei
	ret


;------------------------------------------------------------------------------
; Zero the Held Table (nheld := 0)
;------------------------------------------------------------------------------

zheld	xor	a
	ld	(nheld),a
	ret


;**********************  SECTION 4: INFO KEY ROUTINE  *************************

info	ld	hl,vmes@
	call	cdismes
	ld	hl,vernum
	xor	a		; Previous cursor pos'n
	ld	b,3		; Char count
	call	disstr		; Display version number ( "1.0" etc)
;
; Wait for Info release
.loop	call	tstkys		; PLAY or ENTER pressed?
	jr	c,.exit		; Loop till PLAY or ENTER pressed
	jr	nz,.loop
;
; Restore display
.exit	call_bank	defdis,1
	ret


; * Version Number Message

vmes@	defb	DLIN1+15
	defb	.len
	defb	"ReZyklus v"
.len	equ	$ - vmes@ - 2
