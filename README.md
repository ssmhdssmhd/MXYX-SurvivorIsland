# 幸存者岛屿 · MXYX 二创工程

<p align="center">
  <img src="https://raw.githubusercontent.com/ssmhdssmhd/MXLOGO/main/app/app-icon-512-rounded.png" width="128" alt="MXYX Logo">
</p>

<p align="center">
  <b>基于官方 APK v160(160) 的逆向分析与重打包工程</b><br>
  Unity il2cpp · apktool 重建 · 固定签名 · GitHub Actions 云编译
</p>

> 本项目仅用于逆向学习、资源研究与个人备份，请勿用于商业用途或二次传播。

---

## 一、游戏信息

| 项目 | 内容 |
| --- | --- |
| 应用名称 | 幸存者岛屿 |
| 包名 | `com.upublishing.survivorisland` |
| 二创名称 / 包名 | 幸存者岛屿MX / `com.mxyx.survivorisland` |
| 版本 | versionCode `160` / versionName `160` |
| SDK | minSdk `22` / targetSdk `33` / compileSdk `33` |
| 引擎 | Unity `2021.3.42f1c1`（IL2CPP，global-metadata v31，未加密） |
| ABI | `arm64-v8a`、`armeabi-v7a` |
| 启动页 | `com.u3d.pub.PubActivity`（U3D Publishing 发行壳） |
| 原始签名 | `O=U3D Games`，SHA1 `DA:CA:6A:28:31:99:2A:AA:0B:FF:77:7E:DD:27:F7:17:73:E1:3F:25` |
| 原版 SHA256 | `184dd55ece266f2819613f35432d86bd7fd6797ce6ee8eac4e496a99954f2e9a` |
| 原版大小 | 184,801,189 字节（约 176 MB） |

主要组件：TapSDK（登录 / 合规 / Themis 风控）、穿山甲 Pangle、TradPlus 聚合广告、Bugly、U3D Publishing Runtime、Spine、DOTween、UniTask、Odin Inspector。

## 二、能否继续开发的结论

**源码级开发：不可行。** 游戏逻辑位于 `lib/arm64-v8a/libil2cpp.so`（52 MB）与 `assets/bin/Data/Managed/Metadata/global-metadata.dat`（9.6 MB），原始 C# 已编译为原生代码，仓库内没有 Unity 工程、没有可编译的 C# 脚本，`Assembly-CSharp.dll` 仅存在于 metadata 的引用表中。Il2CppDumper 一类工具只能还原出伪代码，无法重建可编译工程。

**二创级开发：可行。** 已验证可稳定完成“解包 → 修改 → 重建 → 重签”闭环：

- 清单 / 资源 / 字符串 / 图标 / 启动页修改
- `assets/AllAssetBundles/Andriod/` 下 1766 个 AssetBundle 的替换与追加（贴图、UI、预制体等）
- `assets/GridMapData/*.data` 地图数据（MainMap / Game_2 / Game_3 等）分析与编辑
- SDK 裁剪、权限精简、包名与签名替换
- 已验证：apktool 2.9.3 重建成功，zipalign + apksigner 的 v1 / v2 / v3 签名全部通过

注意：原包带 TapTap Themis 风控与联网校验，改动后可能出现登录、支付或校验异常，需自行验证。改包名与签名后，应用在 TapTap / Themis 侧的身份与官方包不一致，被判定为非官方属于预期结果；本项目只做重打包，不包含任何绕过检测、反风控或校验规避实现。

## 三、构建方式

### 本地构建

```bash
# 1. 准备原版 APK，放到仓库根目录并命名为 base.apk
# 2. 执行构建（需要 JDK 17+、Android build-tools、curl）
./scripts/build.sh
```

可用环境变量：

| 变量 | 说明 |
| --- | --- |
| `BASE_APK` | 原版 APK 路径，默认 `base.apk` |
| `BUILD_TOOLS` | build-tools 目录，默认自动探测 `$ANDROID_HOME/build-tools/*` |

产物输出到 `build/MXYX.SurvivorIsland.<版本号>.<时间戳>.apk`。

### GitHub Actions 云编译

- 手动触发：Actions → `Build APK` → Run workflow（可填原版 APK 直链）
- 或推送 `v*` 标签自动触发
- 默认从本仓库 Release `base-160` 的 `base.apk` 资产获取原版包

## 四、二创修改方式

所有改动放在 `overlay/` 目录，按解包后的相对路径存放，构建时自动覆盖到 `work/`。例如：

```
overlay/
├── AndroidManifest.xml          # 清单替换
├── res/values/strings.xml       # 文案替换
└── assets/AllAssetBundles/Andriod/xxx.ab   # 资源包替换
```

## 五、目录结构

```
├── .github/workflows/build.yml   # 云端编译
├── scripts/build.sh              # 本地/云端通用构建脚本
├── keystore/                     # 固定签名（勿用于其他项目）
├── overlay/                      # 二创覆盖层
├── assets/                       # 仓库展示资源
├── VERSION                       # 当前版本号
└── CHANGELOG.md                  # 版本更新日志
```

## 六、版本规范

- 版本号格式：`v.0.0.1`，百位进一（`v.0.0.99` → `v.0.1.0`）
- 产物命名：`MXYX.SurvivorIsland.<版本号>.<yyyyMMddHHmm>.apk`，仅使用点号分隔，不使用连字符
- 每次更新同步修改 `VERSION` 与 `CHANGELOG.md`

## 七、签名

固定签名文件：`keystore/mxyx.jks`（别名 `mxyx`，RSA 2048，有效期至 2056 年）。

- 证书 SHA1：`80:47:A1:38:5A:F1:E7:59:89:F5:3B:DF:91:9C:28:62:FB:19:03:0C`
- 证书 SHA256：`D3:01:2B:E4:E1:24:86:54:49:D7:37:A9:29:79:3D:6E:57:8E:1D:E8:4F:7E:F0:45:9A:7D:AB:10:EC:0D:43:AE`

与原版签名不同，安装前需卸载官方版本。

## 八、免责声明

本项目与游戏官方无关，不提供游戏破解、付费绕过或联机作弊能力。所有资源版权归原权利人所有，请在下载后 24 小时内删除。
