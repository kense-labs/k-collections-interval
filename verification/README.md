# 有限域契约验证

- 实现提交 `4cfa26f3f2e3bfde228e994db39d4b60aacf24da`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为维护子树最大右端点的 AVL 区间树，键为两个 i64 端点，支持相同区间更新、删除和有序半开区间重叠枚举。拒绝空区间和逆序区间。按端点排序，无哈希或并发假设。未验证任意规模的树高界。
- [独立判据及枚举](model.k) 生成 577 个观察值，期望为真的有 241 个，为假的有 336 个。
- 输入边界为四个含相同起点的区间，更新后枚举全部删除子集，查询起止分别 -2 至 3，以逐点交集判定成员与顺序。端到端另测 251 键置换，每步对照数组并检查高度、平衡、最大右端和遍历。
- 契约文件 SHA-256 为 `cebfa08509f6e73295b94d27364ead3321a0727a4720adb788ab3b2ce8768dce`。

## 结果

```text
states: 1153 generated, 577 distinct, 0 left on queue, depth 2
actions (times enabled): Done=576 Evaluate=576
VERDICT: PASS
states: 1155 generated, 578 distinct, 0 left on queue, depth 2
actions (times enabled): Done=577 Evaluate=577
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if n.span.lo >= hi { return; } if n.span.hi > lo` 改为 `    if n.span.lo >= hi { return; } if n.span.hi >= lo` 后，第 267 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
