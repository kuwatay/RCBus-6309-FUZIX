#!/usr/bin/env python3
import struct
import sys
from pathlib import Path


def assemble(kernel, root, output):
    k, fs = kernel.read_bytes(), root.read_bytes()
    if len(k) != 53248 or k[:2] != b'\x68\x09':
        raise ValueError('Invalid kernel size or magic')
    if len(fs) < 1536 or len(fs) % 512:
        raise ValueError('Invalid filesystem size')
    magic, isize, blocks = struct.unpack_from('>HHH', fs, 512)
    if magic != 12742 or not 2 <= isize < blocks or blocks * 512 != len(fs):
        raise ValueError('Expected big-endian FUZIX 512-byte-block filesystem')
    start = 2048
    mbr = bytearray(512)
    # Conventional nonbootable Linux/Unix data partition. FUZIX accepts type 0x83.
    struct.pack_into('<B3sB3sII', mbr, 446, 0, b'\xfe\xff\xff', 0x83,
                     b'\xfe\xff\xff', start, blocks)
    mbr[510:512] = b'\x55\xaa'
    with output.open('xb') as f:
        f.write(mbr)
        f.seek(2 * 512)
        f.write(k)
        f.seek(start * 512)
        f.write(fs)
    data = output.read_bytes()
    assert len(data) == (start + blocks) * 512
    assert data[:512] == mbr
    assert data[1024:106*512] == k
    assert data[start*512:] == fs
    assert data[512:1024] == bytes(512)
    assert data[106*512:start*512] == bytes((start-106)*512)
    print(f'PASS: kernel LBA 2..105; hda1 LBA {start}..{start+blocks-1}; {len(data)} bytes')

if __name__ == '__main__':
    if len(sys.argv) != 4:
        sys.exit('Usage: assemble-cf-v03.py KERNEL ROOTFS OUTPUT')
    assemble(*map(Path, sys.argv[1:]))
