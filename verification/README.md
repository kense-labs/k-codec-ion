# 有限域契约验证

- 实现提交 `f6cefdfa731bb078323f3d081753dff675bf522c`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为Amazon Ion 二进制版本标记 (IVM 0xE0 0x01 0x00 0xEA) 与类型描述符解码，解析高 4 位类型码、低 4 位长度/空标志与边界校验。
- [独立判据及枚举](model.k) 生成 33 个观察值，期望为真的有 7 个，为假的有 26 个。
- 输入边界为覆盖合法/非法 IVM 头、类型码 0..15、空值标志 0x0f 与截断载荷共 32 组样本。
- 契约文件 SHA-256 为 `202a80a7a2d70ac5a91e3ef25afe36619272a3d25219b2a6ba1c74098919924f`。

## 结果

```text
states: 65 generated, 33 distinct, 0 left on queue, depth 2
actions (times enabled): Done=32 Evaluate=32
VERDICT: PASS
states: 67 generated, 34 distinct, 0 left on queue, depth 2
actions (times enabled): Done=33 Evaluate=33
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if !codec_ion_core::has_ivm(buf) {` 改为 `if !codec_ion_core::has_ivm(buf) && false {` 后，第 0 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
