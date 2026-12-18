#!/usr/bin/env python3
"""Add MediaTek 512-byte headers to the kernel and ramdisk of a v0 boot image.

The A3-A40 LK boots images without them, but the display then stays on the
boot logo: like the stock Acer images, ours carry the KERNEL/ROOTFS headers
(RECOVERY instead of ROOTFS for the recovery image, as in the stock one).
Usage: mtk_bootimg_hdr.py <in.img> <out.img> [ramdisk label]
"""
import hashlib
import struct
import sys

MAGIC = 0x58881688


def mtk_hdr(payload, label):
    if len(payload) >= 4 and struct.unpack_from('<I', payload)[0] == MAGIC:
        return payload
    h = struct.pack('<II', MAGIC, len(payload)) + label.ljust(32, b'\0')
    return h + b'\xff' * (512 - len(h)) + payload


def main(src, dst, label='ROOTFS'):
    d = open(src, 'rb').read()
    assert d[:8] == b'ANDROID!', 'not an Android boot image'
    ks, ka, rs, ra, ss, sa, ta, ps, hv = struct.unpack_from('<9I', d, 8)
    assert hv == 0 and ss == 0, 'only v0 images without second stage'
    align = lambda n: (n + ps - 1) // ps * ps
    kernel = d[ps:ps + ks]
    ramdisk = d[ps + align(ks):ps + align(ks) + rs]
    kernel, ramdisk = mtk_hdr(kernel, b'KERNEL'), mtk_hdr(ramdisk, label.encode())
    sha = hashlib.sha1()
    for blob in (kernel, ramdisk, b''):
        sha.update(blob)
        sha.update(struct.pack('<I', len(blob)))
    hdr = bytearray(d[:ps])
    struct.pack_into('<I', hdr, 8, len(kernel))
    struct.pack_into('<I', hdr, 16, len(ramdisk))
    hdr[576:608] = sha.digest().ljust(32, b'\0')
    pad = lambda b: b + b'\0' * ((ps - len(b) % ps) % ps)
    open(dst, 'wb').write(bytes(hdr) + pad(kernel) + pad(ramdisk))


if __name__ == '__main__':
    main(*sys.argv[1:4])
