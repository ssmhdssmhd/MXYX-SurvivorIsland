# 更新日志

## v.0.0.2 · 202612100225

- 应用名改为「幸存者岛屿MX」
- 包名改为 `com.mxyx.survivorisland`（Manifest 全量替换 package、permission、authorities）
- 沿用固定 MXYX 签名（与原版 `O=U3D Games` 不同）
- 可与官方版本共存安装（包名不同、签名不同）
- 说明：TapTap / Themis 等联网校验按官方包名与签名判定，本项目不做绕过或反检测处理

## v.0.0.1 · 202612100210

- 完成原版 APK v160(160) 静态分析：包名、签名、SDK、Unity 版本、IL2CPP 结构
- 确认源码级开发不可行，建立“解包 → overlay 修改 → 重建 → 重签”二创管线
- 新增 apktool 2.9.3 重建脚本与固定签名配置
- 新增 GitHub Actions 云端编译工作流
- 本地验证：重新打包成功，zipalign 与 apksigner v1/v2/v3 签名全部通过
- 输出首个重打包产物
