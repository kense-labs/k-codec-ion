import std;
import codec_ion from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for ivm_ok in 2 {
        for tc_kind in 4 {
            for ln_kind in 4 {
                let tc = if tc_kind == 0 { 2 } else if tc_kind == 1 { 8 } else if tc_kind == 2 { 13 } else { 15 };
                let ln = if ln_kind == 0 { 2 } else if ln_kind == 1 { 15 } else if ln_kind == 2 { 5 } else { 14 };
                var buf: u8[>..] = [];
                buf.push(0xe0);
                buf.push(if ivm_ok == 1 { 0x01 } else { 0x99 });
                buf.push(0x00);
                buf.push(0xea);
                buf.push(((tc << 4) | ln) as! u8);
                // Always attach 2 bytes of payload
                buf.push(0x41);
                buf.push(0x42);
                let expected = ivm_ok == 1 && tc != 15 && (ln == 2 || ln == 15);
                var out = codec_ion::IonValue { .. };
                let rc = codec_ion::read_ion(buf[..], out);
                let actual = rc == 0;
                let post = if expected {
                    out.type_code == tc && out.is_null == (ln == 15)
                } else {
                    out.payload_off == 0 && rc != 0
                };
                law(idx, expected, actual, post);
                idx += 1;
            }
        }
    }
}
