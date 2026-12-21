namespace codec_ion_core;

import std;

inline fn has_ivm(buf: const u8[:]) -> bool {
    return buf.len >= 4 && buf[0] == 0xe0 && buf[1] == 0x01 && buf[2] == 0x00 && buf[3] == 0xea;
}
