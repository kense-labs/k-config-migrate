namespace config_migrate_core;

import std;

inline fn is_supported_version(v: i64) -> bool {
    return v >= 1 && v <= 3;
}

inline fn step_delta(from_v: i64, to_v: i64) -> i64 {
    if to_v < from_v {
        return -1;
    }
    return to_v - from_v;
}
