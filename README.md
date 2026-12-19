# microzig-rp2040-macropad

## Building

Run `zig build`, then, press the BOOTSEL button WHILE you're plugging in the
board via USB.

Then, mount the board's mass storage somewhere, in my case that's
`/run/media/<user>/RPI-RP2`.

And run:

```sh
cp zig-out/firmware/firmware.uf2 /run/media/<user>/RPI-RP2/
```

> Based on (this USB HID example)[https://github.com/ZigEmbeddedGroup/microzig/blob/main/examples/raspberrypi/rp2xxx/src/usb_hid.zig]
