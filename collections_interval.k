namespace collections_interval;
import std;
// AVL tree ordered by (lo,hi), augmented with the greatest exclusive endpoint.
struct Span { lo: i64, hi: i64, value: i64 }
struct Node { span: Span, high: i64, height: i64 = 1, left: i64 = -1, right: i64 = -1 }
struct Tree { root: i64 = -1, free: i64 = -1, size: i64 = 0, nodes: Node[>..] = [] }
inline fn interval_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "empty or reversed"; } if rc == 2 { return "updated"; } return "not found"; }
inline fn height(t: Tree&, id: i64) -> i64 { return if id < 0 || id >= t.nodes.len { 0 } else { t.nodes[id].height }; }
inline fn fix(t: Tree&, id: i64) {
    if id < 0 || id >= t.nodes.len { return; }
    let n = t.nodes[id]; var high = n.span.hi; var h = 0;
    let l = n.left;
    if l >= 0 && l < t.nodes.len {
        let ln = t.nodes[l];
        if ln.high > high { high = ln.high; }
        if ln.height > h { h = ln.height; }
    }
    let r = n.right;
    if r >= 0 && r < t.nodes.len {
        let rn = t.nodes[r];
        if rn.high > high { high = rn.high; }
        if rn.height > h { h = rn.height; }
    }
    t.nodes[id].height = h + 1; t.nodes[id].high = high;
}
inline fn left(t: Tree&, id: i64) -> i64 {
    if id < 0 || id >= t.nodes.len { return id; }
    let root = t.nodes[id].right;
    if root < 0 || root >= t.nodes.len { return id; }
    let middle = t.nodes[root].left;
    t.nodes[id].right = middle; t.nodes[root].left = id; fix(t, id); fix(t, root); return root;
}
inline fn right(t: Tree&, id: i64) -> i64 {
    if id < 0 || id >= t.nodes.len { return id; }
    let root = t.nodes[id].left;
    if root < 0 || root >= t.nodes.len { return id; }
    let middle = t.nodes[root].right;
    t.nodes[id].left = middle; t.nodes[root].right = id; fix(t, id); fix(t, root); return root;
}
inline fn tilt(t: Tree&, id: i64) -> i64 {
    if id < 0 || id >= t.nodes.len { return 0; }
    let n = t.nodes[id]; return height(t, n.left) - height(t, n.right);
}
inline fn balance(t: Tree&, id: i64) -> i64 {
    if id < 0 || id >= t.nodes.len { return id; }
    fix(t, id); let d = tilt(t, id); let n = t.nodes[id];
    if d > 1 { if tilt(t, n.left) < 0 { let a = left(t, n.left); t.nodes[id].left = a; } return right(t, id); }
    if d < -1 { if tilt(t, n.right) > 0 { let a = right(t, n.right); t.nodes[id].right = a; } return left(t, id); }
    return id;
}
recursive fn change(t: Tree&, id: i64, s: Span, remove: bool) -> i64 {
    if id < 0 || id >= t.nodes.len {
        if remove { return -1; }
        let n = Node { span: s, high: s.hi, .. }; t.size += 1; let free = t.free;
        if free >= 0 && free < t.nodes.len { t.free = t.nodes[free].left; t.nodes[free] = n; return free; }
        t.nodes.push(n); return t.nodes.len - 1;
    }
    let node = t.nodes[id]; let p = node.span;
    if s.lo == p.lo && s.hi == p.hi {
        if !remove { t.nodes[id].span = s; return id; }
        if node.left < 0 || node.right < 0 {
            t.nodes[id].left = t.free; t.free = id; t.size -= 1; return if node.left < 0 { node.right } else { node.left };
        }
        var next = node.right; while next >= 0 && next < t.nodes.len && t.nodes[next].left >= 0 { next = t.nodes[next].left; }
        if next >= 0 && next < t.nodes.len {
            let successor = t.nodes[next].span; t.nodes[id].span = successor;
            let r = change(t, node.right, successor, true); if id < t.nodes.len { t.nodes[id].right = r; }
        }
    } else if s.lo < p.lo || (s.lo == p.lo && s.hi < p.hi) {
        let l = change(t, node.left, s, remove); if id < t.nodes.len { t.nodes[id].left = l; }
    } else { let r = change(t, node.right, s, remove); if id < t.nodes.len { t.nodes[id].right = r; } }
    return balance(t, id);
}
inline fn put(t: Tree&, s: Span) -> i64 {
    if s.lo >= s.hi { return 1; } let before = t.size; let id = t.root; let root = change(t, id, s, false); t.root = root; return if before == t.size { 2 } else { 0 };
}
inline fn erase(t: Tree&, lo: i64, hi: i64) -> i64 {
    if lo >= hi { return 1; } let before = t.size; let id = t.root; let root = change(t, id, Span { lo: lo, hi: hi, value: 0 }, true); t.root = root; return if before == t.size { 3 } else { 0 };
}
recursive fn visit(t: Tree&, id: i64, lo: i64, hi: i64, out: Span[>..]&) {
    if id < 0 || id >= t.nodes.len || t.nodes[id].high <= lo { return; } let n = t.nodes[id];
    visit(t, n.left, lo, hi, out);
    if n.span.lo >= hi { return; } if n.span.hi > lo { out.push(n.span); }
    visit(t, n.right, lo, hi, out);
}
inline fn overlaps(t: Tree&, lo: i64, hi: i64, out: Span[>..]&) -> i64 {
    if lo >= hi { return 1; } let root = t.root; visit(t, root, lo, hi, out); return 0;
}
recursive fn any_overlap(t: Tree&, id: i64, lo: i64, hi: i64) -> bool {
    if id < 0 || id >= t.nodes.len || t.nodes[id].high <= lo { return false; }
    let n = t.nodes[id];
    if n.span.lo < hi && n.span.hi > lo { return true; }
    if any_overlap(t, n.left, lo, hi) { return true; }
    if n.span.lo >= hi { return false; }
    return any_overlap(t, n.right, lo, hi);
}
recursive fn count_visit(t: Tree&, id: i64, lo: i64, hi: i64) -> i64 {
    if id < 0 || id >= t.nodes.len || t.nodes[id].high <= lo { return 0; }
    let n = t.nodes[id];
    var c = count_visit(t, n.left, lo, hi);
    if n.span.lo >= hi { return c; }
    if n.span.hi > lo { c += 1; }
    return c + count_visit(t, n.right, lo, hi);
}
inline fn clear(t: Tree&) {
    t.root = -1; t.free = -1; t.size = 0; t.nodes.clear();
}
inline fn has_overlap(t: Tree&, lo: i64, hi: i64) -> bool {
    if lo >= hi { return false; } let root = t.root; return any_overlap(t, root, lo, hi);
}
inline fn contains_point(t: Tree&, p: i64) -> bool {
    let root = t.root; return any_overlap(t, root, p, p + 1);
}
inline fn stab(t: Tree&, p: i64, out: Span[>..]&) -> i64 {
    let before = out.len; let root = t.root; visit(t, root, p, p + 1, out); return out.len - before;
}
inline fn count_overlaps(t: Tree&, lo: i64, hi: i64) -> i64 {
    if lo >= hi { return 0; } let root = t.root; return count_visit(t, root, lo, hi);
}
