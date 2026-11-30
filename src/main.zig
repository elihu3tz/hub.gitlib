const std = @import("std");
const hash = @import("hash-core");
const frame = @import("hybrid-frame");
// Output order: SHA256 (32), SHA255 (32), SHA1 (20), SHA0 (20), HYBRID (32).
// Digests are big endian; separate frame serialization is little endian.
export fn hub_hash(data: [*]const u8, len: usize, out: *[136]u8) void {
    const input = data[0..len];
    const h256 = hash.sha256(input);
    const h255: u255 = @truncate(h256 >> 1);
    const h0 = hash.sha0(input);
    std.mem.writeInt(u256, out[0..32], h256, .big);
    std.mem.writeInt(u256, out[32..64], h255, .big);
    std.mem.writeInt(u160, out[64..84], hash.sha1(input), .big);
    std.mem.writeInt(u160, out[84..104], h0, .big);
    std.mem.writeInt(u256, out[104..136], frame.hybrid(h255, h0), .big);
}
export fn hub_frame_roundtrip(input: *const [32]u8, output: *[32]u8) void {
    output.* = frame.pack(frame.unpack(input));
}
test "reference digest transformation" {
    const h256: u256 = 0xf6a9c6d47740247385f02b16a5ba617d56fd3994bb04a47d336b8c6ef4e25ac1;
    const h255: u255 = 0x7b54e36a3ba01239c2f8158b52dd30beab7e9cca5d82523e99b5c6377a712d60;
    const h0: u160 = 0x35414d05090db6b31ea59fc568dad9595413b5ee;
    try std.testing.expectEqual(@as(u256, h255), h256 >> 1);
    try std.testing.expectEqual(h256 - 1, frame.hybrid(h255, h0));
}
test "C ABI output" {
    var out: [136]u8 = undefined;
    hub_hash("abc", 3, &out);
    try std.testing.expectEqual(hash.sha256("abc"), std.mem.readInt(u256, out[0..32], .big));
    try std.testing.expectEqual(hash.sha0("abc"), std.mem.readInt(u160, out[84..104], .big));
}
