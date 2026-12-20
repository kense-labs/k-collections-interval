# k-collections-interval

K0091 · 区间树 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

维护子树最大右端点的 AVL 区间树，键为两个 i64 端点，支持相同区间更新、删除和有序半开区间重叠枚举。拒绝空区间和逆序区间。按端点排序，无哈希或并发假设。未验证任意规模的树高界。

## 架构与安装

公开接口与实现位于 [`collections_interval.k`](collections_interval.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import collections_interval;`：

```sh
k add kense-labs/k-collections-interval --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](collections_interval.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：四个含相同起点的区间，更新后枚举全部删除子集，查询起止分别 -2 至 3，以逐点交集判定成员与顺序。端到端另测 251 键置换，每步对照数组并检查高度、平衡、最大右端和遍历。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
