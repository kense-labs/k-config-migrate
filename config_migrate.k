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

inline fn latest_version() -> i64 {
    return 3;
}

inline fn can_migrate(src_ver: i64, target_ver: i64) -> bool {
    return config_migrate_core::is_supported_version(src_ver) && config_migrate_core::is_supported_version(target_ver) && target_ver >= src_ver;
}

inline fn needs_migration(doc: ConfigDoc&, target_ver: i64) -> bool {
    return can_migrate(doc.version, target_ver) && doc.version < target_ver;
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
    if !config_migrate_core::is_supported_version(doc.version) || !config_migrate_core::is_supported_version(target_ver) {
        return 1;
    }
    if target_ver < doc.version {
        return 2;
    }
    if doc.port <= 0 || doc.port > 65535 {
        return 3;
    }
    while doc.version < target_ver {
        if doc.version == 1 {
            // v1 -> v2: introduce strict tls_mode default when unset
            if doc.tls_mode[..] == "off" {
                doc.tls_mode = "prefer";
            }
            doc.version = 2;
            doc.steps_applied += 1;
        } else if doc.version == 2 {
            // v2 -> v3: clamp timeout_ms to safe minimum 5000ms
            if doc.timeout_ms < 5000 {
                doc.timeout_ms = 5000;
            }
            doc.version = 3;
            doc.steps_applied += 1;
        }
    }
    return 0;
}

inline fn migrate_to_latest(doc: ConfigDoc&) -> i64 {
    return migrate_version(doc, latest_version());
}
