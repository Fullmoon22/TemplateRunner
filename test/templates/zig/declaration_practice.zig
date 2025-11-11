const std = @import("std");

pub fn main() !void {
    //Let's declare some variables to get practice with Zig.

    // We make them constants because if you put them as var (variable), and don't change them at all, Zig's compiler throws a fit.
    //First, we start with integers.
    const myFirstInt: u8 = 20;
    //Another int
    const mySecondInt: u64 = 4753473;
    //Now we do integers that can go negative!
    const negativeInt: i32 = -36367;

    //Let's try to break the limit!
    //const overTheLimit: u8 = 257;  // -> Commented out so that it doesn't break it!
    // Literally prints the error at runtime:
    //error: type 'u8' cannot represent integer value '257'

    std.debug.print("Let's pring all of the numbers so far and see if it works! {d} {d} {d}\n", .{ myFirstInt, mySecondInt, negativeInt });

    // Now we do... more stuff!

    const myBool: bool = true;
    // Printing the bool.. And then the opposite of the bool.
    std.debug.print("The bool is {}, and then {}\n", .{ myBool, !myBool });
    // Floats kinda suck, don't they?
    const myFloat: f32 = 5.36487;
    std.debug.print("Float: {}\n", .{myFloat});
    //But will Zig let me do something stupid like
    const myFloat2: f128 = 3.6346563574685785534752287593461268; // looks like f128 is the maximum zig can do.
    //That's also as long as zig will print. But it didn't give an error.
    std.debug.print("Printing the f128 float... {} \n", .{myFloat2});
    const myFloat3: f128 = 8.2758326342876534876534875634857634587346583746538456348563418546587436759857634985743956347866282375648237562374613852367587326431872347566244867323895672485762572465813465418756143956438756182569245671348756438975634985628143659674986739867396754096871398674390674367859687569018734986796576;
    //Will you break already!?
    std.debug.print("LOOONG float! {} \n", .{myFloat3}); //Looks like zig just stops printing a float after a certain amount. It still gave no error, though.

    const myOptional: ?u8 = null; //Optionals are variables that store either a value, or a null. Very cool to know. They will be important.
    //.. And as soon s I start to use something SLIGHTLY more advanced, the Zig compiler throws a fit lmao.
    if (myOptional == null) {
        //Okay, so apparently when you're using an optional, you need to have {?}. I better learn about the different things that go in {}.
        //the error looks something like:
        //error: cannot format optional without a specifier (i.e. {?} or {any})
        //@compileError("cannot format optional without a specifier (i.e. {?} or {any})");
        std.debug.print("Optional was Null. {?}\n", .{myOptional});
    } else {
        std.debug.print("Seems like the optional wasn't null! {?} \n", .{myOptional});
    }

    //Another way to write this check for optional is this:
    if (myOptional) |value| {
        std.debug.print("Optional exists and has value: {?}\n", .{value});
    } else {
        std.debug.print("MyOptional is null! {?}\n", .{myOptional});
    }

    // Now... Something very important!
    //Arrays and slices!

    // This needed the 5 between [] to work. Arrays need the size between the []. Otherwise it's a slice.
    const myArray: [5]u8 = .{ 1, 2, 3, 4, 5 }; //This is also how to declare an array. Referring to the .{}, like in the std.debug.print

    //let's try to print it.
    std.debug.print("Array printing, printing myArray directly: {d}\n", .{myArray});
    // Printing myArray directly didn't work. -> Nevermind. It actually worked.
    //Printing myArray directly returns: Array printing, printing myArray directly: { 1, 2, 3, 4, 5 }

    //Let's try iterating over it?
    std.debug.print("Printing myArray iteratively via loop: ", .{});
    for (myArray) |member| {
        std.debug.print("{d} ", .{member});
    }
    //Turns out, you can print it both ways.
    //Printing it iteratively returns: Printing myArray iteratively via loop: 1 2 3 4 5
    std.debug.print("\n", .{}); // A must-know thing: Even if there's no argument to pass to std.debug.print, you still need to pass an array of arguments (empty) so that the compiler doesn't complain.

    // ------------------------------------
    // And now... Slices! Which are very important!
    const mySlice: []const u8 = "This slice is always gonna have this string pointed to. No changes.";

    // Slices are a pointer and a length put together. It's like having an automatic char* A, size_t size from C.
    // Because slices are a pointer and a length, a slice cannot be used to select values from an array or another slice, with breaks in between. Only a single range is allowed.
    const partialSlice: []const u8 = mySlice[0..20]; // This is legal to write, and works.main()
    // const sliceWithBreaks: []const u8 = mySlice[0..10,20..30]; //This is not legal and will result in an error.
    // const before the slice name (the variable name) means that the slice cannot point at anything else.

    std.debug.print("This is the slice: {s}\nAnd this is the partial slice: {s}\n", .{ mySlice, partialSlice });
    //Now... Let's make a variable slice.
    var partialSlice2: []const u8 = mySlice[10..20];
    std.debug.print("If we print the variable slice... {s}\n", .{partialSlice2});
    partialSlice2 = mySlice[20..];
    std.debug.print("Then change it... and print it again... {s}\n", .{partialSlice2});
    //Will it work?
    // It works.
    partialSlice2 = mySlice[0..20]; // Alright. You can use [x..] and it will work, but you cannot use [..x]. You need to specify the start. Makes sense tbh. The pointer needs to point at the first value. Could've pointed to the first one automatically, though... But oh well.
    std.debug.print("This should print the first 20 characters: {s}\n", .{partialSlice2});
    partialSlice2 = mySlice;
    std.debug.print("And this should be the full string again: {s}\n", .{partialSlice2});

    // Now let's define an array that's shorter than the original slice.
    const cutSlice: *const [55]u8 = "This slice is always gonna have this string pointed to."; // Length is 55
    // Since it's an array of characters (string), it is returned as *const [55]u8. It always returns as a pointer, when defining an array. Moreover:
    const cutSlice2 = [_]u8{ 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 123, 154, 6, 3, 2, 46, 57, 25, 2 };
    //const cutSlice3 = *const [_:0]u8{"Well let's see if this works?"}; //This absolutely does not work.

    //Simplest way to declare a string is:
    const cutSlice3 = "Just a bunch of characters that make sense to humans."; //using inference

    // Let's just use both so they don't give unused error.
    std.debug.print("cutSlice2: {d}\ncutSlice3: {s}\n", .{ cutSlice2, cutSlice3 });

    //Now we try to use partialSlice2 to point at cutSlice
    std.debug.print("Let's print the cutSlice first to make sure it works: {s}\n", .{cutSlice});
    partialSlice2 = cutSlice;
    std.debug.print("Let's see what comes out! {s}\n", .{partialSlice2});

    //What if we try to use a string that's too long?
    const tooLongString = "So this is just a sentence to make pad for the program to test if Zig is able to expand the slice or not. I guess it will give error, but let's see. Maybe I'm gonna need it to be a variable slice.";
    partialSlice2 = tooLongString;
    std.debug.print("Too long string via partialSlice2: {s}\n", .{partialSlice2}); //Surprisingly, it works. But why does it work?
    // It works, obviously. And thats because partialSlice2 is a var, not a const! It points to const characters, but it is variable itself.

    //Let's do the opposite, now.

    var sentence: []const u8 = "This is just a sentence";
    const sentenceSlice = sentence[0..10]; // No need to specify a type either. Kind of a cheat... But oh well.

    std.debug.print("Now, sentence and sentenceSlice should come as follow: \n{s}\n{s}\n", .{ sentence, sentenceSlice });
    sentence = "Now this is just another sentence."; //Each time you create a string literal, it gets baked into the final program. Reassigning sentence from "This is just a sentence" to "Now this is just another sentence." is like shifting a pointer from A to B.
    std.debug.print("Now, sentence and sentenceSlice should have been changed: \n{s}\n{s}\n", .{ sentence, sentenceSlice });
}
