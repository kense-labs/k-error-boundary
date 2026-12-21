# 异常边界转换接口草案

建议导入名为 `error_boundary`。以下为讨论用伪签名，未承诺 K ABI。

```text
catch_error<Body>(limit, out) -> i64
make_frame(code, message) -> Frame
is_ok(rc) -> bool
is_caught(rc) -> bool
is_malformed(rc) -> bool
is_limit_exceeded(rc) -> bool
boundary_diagnostic(rc) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 结构化错误，首个夹具使用「为异常边界转换构造最小有效结构化错误，调用 catch_error。对照组覆盖单层和三层嵌套失败」 |
| 成功 | 返回可追溯诊断，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。缺少位置时仍能读取原始原因 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
