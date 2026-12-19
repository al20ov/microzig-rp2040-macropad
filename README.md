# microzig-rp2040-macropad

## Building

Run `zig build`, then, press the BOOTSEL button WHILE you're plugging in the
board via USB.

Then, mount the board's mass storage somewhere, in my case that's
`/run/media/<user>/RPI-RP2`.

And run:

```sh
cp zig-out/firmware/blinky.uf2 /run/media/<user>/RPI-RP2/
```
