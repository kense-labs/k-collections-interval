import std;
import collections_interval from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let starts = [-3, -1, -1, 2]; let ends = [-1, 0, 3, 4]; var k = 0;
    for mask in 16 { for x in 6 { for y in 6 {
        var t = collections_interval::Tree { .. }; for i in 4 { collections_interval::put(t, collections_interval::Span { lo: starts[i], hi: ends[i], value: i }); }
        let update = collections_interval::put(t, collections_interval::Span { lo: -1, hi: 0, value: 9 });
        for i in 4 { if ((mask >> i) & 1) == 0 { collections_interval::erase(t, starts[i], ends[i]); } }
        var out: collections_interval::Span[>..] = []; let rc = collections_interval::overlaps(t, x - 2, y - 2, out);
        var ok = update == 2; var n = 0;
        for i in 4 { var hit = false; for j in 7 { let p = j - 3; if p >= starts[i] && p < ends[i] && p >= x - 2 && p < y - 2 { hit = true; } }
            if hit && ((mask >> i) & 1) == 1 { if n >= out.len || out[n].value != (if i == 1 { 9 } else { i }) { ok = false; } n += 1; } }
        let cnt = collections_interval::count_overlaps(t, x - 2, y - 2);
        let has = collections_interval::has_overlap(t, x - 2, y - 2);
        if cnt != n || has != (n > 0) { ok = false; }
        law(k, x < y, rc == 0, ok && n == out.len); k += 1;
    } } }
    var st = collections_interval::Tree { .. };
    for i in 4 { collections_interval::put(st, collections_interval::Span { lo: starts[i], hi: ends[i], value: i }); }
    var sout: collections_interval::Span[>..] = [];
    let sc = collections_interval::stab(st, -1, sout);
    let cp = collections_interval::contains_point(st, -1) && !collections_interval::contains_point(st, 5);
    collections_interval::clear(st);
    law(k, true, sc == 2 && sout.len == 2, cp && st.size == 0);
}
