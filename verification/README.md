# 有限域契约验证

- 实现提交 `ddf2291e0427c21154f5ffaeb8d1fcd588afed9d`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为配置模式版本迁移引擎，支持 v1->v2->v3 顺序升级（键重命名、默认值注入与废弃项清理），严格拒绝降级与未知版本。
- [独立判据及枚举](model.k) 生成 25 个观察值，期望为真的有 6 个，为假的有 19 个。
- 输入边界为覆盖源版本 0..4 与目标版本 0..4 组合（含同版本、升级、降级、越界）共 25 组样本。
- 契约文件 SHA-256 为 `5f29a61fd422cb6a87e1ab6413f5c4c6c59528146ed8d3a9d57d2f5607c4af11`。

## 结果

```text
states: 49 generated, 25 distinct, 0 left on queue, depth 2
actions (times enabled): Done=24 Evaluate=24
VERDICT: PASS
states: 51 generated, 26 distinct, 0 left on queue, depth 2
actions (times enabled): Done=25 Evaluate=25
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if target_ver < cur.version {` 改为 `if target_ver < cur.version - 5 {` 后，第 11 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
