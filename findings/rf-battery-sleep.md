# RF battery relay and inactivity on controller v1.09

The corrected battery source is described in [rf-battery-source.md](rf-battery-source.md). The original relay inserted battery bits in the shared button word before local activity processing. On the tested WUKONG controller, automatic power-off failed even after the host telemetry service was stopped.

## Firmware evidence

Addresses are image addresses (payload base 0x6000). The scanner at 0xc8f0 stores the raw word at RAM 0x84342c; the store at 0xc8f6 mirrors r4 to 0x84344c. The original shim changes r4 before both stores. At 0xd19e–0xd1a4, the stock inactivity routine compares the entire current and previous button words (0x84342c and 0x843430). A changed word can reset the inactivity counter at 0x843438 (0xd1b0–0xd1b2); the unchanged path increments it at 0xd1ee–0xd1f4. Battery fluctuations can therefore be mistaken for input activity.

The RF dispatcher at 0xa350 calls the original packet builder via alias 0x0ca0 (image 0x6ca0), then calls the transmitter at 0xa354. The builder returns a 20-byte packet in r0. Its original checksum code at 0x6d20–0x6d36 sums bytes 0–16, stores sum8 at byte 17, and stores the little-endian sum16 at bytes 18–19.

## Fix

Restore the scanner to stock by building from the pinned vendor payload. Replace the RF builder call at 0xa350 with a call to the 64-byte wrapper at 0x18280. Call the original builder, load the calculated battery byte at 0x843415, and insert the low five bits into RF byte 5 bits 3–7 and the high two bits into byte 6 bits 5–6. Preserve the other packet bits, the return pointer and callee-saved r4; recompute both checksums. The receiver's report-byte-18 decoding is unchanged, as are the xpad patch, local button state and radio scheduling.

The exact unbranded controller payload is SHA-256 `e91bc8c4c6e1b93f8593680a96ff6b5443caec39dbaf5562ef99751fe42a3854` (60 bytes changed from stock). The new build check compares the assembled upstream output, including its existing branding patch, against that exact reference.

## Validation

- 1,024 simulated packets across all seven-bit battery values checked encoding, unaffected fields and both checksums.
- On a physical Ultimate 2C Wireless WUKONG with controller 1.09 and receiver 1.03, both full controller app banks matched the packet-only image after reboot; the receiver was not reflashed.
- After installing the new controller image and resuming the tray, the owner reported that RF battery information was displayed and the controller powered off normally on inactivity. This validates the intended behavior on that unit.

The hardware test used the unbranded build and a guarded hidraw installation workflow. The Nix derivation/build check has not yet been executed here. Long discharge-cycle accuracy, other variants, comprehensive cross-mode testing and physical restoration are not established. No claim of RF charge detection is made.

Credit for the original RF relay, receiver decoder and firmware analysis belongs to this project.
