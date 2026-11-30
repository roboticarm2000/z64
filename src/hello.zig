// Copyright (c) 2026 Alexis H. Rivera
// SPDX-License-Identifier: Apache-2.0

pub const panic = @import("mos_panic");

const std = @import("std");
const c64io = @import("c64io");
const c64rnd = @import("c64rnd");

export fn main() void {
    c64rnd.sidini();
    c64io.putc(0x8e);

    var buffer: [10]u8 = undefined;
    const result = c64io.input("HOW MANY ITERATIONS? ", &buffer, struct { maxIt: u8, minIt: u8 });

    const maxIt: u8 = result.maxIt;
    var i: u8 = 0;
    while (i < maxIt) {
        const val3: i16 = @intCast(c64rnd.rnd_lo_hi(0, 4));
        c64io.put_int(val3);
        c64io.newline();
        i += 1;
    }

    c64io.puts("DOES THE RESULT LOOK CORRECT?");
    const status = c64io.read_int(u8, &buffer) orelse 0;
    c64io.puts("YOU ANSWERED: ");
    c64io.put_int(status);
}
