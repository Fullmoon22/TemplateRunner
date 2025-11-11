const std = @import("std");
const printf = std.debug.print;

const Test = struct {
    a: u8,
    b: u16,
    c: u32,
};

fn PrintT(comptime T: type) void {
    printf("The comptime variable is: {}, and it's type is: {s}\n", .{ T, @typeName(T) });
    return;
}

fn DescribeType(comptime T: type) void {
    if (T == u8) {
        @compileLog("The type is an u8");
    } else {
        @compileLog("The type is not an u8");
    }
}

fn MakeArray(comptime N: usize) [N]u8 {
    return [_]u8{0} ** N;
}

fn Make12N(comptime N: usize) [N]u8 {
    var arr = [_]u8{0} ** N;
    var i: u8 = 0;
    while (i < N) : (i += 1) {
        arr[i] = i;
    }
    return arr;
}

fn PrintNumbers(comptime N: usize) void {
    comptime var i = 0;
    inline while (i < N) : (i += 1) {
        @compileLog(i);
    }
}

const ExampleStruct = struct {
    HP: u64 = 0,
    MP: u64 = 0,
    Stamina: u64 = 0,
    Attack: u64 = 0,
    Defence: u64 = 0,
    Magic: u64 = 0,
    Speed: u64 = 0,
};

fn PrintStructFields(comptime T: type) void {
    const fields = @typeInfo(T).@"struct".fields;
    inline for (fields) |field| {
        @compileLog(field.name);
    }
}

pub fn main() void {
    const x: comptime_int = 50;

    if (x > 10) {
        printf("This line is compiled.\n", .{});
        PrintT(u8);
        PrintT(Test);
        const array = MakeArray(10);
        _ = array;
        const arr2 = Make12N(5);
        printf("Array2 = ", .{});
        for (arr2) |number| {
            printf("{d}, ", .{number});
        }
        //@compileLog(arr2);
        //PrintNumbers(5);
        PrintStructFields(ExampleStruct);
    } else {
        printf("This line is not compiled", .{});
    }

    return;
}
