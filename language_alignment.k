namespace language_alignment;

import std;
import .internal.language_alignment_core;

struct AlignResult {
    ok:         bool = false,
    rc:         i64  = 0,
    total_cost: i64  = 0,
    src_len:    i64  = 0,
    tgt_len:    i64  = 0,
}

inline fn alignment_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "source and target sentence counts must be in 1..8"; }
    return "sentence length must be positive";
}

inline fn align_text(src_lens: const i64[:], tgt_lens: const i64[:]) -> AlignResult {
    let m = src_lens.len;
    let n = tgt_lens.len;
    if m < 1 || n < 1 || m > 8 || n > 8 {
        return AlignResult { ok: false, rc: 1, .. };
    }
    for i in 0..m { if src_lens[i] <= 0 { return AlignResult { ok: false, rc: 2, .. }; } }
    for j in 0..n { if tgt_lens[j] <= 0 { return AlignResult { ok: false, rc: 2, .. }; } }

    let inf: i64 = 1000000000;
    var dp: i64[256] = [1000000000; 256];
    dp[0] = 0;
    for i in 0..(m + 1) {
        let r0 = i << 4;
        let r1 = (i + 1) << 4;
        let r2 = (i + 2) << 4;
        for j in 0..(n + 1) {
            let cur = dp[(r0 + j) & 255];
            if cur >= inf { continue; }
            if i + 1 <= m && j + 1 <= n {
                let c11 = cur + language_alignment_core::abs_i(src_lens[i] - tgt_lens[j]);
                let k11 = (r1 + j + 1) & 255;
                if c11 < dp[k11] { dp[k11] = c11; }
            }
            if i + 2 <= m && j + 1 <= n {
                let c21 = cur + language_alignment_core::abs_i(src_lens[i] + src_lens[i + 1] - tgt_lens[j]) + 2;
                let k21 = (r2 + j + 1) & 255;
                if c21 < dp[k21] { dp[k21] = c21; }
            }
            if i + 1 <= m && j + 2 <= n {
                let c12 = cur + language_alignment_core::abs_i(src_lens[i] - (tgt_lens[j] + tgt_lens[j + 1])) + 2;
                let k12 = (r1 + j + 2) & 255;
                if c12 < dp[k12] { dp[k12] = c12; }
            }
            if i + 1 <= m {
                let c10 = cur + src_lens[i] + 5;
                let k10 = (r1 + j) & 255;
                if c10 < dp[k10] { dp[k10] = c10; }
            }
            if j + 1 <= n {
                let c01 = cur + tgt_lens[j] + 5;
                let k01 = (r0 + j + 1) & 255;
                if c01 < dp[k01] { dp[k01] = c01; }
            }
        }
    }
    return AlignResult { ok: true, rc: 0, total_cost: dp[((m << 4) + n) & 255], src_len: m, tgt_len: n };
}
