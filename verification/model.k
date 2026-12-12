import std;
import storage_memtable from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let keys = ["a", "aa", "b"]; var k = 0;
    for mask in 8 {
        var t = storage_memtable::Table { .. };
        for i in 3 { let deleted = ((mask >> i) & 1) == 1; assert(storage_memtable::insert_entry(t, i + 1, if i == 1 { "a" } else { "aa" }, if deleted { "" } else { keys[i] }, deleted) == 0); }
        for j in 3 { for at in 5 {
            var latest = -1; for i in 3 { if i + 1 <= at && ((i == 1 && j == 0) || (i != 1 && j == 1)) { latest = i; } }
            let want = latest >= 0 && ((mask >> latest) & 1) == 0; var out = str("keep"); let rc = storage_memtable::lookup(t, keys[j], at, out);
            law(k, want, rc == 0, out == (if want { keys[latest] } else { "keep" }) && t.index[0].revision == 2 && t.index[1].revision == 3 && t.index[2].revision == 1); k += 1;
        } }
    } }
