# 归档与发布安全

范围仅限私有仓库 dbswat/RikkaHub-FloatingFix。只上传明确的源码索引、补丁、脚本、文档和白名单交付产物；禁止签名 ZIP、密码、P12/JKS/keystore、真实 API Key、MCP 凭据、聊天数据库、local.properties、.env、SDK 或缓存进入 GitHub。

本次没有修改原签名备份、密码或私钥，没有更换证书。仓库仍应为 private。不修改其他仓库、账号安全设置，不改写或清除 Git 历史。APK 接收者同时获得 Corresponding Source、补丁和许可证。

推送前执行文件白名单、敏感名称/私钥格式/凭据模式和已知本地签名密码的私密比对，检查最终 APK 签名。比对只输出 PASS/FAIL，不输出敏感值。发布后逐项核验大小和摘要，只有新版全部可读才删除旧 Release/标签。
