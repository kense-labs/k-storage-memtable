# k-storage-memtable

K0665 · 内存有序表 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按二进制键升序、同键修订降序维护内存索引，二分读取指定修订，区分空值和删除。兼容 k-storage-mvcc 的 KV01 带 CRC 日志，回放截断时返回 4 并只装入完整前缀，校验失败保留原表并给出错误位置。单写者，最多 4096 条、16 MiB，插入会重验日志，非 etcd 原生 WAL，不提供并行写入和断电保证。

## 使用与验证

在消费项目运行 `k add kense-labs/k-storage-memtable` 和 `k lock`，然后在源码中使用 `import storage_memtable;`。

[实现](storage_memtable.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

三个版本的八种删除组合、三个前缀相关查询键和五个修订点，独立顺序扫描核对可见性和索引顺序。另测跨页记录、随机尾部中断重开、重复修订、损坏位置与原表隔离。未穷举容量上界和 CRC 碰撞。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
