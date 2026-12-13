from pathlib import Path
import sys, json, struct, hashlib
p=Path(sys.argv[1]); cfg=json.loads((Path(__file__).resolve().parents[1]/'config/disk-layout.json').read_text())
k=(p/'fuzix.img').read_bytes(); fs=(p/'rootfs.img').read_bytes(); cf=(p/'cf-image.img').read_bytes()
assert len(k)==53248 and k[:2]==bytes.fromhex('6809') and k[49152:]==(p/'fuzix.high').read_bytes()
assert b'rcbus-6309' in k and b'VDP timer: 10 ticks delivered' not in k
assert len(fs)==cfg['rootfs_sectors']*512 and struct.unpack_from('>HHH',fs,512)==(12742,cfg['isize'],cfg['rootfs_sectors'])
assert len(cf)==cfg['image_size'] and cf[510:512]==b'\x55\xaa'
assert cf[450]==0x83 and struct.unpack_from('<II',cf,454)==(2048,32768)
assert cf[1024:106*512]==k and cf[2048*512:]==fs
for stem in ['boot-v02','diag-v10']:
    a=(p/(stem+'-16k.bin')).read_bytes(); b=(p/(stem+'-512k.bin')).read_bytes()
    assert len(a)==16384 and a[-2:]==b'\xc0\x00' and len(b)==524288 and b==a+b'\xff'*(524288-16384)
print('PASS: image structure')
