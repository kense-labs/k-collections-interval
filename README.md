# k-collections-interval

K0091 · 区间树 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

维护子树最大右端点的 AVL 区间树，键为两个 i64 端点，支持相同区间更新、删除和有序半开区间重叠枚举。拒绝空区间和逆序区间。按端点排序，无哈希或并发假设。未验证任意规模的树高界。

## 使用与验证

在消费项目运行 `k add kense-labs/k-collections-interval` 和 `k lock`，然后在源码中使用 `import collections_interval;`。

[实现](collections_interval.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

四个含相同起点的区间，更新后枚举全部删除子集，查询起止分别 -2 至 3，以逐点交集判定成员与顺序。端到端另测 251 键置换，每步对照数组并检查高度、平衡、最大右端和遍历。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
