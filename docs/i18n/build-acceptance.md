# Xcode 27.2 构建与验收记录

2026-11-07，macOS 27.0.1，Apple M4，16 GB 内存。构建工作区为 `/Volumes/Extra/RedlampBuild/redlamp-cn`，分支 `build/zh-hans-acceptance`，从 `63c9ae0e` 开始。本文记录本次真实运行；验收尚未结束。

## 环境和构建

Xcode 27.2 (27B52) 安装于 SSD；Apple 代码签名验证通过。Metal Toolchain 27B47 已安装。mise、仓库固定版本的 Tuist、SwiftFormat、SwiftLint，以及固定版本依赖已准备。LibRaw、libjxl 使用仓库固定源码和校验和，仅构建本机 macOS arm64 slice。Tuist 工作区生成通过。

Debug 应用构建通过；产物为 `build/DerivedData/Build/Products/Debug/Redlamp.app`。使用本机 ad-hoc 签名，`codesign --verify --deep --strict` 通过。解码器 XPC 保留 sandbox entitlement，嵌入 frameworks、Metal libraries 与英文/简体中文资源均已检查。构建日志为 `build/acceptance/xcodebuild-debug.log`。没有关闭 Metal 验证。

SwiftFormat 已格式化原本地化变更及 SDK 兼容修复。最近一次检查的 267 个变更 Swift 文件全部通过。运行时发现漏译并修复后，目录校验为 11 个 catalog、4536 条记录、0 错误；字面量调用 2287 处、0 缺失。动态严格校验覆盖 44 组、1583 键、237 调用；英文覆写 105 项与源码阶段逐项一致。校验器已兼容 SwiftFormat 换行，并新增英文覆写集合漂移检查。

## 测试和 GUI

构建 Mac 主机名无法解析，测试按仓库脚本回退本机；编译缓存位于 SSD，测试日志按脚本约定写回主检出的 `build/build-mac/`。

- `CameraProfilePresentationTests`：1 个测试通过。
- `RedlampEngineAPI` 完整套件：134 个测试、17 个套件全部通过。
- 配方展示元数据定向测试：5 个测试通过。
- `RedlampRecipes` 完整套件：326 个测试，309 通过、16 跳过、1 失败。失败因为仓库没有 `process-21/apple-m4/redlamp~essentials~punchy@1.png` 等 Apple M4 参考图集，尚未执行该项像素比较；现有 M1 Ultra/M4 Max 图集没有被挪用或重录。日志位于主检出 `build/build-mac/20261107-125340-test-63c9ae0/`。
- 首次中文 e2e：4 次启动均在照片打开/渲染等待 90 秒后失败，中文场景未开始。报告为 `build/acceptance/gui-zh-hans/report.md`。报告确认原有用户数据和偏好未改变。
- 单次诊断：照片在 2.12 秒内打开并渲染；随后因 Terminal 占据前台焦点停止，中文场景未执行。此前超时原因尚未确定，不能宣称已修复。
- 中文场景的测试照片已由未准备的 `Tram.jpg` 修正为现有 `Bitmap.jpg`；启动失败现在会保存状态及窗口截图。增量构建通过。
- 原生屏幕控制工具返回 screen capture failure，不能作为 GUI 通过证据。
- 中文图库截图场景生成真实窗口图，照片缩略图和主要中文标签显示正常；发现 Folders、Recent Keywords、No keywords yet 漏译，正在修复。场景因窗口没有获得焦点而失败，不能记作完整交互通过。图片位于 `build/acceptance/gui-zh-panels/failures/diagnostics.library-panel-shots-window.png`。
- 图库测试首次编译因现有 LightroomCensusTests 的复杂宏表达式在新编译器下超时；等价拆分后，NamingTemplateTests 与 QueryParserTests 共 25 个测试全部通过。

- 关键词组合输入和关键词集 canonical 选择/用户名称保护：3 个测试通过。
- 8 组本地化 UI 定向测试：19 个测试全部通过。初跑的 1 个失败为新增测试把原英文 Orange 错写成 Hue，对照原版实现修正后复测通过，原始失败日志保留。

- UI 完整套件初跑发现英文单复数与镜头提示回归，随后为用户配合 GUI 时间主动中断；部分结果为 727 通过、7 失败、2 跳过、1 预期失败，不计完整套件完成。诊断保留在主检出 `build/build-mac/20261107-131414-test-63c9ae0/`，修复后必须重跑。
- 用户准备后再次运行中文前台场景，照片 1.85 秒完成渲染，仍因 Terminal 持有焦点退出；报告为 `build/acceptance/gui-zh-hans-focus/report.md`。目前不能宣称中文交互验收通过。

## 安装状态

用户随后明确要求直接安装打开，不再等待完整自动验收。已将当前 Debug 中文构建安装到 `/Applications/Redlamp.app`，签名复核通过，应用语言设为 `zh-Hans`，并通过 Launch Services 打开。旧版仍保存在 `/Volumes/Extra/RedlampBuild/backup/Redlamp-original.app`，替换前的原包另存为 `Redlamp-before-replace-20261107-132511.app`；用户状态备份位于 `backup/UserState`。

英文单数和镜头提示回归已经修复，三套定向复测 12/12 通过。所有测试队列已停止。当前安装的是本地 Debug 构建；Release、完整 UI/Library/Engine 套件和自动化前台 GUI 验收尚未完成，不作通过声明。用户直接查看已安装应用。
