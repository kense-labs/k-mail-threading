import std;
import mail_threading from "..";

fn main() {
    // 01: 4 messages forming 2 distinct threads
    let r1 = mail_threading::group_threads("1:0\n2:1\n3:2\n4:0");
    assert(r1.ok && r1.messages == 4 && r1.threads == 2);

    // 02: diagnostics for self-loop, 2-cycle, malformed line
    let e1 = mail_threading::group_threads("1:1");
    assert(!e1.ok && e1.rc == 2 && mail_threading::threading_diagnostic(e1.rc) == "reply_reference_cycle_detected");
    let e2 = mail_threading::group_threads("1:2\n2:1");
    assert(!e2.ok && e2.rc == 2);
    let e3 = mail_threading::group_threads("bad");
    assert(!e3.ok && e3.rc == 1 && mail_threading::threading_diagnostic(e3.rc) == "malformed_message_node");

    // 03: reply arriving before parent still threads cleanly
    let r2 = mail_threading::group_threads("2:1\n1:0");
    assert(r2.ok && r2.messages == 2 && r2.threads == 1);
    // diagnostic coverage
    assert(mail_threading::threading_diagnostic(0) == "ok");
    assert(mail_threading::threading_diagnostic(1) == "malformed_message_node");
    assert(mail_threading::threading_diagnostic(2) == "reply_reference_cycle_detected");
    assert(mail_threading::threading_diagnostic(99) == "unknown_threading_error");
    assert(mail_threading::threading_diagnostic(-1) == "unknown_threading_error");
    // edge coverage
    let e4 = mail_threading::group_threads("0:0");
    assert(!e4.ok && e4.rc == 1);
    print("E2E OK");
}
