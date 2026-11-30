// Copyright (c) 2026 Alexis H. Rivera
// SPDX-License-Identifier: Apache-2.0
const std = @import("std");

pub fn rnd_lo_hi(lo: i8, hi: i8) i16 {
    const span: i16 = hi - lo;
    return lo + @as(i8, @intCast((span * rnd()) >> 8));
}

pub fn sidini() void {
    @as(*u16, @ptrFromInt(0xd40e)).* = 0xffff;
    @as(*u8, @ptrFromInt(0xd412)).* = 0x80;
}
pub fn rnd() u8 {
    return @as(*u8, @ptrFromInt(0xd41b)).*;
}

// pub fn rnd() u16 {
//     asm volatile (
//         \\ jsr $E0BE
//         ::: .{ .a = true, .x = true, .y = true, .memory = true });
//     const fac1_hi: *volatile u8 = @ptrFromInt(0x0063);
//     const fac1_lo: *volatile u8 = @ptrFromInt(0x0064);

//     return (@as(u16, fac1_hi.*) << 8) | @as(u16, fac1_lo.*);
// }
