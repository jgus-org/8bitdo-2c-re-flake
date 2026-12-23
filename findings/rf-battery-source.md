# RF battery source on controller v1.09

The existing radio relay works; the controller's source byte needed a correction on the tested Ultimate 2C Wireless WUKONG edition.

## Observations

- With the original controller 1.09 / receiver 1.03 relay, a capture contained 6,534 matching RF reports, all reporting 99%. Bluetooth separately reported 64–65%.
- In the stripped stock controller 1.09 payload (image base 0x6000), byte offset 0x12088 is 99. Startup copies this into RAM 0x842e04. Routine 0xa30c writes that byte and calls the BLE notification path.
- The battery calculation at 0xb5a8 feeds routine 0xb6a0, which stores the calculated result at 0x843415 (instructions 0xb6ce–0xb6d0); stock callers include 0xa3ec and 0xb888. This is a better candidate than the BLE characteristic for RF reporting.

## Initial two-byte correction and physical check

Change only the controller link symbol `battery` to `0x843415`. In the unbranded controller build the pointer literal at payload offset 0x122a0 changes from `04 2e 84 00` to `15 34 84 00`. Exactly two image bytes differ. The original radio encoding, receiver relay and host decoder are unchanged.

Both corrected controller application banks were read back after reboot and matched the expected image. The receiver was not reflashed. Fresh RF telemetry reported 72%; Bluetooth immediately afterward reported 70%, without USB charging in between. The earlier 64–65% Bluetooth sample preceded the USB-powered firmware update and is not a contemporaneous comparison.

## Limits

This is evidence from one device and a back-to-back comparison, not full discharge-cycle validation or proof of universal hardware compatibility. The physical test used an unbranded build; the upstream Nix build remains to be checked. No charging-status detection, ADC manipulation or radio scheduling changes are proposed.

The original relay and reverse-engineering work are credited to this project.

## Follow-up: preserve inactivity detection

The current controller patch now inserts the same calculated battery source into the completed outgoing RF packet instead of the internal scanner word. See [the RF sleep fix](rf-battery-sleep.md) for the evidence, implementation and successful physical auto-power-off test. The original two-byte correction above is the historical intermediate image, not the recommended final patch.
