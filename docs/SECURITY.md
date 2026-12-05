# 归档与发布安全

适用仓库为 `dbswat/RikkaHub-FloatingFix`。仓库仅保留明确的源码索引、补丁、脚本、文档和白名单交付产物；严禁任何签名 ZIP、密码、P12/JKS/keystore、真实 API Key、OAuth Token、MCP 凭据、聊天数据库、`local.properties`、`.env`、SDK 或缓存进入 GitHub 或 Release 附件。

原签名备份、密码与私钥始终保留在本地受保护环境中，不进入仓库；在本轮公开前整改与复验全部通过并获明确授权前，仓库继续保持 `private`。对外分发 APK 时，同步提供完整的 Corresponding Source、补丁、AGPL-3.0 与 MIT 许可证及版权声明。

推送与发布前均执行文件白名单、敏感名称/私钥格式/凭据模式及本地签名密码零输出安全比对（仅输出 `PASS/FAIL`，不输出任何敏感值），并逐项核验 Release 附件大小与 SHA-256 摘要。
