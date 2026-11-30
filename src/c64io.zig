// Copyright (c) 2026 Alexis H. Rivera
// SPDX-License-Identifier: Apache-2.0
const std = @import("std");
const commodore = @import("cbm");

pub fn getc() u8 {
    return commodore.cbm_k_chrin();
}

pub fn input(prompt: []const u8, buffer: []u8, comptime ResultT: type) ResultT {
    var result: ResultT = undefined;
    const field_names = @typeInfo(ResultT).@"struct".field_names;
    const field_types = @typeInfo(ResultT).@"struct".field_types;

    while (true) {
        puts(prompt);
        const count = readline(buffer);
        var tokens = std.mem.tokenizeAny(u8, buffer[0..count], &std.ascii.whitespace);
        var valid = true;
        inline for (0..field_names.len) |i| {
            const line = tokens.next() orelse "";
            if (std.fmt.parseInt(field_types[i], line, 10)) |value| {
                @field(result, field_names[i]) = value;
            } else |_| {
                valid = false;
                break;
            }
        }
        if (valid) {
            break;
        } else {
            puts("INVALID INPUTS!\n");
        }
    }
    return result;
}

pub fn readline(buffer: []u8) u8 {
    var count: u8 = 0;
    while (count < buffer.len) {
        const ch = getc();
        if (ch == 0xd) {
            putc(ch);
            break;
        }
        buffer[count] = ch;
        count += 1;
    }
    return count;
}

pub fn read_int(comptime T: type, buffer: []u8) ?T {
    const count = readline(buffer);
    var tokens = std.mem.tokenizeAny(u8, buffer[0..count], &std.ascii.whitespace);
    const line = tokens.next() orelse "";
    return std.fmt.parseInt(T, line, 10) catch null;
}

//extern fn cbm_k_chrout(char : u8) void;
pub fn putc(c: u8) void {
    commodore.cbm_k_chrout(c);
}

pub fn newline() void {
    putc(0xd);
}
pub fn puts(s: []const u8) void {
    for (s) |c| {
        putc(c);
    }
}

pub fn put_int(val: anytype) void {
    if (val == 0) {
        putc('0');
        return;
    }

    const num_bits = @as(comptime_float, @typeInfo(@TypeOf(val)).int.bits);
    const log10_of_2 = comptime std.math.log10(2.0);
    const digits = @as(u8, @intFromFloat(num_bits * log10_of_2)) + 1;
    var buf: [digits]u8 = undefined;
    var i: u8 = 0;
    var n = @abs(val);

    while (n > 0) {
        buf[i] = @as(u8, @intCast(n % 10)) + '0';
        n /= 10;
        i += 1;
    }

    if (val < 0) {
        putc('-');
    }

    while (i > 0) {
        i -= 1;
        putc(buf[i]);
    }
}

/// Convert a 5-byte C64 BASIC float to IEEE-754 f32
pub fn c64FloatToF32(bytes: [5]u8) f32 {
    // If exponent byte is zero, value is zero
    if (bytes[0] == 0) return 0.0;

    const exponent_c64 = bytes[0];
    const sign_bit = (bytes[4] & 0x80) != 0;

    // Mantissa: bytes[1..4], big-endian, with implicit leading 1
    var mantissa: u32 = 0;
    mantissa |= @as(u32, bytes[1]) << 24;
    mantissa |= @as(u32, bytes[2]) << 16;
    mantissa |= @as(u32, bytes[3]) << 8;
    mantissa |= @as(u32, bytes[4] & 0x7F) << 0; // remove sign bit

    // Convert to fraction: implicit 1 + mantissa / 2^31
    const fmantissa: f32 = @floatFromInt(mantissa);
    const fdenom: f32 = @floatFromInt((1 << 31));
    const fraction: f32 = 1.0 + fmantissa / fdenom;

    // Adjust exponent bias: C64 bias 128 → IEEE bias 127
    const exponent_ieee = @as(i32, exponent_c64) - 128 + 127;

    // Compute value
    const fexponent: f32 = @floatFromInt((exponent_ieee - 127));
    var value: f32 = fraction * std.math.pow(f32, 2.0, fexponent);
    if (sign_bit) value = -value;

    return @as(f32, value);
}
