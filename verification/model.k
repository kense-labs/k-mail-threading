import std;
import mail_threading from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    let cases = [
        "",
        "1:0",
        "1:0\n2:1\n3:1",
        "1:0\n2:0\n3:2",
        "2:1\n1:0",
        "1:1",
        "1:2\n2:1",
        "0:0",
    ];
    let exp_ok = [true, true, true, true, true, false, false, false];
    let ths = [0, 1, 1, 2, 1, 0, 0, 0];
    for i in 8 {
        let r = mail_threading::group_threads(cases[i]);
        let post = if exp_ok[i] {
            r.rc == 0 && r.threads == ths[i] && r.threads <= r.messages
        } else {
            r.rc != 0 && r.threads == 0
        };
        law(i, exp_ok[i], r.ok, post);
    }
}
