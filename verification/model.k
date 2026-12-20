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
            let rc = config_migrate::migrate_version(doc, dst_v);
            let actual = rc == 0;
            let post = if expected {
                doc.version == dst_v && doc.steps_applied == (dst_v - src_v) && (src_v == dst_v || dst_v < 3 || doc.timeout_ms >= 5000)
            } else {
                doc.version == src_v && doc.steps_applied == 0 && rc != 0
            };
            law(idx, expected, actual, post);
            idx += 1;
        }
    }
}
