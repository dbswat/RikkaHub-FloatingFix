# 3.3.1 对应源码

[SOURCES.json](SOURCES.json) 固定 RikkaHub 3.3.1 和 FloatingX 3.0.0。运行 `bash scripts/prepare-source.sh` 将两份固定上游检出到隔离目录，顺序重放五份补丁。完整对应源码包包含应用和 FloatingX 的修补源码、许可证、构建脚本及本轮证据。构建和签名见 [文档](../docs/BUILD-3.3.1.md)。

[ARTIFACTS.json](ARTIFACTS.json) 记录本轮交付状态。已发布的 3.2.0 回退包及其原始对应源码在 [3.2.0 Release](https://github.com/dbswat/RikkaHub-FloatingFix/releases/tag/v3.2.0-floatingfix.1)。
