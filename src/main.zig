const std = @import("std");
const microzig = @import("microzig");

const rp2xxx = microzig.hal;
const time = rp2xxx.time;
const usb = microzig.core.usb;
const USB_Device = rp2xxx.usb.Polled(.{});
const gpio = rp2xxx.gpio;

pub const std_options = microzig.std_options(.{
    .log_level = .debug,
    .log_scope_levels = &.{
        .{ .scope = .usb_dev, .level = .warn },
        .{ .scope = .usb_ctrl, .level = .warn },
        .{ .scope = .usb_hid_int_driver, .level = .warn },
    },
    .logFn = rp2xxx.uart.log,
});

comptime {
    _ = microzig.export_startup();
}

const hid_driver_options: usb.drivers.HID_Interrupt = .{
    .subclass = .Boot,
    .protocol = .Boot,
    .itf_string = "Hello keyboard",
    .poll_interval = 1,
    .report = .boot_keyboard,
};

var usb_device: USB_Device = undefined;

var usb_controller: usb.DeviceController(.{
    .device_triple = .unspecified,
    .bcd_device = .v1_00,
    .serial = "someserial",
    .device_capabilities = USB_Device.device_capabilities,
}, &.{usb.Configuration(
    .{ .attributes = .{ .self_powered = false }, .max_current_ma = 50 },
    .{
        .keyboard = hid_driver_options,
    },
)}) = .init;

const pin_config: rp2xxx.pins.GlobalConfiguration = .{
    .GPIO0 = .{ .name = "z", .direction = .in, .pull = .up },
    .GPIO1 = .{ .name = "x", .direction = .in, .pull = .up },
    .GPIO2 = .{ .name = "c", .direction = .in, .pull = .up },
};

pub fn main() !void {
    const pins = pin_config.apply();

    const keys = [_]gpio.Pin{ pins.z, pins.x, pins.c };
    const codes = [3]usb.HID_report.Keycode{ .z, .x, .c };

    usb_device = .init();

    while (true) {
        usb_device.poll(&usb_controller);

        if (usb_controller.drivers()) |drivers| {
            var report = std.mem.zeroes(@TypeOf(drivers.keyboard).ReportIn);

            for (keys, 0..) |pin, i| {
                if (pin.read() == 0) {
                    report.keys[i] = codes[i];
                }
            }

            while (drivers.keyboard.receive_report() != null) {}
            _ = drivers.keyboard.send_report(&report);
        }
    }
}
