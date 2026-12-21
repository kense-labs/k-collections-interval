# 区间树接口草案

建议导入名为 `collections_interval`。以下为讨论用伪签名，未承诺 K ABI。

```text
put(t: Tree&, s: Span) -> i64
erase(t: Tree&, lo: i64, hi: i64) -> i64
overlaps(t: Tree&, lo: i64, hi: i64, out: Span[>..]&) -> i64
has_overlap(t: Tree&, lo: i64, hi: i64) -> bool
contains_point(t: Tree&, p: i64) -> bool
stab(t: Tree&, p: i64, out: Span[>..]&) -> i64
count_overlaps(t: Tree&, lo: i64, hi: i64) -> i64
clear(t: Tree&)
interval_diagnostic(rc: i64) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 元素序列与操作，首个夹具使用「为区间树构造最小有效元素序列与操作，调用 overlaps。对照组覆盖空集、重复键与相同哈希」 |
| 成功 | 返回查询结果和容器状态，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。非法操作不得破坏已有元素 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
