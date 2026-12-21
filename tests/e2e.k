import std;
import storage_memtable from "..";
import os;
fn main() {
    var dir = str(""); assert(temp_dir(dir)); let file = str(dir, "/mem-", random_seed());
    var t = storage_memtable::Table { .. }; var b = storage_memtable::Table { .. }; var big = str(""); for i in 8193 { big.push((i % 251) as u8); }
    assert(storage_memtable::insert_entry(t, 1, "z", "", false) == 0); let first = t.data.len;
    assert(storage_memtable::insert_entry(t, 2, "a", big, false) == 0); let second = t.data.len;
    assert(storage_memtable::insert_entry(t, 3, "a", "", true) == 0 && storage_memtable::insert_entry(t, 3, "b", "", false) == 3);
    assert(write_file_atomic(file, t.data)); defer delete_file(file); var valid = 0; var out = str("");
    assert(storage_memtable::recover(file, b, valid) == 0 && valid == t.data.len && b.index[0].revision == 3 && b.index[1].revision == 2);
    assert(storage_memtable::lookup(b, "a", 2, out) == 0 && out == big && storage_memtable::lookup(b, "a", 3, out) == 8 && out == big);
    assert(storage_memtable::lookup(b, "z", 3, out) == 0 && out.len == 0);
    for i in 12 {
        let cut = first + 1 + (random_seed() % ((second - first - 1) as u64)) as i64;
        assert(write_file_atomic(file, t.data[..cut]) && storage_memtable::recover(file, b, valid) == 4 && valid == first && b.index.len == 1);
    }
    t.data[first + 4096] ^= 1; assert(write_file_atomic(file, t.data) && storage_memtable::recover(file, b, valid) == 2 && valid == first && b.index.len == 1);
    for rc in 9 { assert(storage_memtable::memtable_diagnostic(rc).len > 0); }
    assert(storage_memtable::memtable_diagnostic(8) == "not found");
    var lk = storage_memtable::Table { .. }; var lout: u8[>..] = [];
    assert(storage_memtable::insert_entry(lk, 1, "prefix/long-key-01", "v1", false) == 0);
    assert(storage_memtable::insert_entry(lk, 2, "prefix/long-key-02", "v2", false) == 0);
    assert(storage_memtable::lookup(lk, "prefix/long-key-01", 2, lout) == 0 && lout[..] == "v1");
    print("E2E OK");
}
