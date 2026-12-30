#!/usr/bin/env python3
"""Write an EPROM image as Intel HEX.   bin2hex.py <in.bin> <out.hex> [load-address]
The load address defaults to 0 (chip-relative, what most EPROM programmers expect)."""
import sys
data = open(sys.argv[1], 'rb').read()
base = int(sys.argv[3], 0) if len(sys.argv) > 3 else 0
with open(sys.argv[2], 'w', newline='\r\n') as f:
    for off in range(0, len(data), 16):
        chunk = data[off:off + 16]
        a = base + off
        rec = bytes([len(chunk), (a >> 8) & 0xFF, a & 0xFF, 0]) + chunk
        f.write(':' + rec.hex().upper() + '%02X' % (-sum(rec) & 0xFF) + '\n')
    f.write(':00000001FF\n')
