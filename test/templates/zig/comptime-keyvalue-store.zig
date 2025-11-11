const std = @import("std");

fn CreateStruct(comptime A: type, comptime B: type) type {
    comptime var myfields: [2]std.builtin.Type.StructField = undefined;
    const default_key: [128:0]u8 = [_:0]u8{ 'C', 'h', 'a', 'n', 'g', 'e', ' ', 'm', 'e', 0 } ++ [_:0]u8{0} ** (128 - 10);

    myfields[0] = .{
        .name = "Key",
        .type = A,
        .default_value_ptr = &default_key,
        .alignment = @alignOf(A),
        .is_comptime = false, // ← this
    };

    myfields[1] = std.builtin.Type.StructField{ .name = "Value", .type = B, .is_comptime = false, .default_value_ptr = null, .alignment = @alignOf(B) };
    return @Type(.{ .@"struct" = .{
        .layout = .auto,
        .fields = &myfields,
        .decls = &.{},
        .is_tuple = false,
    } });
}
pub fn main() void {
    const KeyType: type = [128:0]u8;
    const MyStruct = CreateStruct(KeyType, u64);
    std.debug.print("MyStruct: {any}", .{MyStruct});

    const my_key: [128:0]u8 = blk: {
        var tmp = [_:0]u8{0} ** 128;
        const msg = "Experience Points";
        inline for (msg, 0..) |c, i| {
            tmp[i] = c;
        }
        break :blk tmp;
    };
    const data = MyStruct{ .Key = my_key, .Value = 10000 };
    std.debug.print("What I'm looking at? {s}, and how much? {d}", .{ data.Key, data.Value });
    return;
}
