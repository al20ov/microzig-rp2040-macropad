const std = @import("std");
const microzig = @import("microzig");

const usb = microzig.core.usb;

const Key = struct {
    gpio: u6,
    keycode: usb.HID_report.Keycode,
};

pub const keymap = [_]Key{
    .{.gpio = 0, .keycode = .z},
    .{.gpio = 1, .keycode = .x},
    .{.gpio = 2, .keycode = .c},
    .{.gpio = 3, .keycode = .v},
    .{.gpio = 4, .keycode = .b},
    .{.gpio = 5, .keycode = .n},
    .{.gpio = 6, .keycode = .m},

    .{.gpio = 7, .keycode = .a},
    .{.gpio = 8, .keycode = .s},
    .{.gpio = 9, .keycode = .d},
    .{.gpio = 10, .keycode = .f},
    .{.gpio = 11, .keycode = .g},
    .{.gpio = 12, .keycode = .h},
    .{.gpio = 13, .keycode = .j},

    .{.gpio = 14, .keycode = .@"`"},

    .{.gpio = 15, .keycode = .q},
    .{.gpio = 18, .keycode = .w},
    .{.gpio = 19, .keycode = .e},
    .{.gpio = 20, .keycode = .r},
    .{.gpio = 21, .keycode = .t},
    .{.gpio = 22, .keycode = .y},
    .{.gpio = 26, .keycode = .u},
};
