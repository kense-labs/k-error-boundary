import std;
import error_boundary from "..";
import exception;
fn failure() {
    var frames: error_boundary::Frame[>..] = [];
    frames.push(error_boundary::Frame { code: 5, message: "read", .. });
    frames.push(error_boundary::Frame { code: 6, message: "parse", file: "test.k", line: 4, cause: 0, .. });
    frames.push(error_boundary::Frame { code: 7, message: "load", cause: 1, .. });
    exception::throw(copy(frames));
}
fn main() {
    var out: error_boundary::Frame[>..] = []; var calls = 0;
    fn normal() { calls += 1; }
    assert(error_boundary::catch_error(3, out, failure) == 1 && out.len == 3 && out[1].line == 4 && out[0].message[..] == "read");
    assert(error_boundary::catch_error(3, out, normal) == 0 && calls == 1 && out.len == 3);
    assert(error_boundary::boundary_diagnostic(error_boundary::catch_error(5, out, failure)) == "frame limit" && out.len == 3);
    var b: error_boundary::Frame[>..] = []; assert(error_boundary::catch_error(3, b, failure) == 1 && error_boundary::root_index(b, 2) == 0 && b[0].code == out[0].code);
    fn single_fail() { var frames: error_boundary::Frame[>..] = []; frames.push(error_boundary::make_frame(42, "single")); exception::throw(copy(frames)); }
    var c: error_boundary::Frame[>..] = [];
    assert(error_boundary::is_caught(error_boundary::catch_error(2, c, single_fail)) && c.len == 1 && c[0].code == 42);
    assert(error_boundary::is_ok(error_boundary::catch_error(2, c, normal)));
    assert(error_boundary::is_limit_exceeded(error_boundary::catch_error(1, c, failure)) && !error_boundary::is_malformed(1));
    print("E2E OK");
}
