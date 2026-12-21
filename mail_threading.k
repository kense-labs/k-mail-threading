namespace mail_threading;
import std;
import .internal.mail_threading_core;

struct ThreadSummary {
    ok:       bool = false,
    rc:       i64  = 0,
    messages: i64  = 0,
    threads:  i64  = 0,
}

inline fn threading_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "malformed_message_node"; }
    if rc == 2 { return "reply_reference_cycle_detected"; }
    return "unknown_threading_error";
}

// Lines: "msg_id:parent_id" (parent_id=0 means root)
fn group_threads(nodes: const u8[:]) -> ThreadSummary {
    var ids:     i64[16] = [0; 16];
    var parents: i64[16] = [0; 16];
    var n:       i64     = 0;
    var start:   i64     = 0;

    for i in 0..nodes.len + 1 {
        if i == nodes.len || nodes[i] == 10 {
            if i > start {
                let line = nodes[start..i];
                var col: i64 = -1;
                for j in line.len { if line[j] == 58 { col = j; break; } }
                if col <= 0 || col + 1 >= line.len || n >= 16 {
                    return ThreadSummary { ok: false, rc: 1, .. };
                }
                let id = mail_threading_core::parse_i(line[..col]);
                let parent = mail_threading_core::parse_i(line[col + 1..]);
                if id <= 0 || parent < 0 {
                    return ThreadSummary { ok: false, rc: 1, .. };
                }
                if parent == id {
                    return ThreadSummary { ok: false, rc: 2, .. };
                }
                ids[n] = id;
                parents[n] = parent;
                n += 1;
            }
            start = i + 1;
        }
    }

    var roots: i64[16] = [0; 16];
    var rcnt:  i64     = 0;
    for i in n {
        var cyc = false;
        let rt = mail_threading_core::find_root(ids, parents, n, i, cyc);
        if cyc {
            return ThreadSummary { ok: false, rc: 2, .. };
        }
        var seen = false;
        for k in rcnt { if roots[(k) & 15] == rt { seen = true; break; } }
        if !seen {
            roots[(rcnt) & 15] = rt;
            rcnt += 1;
        }
    }
    return ThreadSummary { ok: true, rc: 0, messages: n, threads: rcnt };
}
