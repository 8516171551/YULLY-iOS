#!/usr/bin/env python3
"""Verify the CI output is an arm64 iOS Mach-O dylib before it is uploaded."""

import struct
import sys
from pathlib import Path


def main() -> int:
    if len(sys.argv) != 2:
        print("usage: verify_macho.py <libmylibrary.dylib>")
        return 2
    path = Path(sys.argv[1])
    data = path.read_bytes()
    if len(data) < 32:
        print("FAIL: dylib is too small")
        return 1
    magic, cpu_type, _subtype, file_type = struct.unpack_from("<IIII", data, 0)
    checks = {
        "MH_MAGIC_64": magic == 0xFEEDFACF,
        "CPU_TYPE_ARM64": (cpu_type & 0x00FFFFFF) == 12 and (cpu_type & 0x01000000) != 0,
        "MH_DYLIB": file_type == 6,
    }
    for name, ok in checks.items():
        print(f"{'PASS' if ok else 'FAIL'}: {name}")
    if not all(checks.values()):
        return 1
    print(f"PASS: {path} ({len(data)} bytes, arm64 Mach-O dylib)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
