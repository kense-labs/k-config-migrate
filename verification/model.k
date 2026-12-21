import std;
import config_migrate from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for src_v in 0..5 {
        for dst_v in 0..5 {
            var doc = config_migrate::ConfigDoc { version: src_v, port: 8080, timeout_ms: 2000, .. };
            let expected = src_v >= 1 && src_v <= 3 && dst_v >= 1 && dst_v <= 3 && dst_v >= src_v;
            let can = config_migrate::can_migrate(src_v, dst_v);
            let rc = config_migrate::migrate_version(doc, dst_v);
            let actual = rc == 0;
            let post = if expected {
                can && doc.version == dst_v && doc.steps_applied == (dst_v - src_v) && (src_v == dst_v || dst_v < 3 || doc.timeout_ms >= 5000)
            } else {
                !can && doc.version == src_v && doc.steps_applied == 0 && rc != 0
            };
            law(idx, expected, actual, post);
            idx += 1;
        }
    }
    var d = config_migrate::ConfigDoc { version: 1, port: 8080, timeout_ms: 1000, .. };
    let need = config_migrate::needs_migration(d, config_migrate::latest_version());
    let rc_l = config_migrate::migrate_to_latest(d);
    law(idx, true, rc_l == 0, need && d.version == 3 && d.timeout_ms == 5000);
}
