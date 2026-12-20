import std;
import codec_ion from "..";

fn main() {
    var v = codec_ion::IonValue { .. };
    // IVM + UTF-8 string (type 8, len 3) "ion"
    let good: u8[8] = [0xe0, 0x01, 0x00, 0xea, 0x83, 105, 111, 110];
    assert(codec_ion::read_ion(good, v) == 0 && v.type_code == 8 && !v.is_null && v.payload_len == 3);

    // Null int (type 2, ln 15)
    let null_int: u8[5] = [0xe0, 0x01, 0x00, 0xea, 0x2f];
    assert(codec_ion::read_ion(null_int, v) == 0 && v.type_code == 2 && v.is_null);

    // Bad IVM rejected
    let bad_ivm: u8[5] = [0xe0, 0x02, 0x00, 0xea, 0x2f];
    let rc_i = codec_ion::read_ion(bad_ivm, v);
    assert(rc_i == 1 && codec_ion::ion_diagnostic(rc_i) == "invalid_ivm_header");

    // Truncated after IVM, reserved type 15, ln=14, truncated payload & diagnostics
    let ivm_only: u8[4] = [0xe0, 0x01, 0x00, 0xea];
    assert(codec_ion::read_ion(ivm_only, v) == 3);
    let res_tc: u8[5] = [0xe0, 0x01, 0x00, 0xea, 0xf0];
    assert(codec_ion::read_ion(res_tc, v) == 2);
    let ln14: u8[5] = [0xe0, 0x01, 0x00, 0xea, 0x8e];
    assert(codec_ion::read_ion(ln14, v) == 3);
    let short_p: u8[6] = [0xe0, 0x01, 0x00, 0xea, 0x85, 1];
    assert(codec_ion::read_ion(short_p, v) == 3);
    assert(codec_ion::ion_diagnostic(2) == "reserved_type_code");
    assert(codec_ion::ion_diagnostic(3) == "truncated_payload");
    print("E2E OK");
}
