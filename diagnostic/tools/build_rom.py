#!/usr/bin/env python3
"""Two-pass assembler for ONLY the instruction subset in src/diag.asm."""
from pathlib import Path
import re, hashlib
ROOT = Path(__file__).resolve().parents[1]
src = ROOT / 'src/diag.asm'
# Strip comments only outside quoted strings.
lines = [re.split(r';(?=(?:[^"]*"[^"]*")*[^"]*$)', s, maxsplit=1)[0].strip() for s in src.read_text().splitlines()]
symbols = {}
base = 0xc000

def number(s):
    s = s.strip()
    if s.startswith('$'): return int(s[1:],16)
    if s.isdecimal(): return int(s)
    return symbols[s.upper()]

def word(n):
    assert 0 <= n <= 65535
    return bytes([n>>8,n&255])

def encode(op,arg,pc,first):
    def val(s): return 0 if first else number(s)
    if op in ('incb','decb','lsra'): return bytes([{'incb':0x5c,'decb':0x5a,'lsra':0x44}[op]])
    if op in ('inc','dec','asl','rol','tst'): return bytes([{'inc':0x7c,'dec':0x7a,'asl':0x78,'rol':0x79,'tst':0x7d}[op]])+word(val(arg))
    if op=='leau' and arg=='-1,u': return b'\x33\x5f'
    if op=='leax' and arg=='2,x': return b'\x30\x02'
    if op=='lda' and arg in (',x','1,x'): return bytes([0xa6,0x84 if arg==',x' else 1])

    if arg == ',s' and op in ('lda','sta'): return bytes([0xa6 if op=='lda' else 0xa7,0xe4])
    if op == 'tfr': return bytes([0x1f, {'x,d':0x10,'u,d':0x30,'y,d':0x20,'b,a':0x98,'a,b':0x89,'a,dp':0x8b,'dp,a':0xb8}[arg]])
    if op == 'leau' and arg == '1,u': return b'\x33\x41'
    if op in ('rts','swi','rti'): return bytes([{'rts':0x39,'swi':0x3f,'rti':0x3b}[op]])
    if arg == ',y+': return bytes([{'lda':0xa6,'sta':0xa7,'cmpa':0xa1}[op],0xa0])
    if op in ('pshs','puls'): 
        assert arg=='d,x'
        return bytes([0x34 if op=='pshs' else 0x35,0x16])
    if op == 'fcc': return arg[1:-1].encode('ascii')
    if op == 'fcb': return bytes(val(x) for x in arg.split(','))
    if op == 'fdb': return word(val(arg))
    if arg == ',x+': return bytes([{'lda':0xa6,'sta':0xa7,'cmpa':0xa1,'stb':0xe7,'cmpb':0xe1}[op],0x80])
    if op == 'jmp' and arg == ',y': return b'\x6e\xa4'
    if op == 'leay' and arg == '-1,y': return b'\x31\x3f'
    if op in ('beq','bne','bra','blo','bhi','bhs','bls'):
        d = 0 if first else val(arg)-(pc+2)
        assert -128 <= d <= 127, (hex(pc), op, arg, d)
        return bytes([{'beq':0x27,'bne':0x26,'bra':0x20,'blo':0x25,'bhi':0x22,'bhs':0x24,'bls':0x23}[op],d&255])
    if arg.startswith('#'):
        if op in ('ldx','ldy','cmpx','lds','cmps','ldu','cmpu','cmpy'):
            return {'ldx':b'\x8e','ldy':b'\x10\x8e','cmpx':b'\x8c','lds':b'\x10\xce','cmps':b'\x11\x8c','ldu':b'\xce','cmpu':b'\x11\x83','cmpy':b'\x10\x8c'}[op]+word(val(arg[1:]))
        return bytes([{'andcc':0x1c,'ora':0x8a,'orcc':0x1a,'lda':0x86,'bitb':0xc5,'cmpa':0x81,'cmpb':0xc1,'ldb':0xc6,'adda':0x8b,'eorb':0xc8,'anda':0x84}[op],val(arg[1:])])
    return bytes([{'sta':0xb7,'ldb':0xf6,'lda':0xb6,'jmp':0x7e,'jsr':0xbd,'stb':0xf7,'cmpb':0xf1,'cmpa':0xb1,'adda':0xbb,'std':0xfd,'cmpx':0xbc}[op]])+word(val(arg))

rom = bytearray([255])*16384
used = set()
listing = []
for first in (True,False):
    pc = base
    for line in lines:
        if not line: continue
        if line.endswith(':'):
            if first: symbols[line[:-1].upper()] = pc
            continue
        m = re.fullmatch(r'(\w+)\s+equ\s+(.+)',line,re.I)
        if m:
            if first: symbols[m[1].upper()] = number(m[2])
            continue
        parts=line.split(None,1); op=parts[0].lower(); arg=parts[1] if len(parts)>1 else ""
        if op=='org': pc=number(arg); continue
        data = encode(op,arg,pc,first)
        if not first:
            offset=pc-base
            assert 0<=offset<=len(rom)-len(data)
            for i in range(offset,offset+len(data)):
                assert not 0x3e00<=i<0x3f00, (hex(i+base),line)
                assert i not in used, (hex(i+base), line)
                used.add(i)
            rom[offset:offset+len(data)] = data
            listing.append(f'{pc:04X}  {data.hex(" ").upper():<60} {line}')
        pc+=len(data)
assert rom[-2:]==b'\xc0\x00'
out=ROOT/'build'; out.mkdir(exist_ok=True)
(out/'diag-v10-16k.bin').write_bytes(rom)
(out/'diag-v10-512k.bin').write_bytes(rom+b'\xff'*(524288-len(rom)))
(out/'diag-v10.lst').write_text('\n'.join(listing)+'\n')
for p in sorted(out.glob('*.bin')):
    print(p.name, p.stat().st_size, hashlib.sha256(p.read_bytes()).hexdigest())
(out/'SHA256SUMS').write_text(''.join(hashlib.sha256(p.read_bytes()).hexdigest()+'  '+p.name+'\n' for p in sorted(out.glob('*.bin'))))
