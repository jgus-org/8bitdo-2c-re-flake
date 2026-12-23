#!/usr/bin/env python3
"""Compare the assembled, branded Nix output with the verified RF-only image.

No hardware access. The unbranded reference is reconstructed from the pinned
stock image and reviewed patch bytes. Branding remains the upstream behavior.
"""

import hashlib
import runpy
import sys
from pathlib import Path


def sha(data):
    return hashlib.sha256(data).hexdigest()


def require(ok, message):
    if not ok:
        raise SystemExit(message)


def main():
    stock = Path(sys.argv[1]).read_bytes()
    actual = Path(sys.argv[2]).read_bytes()
    brand = runpy.run_path(sys.argv[3])["patch"]
    require(len(stock) == 74752 and sha(stock) == "dfd443c77f831008aa453ee2c1c9cb6871c36f8947c548e61d4387fba0a9da70", "Unexpected stock payload")
    expected = bytearray(stock)
    for offset, old, new in (
        (0x4350, bytes.fromhex("f697a69c"), bytes.fromhex("0d90969f")),
        (
            0x12280,
            bytes(64),
            bytes.fromhex(
                "1065e8970d9d0d0909481fa20a00d2f0434907a423001303434160a211008349"
                "13020b03834100a200a3c11c52e801b311abfac142444222106d000015348400"
            ),
        ),
    ):
        require(expected[offset : offset + len(old)] == old, "Stock patch site mismatch")
        require(len(old) == len(new), "Patch size mismatch")
        expected[offset : offset + len(old)] = new
    require(sha(expected) == "e91bc8c4c6e1b93f8593680a96ff6b5443caec39dbaf5562ef99751fe42a3854", "Hardware-tested reference hash mismatch")
    require(
        expected[0x68F0:0x68F8] == stock[0x68F0:0x68F8] == bytes.fromhex("11080450110b1c50"),
        "Stock button scanner changed",
    )
    brand(expected)
    require(actual == expected, "Assembled branded firmware differs from expected image")
    print("PASS: exact tested RF-only controller patch, stock scanner and upstream branding")


if __name__ == "__main__":
    main()
