# k-storage-memtable

English | [简体中文](README.zh-CN.md)

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE) [![K >= 0.8.5](https://img.shields.io/badge/K-%3E%3D0.8.5-0f766e.svg)](https://github.com/kense-labs/klang) [![Version](https://img.shields.io/badge/version-v0.2.1-1d4ed8.svg)](CHANGELOG.md) [![E2E Coverage](https://img.shields.io/badge/E2E%20Coverage-100.00%25-16a34a.svg)](tests/e2e.k) [![TLC Verified](https://img.shields.io/badge/TLC%201.7.4-PASS%20x2-16a34a.svg)](verification/README.md)

**K0665** · Pure-K **内存有序表** library (`数据与存储 / 存储引擎`) for the [Kense K Language Ecosystem](https://github.com/kense-labs/kense/tree/main/ecosystem).

## Overview

按二进制键升序、同键修订降序维护内存索引，二分读取指定修订，区分空值和删除。兼容 k-storage-mvcc 的 KV01 带 CRC 日志，回放截断时返回 4 并只装入完整前缀，校验失败保留原表并给出错误位置。单写者，最多 4096 条、16 MiB，插入会重验日志，非 etcd 原生 WAL，不提供并行写入和断电保证。

## Architecture

- **Public Facade**: [`storage_memtable.k`](storage_memtable.k) (`namespace storage_memtable;`) exposes stable domain types, diagnostics, and primary APIs.
- **Isolated Internals**: [`internal/`](internal/) (`mem_crc.k, mem_log.k`) encapsulates core algorithms and invariants in package-scoped namespaces for collision-free multi-package imports.
- **Zero Native/FFI Dependencies**: 100% pure K (`>=0.8.5`), offline-lockable via `k.kcl` + `k.lock`.

## Installation & Usage

Install via the K package manager (`k >= 0.8.5`) with SemVer range resolution:

```sh
k add kense-labs/k-storage-memtable --version "^0.2.1"
k lock
k audit
```

Import the root module in your K source file:

```k
import storage_memtable;
```

See [`tests/e2e.k`](tests/e2e.k) for complete runnable end-to-end examples covering normal flows, error diagnostics, and isolated replay.

## Verification & Quality Gates

| Gate | Status | Evidence |
| --- | --- | --- |
| Pure-K Purity | **PASS** (zero FFI / foreign code) | [`storage_memtable.k`](storage_memtable.k) |
| End-to-End Tests | **PASS** (**100.00%** `.k` line coverage via `clang --coverage` + `llvm-cov`) | [`tests/e2e.k`](tests/e2e.k) |
| Formal Verification | **PASS x2** (120 bounded observations, TLC 1.7.4 `Prefix` & `Full`, `able-to-fail`, `escape-hatches: 0`) | [`verification/README.md`](verification/README.md) |
| Mutation Testing | **KILLED** (single-site source mutant caught with recorded counterexample) | [`verification/contract.json`](verification/contract.json) |
| Package & SemVer | **PASS** (`k lock`, `k audit`, `k build`, `k publish --dry-run`, consumer install verified) | [`k.kcl`](k.kcl) · [`CHANGELOG.md`](CHANGELOG.md) |

Run all checks locally:

```sh
k task ci
```

Verification domain: 三个版本的八种删除组合、三个前缀相关查询键和五个修订点，独立顺序扫描核对可见性和索引顺序。另测跨页记录、随机尾部中断重开、重复修订、损坏位置与原表隔离。未穷举容量上界和 CRC 碰撞。

## Versioning & Documentation

This package follows [SemVer 2.0.0](https://semver.org/) and the [K Ecosystem Versioning Policy](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md).

- [CHANGELOG](CHANGELOG.md) · [Architecture & Design](DESIGN.md) · [API Specification](API.md) · [Acceptance Criteria](ACCEPTANCE.md)

## License

Licensed under the [MIT License](LICENSE).
