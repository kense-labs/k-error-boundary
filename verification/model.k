import std;
import error_boundary from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
import exception;
fn main() {
    var k = 0;
    var out: error_boundary::Frame[>..] = [];
    for depth in 5 { for budget in 6 { for prefix in 2 { for fault in 2 {
        out.clear(); if prefix == 1 { out.push(error_boundary::Frame { code: 88, message: "keep", .. }); }
        var calls = 0;
        fn run() {
            calls += 1; var a: error_boundary::Frame[>..] = [];
            for i in depth { a.push(error_boundary::Frame { code: i + 1, message: "a", line: i, cause: i - 1, .. }); }
            if depth > 0 && fault == 1 { a[0].cause = 0; }
            exception::throw(copy(a));
        }
        let rc = error_boundary::catch_error(budget, out, run);
        let malformed = depth == 0 || fault == 1; let want = !malformed && depth + prefix <= budget;
        var ok = rc == (if malformed { 2 } else { 3 }) && out.len == prefix;
        if want { ok = out.len == prefix + depth && error_boundary::root_index(out, out.len - 1) == prefix && out[prefix].code == 1 && out[out.len - 1].line == depth - 1; }
        law(k, want, error_boundary::is_caught(rc), ok && calls == 1); k += 1;
    } } } }
}
