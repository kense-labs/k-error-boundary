# 有限域契约验证

- 实现提交 `0a85aeae0b8cfcd935d05b6960001c13af9db876`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为通过 K 标准库 exception 捕获拥有帧数组的异常。正常返回不追加，合法异常整链复制并重定位原因，畸形和超预算载荷保留旧输出。仅处理明确抛出的 Frame[]，不拦截进程崩溃或断言，不回滚调用方副作用。
- [独立判据及枚举](model.k) 生成 120 个观察值，期望为真的有 24 个，为假的有 96 个。
- 输入边界为0–4 层异常载荷、六档预算、两种已有帧数与自环注入，实际执行 throw 和 catch，核对调用次数、根因、位置和失败保留。端到端另测正常返回和三层异常的隔离重放。
- 契约文件 SHA-256 为 `5c78ee2c14c2e5ade2e8d9b995f25fd92bec5b555ace354333295af1ac941bc3`。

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

在临时副本把 `frames.len > limit - out.len` 改为 `frames.len >= limit - out.len` 后，第 28 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
