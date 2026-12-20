namespace mail_threading_core;
import std;

fn parse_i(s: const u8[:]) -> i64 {
    if s.len == 0 { return -1; }
    var v: i64 = 0;
    for i in s.len {
        let c = s[i];
        if c < 48 || c > 57 { return -1; }
        v = v * 10 + (c - 48) as i64;
        if v > 100000 { return -1; }
    }
    return v;
}

fn find_root(ids: i64[16], parents: i64[16], n: i64, start_idx: i64, cycle: bool&) -> i64 {
    var cur = start_idx;
    var steps: i64 = 0;
    while parents[cur] != 0 {
        var next_i: i64 = -1;
        for j in n { if ids[j] == parents[cur] { next_i = j; break; } }
        if next_i < 0 { break; }
        cur = next_i;
        steps += 1;
        if steps > n { cycle = true; return -1; }
    }
    return ids[cur];
}
