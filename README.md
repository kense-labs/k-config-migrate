# k-config-migrate

K0218 · 版本迁移 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

配置模式版本迁移引擎，支持 v1->v2->v3 顺序升级（键重命名、默认值注入与废弃项清理），严格拒绝降级与未知版本。

## 架构与安装

根门面 [`config_migrate.k`](config_migrate.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import config_migrate;`：

```sh
k add kense-labs/k-config-migrate --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](config_migrate.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：覆盖源版本 0..4 与目标版本 0..4 组合（含同版本、升级、降级、越界）共 25 组样本。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
