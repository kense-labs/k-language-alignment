import std;
import language_alignment from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let ms = [0, 1, 3, 8];
    for mi in 0..4 {
        let m = ms[mi];
        for pos_ok in 0..2 {
            var s: i64[>..] = [];
            var t: i64[>..] = [];
            for i in 0..m { s.push(if pos_ok == 1 { 8 } else { 0 }); t.push(8); }
            let res = language_alignment::align_text(s[..], t[..]);
            let expected = m >= 1 && m <= 8 && pos_ok == 1;
            let post = if expected {
                res.rc == 0 && res.total_cost == 0
            } else {
                res.rc > 0
            };
            law(idx, expected, res.ok, post);
            idx += 1;
        }
    }
}
