namespace error_boundary;
import std;
import exception;
// A chain is stored root first. Cause points to an earlier frame or -1.
// Zero line and column mean that the source position is unavailable.
struct Frame { code: i64, message: u8[..255], file: u8[..127] = "", line: i64 = 0, column: i64 = 0, cause: i64 = -1 }
inline fn validate(frames: const Frame[:]) -> i64 {
    for i in frames.len { let f = frames[i];
        if f.code == 0 || f.message.len == 0 || f.line < 0 || f.column < 0 || (f.line == 0 && f.column != 0) { return 1; }
        if f.cause < -1 || f.cause >= i { return 2; }
    }
    return 0;
}
inline fn root_index(frames: const Frame[:], at: i64) -> i64 {
    var pos = at; if pos < 0 || pos >= frames.len { return -1; }
    while frames[pos].cause != -1 { let next = frames[pos].cause; if next < 0 || next >= pos { return -1; } pos = next; }
    return pos;
}
inline fn boundary_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "success"; } if rc == 1 { return "caught"; } if rc == 2 { return "malformed exception"; } return "frame limit"; }
inline fn is_ok(rc: i64) -> bool { return rc == 0; }
inline fn is_caught(rc: i64) -> bool { return rc == 1; }
inline fn is_malformed(rc: i64) -> bool { return rc == 2; }
inline fn is_limit_exceeded(rc: i64) -> bool { return rc == 3; }
inline fn make_frame(code: i64, message: const u8[:]) -> Frame {
    return Frame { code: code, message: message, .. };
}
// Receives exception::throw(copy(frames)). Existing diagnostics survive success and rejected payloads.
inline fn catch_error<Body>(limit: i64, out: Frame[>..]&) -> i64 {
    if limit < 0 { return 3; } var status = 0;
    exception::try<Frame[]>(Body) { frames =>
        if frames.len == 0 || validate(frames) != 0 { status = 2; }
        else if out.len > limit || frames.len > limit - out.len { status = 3; }
        else { let base = out.len; for frame in frames { var f = frame; if f.cause >= 0 { f.cause += base; } out.push(f); } status = 1; }
    };
    return status;
}
