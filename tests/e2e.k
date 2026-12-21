import std;
import config_migrate from "..";

fn main() {
    var doc = config_migrate::ConfigDoc { version: 1, port: 8443, timeout_ms: 1000, .. };
    assert(config_migrate::latest_version() == 3);
    assert(config_migrate::can_migrate(1, 3) && !config_migrate::can_migrate(3, 1));
    assert(config_migrate::needs_migration(doc, 3) && !config_migrate::needs_migration(doc, 1));
    assert(config_migrate::migrate_to_latest(doc) == 0);
    assert(doc.version == 3 && doc.tls_mode[..] == "prefer" && doc.timeout_ms == 5000 && doc.steps_applied == 2);
    assert(!config_migrate::needs_migration(doc, 3));

    // Downgrade rejected without mutating doc
    let rc_down = config_migrate::migrate_version(doc, 2);
    assert(rc_down == 2 && config_migrate::migrate_diagnostic(rc_down) == "downgrade_forbidden");
    assert(doc.version == 3);

    // Unsupported version rejected
    var d2 = config_migrate::ConfigDoc { version: 1, .. };
    assert(config_migrate::migrate_version(d2, 9) == 1 && d2.version == 1);

    // Invalid port & diagnostics
    var d3 = config_migrate::ConfigDoc { version: 1, port: 0, .. };
    let rc_p = config_migrate::migrate_version(d3, 2);
    assert(rc_p == 3 && config_migrate::migrate_diagnostic(rc_p) == "invalid_port");
    assert(config_migrate::migrate_diagnostic(0) == "ok");
    assert(config_migrate::migrate_diagnostic(1) == "unsupported_version");
    print("E2E OK");
}
