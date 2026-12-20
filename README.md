# k-storage-memtable

K0665 · 内存有序表 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按二进制键升序、同键修订降序维护内存索引，二分读取指定修订，区分空值和删除。兼容 k-storage-mvcc 的 KV01 带 CRC 日志，回放截断时返回 4 并只装入完整前缀，校验失败保留原表并给出错误位置。单写者，最多 4096 条、16 MiB，插入会重验日志，非 etcd 原生 WAL，不提供并行写入和断电保证。

## 架构与安装

根门面 [`storage_memtable.k`](storage_memtable.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import storage_memtable;`：

```sh
k add kense-labs/k-storage-memtable --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](storage_memtable.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：三个版本的八种删除组合、三个前缀相关查询键和五个修订点，独立顺序扫描核对可见性和索引顺序。另测跨页记录、随机尾部中断重开、重复修订、损坏位置与原表隔离。未穷举容量上界和 CRC 碰撞。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
