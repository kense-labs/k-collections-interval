import std;
import collections_interval from "..";
recursive fn check(t: collections_interval::Tree&, id: i64) -> i64 {
    if id < 0 { return 0; }
    let n = t.nodes[id]; let a = check(t, n.left); let b = check(t, n.right);
    assert(a - b <= 1 && b - a <= 1 && n.height == 1 + (if a > b { a } else { b }));
    var high = n.span.hi; let children = [n.left, n.right]; for j in children { if j >= 0 && t.nodes[j].high > high { high = t.nodes[j].high; } }
    assert(n.high == high); return n.height;
}
fn inspect(t: collections_interval::Tree&, ref: const i64[:]) {
    let root = t.root; check(t, root); var out: collections_interval::Span[>..] = [];
    assert(collections_interval::overlaps(t, -1, 1000, out) == 0 && out.len == t.size);
    var n = 0; for i in ref.len { if ref[i] != 0 { assert(out[n].lo == i && out[n].value == ref[i]); n += 1; } } assert(n == t.size);
}
fn main() {
    var t = collections_interval::Tree { .. }; var ref: i64[251] = [0; 251];
    for j in 251 { let i = j * 137 % 251; ref[i] = j + 1; assert(collections_interval::put(t, collections_interval::Span { lo: i, hi: i + 1 + i % 13, value: j + 1 }) == 0); inspect(t, ref[..]); }
    assert(collections_interval::interval_diagnostic(collections_interval::erase(t, 0, 0)) == "empty or reversed" && t.size == 251);
    for j in 251 { let i = j * 73 % 251; ref[i] = 0; assert(collections_interval::erase(t, i, i + 1 + i % 13) == 0 && collections_interval::erase(t, i, i + 1 + i % 13) == 3); inspect(t, ref[..]); }
    var b = collections_interval::Tree { .. }; assert(collections_interval::put(b, collections_interval::Span { lo: 0, hi: 1, value: 1 }) == 0 && b.size == 1 && t.size == 0);
    assert(collections_interval::put(b, collections_interval::Span { lo: 0, hi: 5, value: 2 }) == 0);
    assert(collections_interval::put(b, collections_interval::Span { lo: 3, hi: 7, value: 3 }) == 0);
    assert(collections_interval::has_overlap(b, 4, 6) && !collections_interval::has_overlap(b, 7, 9) && !collections_interval::has_overlap(b, 5, 5));
    assert(collections_interval::contains_point(b, 0) && collections_interval::contains_point(b, 4) && !collections_interval::contains_point(b, 7));
    assert(collections_interval::count_overlaps(b, 0, 1) == 2 && collections_interval::count_overlaps(b, 3, 5) == 2 && collections_interval::count_overlaps(b, 8, 9) == 0 && collections_interval::count_overlaps(b, 5, 5) == 0);
    var stab_out: collections_interval::Span[>..] = [];
    assert(collections_interval::stab(b, 0, stab_out) == 2 && stab_out.len == 2);
    collections_interval::clear(b);
    assert(b.size == 0 && !collections_interval::has_overlap(b, 0, 10) && !collections_interval::contains_point(b, 0));
    print("E2E OK");
}
