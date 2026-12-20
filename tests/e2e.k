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
    print("E2E OK");
}
