;******************************************************************************
; MPS Source Code.  				Copyright ZYKLUS Ltd 1987
;******************************************************************************
;
; Module: INT
;
; Interrupt & related code.
;
;******************************************************************************
; PRK  5/5/87.  Started out from CODE.ASM
;******************************************************************************


; extern	vram, mstabs, ivtab, intret, hldtab, oldtab, ontab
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
; extern	cptab., mobfre., tisfg., mobadd., mobrem., siod., sioc.
; extern	sflcnt, kbnkno, msta, mstb, mstc, mstd, btfg, running, qtab
; extern	dfocnt, dfofg, locatfg, curtimc, sxfg, sxcnt, sxredy, timout
; extern	sxbuf

; extern	nvram, globlk, membnk, cksrce, icppqn, ocppqn, mocctl, dfmsk
; extern	ancpmsk, mtctl, perlen, globlen, verif, wrpkey, curtem
; extern	nxtem, curcnf, nxcnf, curprf, curtp, sixtab, pixtab, sqhdrs
; extern	pfhdrs, cnfigs, seqs, inchn
; extern	Ctp., Ctem., Crq., Crng., Cnam.

; extern	ancout, clrtrig, sbeep, ctrans, wrprot, lwait, clrdis
; extern 	dismes


; global	rxeint, ignore, rxint, txaint, txbint, txcint, txdint
; global	synint, mcint, polint, wcint, putib1, putib, getibev, ungibev
; global	putmob1, putmobe, putmob, kikmob, moblim, incct, decct
; global	runcnts, mtswit


;------------------------------------------------------------------------------
; Interrupt error handling & Misc
;------------------------------------------------------------------------------

; * 'Special Receive' (Rx error) on MIDI input

rxeint	ex	af,af'
;
	ld	a,1		; Point to RR1
	out	(sio1ac),a
	in	a,(sio1ac)	; Read in status. (Reqd in clearing error)
;
	ld	a,00110000B	; Issue an error reset command
	out	(sio1ac),a
;
	in	a,(sio1ad)	; Read in data byte to clear Rx buffer
;
	ex	af,af'
	jp	intret		; Retn from int (ei + reti)


; * Common interrupt exit point: swap alt regs back & retn from int

exret	exx
	ex	af,af'		; Swap reg set & drop thru to jp intret


; * Unused ints vectored to here

ignore	jp	intret		; Return from int (ei + reti)


;------------------------------------------------------------------------------
; Rx interrupt: MIDI input
;
; Note: This routine is partially speed-optimised for NON & NOF events
;
; In:	inck indicating clock source ( = 1 for MIDI clocking )
;	inchn holding input channel control byte
; 	dfmsk holding current data filter mask
;     	evbufi supplying >= 2 free bytes for temp storage
; 	ibadd pointing to next free location in input buffer
;	ibfre holding input buffer free count
;
; Out:	ibadd & ibfre updated once complete event rcvd & put in input buffer
;
; /Alt set/
;------------------------------------------------------------------------------

rxint	ex	af,af'
	exx			; Keep entry state in alternative regs
	in	a,(sio1ad)	; Get MIDI byte
	ld	b,a		; Also keep in b
;
	cp	0F8H		; Is it a system real time event (>= F8) ?
	jr	nc,.rt		; Jump if so
;
	ld	a,(sxfg)
	or	a		; System Exclusive handling enabled?
	call	nz,chksx	; If so, check for & handle sysex messages
;
	ld	a,b		; Get rcvd byte again
	cp	80H		; Is it a data byte  (< 80) ?
	jr	c,.dat		; If so, jump to data byte handler
;
	cp	0F0H		; Is it a channel event (80 - EF) ?
	jr	c,.chan		; If so, jump to chan. ev status byte handler
	jr	.sysc		; Else it is system common/exl (F0 - F7)


; Part 1: System real-time event handling (>= F8)
; -----------------------------------------------

.rt	ld	a,(cksrce)	; Clock source
	cp	1		; Is it MIDI ?
	jp	nz,exret	; Ignore all real-time events if not
;
	ld	a,b		; Recover event
	cp	MI_CK		; MIDI clock event ?
	jp	z,icipl		; If so, go to Input Clock interpolator
;
	cp	MI_STRT		; MIDI start command
	jr	z,.put1
	cp	MI_CONT		; MIDI continue command
	jr	z,.put1
	cp	MI_STOP		; MIDI stop command
	jr	z,.put1
	jp	exret		; Ignore all other real-time events
;
; Put start/stop/cont event in ib.
; NB: Goes in AHEAD of any channel event currently being built in evbufi.
.put1	call	putib1
	jp	exret


; Part 2: System common event handling.  Only song pointers passed
; ------------------------------------------------------------------

.sysc	cp	MI_SNGP		; MIDI song pointer?
	jr	nz,.close	; If not, ignore & close filter
;
	ld	hl,modeno
	bit	2,(hl)		; Performance mode?
	jr	z,.close	; If not, ignore & close filter
;
	ld	(evbufi),a	; Song pointer status byte to buffer
	ld	a,2		; 2 data bytes
	jr	.L40
;
; Close filter
.close	xor	a
	jr	.L40


; Part 3: Channel event status byte handling
; ------------------------------------------

.chan	ld	a,(inchn)	; Input channel control byte in NVRAM
	bit	7,a		; Omni on?
	jr	z,.L30		; Jump if so - Rx on any channel
;
	and	0FH		; Isolate input channel
	ld	c,a
	ld	a,b
	and	0FH		; Isolate channel of received byte
	cp	c		; Same as input channel?
	jr	nz,.close	; If not, ignore & close filter
;
; Here to pass event on to filter
.L30	ld	a,b
	and	0F0H		; Mask off channel nybble to form event ID byte
	ld	(evbufi),a	; Keep ID byte (gets ignored if filter closes)
;
	call	datflt		; Data filter.  Retns event data length (0,1,2)
				; Note: Chan events always have >= 1 data byte
				;       so 0 return means event is masked out.
.L40	ld	(ievlen),a	; Keep event data length
	ld	(ievcnt),a	; Start byte countdown
	jp	exret


; Part 4: Data byte handling
; --------------------------

.dat	ld	a,(ievcnt)
	or	a		; If ievcnt = 0 here, event is masked out ...
	jp	z,exret		; ... so ignore
;
	dec	a		; Dec event length countdown
	jr	z,.cmplt	; If = 0, complete event rcvd
;
	ld	(ievcnt),a	; Event not complete, so update countdown
	ld	a,b		; Recover data byte (This is mid byte.)
	ld	(evbufi+1),a	; Put in temp buffer
	jp	exret


; Part 5: Complete event rcvd.  Special event handling
; ----------------------------------------------------
; Here: 1 or 2 bytes in evbufi & last byte in b

.cmplt	ld	a,(evbufi)	; Get ID byte
	ld	c,a		; Keep in c
	cp	MI_NON		; Is it a note-on event ?
	jr	nz,.put		; If not, bypass NOF conversion check


; !!! Controller/Mode events included in "Other" option in data filter
;	cp	MI_CM		; Is it a controller or mode event ?
;	jr	nz,$put		; If not, go put event straight in buffer
;
; * Controller or Mode event: Do second level filtering
;
;	ld	a,(evbufi+1)	; Get mid byte again
;	cp	122		; >= 122 ?
;	jr	nc,$mode	; If so it's a Mode event
;
;	ld	a,(dfmsk)	; Current data filter mask
;	bit	ctl#,a		; Are Controller events allowed ?
;	jp	z,exret		; If not, discard event
;	jr	$put		; If allowed, put in buffer
;
;$mode	ld	a,(dfmsk)	; Current data filter mask
;	bit	oth#,a		; Are 'Other' events allowed ?
;	jp	z,exret		; If not, discard event
;	jr	$put		; If allowed put in buffer


; * NON event, so check for & do 90H - 80H NOF Conversion reqd

.non	ld	a,b		; Get velocity byte
	or	a		; = 0 ?
	jr	nz,.put		; If vel not = 0, put straight in input buffer
	res	4,c		; Do 90H - 80H NOF conversion to ID byte


; Part 6: Transfer event to Input Buffer
; --------------------------------------
; Here: ID byte in c, last byte in b, possible mid byte in evbufi+1

.put	ld	a,(ievlen)	; Get event data length (1,2)
	ld	(ievcnt),a	; Restart byte countdown (for running status)
;
	cp	2		; Long event (2 data bytes) ?
	ld	a,(ibfre)	; Load ready for jump
	ld	hl,(ibadd)	; Ditto
	jr	z,.put3		; Jump if long event
;
; Short event (Total: 2 bytes)
	sub	2		; Update buffer free count - is there space ?
	jp	c,exret		; If not, discard new event
	ld	(ibfre),a	; Keep updated count
;
	ld	(hl),c		; Put ID byte in buffer
	jr	.last		; Go to common last event handling
;
; Long event (Total: 3 bytes)
.put3	sub	3		; Update buffer free count - is there space ?
	jp	c,exret		; If not, discard new event
	ld	(ibfre),a	; Keep updated count
;
	ld	(hl),c		; Put ID byte in buffer
	inc	l		; Update pointer (100H auto-loop)
	ld	a,(evbufi+1)	; Get mid byte
	ld	(hl),a		; Put in buffer
;
; Common last event handling
.last	inc	l		; Update pointer (100H auto-loop)
	ld	(hl),b		; Put last byte in buffer
	inc	l		; Update pointer (100H auto-loop)
	ld	(ibadd),hl	; Keep updated pointer
	jp	exret


;------------------------------------------------------------------------------
; Check for & handle System Exclusive messages
;
; This is called for every received byte if the sysex flag (sxfg) is set.
;
; To start receipt of a sysex message, this looks for a sysex status byte (F0).
; When one is rcvd, it starts a count (sxcnt) in order to "open the sysex
; filter".  If the next byte is a valid ID (7EH for universal non RT, or 34H
; for Zyklus) the sysex filter will remain open and all data bytes up to the
; next status byte will be handled by this routine, the message being built up
; in the sysex buffer.  (The ib is not used as sysex messages could get
; scrambled with key/wheel events.)  On receiving the next status byte the
; sysex ready flag (sxredy) gets set to tell background code that a sysex
; message is ready.
;
; NB: THE SYSEX BUFFER IS LINEAR, SO BACKGROUND CODE MUST PICK UP EACH MESSAGE
; BEFORE THE NEXT STARTS.  This is OK for dumping using the sample dump
; standard as it is block-structured.   If later supporting other sysex data,
; probably keep this as a separate buffer, but make circular.
;
; Note that this routine always returns control to the normal event handling
; which will simply ignore the sysex message since the sysex and normal
; filters are mutually exclusive.  The normal filter may get re-opened when
; the next status byte is passed back from here, though typically the
; terminating status byte will be an EOX (F7H).
;
; In:	b	received byte
;
; /af, c, hl/
;------------------------------------------------------------------------------

chksx	ld	a,b		; Get rcvd byte
	cp	MI_SX		; Sysex status byte?
	jr 	z,.byt1		; Jump if so - first byte of message
;
	ld	a,(sxcnt)
	cp	1
	ret	c		; If sysex count = 0, sysex filter is closed
	jr	z,.byt2		; If sysex count = 1, this is second byte (ID)
;
	ld	a,b		; Get rcvd byte
	cp	80H		; Status byte?
	jr	nc,.end		; If so, end sysex message
	jr	.put1		; Put all other bytes straight to sxbuf


; * Here for sysex status byte.

.byt1	xor	a
	ld	(sxcnt),a	; Ensure sysex byte count is restarted
	ld	(sxredy),a	; Cancel last message if b/g hasn't picked up
	ld	a,b		; Get rcvd status byte
	jr	.put1		; Put in sxbuf, incing sxcnt


; * Here for sysex ID byte

.byt2	ld	a,b
	cp	UNID		; Universal ID, (non real-time) ?
	jr	z,.put1		; If so, proceed to receive sysex message
	cp	ZYKID		; Zyklus ID ?
	jr	z,.put1		; If so, proceed to receive sysex message
	jr	.close


; * Here to end sysex message.
;   Insert EOX even if sysex message terminated by some other status byte

.end	ld	a,MI_EOX
	call	.put1		; Put EOX in sxbuf
;
	ld	a,1
	ld	(sxredy),a	; Tell b/g code a sysex message is ready ...
				; ... and drop through to close sysex filter

; * Here to close sysex filter

.close	xor	a
	ld	(sxcnt),a
	ret


; Here to put 1 byte in sysex buffer, updating sxcnt
; NB: sysex buffer starts on XX00H boundary.

.put1	ld	hl,(sxcnt)	; sxcnt to l (single byte)
	ld	h,high (sxbuf)
	ld	(hl),a		; Put rcvd byte in sxbuf
;
	inc	l		; Bump sxcnt
	ld	a,l
	ld	(sxcnt),a
	ret


;------------------------------------------------------------------------------
; Transfer single byte to IB
;
; This is a general-purpose routine for transferring a single byte into the
; input buffer.
;
; In:	a	Byte to insert in buffer
;
; Out:	Carry set if not enough space, else NC
;
; Ints:	DI only
;
; /af, c, hl/
;------------------------------------------------------------------------------

putib1	di
	ld	c,a
	ld	a,(ibfre)
	sub	1			; (Not dec a !)  Space for one byte ?
	ret	c			; Return C condition if not
;
	ld	(ibfre),a		; There is space so update free count
	ld	hl,(ibadd)		; Get add pointer
	ld	(hl),c			; Put byte in buffer
;
	inc	l			; Bump add pointer (100H auto-loop)
	ld	(ibadd),hl		; Update Add pointer
	or	a			; NC condition
	ret


;------------------------------------------------------------------------------
; Transfer block of bytes to IB
;
; This is a general-purpose routine for transferring a block of bytes into the
; input buffer.
;
; In:	b	Byte count for transfer ( >= 1 )
;	hl	Pointer to lowest byte in block
;
; Out:	Carry set if not enough space, else NC
;
; Ints:	DI only
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

putib	di
	ld	a,(ibfre)
	sub	b			; Is there space in ib for new block ?
	ret	c			; Return C condition if not
;
	ld	(ibfre),a		; There is space so update free count
	ld	de,(ibadd)		; Get Add pointer
	ld	a,d			; Keep MSB for special fast loop
	ld	c,b
	ld	b,0			; Also transfer count to bc
;
.loop	ldi				; Transfer byte, update pntrs & count
	ld	d,a			; Restore MSB of Add pntr
	jp	pe,.loop		; Loop till whole block transferred
					; (pe condition means bc not = 0)
;
	ld	(ibadd),de		; Update Add pointer
	or	a			; NC condition
	ret


;------------------------------------------------------------------------------
; Input Data Filter
;
; This uses the current data filter mask (dfmsk) to establish whether an event
; should be filtered out of the input MIDI data stream.  If event is passed
; this routine also returns the event data length (1 or 2 bytes).
;
; In:	a	Channel Event ID byte (ie Status byte with chan nybble zeroed)
;		Valid vals: MI_NOF (80), MI_NON (90), MI_PPR (A0), MI_CM (B0),
;			    MI_PRG (C0), MI_CPR (D0), MI_PB (E0)
;
; Out:  a	If = 0 then event to be rejected else holds the event data
;		length (1 or 2).
;
; /af,e/
;------------------------------------------------------------------------------

datflt	ld	hl,dfmsk
	ld	e,(hl)		; Keep mask byte in e
;
	cp	MI_NOF		; Note-off ?
	jr	z,.L10
	cp	MI_NON		; Note-on ?
	jr	z,.L10
	cp	MI_PPR		; Poly-pressure ?
	jr	z,.L20
	cp	MI_CM		; Controller or Mode ?
	jr	z,.L30
	cp	MI_PRG		; MIDI Program Change ?
	jr	z,.L40
	cp	MI_CPR		; Channel Pressure ?
	jr	z,.L50
	cp	MI_PB		; Pitch-bend ?
	jr	z,.L60
	jr	.close		; If something else has sneaked through ...
				; ... close filter.


; * NON or NOF event

.L10	bit	not#,e		; Note events allowed ?
	jr	z,.close	; If not, close filter
	ld	a,2		; Allowed, so data length = 2 bytes
	ret


; * Poly-pressure event

.L20	bit	prs#,e		; Pressure events allowed ?
	jr	z,.close	; If not, close filter
	ld	a,2		; Allowed, so data length = 2 bytes
	ret


; * Controller or Mode event

.L30	bit	oth#,e		; 'Other' events allowed ?
	jr	z,.close	; If not, close filter
	ld	a,2		; Allowed, so data length = 2 bytes
	ret


; * MIDI Program change event

.L40	bit	prg#,e		; MIDI Program Change events allowed ?
	jr	z,.close	; If not, close filter
	ld	a,1		; Allowed, so data length = 1 byte
	ret


; * Channel Pressure event

.L50	bit	prs#,e		; Pressure events allowed ?
	jr	z,.close	; If not, close filter
	ld	a,1		; Allowed, so data length = 1 byte
	ret


; * Pitch-bend event

.L60	bit	pb#,e		; Pitch-bend events allowed ?
	jr	z,.close	; If not, close filter
	ld	a,2		; Allowed, so data length = 2 bytes
	ret


; * Close filter

.close	xor	a		; Length := 0 means reject event
	ret


;------------------------------------------------------------------------------
; Get next event from Input Buffer
;
; Routine getibev returns the next complete event from the ib, updating the
; pointers.  An event is 1 to 3 bytes long; this routine stops transfer when
; any one of 3 conditions occurs:
;
;   a) A new ID byte ( >= 80H ) is detected in buffer
;   b) The buffer empties (ie the free count = buffer length)
;   c) 3 bytes have been transferred
;
; NB: 	This routine handles restoration of tempo and low TP specifiers which
;	undergo a shift on passing through the ib (see SWNOTES for details).
;	THese are returned as 2-byte events in unshifted form.
;
; In:	evbufg supplying 3 free bytes for temp storage
;
; Out:	C condition if buffer empty else NC and ...
;	hl pointing to removed event (ie to base of evbufg)
;
; Ints: DI + EI (Call only from background code.)
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

getibev	di
	ld	a,(ibfre)
	ld	c,a		; Keep free count in c
	sub	IBLEN		; Buffer empty ?
	jr	z,.empty	; If so, set C, ei & ret
;
	neg			; a now has buffer byte count
	ld	b,3		; Max no of bytes to pick up
	cp	b		; Count >= 3 ?
	jr	nc,.L10		; Jump if so
	ld	b,a		; If count < 3, put it in b
;
.L10	ld	hl,(ibrem)	; Source: Buffer remove pointer
	ld	de,evbufg	; Destination: Put bytes in evbufg
	ld	a,(hl)		; Get first byte from buffer


; * Transfer 1 - 3 bytes into evbufg

.loop	ld	(de),a		; Put byte in evbufg
	inc	l		; Inc source pointer (100H auto-loop)
	inc	e		; & dest pointer
	inc	c		; & free count
;
	ld	a,(hl)
	cp	80H		; ID byte ( >= 80H) ?
	jr	nc,.done	; If so, complete event done
	djnz	.loop		; Also complete event if count in b runs out


; * Complete event transferred

.done	ld	a,c
	ld	(ibfre),a	; Keep new free count
	ld	(ibrem),hl


; * Check for tempo or low TP specifier

	ld	hl,evbufg	; Point hl at event
	ld	a,(hl)
	cp	TEMSPE
	jr	z,.shift
	cp	LTPSPE
	jr	nz,.okex	; If neither, just return


; * Here for tempo or low TP specifiers: restore ib shift

.shift	inc	hl
	inc	hl		; Move up to 2nd data byte
;
	ld	a,(hl)
	rrca			; Move bit 0 into carry
;
	dec	hl
	rl	(hl)		; Shift 1st data byte left, restoring bit 0
				;   from carry
;
	dec	hl		; Point hl at start of event again


; * Here if returning an event

.okex	or	a		; Set NC condition
	ei
	ret


; * Here if buffer empty

.empty	scf			; Set C condition
	ei
	ret


;------------------------------------------------------------------------------
; Unget input buffer event
;
; This routine is called when an event has been taken from the ib using
; getibev and it is necessary to reverse the ib pointers (remove & freespace)
; so that the event is effectively "put back" in the ib.
;
; NB: This routine is subject to the following limitations:
;
; 1. It must only be called after a successful call to getibev (ie a call which
;    returned an event).  NEVER call after getibev returned a C condition.
;
; 2. In exceptional circumstances this will return a C condition meaning that
;    it cannot unget the last event .  This happens when the buffer is almost
;    full and a new event has been inserted under interrupt between the getibev
;    call and the ungibev call overwriting the 'got' event.  To minimise the
;    possibility of this occurence, always call ungibev as soon as possible
;    after getibev.  If any cases still get through, it's probably best to
;    forget about putting the event back, as the buffer is so full that
;    incoming events are about to be lost anyway.
;
; Out:	C condition if event cannot be ungot
;
; Ints: DI + EI (Call only from background code.)
;
; /af, bc, hl/
;------------------------------------------------------------------------------

ungibev	di
	ld	hl,(ibrem)
	ld	a,(ibfre)
;
	ld	c,a
	ld	b,3		; Max loop count


; * Move ibrem back till ID byte found

.loop	dec	l		; Move ibrem back (100H auto-loop)
	dec	c		; Dec free count
	ld	a,c
	cp	0FFH		; Dec'd past 0?
	jr	z,.erret
;
	ld	a,(hl)
	cp	80H		; ID byte (>= 80H)
	jr	nc,.done
	djnz	.loop


; * Error return: can't unget event - it's been overwritten

.erret	scf			; Error return: ID byte (>= 80H) not found
	ei
	ret


; * Event succesfully ungot

.done	ld	(ibrem),hl
	ld	a,c
	ld	(ibfre),a
;
	or	a
	ei
	ret


;------------------------------------------------------------------------------
; Transmit interrupt routines
;
; Tx interrupts on the 4 SIO channels are vectored to one of these addresses.
;
; /Alt set/
;------------------------------------------------------------------------------

; * MIDI Bus A

txaint	ex	af,af'
	exx			; Keep entry state in alternative regs
;
	ld	hl,msta		; Specific addresses for this bus
	ld	b,sio1ac
	ld	c,sio1ad
;
	jr	txbyt		; Tx a byte


; * MIDI Bus B

txbint	ex	af,af'
	exx			; Keep entry state in alternative regs
;
	ld	hl,mstb		; Specific addresses for this bus
	ld	b,sio1bc
	ld	c,sio1bd
;
	jr	txbyt		; Tx a byte


; * MIDI Bus C

txcint	ex	af,af'
	exx			; Keep entry state in alternative regs
;
	ld	hl,mstc		; Specific addresses for this bus
	ld	b,sio2ac
	ld	c,sio2ad
;
	jr	txbyt		; Tx a byte


; * MIDI Bus D

txdint	ex	af,af'
	exx			; Keep entry state in alternative regs
;
	ld	hl,mstd		; Specific addresses for this bus
	ld	b,sio2bc
	ld	c,sio2bd
;
	jr	txbyt		; Tx a byte


;------------------------------------------------------------------------------
; Transmit a byte from MOB
;
; This routine transfers a single byte from a MOB to an SIO channel.  Tx ints
; on all 4 channels arrive here once the specific bus addresses been set up.
;
; In:	b	SIO control channel address
;	c	SIO data channel address
;	hl	Base of MOB State Table
;
;------------------------------------------------------------------------------

txbyt	ld	a,(hl)		; MOB free count
	cp	MOBLEN		; Any data in MOB ?
	jr	z,.empty	; Jump if empty


; * Here if there is data in MOB

	inc	(hl)		; Update free count
;
	inc	l		; Move up to get remove pointer (mobrem.)
	ld	e,(hl)		; Pick up LSB of mobrem
	inc	(hl)		; Update mobrem (100H auto-loop)
	inc	l
	ld	d,(hl)		; mobrem now in de
;
	ld	a,(de)		; Get next byte to send
	out	(c),a		; Send it
;
	exx			; Note: exret not used for speed
	ex	af,af'		; Restore entry status
	jp	intret		; Ret via RAM (ei + reti)


; * Here if MOB is empty

.empty	ld	c,b		; SIO control address to c
	ld	a,00101000B	; SIO Reset Tx Int Pending command
	out	(c),a		; Switch off Tx ints on this chan
;
	ld	de,tisfg.
	add	hl,de
	ld	(hl),1		; Set Tx Ints Suspended flag
;
	exx			; Note: exret not used for speed
	ex	af,af'		; Restore entry status
	jp	intret		; Ret via RAM (ei + reti)


;------------------------------------------------------------------------------
; Transfer single byte to MIDI Output Buffer
;
; In:	a	Byte to put in MOB
;	iy	Base of MOB State Table
;
; Out:	Carry set if not enough space, else NC
;
; Ints:	DI only
;
; /af, c, hl/
;------------------------------------------------------------------------------

putmob1	di
	ld	c,a			; Keep input byte in a
	ld	a,(iy+mobfre.)
	sub	1			; (Not dec a!) Space for 1 byte ?
	ret	c			; Ret with C condition if not
;
	ld	(iy+mobfre.),a		; There is space so update free count
	ld	l,(iy+mobadd.)
	ld	h,(iy+mobadd.+1)	; Destination is at mobadd
	ld	(hl),c			; Put byte in MOB
;
	inc	(iy+mobadd.)		; Update Add pointer
	call	kikmob			; Kick off Tx ints if reqd
;
	or	a			; OK exit: set NC condition
	ret


;------------------------------------------------------------------------------
; Transfer MIDI event to MOB
;
; This is basically putmob, but is designed to simplify transferring a MIDI
; event when ix is already pointing to the base of the current PST.  It
; carries out 2 tasks before transferring the event:
;
; a) It channel-stamps the first byte of the event using PST data (ix+dschn.)
;    NB: This means it must only be used for MIDI Channel Messages and that
;    seq/perf events must be sent via a temp buffer, OR CHANNEL-STAMPING WILL
;    ALTER THEM.
;
; b) It sets up the MST pointer automatically using PST data (ix+dsmst.).
;
; 9/10/87.  This now checks for procno > 11 and if so does nothing.  This
;	    inhibits mob output from perfs (and bad ix errors)
;
; In:	b	Byte count for transfer (1 to 3)
;	hl	Pointer to lowest byte
;	ix	Base of Process State Table
;
; Ints:	DI only
;
; /af, bc, de, hl, iy/
;------------------------------------------------------------------------------

putmobe:

; Check for valid proc number
	ld	a,(ix+procno.)
	cp	12
	ccf
	ret	c		; Error ret'n if process number > 11
;
; Here if valid proc number
	ld	e,(ix+dsmst.)	; LS byte of destination MST address
	ld	d,high (mstabs)	; MS byte of all MSTs
	push	de
	pop	iy		; iy now pointing to base of MST
;
	ld	a,(hl)		; Get MIDI status byte
	and	0F0H		; Zero the channel nybble
	or	(ix+dschn.)	; Channel stamp with process dest chan
	push	hl		; Preserve
	call	putmob1		; Send channel-stamped byte
	pop	hl
;
	inc	hl		; Move up to 2nd byte
	dec	b		; Adjust byte count
	ret	z		; Return if no more
;
; If more bytes to send, drop through into putmob

;------------------------------------------------------------------------------
; Transfer block of bytes into MOB
;
; This routine transfers a block of one or more bytes into MOB.  It is
; optimised for transfers of > 1 byte.
;
; In:	b	Byte count for transfer ( >= 1 )
;	hl	Pointer to lowest byte
;	iy	Base of MOB State Table
;
; Out:	Carry set if not enough space, else NC
;
; Ints:	DI only
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

putmob	di
	ld	a,(iy+mobfre.)
	sub	b			; Space in MOB to make transfer ?
	ret	c			; Ret with C condition if not
;
	ld	(iy+mobfre.),a		; There is space so update free count
	ld	e,(iy+mobadd.)
	ld	d,(iy+mobadd.+1)	; Destination is at mobadd
;
; Set up regs for special fast loop
	ld	a,d			; Keep MSB of Add pntr in a
	ld	c,b
	ld	b,0			; Put byte count in bc
;
.loop	ldi				; Transfer byte, update pntrs & count
	ld	d,a			; Restore MSB of Add pntr
	jp	pe,.loop		; Loop till whole block transferred
					; (pe condition means bc not = 0)
;
	ld	(iy+mobadd.),e		; Update Add pointer
	call	kikmob			; Kick off Tx ints if reqd
;
	or	a			; OK exit: set NC condition
	ret


;------------------------------------------------------------------------------
; Kick off MOB emptying
;
; This routine should be called anytime bytes have been inserted in a MOB.  It
; checks whether transmit interrupts were previously suspended because MOB
; became empty, and if so takes a byte from the MOB and puts it to the SIO,
; thus restarting Tx interrupts.
;
; In:	iy	Base of MOB State Table
;
; Ints:	DI only
;
; /af, c, hl/
;------------------------------------------------------------------------------

kikmob	di
	bit	0,(iy+tisfg.)		; Tx Ints suspended ?
	ret	z			; If not, nothing to do
;
	ld	a,(iy+mobfre.)
	cp	MOBLEN			; Check that MOB now has data
	ret	z			; If not, nothing to do


; * Here if there is data in MOB

	ld	c,(iy+siod.)		; Get SIO data address for this O/P
	ld	l,(iy+mobrem.)
	ld	h,(iy+mobrem.+1)	; hl now pointing to MOB remove addr
	ld	a,(hl)			; Pick up byte
	out	(c),a			; Send it to SIO
;
	inc	(iy+mobrem.)		; Bump remove pointer (100H auto-loop)
	inc	(iy+mobfre.)		; Bump free count
	res	0,(iy+tisfg.)		; Reset Tx Ints Suspended flag
	ret


;------------------------------------------------------------------------------
; MOB limiter routine.
;
; This checks that the freespace in the MOB attached to the current process
; is > a supplied value.  If not, it returns a C condition as warning.
;
; In:	a	Value to compare freespace against
;	ix	Base of Process State Table
;
; Out:	C set if freespace <= supplied value
;
; /f/						*** DI removed 2/9/87 ***
;------------------------------------------------------------------------------

moblim	push	hl
	ld	l,(ix+dsmst.)	; LS byte of destination MST address
	ld	h,high (mstabs)	; MS byte of all MSTs
	cp	(hl)		; Supplied val minus freespace.  WARNING: This
				; assumes free count is the first entry in MST!
	ccf
	pop	hl
	ret


;------------------------------------------------------------------------------
; CTC Ch 0 interrupt: Sync input
;
; This interrupt is only significant if Sync In clocking is selected; otherwise
; it is ignored.
;
; The handling of external clocks is described in the MPS Software Notes.
;
; Note: 'MC' = Master Clock, 'IC' = Input Clock
;
; /Alt set/
;------------------------------------------------------------------------------

synint	ex	af,af'
	exx
	ld	a,(cksrce)	; Clock source
	cp	2		; Is it Sync In ?
	jr	z,.L10		; Jump if so


; * Clock source is not Sync In so switch off ints on this channel

	ld	a,C_DCR		; Dis ints, counter, no TC, reset
	out	(ctc0),a	; Output to CTC Ch 0
	jp	exret


; * Clock source is Sync In.  Now check input clock rate

.L10	ld	a,(icppqn)	; IC ppqn
	cp	96		; Sync In at 96 ppqn ?
	jr	nz,icipl	; If not, jump to IC interpolator


; * Sync In at 96 ppqn

	ld	a,C_ETFR	; En ints, timer/256, TC follows, reset
	out	(ctc1),a	; Send to master clock channel
	ld	a,1		; Set MC tc to minimum ...
	out	(ctc1),a	; ... MC will int after 64 uS
	ld	(tc1),a
	jp	exret


; * Input Clock interpolator: here if IC is 24 or 48 ppqn
;   Note : MIDI clocking joins Sync In clocking here

icipl	ld	b,1		; Default val to add to or sub't from tc1
	ld	a,(iccnt)	; Countdown of MC ints since last IC int
	or	a
	jr	z,.L40		; Jump if count = 0
	jp	p,.L60		; Jump if > 0


; * Count is < 0, so MC is running considerably too fast

	neg			; Turn count into +ve number (count')
	cp	22		; Check it's < 22
	jp	nc,exret	; If not, then error so quit
;
	ld	b,a
	sla	b
	sla	b
	sla	b		; b = 8 * count'


; * Here in all cases where MC is too fast.  b has value to add to tc1

.L40	ld	a,(tc1)
	add	a,b		; tc1 + b reg


; * Here when new tc1 is in a.  Update tc1 & CTC then reload count

	cp	MAXTC1+1	; First check new tc1 is <= max allowed val
	jr	c,.L54		; Jump if ok
	ld	a,MAXTC1	; If not, use max tc1
;
.L54	ld	(tc1),a		; Update tc1 in memory
	ld	b,a
;
	ld	a,C_ETFR	; En ints, timer/256, TC follows, RESET
	out	(ctc1),a
	ld	a,b		; Get new tc1
	out	(ctc1),a	; Send to CTC
;
	ld	a,(icsf)
	ld	(iccnt),a	; count := icsf
	jp	exret


; * Count is > 0, so MC is running too slow

.L60	ld	c,a		; Keep count in c
	cp	1		; Is count = 1 ?
	jr	z,.L70		; Jump if so
;
	cp	5		; Check count <= 4
	jp	nc,exret	; If not, then error so quit


; * Count is > 1 so MC is running considerably too slow

	ld	b,a
	sla	b
	sla	b
	sla	b		; b = 8 * count


; * Here in all cases where MC is too slow.  b has value to sub from tc1

.L70	ld	a,(tc1)
	sub	b		; tc1 - b reg


; * Here when new tc1 is in a.  Update tc1 & CTC then reload count

	cp	MINTC1		; First check new tc1 is > min allowed val
	jr	nc,.L74		; Jump if ok
	ld	a,MINTC1	; If not, use min tc1
;
.L74	ld	(tc1),a		; Update tc1 in memory
	ld	b,a
;
	ld	a,C_ETF		; En ints, timer/256, TC follows, NO RESET
	out	(ctc1),a
	ld	a,b		; Get new tc1
	out	(ctc1),a	; Send to CTC
;
	ld	a,(icsf)
	add	a,c		; count := count + icsf
	ld	(iccnt),a
	jp	exret


;------------------------------------------------------------------------------
; CTC Ch 1 interrupt: Master Clock
;
; This interrupt (and only this interrupt) drives the clocker - even if
; external input clocking is selected.
;
; The handling of Master & Input Clocks is described in the MPS Software Notes.
;
; Note: 'MC' = Master Clock, 'IC' = Input Clock
;
; /Alt set/
;------------------------------------------------------------------------------

mcint	ex	af,af'
	exx
	ld	a,(cksrce)	; Clock source
	or	a		; Is it internal ?
	jr	z,clocker	; If so, run clocker


; * External input clocking.  Now check clocking rate

	ld	a,(icppqn)	; IC ppqn
	cp	96		; 96 ppqn ?
	jr	nz,.L10		; Jump if not


; * IC is 96 ppqn

	ld	a,C_DTR		; Dis ints, timer/256, reset
	out	(ctc1),a	; Send to master clock channel to switch it off
	jr	clocker


; * IC is 24 or 48 ppqn

.L10	ld	hl,iccnt	; Count of MC ints since last IC pulse
	dec	(hl)
	jp	p,clocker	; If count >= 0 run clocker
;
	ld	a,(hl)
	neg			; It's safer to limit check on +ve value
	cp	25		; Count > -25 ?
	jp	c,exret		; If so, no more on this int.
				; Keep decing count on future MC ints


; * Count <= -25 so assume IC has stopped.  Re-init ready for restart

	xor	a
	ld	(iccnt),a	; Count := 0
	ld	a,MINTC1
	ld	(tc1),a		; Set tc1 to fastest
;
	ld	a,C_DTR		; Dis ints, timer/256, reset
	out	(ctc1),a	; Send to master clock channel to switch it off
	jp	exret


;------------------------------------------------------------------------------
; Clocker: This is the master clock.  It is entered from the MC interrupt at
;	   96 ppqn.
;
; The code for stopped & run modes is largely different & uses different
; variables; this ensures that the run state can be picked up intact if the
; the user does a RUN - STOP - RUN in PLAY modes.  (The only exception is the
; flash on-time countdown, which is trivial.)
;
; Note:	This is designed to be jumped into from an interrupt routine which has
;	swapped in the alt reg set.  It returns from int via exret.
;
;------------------------------------------------------------------------------

clocker	ld	a,(locatfg)	; Locater flag
	or	a		; Is a locate taking place?
	jr	nz,.loc		; Jump if so


; * Here if locate NOT taking place

	ld	a,(running)
	or	a		; Is clock running?
	jr	z,.stopd	; Jump if not


; * Here in run modes

	call	incct		; Inc Current Time
	call	runcnts		; Run counters (moc, rq, q & bt)
	call	mtswit		; Met pulse & flash-on timer/switch
	jp	exret


; * Here when clocked stopped - only action is to flash leds

.stopd	call	sfl		; Stopped LED flasher
	call	mtswit		; Met pulse & flash-on timer/switch
				; (This also ensures met goes off when stopped)
	jp	exret


; * Here if locate taking place.  If ext clock, keep sync using curtimc.

.loc	ld	a,(cksrce)
	or	a
	call	nz,incctc	; If external clock inc curtimc
	jp	exret


;------------------------------------------------------------------------------
; Current Time Incrementors
;
; /f, hl/
;------------------------------------------------------------------------------

; * Here to inc curtimc (during locate)

incctc	ld	hl,curtimc
	jr	incct.com


; * Here to inc normal current time

incct	ld	hl,curtim
.com	inc	(hl)		; LSB
	ret	nz
;
	inc	hl
	inc	(hl)		; Mid byte
	ret	nz
;
	inc	hl
	inc	(hl)		; MSB
	ret


;------------------------------------------------------------------------------
; Run counters.
;
; This routine runs the following down-counters, calling the appropriate
; action routines and restarting the count when the counters reach 0:
;
;	Rel quant counter (rqcnt)
;	12 x quant counters (in qtab)
;	MIDI output clock counter (moccnt)
; 	Beat size/metronome/LED flash counter (bsizcnt)
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

runcnts:

; * RQ counter

	ld	hl,rqcnt
	dec	(hl)
	jr	nz,.L40		; Jump if not
;
	ld	a,(rqlev)
	ld	(hl),a


; * 12 x Quant counters

.L40	ld	hl,qtab		; qtab is 12 3-byte entries: cnt/lev/flag
	ld	b,0CH
;
.loop	dec	(hl)
	jr	z,.act		; If so, action reqd
;
	inc	l
	inc	l
	inc	l		; Move up 3 bytes to next entry
	djnz	.loop
	jr	.L60
;
.act	ld	e,l
	ld	d,h
	inc	l
	ld	a,(hl)		; Get qlevel
	ld	(de),a		; Reload q counter with it
	inc	l
	ld	(hl),1		; Set flag
	inc	l
	djnz	.loop


; * MIDI output clock counter

.L60	ld	hl,moccnt
	dec	(hl)
	call	z,mocact	; If 0, call MOC action rtn


; * Beat size counter
;   NB: This counter must come last, as btact re-syncs the other counters.
;	Signif. transitions of the other counters are lost if this is not last.

	ld	hl,bsizcnt
	dec	(hl)
	call	z,btact		; If 0, call beat action routine
	ret


;------------------------------------------------------------------------------
; MIDI Output Clock (MOC) action routine
;
; In:	hl pointing to moccnt
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

mocact	ld	(hl),4		; Restart countdown
;
	ld	a,(mocctl)	; MOC control byte
	or	a		; Any bits set ?
	ret	z		; If not, no MOCs active


; * Here if at least 1 MOC is active

	ld	c,a		; MOC control byte to c
;
	push	iy		; Must not be altered by this routine!
	ld	iy,mstabs
	ld	b,4		; Loop count: MOC on any of 4 O/P busses
;
.loop	bit	0,c		; MOC active on this bus ?
	jr	z,.nxt		; If not, jump to next bus
;
	push	bc
	ld	a,MI_CK		; MIDI clock event
	call	putmob1		; Put in MOB
	pop	bc
;
.nxt	srl	c		; Shift next control bit into bit 0
	ld	de,MSTLEN	; Length of 1 MOB state table
	add	iy,de		; Move up to next MST
	djnz	.loop		; Loop for 4 busses
;
	pop	iy
	ret


;------------------------------------------------------------------------------
; Beat action routine.
;
; This is called when the beat size counter reaches 0.  It handles the
; following:
; 1. Sets btfg to tell b/g code that a beat has occured.  (Eg used in RR mode
;    to cause a redisplay of current time.)
; 2. Force all other counters into sync with this one.  (Reqd during config
;    changes, etc.)
; 3. Metronome control.
; 4. LED flashing.
; 5. Control of the beat of bar downcounter. (Handles long flash & met times,
;    etc.)
;
; In:	hl pointing to bsizcnt
;
; /af, b, de, hl/
;------------------------------------------------------------------------------

btact	ld	a,(btsiz)	; Beat size is 48, 96 or 192
				;   (depends on Time Sig denominator)
	ld	(hl),a		; Restart beat size count with this value
;
	ld	a,1
	ld	(btfg),a	; Flag to b/g code that a beat has occured


; * Force all other counters to sync up with beat by setting to max

	ld	a,(btsiz)
	ld	(sflcnt),a	; Stopped mode LED flasher
;
	ld	a,4		; (MIDI output clock always 24 ppqn)
	ld	(moccnt),a
;
	ld	a,(rqlev)
	ld	(rqcnt),a


; * 12/12/87:  Don't switch on metronomes during locate

	ld	a,(locatfg)
	or	a
	jr	nz,.L30		; Jump if locating


; * Metronome control.
;   Note that Metronome Output is always active

	ld	a,(ancoima)	; Image of ancillary port output bits
	set	met#,a		; Metronome bit on
	call	ancout		; Update image, apply inversion mask & output
;
	ld	a,(mtctl)	; Metronome control byte
	bit	0,a		; Internal met (buzzer) enabled ?
	jr	z,.L30		; Jump if not
;
	ld	a,(modeno)
	bit	1,a		; Are we in a record mode?
	jr	z,.L30		; If not, internal buzzer ALWAYS off
;
	xor	a
	out	(buzzer),a	; Buzzer on


; * Switch on flashing LEDs

.L30	ld	hl,ontab	; LEDs on table
	ld	de,fltab	; LEDs flashing table
	ld	b,2		; Count - only LEDs in 1st 2 banks can flash
	ld	c,ledbk0
;
.loop	ld	a,(de)		; Get FLASH byte (bits = 0 if flashing)
	and	(hl)		; Negative-OR with On byte to ensure that ...
				; ... on LEDs stay on !
	call	intx1		; See below
	djnz	.loop		; Loop for the 2 banks


; * Set display flash on countdown

	ld	a,DFO
	ld	(dfocnt),a


; * Determine position in bar & set met/LED on times accordingly

	ld	hl,btcnt	; Beat (of bar) count
	dec	(hl)
	jr	z,.long		; If on first beat, set long on-times
;
.short	ld	a,MTO_S		; Met-on short time
	ld	(mtocnt),a	; Init on-time count
	ld	a,FLO_S		; Flash-on short time
	ld	(flocnt),a	; Init on-time count
	ret


; * This is first beat of bar - set long met & flash times

.long	ld	a,(nbeats)	; No of beats in bar (1 - 32)
	ld	(hl),a		; Restart beat count with this value
;
	ld	a,MTO_L		; Met-on time is long as this is 1st beat
	ld	(mtocnt),a	; Init on-time count
	ld	a,FLO_L		; Flash-on time is also long
	ld	(flocnt),a	; Init on-time count
;
	ld	a,(ontab+3)
	set	rs#,a		; Run/Stop LED blip - switch off here
	out	(ledbk3),a
	ret


;------------------------------------------------------------------------------
; Metronome pulse & flash-on timer/switch
;
; Handles countdown of met pulse length & LED on time, then switches off
;
; /af, b, de, hl/
;------------------------------------------------------------------------------

; * Metronome switch-off timing

mtswit	ld	a,(mtocnt)	; Metronome on-time count
	or	a		; Zero already ?
	jr	z,.leds		; If so, no met action - go handle LEDs
;
	dec	a
	ld	(mtocnt),a
	jr	nz,.leds	; If count still not zero go handle LEDs


; * Met on-time count is zero, so switch off metronome
;   Note: always switches both mets off, ignoring mtctl

	ld	a,1		; Bit 0 high
	out	(buzzer),a	; Buzzer off
;
	ld	a,(ancoima)	; Image of ancillary port output bits
	res	met#,a		; Metronome bit off
	call	ancout		; Update image, apply inversion mask & output


; * LED switch-off timing

.leds	ld	a,(flocnt)	; LED on-time count
	or	a		; Zero already ?
	jr	z,.dis		; If so, handle display flashing flag
;
	dec	a
	ld	(flocnt),a
	jr	nz,.dis		; If count still not 0, no more to do for LEDs


; * LED on-time count is zero, so switch off flashing LEDs

	ld	hl,ontab	; LEDs on table
	ld	b,2		; Count - only LEDs in 1st 2 banks can flash
	ld	c,ledbk0
;
.L35	ld	a,(hl)		; Pick up static on/off states ...
				; ... these don't change during flashing
	call	intx1		; See below
	djnz	.L35		; Loop for the 2 banks


; * Run/stop LED blipper - restore proper ledbk3 state here

	ld	a,(ontab+3)
	out	(ledbk3),a


; * Display flasher - sets dfofg when countdown expires

.dis	ld	a,(dfocnt)	; Display on-time count
	or	a		; Zero already ?
	ret	z		; If so, nothing to do
;
	dec	a
	ld	(dfocnt),a
	ret	nz		; If still not 0, nothing to do
;
	ld	a,1
	ld	(dfofg),a	; Set "display flash off" flag
	ret


;------------------------------------------------------------------------------
; LED flasher routine used in stopped modes
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

sfl	ld	hl,sflcnt
	dec	(hl)
	ret	nz		; No action till sfl count reaches zero
;
	ld	a,(btsiz)	; Use beat size (48, 96 or 192)
				;   (depends on Time Sig denominator)
	ld	(hl),a		; Restart sfl count with this value


; * Switch on flashing LEDs

.L30	ld	hl,ontab	; LEDs on table
	ld	de,fltab	; LEDs flashing table
	ld	b,2		; Count - only LEDs in 1st 2 banks can flash
	ld	c,ledbk0
;
.L35	ld	a,(de)		; Get FLASH byte (bits = 0 if flashing)
	and	(hl)		; Negative-OR with On byte to ensure that ...
				; ... On LEDs stay on !
	call	intx1		; See below
	djnz	.L35		; Loop for the 2 banks


; * Set short on-time

	ld	a,FLO_S		; Flash-on short time
	ld	(flocnt),a	; Init on-time count
	ret


;------------------------------------------------------------------------------
; Compression subroutine
;------------------------------------------------------------------------------

intx1	out	(c),a
	inc	hl
	inc	de
	inc	c
	inc	c
	ret


;------------------------------------------------------------------------------
; Poller interrupt (CTC Ch3)
;
; CTC Ch3 interrupts at a constant speed (16.4 mS) in all modes.  During a
; poll the state of the front-panel keys and the ancillary input signals are
; read in and changes result in events being put into the Input Buffer.  A
; mask mechanism is provided which allows only the reqd transitions to be
; reported - all others will be ignored (unwanted key presses produce an
; error beep).
;
; The trigger profile keys are treated differently from others.  The current
; TP is used to turn TP key transitions into either a low-byte or a high-byte
; TP specifier which is placed in the Input Buffer.  The background code
; should ensure that this specifier is used to replace the appropriate byte of
; the current TP once any necessary TP change operations have been carried out.
;
; Ancillary signal handling in this routine uses the internal On/Off
; representation rather than the interface-level High/Low representation
; (ie post-inversion mask).
;
; Note 9/8/87:	Optimised for case where no key transitions have occured.
;
;
; This interrupt also handles the following:
;
; 1. Polling for cart present when cart mem is selected.  This is done by
;    reading in the state of the CARTPRES' line (PIO chan A, bit 2); if low,
;    a cart is present.  If this is not the case a CARTNP event is put in the
;    ib, telling the background code to issue a user warning then restart the
;    system.
;
; 2. Countdown on error beeps, switching off the beep after SBEEP or LBEEP
;    polls.
;
;
; In:	oldtab  7-byte table holding previous states of keys & anc input
;		signals (pre polarity mask).
;		Bytes 0 - 5 : Old key states
;			  6 : Old ancillary state
;		Key bits: 0 = pressed, 1 = released
;		Anc bits: 0 = Low, 1 = High
;
;	mtabptr	Pointer to 14 byte mask table
;		Bytes 0 - 11 :	Key press & release masks (alternately)
;			  12 :  Ancillary On signal mask (post inv'n mask)
;			  13 :  Ancillary Off signal mask (post inv'n mask)
;		Bits = 1 to pass event
;
;  /Alt set/
;------------------------------------------------------------------------------

polint	ex	af,af'
	exx


; * Set up regs for quick poll

	ld	hl,oldtab	; Table of previous key/ancillary states
	ld	c,keybk0	; Lowest bank
	ld	b,6		; Poll 6 banks


; * Quick polling loop - checks for any transitions

.loop	in	a,(c)
	xor	(hl)		; Any transitions?
	call	nz,polkys	; If so, do full key poll
	inc	hl
	inc	c
	inc	c		; Next key bank is up 2
	djnz	.loop


; * Quick ancillary poll

	in	a,(piobd)	; Get new ancillary input states
	and	00010111B	; Mask out unused & O/P bits
	ld	b,a
	xor	(hl)		; Any transitions?
	call	nz,polanc	; If so, do full ancillary poll


; * Cart present check

	ld	a,(memima)	; Use mem image to determine whether cart is
				;   selected, as membnk variable can't be read!
	bit	1,a		; Is Cart selected ?
	jr	z,.L60		; Jump if not
;
	in	a,(pioad)
	bit	2,a
	jr	z,.L60		; Jump if cart is present
;
	ld	a,CARTNP
	call	putib1		; Put CARTNP event in ib


; * Beep off handling

.L60	ld	a,(beepcnt)	; Countdown from SBEEP or LBEEP
	or	a		; Already zero ?
	jr	z,.L80		; Jump if so
;
	dec	a
	ld	(beepcnt),a
	jr	nz,.L80		; Jump if count still not zero
;
	ld	a,1		; Count reached zero, so switch buzzer off
	out	(buzzer),a


; * Timeout handling: decs timout to 0 unless inhibited

.L80	ld	a,(timout)
	or	a		; Timeout countdown alraedy zero?
	jp	z,exret		; Exit if so
;
	cp	T_INH		; Timeout inhibited?
	jp	z,exret		; Exit if so
;
	dec	a
	ld	(timout),a
	jp	exret


;------------------------------------------------------------------------------
; Key poller
;
; This is called from polint when a key transition is detected.  It handles
; masking and the first level of decoding.  See comments above polint for more
; info.
;
; In:	c holding I/O address of current key bank
;	hl pointing to current oldtab entry
;	b holding bank countdown (6 - 1)
;
; /af, de/
;------------------------------------------------------------------------------

polkys	push	bc
	ld	a,6
	sub	b
	ld	(kbnkno),a	; kbnkno is value 0 - 5
;
	push	hl
	rlca			; 2 x kbnkno
	ld	e,a
	ld	d,0
	ld	hl,(mtabptr)
	add	hl,de
	ex	de,hl		; de now pointing to mask table Press entry
	pop	hl		; hl pointing to oldtab entry


; * Do full poll of key bank

	in	a,(c)		; a := NEW
	ld	b,a		; b := NEW
	cpl			; a ;= NEW'
	and	(hl)		; a := NEW'.OLD    (press bits now 1 in a)
	jr	z,.rl		; If no bits set, go look for rlse events
;
; Here if key has been pressed - apply mask
	ex	de,hl		; Point hl at msktab entry
	and	(hl)		; Apply mask
	push	af		; Keep f
	call	nz,kpress	; If any bits set after msking then valid press
	pop	af		; Restore f
	call	z,sbeep		; Masked out key press causes beep
	ex	de,hl		; Restore: hl - oldtab, de - msktab
;
.rl	inc	de		; Move up mask table pointer
	ld	a,(hl)		; a := OLD
	cpl			; a := OLD'
	and	b		; a := NEW.OLD'   (release bits now 1 in a)
	jr	z,.fin		; Finished if no bits set
;
; Here if key has been released - apply mask
	ex	de,hl		; Point hl at msktab entry
	and	(hl)		; Apply mask
	call	nz,krlse	; If any bits set after msking then valid rlse
	ex	de,hl		; Restore: hl - oldtab, de - msktab


; * Here when poll finished

.fin	ld	(hl),b		; Update oldtab (OLD := NEW)
	pop	bc
	ret


;------------------------------------------------------------------------------
; Ancillary poller
;
; This is called from polint when an ancillary transition is detected.  It
; handles masking and the first level of decoding.  See comments above polint
; for more info.
;
; In:	a holding old/new XOR byte
;	b holding new value
;	hl pointing to oldtab ancillary entry
;
; /af, bc, de, hl/
;------------------------------------------------------------------------------

polanc	ld	c,a		; Keep XOR in c
	bit	trg#,c		; Is trig input high (latched on)?
	call	nz,clrtrig	; If so, clear it
;
	ld	a,(ancpmsk)	; Get ancillary polarity mask
	and	00000111B	; Mask out trig & output bits
	xor	b		; Apply pol mask - this is true NEW value
;
	res	trg#,b
	ld	(hl),b		; Update oldtab with trg# bit always reset
;
; ON transition handling
	ld	b,a		; Keep NEW in b
	and	c		; a := NEW.XOR: These are ON bits
;
	ld	hl,(mtabptr)	; Mask table pointer
	ld	de,12		; Ancillary On mask is entry 12
	add	hl,de		; hl now pointing to On mask
;
	and	(hl)		; Apply mask
	call	nz,ancon	; Call if any bits set after masking
;
; OFF transition handling
	ld	a,b		; a := NEW
	cpl			; a := NEW'
	and	c		; a := NEW'.XOR: These are OFF bits
;
	inc	hl		; Move up mask pointer to Anc Off
	and 	(hl)		; Apply mask
	call	nz,ancof	; Call if any bits set after masking
;
	ret


;------------------------------------------------------------------------------
; Key press handler
;
; The poller interrupt calls this routine when one or more valid key presses
; in a single bank has been detected.  This routine will turn all presses into
; events and place them in the input buffer.
;
; Most key presses result in single-byte ID codes being put in ib.  TP key
; presses result in 2 or 3 byte TP specifiers being put in ib.
;
; In:	a	press byte (Bit = 1 means key has been pressed)
;	kbnkno	Bank number (0 - 5)
;
; /af/
;------------------------------------------------------------------------------

kpress	push	bc
	push	de
	push	hl
	ld	c,a		; Keep press byte in c


; * Check for & handle bank 2 (low TP keys)

	ld	a,(kbnkno)
	cp	2		; Is this bank 2 (low TP) ?
	jr	nz,.L10		; Jump if not
;
	ld	a,(curtp)
	xor	c		; Invert all bits where key is pressed
;
	ld	b,a		; Keep new TP value in b
	xor	a
	srl	b		; Do shift to make TP value < 80H
	rla			; Keep shifted bit in a
;
	ld	hl,evbufp+2	; Point to top of temp buffer
	ld	(hl),a
	dec	hl
	ld	(hl),b
	dec	hl
	ld	(hl),LTPSPE	; ID byte for low TP specifier
;
	ld	b,3		; Byte count
	call	putib		; Put event in ib
	jr	.exit


; * Check for & handle bank 3 (high TP keys etc)

.L10	ld	a,(kbnkno)
	cp	3		; Is this bank 3 (high TP, etc) ?
	jr	nz,.L20		; If not then jump
;
	ld	a,00011111B	; Mask to separate TP bits from others
	and	c		; Apply to press byte
	jr	z,.L15		; Jump if no high TP bits set - must be other
;				    bank 3 keys
;
; Press byte includes high TP keys - insert high TP specifier in ib
	ld	hl,curtp+1
	xor	(hl)		; Invert all bits where key is pressed
	and	00011111B	; Ensure ONLY TP bits set in HTP specifier
;
	ld	hl,evbufp+1	; Point to top of temp buffer
	ld	(hl),a
	dec	hl
	ld	(hl),HTPSPE	; ID byte for a high TP specifier
;
	ld	b,2
	push	bc
	call	putib		; Put high TP event in input buffer
	pop	bc
;
; Handle non-TP bits in bank 3
.L15	ld	a,c
	and	01100000B	; Isolate valid non-TP bits (prf# & rs#)
	jr	z,.exit		; If these not set, no action
	ld	c,a		; Update press byte with TP bits masked out
	jr	.L30		;   and handle like normal banks


; * Check for & handle ENTER key (Single key in bank 5)

.L20	ld	a,(kbnkno)
	cp	5		; Is this bank 5 ?
	jr	nz,.L30		; If not then jump
;
	ld	a,ENT_P		; ENTER key press event
	call	putib1		; Put single byte in input buffer
	jr	.exit


; * Turn bank no (0, 1, 3, or 4) into bank offset

.L30	ld	a,(kbnkno)
	rlca			; 2 x kbnkno
	rlca			; 4 x
	rlca			; 8 x
	ld	d,a		; Bank offset (0, 8, 18H or 20H) now in d


; * Isolate each set bit in press byte & call $1key to put code in ib

	ld	b,8		; Loop count - check for 8 keys
;
.loop	bit	7,c		; Is bit set in press byte ?
	call	nz,.L1key	; If so, handle one key press
	sla	c		; Get next press bit
	djnz	.loop
;
.exit	pop	hl
	pop	de
	pop	bc
	ret


;-------------------------  LOCAL SUBROUTINE  ---------------------------------
;
; Called when a single key press has been isolated.   This translates it into
; the ID byte code & puts it in the ib.
;
; In:	d	Bank offset ( 0, 8, 18H or 20H)
;	b	keybit number+1
;
; /af, hl/
;------------------------------------------------------------------------------

.L1key	push	bc
	dec	b
	ld	a,b		; Keybit no (0 - 7) to a
	add	a,d		; Add bank offset


; a now has a temp code in range 00H - 27H  representing key pressed
; Possible values: 	00 - 0B: CKEY
;			0C - 0F: TEM/CNF/RE/PLY
;			1D - 1E: PRF/RS
;			20 - 27: Function key


; * Now turn code into ID byte

	cp	0CH		; < 0CH ?
	jr	c,.ckey		; Jump if so - control key
	cp	20H		; >= 20H ?
	jr	nc,.fkey	; Jump if so - function key
;
	ld	hl,.ttab	; Translation table for other values
	call	ctrans		; Call gen-purpose code translator
	call	nc,putib1	; If code translated OK, put in input buffer
;
	pop	bc
	ret


; * Control & Function key translation to ID byte

.ckey	add	a,CKEY_P	; Control key press
	jr	.putb
;
.fkey	add	a,FKEY_P - 20H	; Function key press
;
.putb	call	putib1
	pop	bc
	ret


; * Key press translation table

.ttab	defb	.len
	defb	0CH
	defb	TEM_P		; Tempo key press
	defb	0DH
	defb	CNF_P		; Config key press
	defb	0EH
	defb	RE_P		; Rec/Edit key press
	defb	0FH
	defb	PLY_P		; Play key press
	defb	1DH
	defb	PRF_P		; Performance key press
	defb	1EH
	defb	RS_P		; Run/Stop key press
.len	equ	($-.ttab-1)/2	; Length (no of entries)


;------------------------------------------------------------------------------
; Key release handler
;
; The poller interrupt calls this routine when one or more valid key releases
; in a single bank has been detected.  This routine will turn all valid
; releases into events and place them in the input buffer.
;
; Note: TP key releases are ignored.  (This routine should not even get called
;	for these if mask has been set up properly.)
;
; In:	a	Release byte ( Bit = 1 means key has been released )
;	kbnkno	Bank number (0 - 5)
;
; /af/
;------------------------------------------------------------------------------

krlse	push	bc
	push	de
	push	hl
	ld	c,a		; Keep release byte in c


; * Check for & ignore TP key releases

	ld	a,(kbnkno)
	cp	2		; Is this bank 2 (low TP) ?
	jr	z,.exit		; If so, exit
;
	cp	3		; Is this bank 3 (includes high TP) ?
	jr	nz,.L20		; If not then jump
;
	ld	a,01100000B	; Mask to isolate the non-TP bits (prf# & rs#)
	and	c		; Apply to release byte
	jr	z,.exit		; Exit if no other bits set
	ld	c,a		; Update release byte
	jr	.L30


; * Check for & handle ENTER key (Single key in bank 5)

.L20	ld	a,(kbnkno)
	cp	5		; Is this bank 5 ?
	jr	nz,.L30		; If not then jump
;
	ld	a,ENT_R		; ENTER key release event
	call	putib1		; Put single byte in input buffer
	jr	.exit


; * Turn bank no (0, 1, 3, or 4) into bank offset

.L30	ld	a,(kbnkno)
	rlca			; 2 x kbnkno
	rlca			; 4 x
	rlca			; 8 x
	ld	d,a		; Bank offset (0, 8, 18H or 20H) now in d


; * Isolate each set bit in release byte & call $1key to put code in ib

	ld	b,8		; Loop count - check for 8 keys
;
.loop	bit	7,c		; Is bit set in release byte ?
	call	nz,.L1key	; If so, handle one key release
	sla	c		; Get next release bit
	djnz	.loop
;
.exit	pop	hl
	pop	de
	pop	bc
	ret


;-------------------------  LOCAL SUBROUTINE  ---------------------------------
;
; Called when a single key release has been isolated.   This translates it into
; the ID byte code & puts it in the ib.
;
; In:	d	Bank offset ( 0, 8, 18H or 20H)
;	b	keybit number+1
;
; /af, hl/
;------------------------------------------------------------------------------

.L1key	push	bc
	dec	b
	ld	a,b		; Keybit no (0 - 7) to a
	add	a,d		; Add bank offset


; a now has a temp code in range 00H - 27H  representing key released
; Possible values: 	00 - 0B: CKEY
;			0C - 0F: TEM/CNF/RE/PLY
;			1D - 1E: PRF/RS
;			20 - 27: Function key


; * Now turn code into ID byte

	cp	0CH		; < 0CH ?
	jr	c,.ckey		; Jump if so - control key
	cp	20H		; >= 20H ?
	jr	nc,.fkey	; Jump if so - function key
;
	ld	hl,.ttab	; Translation table for other values
	call	ctrans		; Call gen-purpose code translator
	call	nc,putib1	; If code translated OK, put in input buffer
;
	pop	bc
	ret


; * Control & Function key translation to ID byte

.ckey	add	a,CKEY_R	; Control key release
	jr	.putb
;
.fkey	add	a,FKEY_R - 20H	; Function key release
;
.putb	call	putib1
	pop	bc
	ret


; * Key release translation table

.ttab	defb	.len
	defb	0CH
	defb	TEM_R		; Tempo key release
	defb	0DH
	defb	CNF_R		; Config key release
	defb	0EH
	defb	RE_R		; Rec/Edit key release
	defb	0FH
	defb	PLY_R		; Play key release
	defb	1DH
	defb	PRF_R		; Performance key release
	defb	1EH
	defb	RS_R		; Run/Stop key release
.len	equ	($-.ttab-1)/2	; Length in bytes


;------------------------------------------------------------------------------
; Ancillary On transition handler
;
; The poller interrupt calls this routine when one or more valid On transitions
; have been detected on the ancillary input.  This routine turns these into
; ancillary events and places them in the input buffer.
;
; In:	a	On byte ( Bit = 1 for each Anc On transition )
; /af/
;------------------------------------------------------------------------------

ancon	push	bc
	push	hl
	ld	b,a		; b is not altered by putib1
;
	ld	a,RSF_ON	; Run/Stop footswitch On
	bit	rsf#,b
	call	nz,putib1
;
	ld	a,ENF_ON	; Enter footswitch On
	bit	entf#,b
	call	nz,putib1
;
	ld	a,CF_ON		; Control footswitch On
	bit	ctlf#,b
	call	nz,putib1
;
	ld	a,TRIG
	bit	trg#,b
	call	nz,putib1
;
	pop	hl
	pop	bc
	ret


;------------------------------------------------------------------------------
; Ancillary Off transition handler
;
; The poller interrupt calls this routine when one or more valid Off
; transitions have been detected on the ancillary input.  This routine turns
; these into ancillary events and places them in the input buffer.
;
; In:	a	Off byte ( Bit = 1 for each Anc Off transition )
; /af/
;------------------------------------------------------------------------------

ancof	push	bc
	push	hl
	ld	b,a		; b is not altered by putib1
;
	ld	a,RSF_OF	; Run/Stop footswitch Off
	bit	rsf#,b
	call	nz,putib1
;
	ld	a,ENF_OF	; Enter footswitch Off
	bit	entf#,b
	call	nz,putib1
;
	ld	a,CF_OF		; Control footswitch Off
	bit	ctlf#,b
	call	nz,putib1
;
	pop	hl
	pop	bc
	ret


;------------------------------------------------------------------------------
; Wheel & Cart Port Interrupt
;
; This interrupt occurs when PIO Port A detects a high transition on either of
; the wheel inputs (bit 0 = ckwise, bit 1 = antickwise).
;
; Pulses on the wheel inputs are scaled by the wheel scaling factor (whsf).
; When the number of input pulses has counted down from whsf, a 'significant
; pulse' occurs.  This can cause several possible actions depending on the
; wheel action control variable (whact).  The currently assigned values are:
;
;	whact = 00H - 7FH :  Put a wheel event (WHINC or WHDEC) in the ib.
;	whact = 80H - FFH :  Inc or Dec the Current Time.  REMOVED 21/10/87
;
; /Alt set/
;------------------------------------------------------------------------------

wcint	ex	af,af'
	exx
;
	in	a,(pioad)
	and	03H
	jp	z,exret		; Return if false int
;
	cp 	3
	jp	z,exret		; Also return if double pulse.


; * Wheel inc/dec handling - establish direction & apply scaling

	ld	d,1
	bit	0,a		; Clockwise ?
	jr	nz,.scal
;
	ld	d,-1
;
.scal	ld	hl,whcnt
	dec	(hl)
	jp	nz,exret	; No action if countdown still > 0
;
	ld	a,(whsf)
	ld	(hl),a		; Countdown = 0, so restart it
;
	ld	a,(whact)	; Wheel action
	bit	7,a
	jp	nz,exret	; 21/10/87: IGNORE
; !!!	jr	nz,$ct		; Jump to inc/dec Current Time


; * Here to place WHINC or WHDEC events in ib

	bit	7,d		; Direction ( +1 or -1 ) ?
	jr	nz,.ackw	; Jump if -1
;
	ld	a,WHINC
	call	putib1
	jp	exret
;
.ackw	ld	a,WHDEC
	call	putib1
	jp	exret


; * Here when wheel action is inc/dec Current Time
;
; !!! NOT USED: COMMENTED OUT 21/10/87
;$ct 	bit	7,d		; Direction ( +1 or -1 ) ?
;	push	af		; Keep Z condition
;	call	z,incct		; If dir = +1, inc CT
;	pop	af		; Restore Z condition
;	call	nz,decct	; If dir = -1, dec CT
;	jp	exret


;------------------------------------------------------------------------------
; Current Time Decrementor
;
; This is not called during Master Clock interrupts.  It is only called when
; during wheel ints when wheel action is inc/dec Current Time.
;
; This will not decrement curtim past 000000.
;
; /af, hl/
;------------------------------------------------------------------------------

decct	ld	hl,curtim
	ld	a,0FFH
	dec	(hl)		; LSB
	cp	(hl)
	ret	nz
;
	inc	hl
	dec	(hl)		; Mid byte
	cp	(hl)
	ret	nz
;
	inc	hl
	dec	(hl)		; MSB
	cp	(hl)
	ret	nz


; * Gone to FFFFFFH, so force back to 0

	ld	(hl),0
	dec	hl
	ld	(hl),0
	dec	hl
	ld	(hl),0
	ret


;############################ End of INT.ASM ##################################
