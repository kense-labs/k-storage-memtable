# 有限域契约验证

- 实现提交 `f8262dd2ce64cc154d45f84b51666054e09c7fd4`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为按二进制键升序、同键修订降序维护内存索引，二分读取指定修订，区分空值和删除。兼容 k-storage-mvcc 的 KV01 带 CRC 日志，回放截断时返回 4 并只装入完整前缀，校验失败保留原表并给出错误位置。单写者，最多 4096 条、16 MiB，插入会重验日志，非 etcd 原生 WAL，不提供并行写入和断电保证。
- [独立判据及枚举](model.k) 生成 120 个观察值，期望为真的有 28 个，为假的有 92 个。
- 输入边界为三个版本的八种删除组合、三个前缀相关查询键和五个修订点，独立顺序扫描核对可见性和索引顺序。另测跨页记录、随机尾部中断重开、重复修订、损坏位置与原表隔离。未穷举容量上界和 CRC 碰撞。
- 契约文件 SHA-256 为 `e58035a62f86439c85ebe93281fbd7435aa267b62f3926fcc4d7cf923327de72`。

## 结果

```text
states: 239 generated, 120 distinct, 0 left on queue, depth 2
actions (times enabled): Done=119 Evaluate=119
VERDICT: PASS
states: 241 generated, 121 distinct, 0 left on queue, depth 2
actions (times enabled): Done=120 Evaluate=120
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `e.revision > rev` 改为 `e.revision >= rev` 后，第 2 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
