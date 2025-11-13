const std = @import("std");
const mem = std.mem;

pub const TranslationError = error{
    InvalidCodon,
};

pub const Protein = enum {
    methionine,
    phenylalanine,
    leucine,
    serine,
    tyrosine,
    cysteine,
    tryptophan,
};

pub fn proteins(allocator: mem.Allocator, strand: []const u8) (mem.Allocator.Error || TranslationError)![]Protein {
    var protein_list = try std.ArrayList(Protein).initCapacity(allocator, strand.len / 3);
    errdefer protein_list.deinit(allocator);

    var iter = std.mem.window(u8, strand, 3, 3);
    while (iter.next()) |s| {
        const protein: Protein = if (mem.eql(u8, s, "AUG"))
            .methionine
        else if (mem.eql(u8, s, "UUU") or mem.eql(u8, s, "UUC"))
            .phenylalanine
        else if (mem.eql(u8, s, "UUA") or mem.eql(u8, s, "UUG"))
            .leucine
        else if (mem.eql(u8, s, "UCU") or mem.eql(u8, s, "UCC") or mem.eql(u8, s, "UCA") or mem.eql(u8, s, "UCG"))
            .serine
        else if (mem.eql(u8, s, "UAU") or mem.eql(u8, s, "UAC"))
            .tyrosine
        else if (mem.eql(u8, s, "UGU") or mem.eql(u8, s, "UGC"))
            .cysteine
        else if (mem.eql(u8, s, "UGG"))
            .tryptophan
        else if (mem.eql(u8, s, "UAA") or mem.eql(u8, s, "UAG") or mem.eql(u8, s, "UGA") or mem.eql(u8, s, ""))
            break
        else
            return TranslationError.InvalidCodon;

        try protein_list.append(allocator, protein);
    }

    return protein_list.toOwnedSlice(allocator);
}
