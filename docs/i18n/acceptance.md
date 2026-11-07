# 中文版构建与验收

本文件是可重复执行的验收说明，不是通过证明。Xcode 27.2、mise 与构建输入现已安装在 SSD，Debug 构建通过，构建 Mac 仍无法解析。实际结果见 [构建验收记录](build-acceptance.md)。已安装的 `/Applications/Redlamp.app` 已替换为当前 Debug 中文构建，完整验收未完成。

## 构建与启动

在已具备仓库要求的 Xcode、mise、Tuist 依赖与 vendor 输入的 Mac 上，从仓库根目录执行：

```sh
mise exec -- tuist generate --no-open
mise run build
mise run run
```

本次 SSD 构建工作区已准备 `vendor/build`、`vendor/cache`、`Tuist/.build` 和测试 RAW 夹具。运行前加载 `/Volumes/Extra/RedlampBuild/environment.sh`，使用该 SSD 上的 Xcode 和工具缓存。全新检出仍需按 README 的 Build and run 流程恢复固定版本的构建输入。

这些命令使用仓库自己的配置。不要用已安装的旧版应用验证本次改动，也不要覆盖私人照片；使用测试照片的副本。

系统设置 → 通用 → 语言与地区 → 应用程序，添加本次构建的 Redlamp，选择简体中文并重新启动应用。英文回归时选择 English 后重新启动。一次性中文启动也可使用：

```sh
open build/DerivedData/Build/Products/Debug/Redlamp.app --args -AppleLanguages '(zh-Hans)' -AppleLocale zh_CN
```

先退出正在运行的 Redlamp，确保打开的是上述构建产物。系统选择语言应同时影响主应用和 RedlampUI framework 的资源。

## 自动检查

```sh
python3 scripts/check-localization.py
scripts/build-mac.py test --scheme RedlampUITests --only RedlampUITests/PaletteCompositionTests
scripts/build-mac.py test --scheme RedlampUITests
mise run e2e
```

资源检查仅证明 catalog 的语言条目和格式参数通过检查，不能证明所有 UI 文案已经提取。Swift 语法解析也不能替代类型检查、资源编译或完整构建。构建 Mac 不响应时测试脚本按仓库规则回退本机。

## 双语手动验收

分别在简体中文和英文中执行相同操作并记录应用构建版本、系统版本及截图：

1. 在第一次展开菜单之前测试快捷键；检查菜单项和命令面板能执行同一操作。
2. 打开测试照片文件夹，切换图库和显影，检查侧栏、工具栏、右键菜单、空状态、加载状态和无障碍文本。
3. 检查曝光、白平衡、色调曲线、颜色、细节、镜头、裁剪、蒙版和修复面板，调整参数并撤销；检查窄窗口下标签和按钮是否被截断。
4. 用中文和英文分别搜索同一命令与调整参数。输入拼音时用方向键选候选字、Return 确认和 Escape 取消，确保没有误执行命令；输入完成后再执行命令。
5. 打开含既有英文历史和用户自定义名称的编辑，确认显示可翻译，存储 ID、配方、用户名称与历史编码没有被改写。
6. 检查导入、导出、设置、反馈、权限提示、错误信息和帮助窗口；验证动态计数、路径及文件名完整。
7. 比较同一参数下的图像输出，确认本地化没有改变像素处理。运行仓库已有的回归与过程稳定性测试，并保留实际日志。

## 源码阶段历史记录

以下为安装工具链之前的记录；当前运行结果以 [构建验收记录](build-acceptance.md) 为准。

- 2026-11-07：Settings、Shortcuts、InfoPlist 三个 catalog 共 331 条通过静态资源检查。
- 恢复后的第一批 69 个 Swift 文件通过 `swiftc -frontend -parse`；后续变更需重新检查。
- Tuist 生成、SwiftFormat、应用构建、单元测试、e2e 和 GUI：NOT RUN，缺失工具链及不可达构建 Mac。
- 全量 UI 覆盖：尚未完成。详见 `zh-Hans-progress.md` 和各 Worker 进度记录。

文件类型的可读描述也加入 InfoPlist 资源；UTI `app.redlamp.edit` 与 `.redlamp` 扩展名保持原值。Apple 文档说明可通过 InfoPlist.strings 本地化该描述；本次仍需在实际构建中验证打包和系统显示。[Apple：声明文件类型](https://developer.apple.com/documentation/uniformtypeidentifiers/defining-file-and-data-types-for-your-app)。
