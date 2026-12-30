#!/usr/bin/env python3
#
# SPDX-FileCopyrightText: Afnaan Shifau
# SPDX-License-Identifier: Apache-2.0
#
"""Prepare the stock vendor and odm images for the build.

usage: prepare-images.py <dir with vendor.img, odm.img and vbmeta_vendor.img> <output dir>

Checks both images against Nothing's signed hashes, then gives them a new
AVB footer so our own vbmeta_vendor can include them. Contents stay unchanged.
"""

import hashlib
import multiprocessing
import re
import shutil
import subprocess
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

BLOCK = 4096
CHUNK = 4 << 20


def hash_blocks(data, salt):
    return b''.join(
        hashlib.sha256(salt + data[i : i + BLOCK].ljust(BLOCK, b'\0')).digest()
        for i in range(0, len(data), BLOCK)
    )


def hash_chunk(args):
    path, offset, size, salt = args
    want = min(CHUNK, size - offset)
    with open(path, 'rb') as f:
        f.seek(offset)
        data = f.read(want)
    if len(data) != want:
        raise ValueError(f'{path} is truncated')
    return hash_blocks(data, salt)


def signed_values(vbmeta, partition):
    info = subprocess.run(
        ['avbtool', 'info_image', '--image', vbmeta],
        check=True, capture_output=True, text=True,
    ).stdout
    for block in info.split('Hashtree descriptor:')[1:]:
        if re.search(rf'Partition Name:\s+{partition}\n', block):
            def get(key):
                return re.search(rf'{key}:\s+(\S+)', block)[1]
            return int(get('Image Size')), bytes.fromhex(get('Salt')), get('Root Digest')
    raise ValueError(f'{partition} not found in {vbmeta}')


def verity_root(image, size, salt):
    jobs = [(image, o, size, salt) for o in range(0, size, CHUNK)]
    ctx = multiprocessing.get_context('fork')
    with ProcessPoolExecutor(mp_context=ctx) as pool:
        level = b''.join(pool.map(hash_chunk, jobs, chunksize=8))
    while len(level) > BLOCK:
        level = hash_blocks(level, salt)
    return hashlib.sha256(salt + level.ljust(BLOCK, b'\0')).hexdigest()


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    src, dst = Path(sys.argv[1]), Path(sys.argv[2])
    dst.mkdir(parents=True, exist_ok=True)
    for name in ('odm', 'vendor'):
        image = src / f'{name}.img'
        size, salt, root = signed_values(src / 'vbmeta_vendor.img', name)
        if verity_root(image, size, salt) != root:
            sys.exit(f'{image} does not match the stock hash, refusing to use it')
        out = dst / f'{name}.img'
        tmp = dst / f'{name}.img.tmp'
        shutil.copyfile(image, tmp)
        with open(tmp, 'r+b') as f:
            f.truncate(size)
        subprocess.run(
            ['avbtool', 'add_hashtree_footer', '--image', tmp,
             '--partition_name', name, '--partition_size', '0',
             '--hash_algorithm', 'sha256', '--do_not_generate_fec'],
            check=True,
        )
        tmp.replace(out)
        print(f'{out}: verified and ready, {out.stat().st_size} bytes')


if __name__ == '__main__':
    main()
