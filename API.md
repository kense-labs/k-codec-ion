# 富类型文档接口草案

建议导入名为 `codec_ion`。以下为讨论用伪签名，未承诺 K ABI。

```text
read_ion(buf: const u8[:], out: IonValue&) -> i64
read_ion_at(buf: const u8[:], offset: i64, out: IonValue&, next_off: i64&) -> i64
has_ivm(buf: const u8[:]) -> bool
write_ivm(out: u8[>..]&)
write_ion_null(type_code: i64, out: u8[>..]&) -> bool
write_ion_value(type_code: i64, payload: const u8[:], out: u8[>..]&) -> bool
ion_diagnostic(rc: i64) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 模式与二进制片段，首个夹具使用「为富类型文档构造最小有效模式与二进制片段，调用 read_ion。对照组覆盖空记录、未知字段和多字节整数」 |
| 成功 | 返回类型值与偏移，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。截断输入不得越界读取 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
