const std = @import("std");
const microzig = @import("microzig");

const keys = @import("keys.zig");

const keymap = keys.keymap;

const rp2xxx = microzig.hal;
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

// reference: https://github.com/ZigEmbeddedGroup/microzig/blob/de2f00d07c8eb95d15558646dcc2a83c5e81bba5/core/src/core/usb/HID_report.zig#L308
const hid_report: usb.HID_report.Finalized = blk: {
    var ret: usb.HID_report = .generic_desktop;
    ret.add_raw(.local_usage_enum(.{ .generic_desktop = .keyboard }));
    ret.add_raw(.{ .main_collection = .Application });
    ret.add_data_selector("keys", .keyboard, keymap.len, .in);
    break :blk ret.finalize();
};

const hid_driver_options: usb.drivers.HID_Interrupt = .{
    .subclass = .Unspecified,
    .protocol = .NoneRequired,
    .itf_string = "Hello keyboard",
    .poll_interval = 1,
    .report = hid_report,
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

pub fn main() !void {
    inline for (keymap) |key| {
        const pin = gpio.num(key.gpio);

        pin.set_direction(.in);
        pin.set_pull(.up);
    }

    usb_device = .init();

    while (true) {
        usb_device.poll(&usb_controller);

        if (usb_controller.drivers()) |drivers| {
            var report = std.mem.zeroes(@TypeOf(drivers.keyboard).ReportIn);

            for (keymap, 0..) |key, i| {
                if (gpio.num(key.gpio).read() == 0) {
                    report.keys[i] = key.keycode;
                }
            }

            while (drivers.keyboard.receive_report() != null) {}
            _ = drivers.keyboard.send_report(&report);
        }
    }
}
