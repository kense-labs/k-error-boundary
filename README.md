# k-error-boundary

K0068 · 异常边界转换 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

通过 K 标准库 exception 捕获拥有帧数组的异常。正常返回不追加，合法异常整链复制并重定位原因，畸形和超预算载荷保留旧输出。仅处理明确抛出的 Frame[]，不拦截进程崩溃或断言，不回滚调用方副作用。

## 使用与验证

在消费项目运行 `k add kense-labs/k-error-boundary` 和 `k lock`，然后在源码中使用 `import error_boundary;`。

[实现](error_boundary.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

0–4 层异常载荷、六档预算、两种已有帧数与自环注入，实际执行 throw 和 catch，核对调用次数、根因、位置和失败保留。端到端另测正常返回和三层异常的隔离重放。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
