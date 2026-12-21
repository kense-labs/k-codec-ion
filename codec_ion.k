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

inline fn has_ivm(buf: const u8[:]) -> bool {
    return codec_ion_core::has_ivm(buf);
}

inline fn read_ion_at(buf: const u8[:], offset: i64, out: IonValue&, next_off: i64&) -> i64 {
    out = IonValue { .. };
    next_off = offset;
    if offset < 0 || offset >= buf.len {
        return 3;
    }
    let desc = buf[offset] as i64;
    let tc = (desc >> 4) & 0x0f;
    let ln = desc & 0x0f;
    if tc == 15 {
        return 2;
    }
    if ln == 15 {
        out = IonValue { type_code: tc, is_null: true, payload_len: 0, payload_off: offset + 1 };
        next_off = offset + 1;
        return 0;
    }
    if ln == 14 {
        return 3;
    }
    if offset + 1 + ln > buf.len {
        return 3;
    }
    out = IonValue { type_code: tc, is_null: false, payload_len: ln, payload_off: offset + 1 };
    next_off = offset + 1 + ln;
    return 0;
}

inline fn read_ion(buf: const u8[:], out: IonValue&) -> i64 {
    out = IonValue { .. };
    if !codec_ion_core::has_ivm(buf) {
        return 1;
    }
    var next_off: i64 = 0;
    return read_ion_at(buf, 4, out, next_off);
}

inline fn write_ivm(out: u8[>..]&) {
    out.push(0xe0);
    out.push(0x01);
    out.push(0x00);
    out.push(0xea);
}

inline fn write_ion_null(type_code: i64, out: u8[>..]&) -> bool {
    if type_code < 0 || type_code > 14 {
        return false;
    }
    out.push(((type_code << 4) | 0x0f) as u8);
    return true;
}

inline fn write_ion_value(type_code: i64, payload: const u8[:], out: u8[>..]&) -> bool {
    if type_code < 0 || type_code > 14 || payload.len < 0 || payload.len > 13 {
        return false;
    }
    out.push(((type_code << 4) | payload.len) as u8);
    for i in payload.len {
        out.push(payload[i]);
    }
    return true;
}
