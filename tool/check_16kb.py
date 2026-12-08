"""Fails when a native library in the app bundle is not 16 KB aligned.

Google Play rejects releases whose .so files have LOAD segments aligned
below 16 KB (Android 15+ devices with 16 KB memory pages).
Usage: python3 tool/check_16kb.py build/app/outputs/bundle/release/app-release.aab
"""
import struct
import sys
import zipfile

MIN_ALIGN = 16384
# 16 KB pages exist only on 64-bit devices; 32-bit ABIs keep 4 KB pages.
ABIS_64 = ("/arm64-v8a/", "/x86_64/")


def load_alignment(data):
    if data[:4] != b"\x7fELF":
        return None
    is64 = data[4] == 2
    if is64:
        phoff = struct.unpack_from("<Q", data, 0x20)[0]
        phentsize, phnum = struct.unpack_from("<HH", data, 0x36)
    else:
        phoff = struct.unpack_from("<I", data, 0x1C)[0]
        phentsize, phnum = struct.unpack_from("<HH", data, 0x2A)
    aligns = []
    for i in range(phnum):
        offset = phoff + i * phentsize
        if struct.unpack_from("<I", data, offset)[0] != 1:  # PT_LOAD
            continue
        if is64:
            aligns.append(struct.unpack_from("<Q", data, offset + 48)[0])
        else:
            aligns.append(struct.unpack_from("<I", data, offset + 28)[0])
    return min(aligns) if aligns else None


def main(path):
    bad = 0
    with zipfile.ZipFile(path) as bundle:
        for name in bundle.namelist():
            if not name.endswith(".so") or not any(a in name for a in ABIS_64):
                continue
            align = load_alignment(bundle.read(name))
            ok = align is not None and align >= MIN_ALIGN
            bad += 0 if ok else 1
            print(f"{'OK ' if ok else 'BAD'} {align} {name}")
    if bad:
        print(f"{bad} native libraries are not 16 KB aligned")
        sys.exit(1)
    print("All native libraries are 16 KB aligned")


if __name__ == "__main__":
    main(sys.argv[1])
