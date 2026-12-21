namespace codec_ion;

import std;
import .internal.codec_ion_core;

struct IonValue {
    type_code:   i64  = 0,
    is_null:     bool = false,
    payload_len: i64  = 0,
    payload_off: i64  = 0,
}

inline fn ion_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_ivm_header"; }
    if rc == 2 { return "reserved_type_code"; }
    return "truncated_payload";
}

inline fn read_ion(buf: const u8[:], out: IonValue&) -> i64 {
    out = IonValue { .. };
    if !codec_ion_core::has_ivm(buf) {
        return 1;
    }
    if buf.len < 5 {
        return 3;
    }
    let desc = buf[4] as i64;
    let tc = (desc >> 4) & 0x0f;
    let ln = desc & 0x0f;
    if tc == 15 {
        return 2;
    }
    if ln == 15 {
        out = IonValue { type_code: tc, is_null: true, payload_len: 0, payload_off: 5 };
        return 0;
    }
    if ln == 14 {
        return 3;
    }
    if 5 + ln > buf.len {
        return 3;
    }
    out = IonValue { type_code: tc, is_null: false, payload_len: ln, payload_off: 5 };
    return 0;
}
