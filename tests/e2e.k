import std;
import codec_ion from "..";

fn main() {
    var v = codec_ion::IonValue { .. };
    // IVM + UTF-8 string (type 8, len 3) "ion"
    let good: u8[8] = [0xe0, 0x01, 0x00, 0xea, 0x83, 105, 111, 110];
    assert(codec_ion::has_ivm(good));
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

    // New APIs: write_ivm, write_ion_value, write_ion_null, read_ion_at
    var stream: u8[>..] = [];
    codec_ion::write_ivm(stream);
    let s: u8[3] = [105, 111, 110];
    assert(codec_ion::write_ion_value(8, s, stream));
    assert(codec_ion::write_ion_null(2, stream));
    assert(!codec_ion::write_ion_null(15, stream));
    var next_off: i64 = 0;
    assert(codec_ion::read_ion_at(stream[..], 4, v, next_off) == 0 && v.type_code == 8 && v.payload_len == 3 && next_off == 8);
    assert(codec_ion::read_ion_at(stream[..], next_off, v, next_off) == 0 && v.type_code == 2 && v.is_null && next_off == 9);
    print("E2E OK");
}
