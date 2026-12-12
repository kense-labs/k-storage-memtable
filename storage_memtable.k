namespace storage_memtable;
import std;
import os;
import .internal.mem_crc;
import .internal.mem_log;
struct Entry { start: i64 = 0, mid: i64 = 0, end: i64 = 0, revision: i64 = 0, deleted: bool = false, }
root struct Table { data: u8[>..] = [], index: Entry[>..] = [], }
fn memtable_diagnostic(rc: i64) -> const u8[:] { if rc == 7 { return "index full"; } if rc == 8 { return "not found"; } return mem_log::mvcc_diagnostic(rc); }
fn order(a: const u8[:], b: const u8[:]) -> i64 { for i in min(a.len, b.len) { if a[i] < b[i] { return -1; } if a[i] > b[i] { return 1; } } return a.len - b.len; }
// Keys ascend and revisions for the same key descend.
fn lower(t: const Table&, key: const u8[:], rev: i64) -> i64 {
    var lo = 0; var hi = t.index.len;
    while lo < hi { let m = lo + (hi - lo) / 2; let e = t.index[m]; let cmp = order(t.data[e.start..e.mid], key);
        if cmp < 0 || (cmp == 0 && e.revision > rev) { lo = m + 1; } else { hi = m; } }
    return lo;
}
fn index_at(t: Table&, offset: i64) -> i64 {
    let h = t.data[offset..]; var rev = 0; for i in 8 { rev = (rev << 8) | h[4 + i]; }
    let start = offset + 25; let mid = start + mem_crc::read32(h, 12); let end = mid + mem_crc::read32(h, 16);
    let pos = lower(t, t.data[start..mid], rev); let e = Entry { start, mid, end, rev, h[20] != 0 };
    var j = t.index.len; t.index.push(e); while j > pos { t.index[j] = t.index[j - 1]; j -= 1; } t.index[pos] = e; return end + 4;
}
fn insert_entry(t: Table&, rev: i64, key: const u8[:], value: const u8[:], deleted: bool) -> i64 {
    if t.index.len >= 4096 { return 7; }
    let offset = t.data.len; let rc = mem_log::commit(t.data, rev, key, value, deleted); if rc != 0 { return rc; }
    let end = index_at(t, offset); return 0;
}
fn lookup(t: const Table&, key: const u8[:], rev: i64, out: u8[>..]&) -> i64 {
    if rev < 0 || key.len == 0 || key.len > 4096 { return 1; } let i = lower(t, key, rev);
    if i >= t.index.len { return 8; } let e = t.index[i]; if e.deleted || t.data[e.start..e.mid] != key { return 8; }
    out.clear(); out.append(t.data[e.mid..e.end]); return 0;
}
fn replay(t: Table&, data: const u8[:], valid: i64&) -> i64 {
    var state = mem_log::Snapshot { .. }; var ignored = str(""); let rc, stop = mem_log::visible_at(data, "_", 0, state, ignored);
    if rc != 0 { valid = stop; return rc; }
    var next = Table { .. }; next.data.append(data[..stop]); var pos = 0;
    while pos < stop { if next.index.len >= 4096 { valid = pos; return 7; } pos = index_at(next, pos); }
    t.data.clear(); t.data.append(next.data); t.index.clear(); for e in next.index { t.index.push(e); }
    valid = stop; return if state.torn { 4 } else { 0 };
}
fn recover(path: const u8[:], t: Table&, valid: i64&) -> i64 {
    if contains(path, 0) || stat_kind(path, false) != 1 || stat_size(path, false) > 16777216 { return 6; }
    var data = str(""); if !read_file(path, data) { return 6; } return replay(t, data, valid);
}
