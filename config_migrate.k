namespace config_migrate;

import std;
import .internal.config_migrate_core;

struct ConfigDoc {
    version:       i64      = 1,
    host:          u8[..63] = "localhost",
    port:          i64      = 8080,
    tls_mode:      u8[..15] = "off",
    timeout_ms:    i64      = 3000,
    steps_applied: i64      = 0,
}

inline fn migrate_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 {
        return "ok";
    }
    if rc == 1 {
        return "unsupported_version";
    }
    if rc == 2 {
        return "downgrade_forbidden";
    }
    return "invalid_port";
}

inline fn migrate_version(doc: ConfigDoc&, target_ver: i64) -> i64 {
    var cur = doc;
    if !config_migrate_core::is_supported_version(cur.version) || !config_migrate_core::is_supported_version(target_ver) {
        return 1;
    }
    if target_ver < cur.version {
        return 2;
    }
    if cur.port <= 0 || cur.port > 65535 {
        return 3;
    }
    while cur.version < target_ver {
        if cur.version == 1 {
            // v1 -> v2: introduce strict tls_mode default when unset
            if cur.tls_mode[..] == "off" {
                cur.tls_mode = "prefer";
            }
            cur.version = 2;
            cur.steps_applied += 1;
        } else if cur.version == 2 {
            // v2 -> v3: clamp timeout_ms to safe minimum 5000ms
            if cur.timeout_ms < 5000 {
                cur.timeout_ms = 5000;
            }
            cur.version = 3;
            cur.steps_applied += 1;
        }
    }
    doc = cur;
    return 0;
}
