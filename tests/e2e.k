import std;
import language_alignment from "..";

fn main() {
    let s = [10, 5, 5];
    let t = [10, 10];
    // 1:1 (10 vs 10 cost 0) + 2:1 (5+5 vs 10 cost 2) = 2
    let r = language_alignment::align_text(s[..], t[..]);
    assert(r.ok && r.total_cost == 2);

    let bad_s = [0, 5];
    let bad = language_alignment::align_text(bad_s[..], t[..]);
    assert(!bad.ok && bad.rc == 2);
    assert(language_alignment::alignment_diagnostic(bad.rc) == "sentence length must be positive");

    var empty_s: i64[>..] = [];
    let b1 = language_alignment::align_text(empty_s[..], t[..]);
    assert(!b1.ok && b1.rc == 1);
    assert(language_alignment::alignment_diagnostic(0) == "ok");
    assert(language_alignment::alignment_diagnostic(1) == "source and target sentence counts must be in 1..8");
    print("E2E OK");
}
