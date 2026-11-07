# 简体中文本地化交付

状态：源码已交付，SSD 上的 Xcode 27.2 Debug 构建已通过，正在运行真实测试和 GUI 验收；已按用户要求安装并打开当前 Debug 中文版，完整自动验收未完成。当前证据和限制见 [构建验收记录](build-acceptance.md)。下方源码阶段的验证数字保留为历史记录。

## 完成范围

应用菜单、窗口、工具栏、快捷键、命令面板、图库、集合、筛选、元数据、导入/导出、Apple 照片、Lightroom 迁移、显影、曲线、镜头、裁剪、蒙版、修复、景深堆栈、配方、基础外观、设置、欢迎、反馈、关于、相机测试以及对应提示和无障碍文案已接入资源。

共 11 个 String Catalog、4,513 个 `table + key` 条目，均有 en 和 zh-Hans：已提取资源覆盖率为 **4,513 / 4,513 = 100%**。其中 4,428 项中英文内容不同；85 项保留专有名称、标准标识、符号或格式。这个分母是资源条目，不是 GUI 验收或全部运行状态的覆盖率。详见 [资源统计](resource-coverage.json)。

512 个主应用与共享 UI/Design/Canvas 源文件列入 [覆盖索引](coverage-index.json)。动态来源审查包含 44 组、1,583 个域键及 236 处辅助函数调用；[动态清单](dynamic-lookups.json) 的说明是源码审查注记，验证器不声称完成任意数据流分析。

主要工程处理：

- 使用 Apple String Catalog、框架自己的 Bundle 与应用语言声明，保留英文回退；权限说明和文件类型描述放入 InfoPlist 资源。
- 显示名称与参数 ID、查询/命名语法、持久化名称、历史和日志分开；内置配方与外观按身份判断，用户或导入名称保持原样。
- 错误提示通过类型化、非持久化显示信息转换；原始错误、范围、相等性及相关编码保持兼容。
- 保留英文搜索词，加入中文名称；中文双字支持内部匹配。输入法标记文本期间，命令面板、筛选栏、关键词框和数值框把命令交还 AppKit。
- 新建蒙版/副本名称支持中文，现有名称不重写。摄影参数组合名称使用独立格式，区分颜色/彩色、风景/横向等语境。

用户名称、相机/镜头/胶片型号、标准色彩空间、EXIF/协议字段、文件扩展名、查询/命名模板、官方许可正文、远端发行说明与未知外部诊断保持原文。历史中缺少足够语义信息的旧文本也保留原值。这些不是运行时全局字符串替换的目标。

## 验证结果

| 检查 | 结果与范围 |
| --- | --- |
| 资源结构、重复键、语言完整性、参数类型/位置、百分号 | PASS，11 个目录、4,513 条目；不证明源码全部覆盖 |
| 原生 Swift 静态字面量键 | PASS，2,257 个调用、0 个缺失键；不涵盖动态插值 |
| 动态域及调用点 | PASS，严格 catalogs-only、无源码/域/调用漂移、无缺失键 |
| Foundation 实际格式化 | PASS，1,858 次中英文格式执行、无字符串参数遗漏；不编译 xcstrings 或应用 |
| Swift 6 语法 | PASS，293 个变更/新增 Swift 文件；不是类型检查或构建 |
| 引擎依赖纯度、焦点环、Python 编译、Git 空白检查 | PASS |
| 独立命名解析回归 | PASS，340 个输入/键入场景与固定基线结果一致 |
| 独立查询解析回归 | PASS，584 个场景的 AST 描述、错误与范围与固定基线一致 |
| 独立搜索回归 | PASS，2,076 个英文评分与基线一致，并验证中文匹配 |
| 新名称、传感器说明、元数据及格式探针 | PASS；详情见验证记录，均不替代应用测试 |
| Tuist、SwiftFormat、Xcode 构建、完整测试套件 | Tuist、SwiftFormat、Debug 构建通过；部分定向和完整套件已运行，详见构建验收记录 |
| 英文 e2e、zh-Hans 冒烟、真实拼音候选窗、GUI 布局 | 中文真实窗口已查看并修复漏译；前台交互场景尚未通过，英文 e2e 和真实拼音候选窗待验收 |

另对 116 个带量词的字符串参数候选进行了源代码语义复核，修正了参数已经包含单位、快捷键被误作次数、类型名称被误作数量等问题；删除了 2 个确认不再使用的旧键。

最终整合证据见 [integration-verification.json](integration-verification.json)。详细证据见 [验证记录](verification-report.md)、[验证索引](verification-evidence.json)、[独立 probe 日志](../../build/i18n/) 和各工作流审查报告。未运行的测试不得解释为通过。

## 构建、启动与语言选择

此检出还缺少 `vendor/build`、`vendor/cache`、`Tuist/.build` 和 RAW 测试夹具。按仓库 README 准备 Xcode、mise 与既有构建依赖后，执行：

```sh
mise run generate
mise run build
mise run run
```

源码交付后已按用户授权在 SSD 安装 Xcode 和构建工具、下载仓库公开测试夹具并构建 Debug 应用；`/Applications/Redlamp.app` 已按用户要求替换为当前 Debug 中文构建并打开，旧版已备份。

在 macOS“系统设置 → 通用 → 语言与地区 → 应用程序”中，为本次构建的 Redlamp 选择简体中文后重新启动。选择 English 可做英文回归。一次性中文启动可用：

```sh
open build/DerivedData/Build/Products/Debug/Redlamp.app --args -AppleLanguages '(zh-Hans)' -AppleLocale zh_CN
```

先退出其他正在运行的 Redlamp。用测试照片副本验证菜单/快捷键、图库、曝光与白平衡、曲线、蒙版/修复、导入导出、设置、旧编辑重开及中文输入；检查窄窗口下的截断与重叠。详细步骤见 [验收说明](acceptance.md)。

需要补做的自动检查：

```sh
# 先按 .swiftformat 配置格式化本次变更的 Swift 文件，再重新生成。
mise exec -- tuist generate --no-open
scripts/build-mac.py test --scheme RedlampEngineAPI
scripts/build-mac.py test --scheme RedlampEngine
scripts/build-mac.py test --scheme RedlampRecipes
scripts/build-mac.py test --scheme RedlampLibrary
scripts/build-mac.py test --scheme RedlampUITests
mise run e2e -- --language en --focus
mise run e2e -- --language zh-Hans --scenario localization.zh-hans --focus
```

中文场景使用实际菜单、文本框和 Return 输入路径，同时检查中文及保留的英文搜索；它不模拟真实拼音候选窗。完整 Debug 构建、类型检查与资源打包现已通过；真实交互 GUI 和图片回归仍有未完成项，见构建验收记录。

## Git 与恢复

分支：`feat/zh-hans-localization`。全部交付仅在本地提交，不推送、不创建 PR。实现提交为 `2c913413`，资源提交为 `0d337b0c`；最终文档提交与工作区状态由交付时的 `git log -1` 和 `git status` 确认。实现阶段记录见 [进度](zh-Hans-progress.md)。

Worker 均通过工具参数显式指定模型：翻译为 `gpt-6-luna`，工程和审校为 `gpt-6.1-sol`，最多 3 个 Worker 同时运行，没有默认继承主模型。工具未提供独立的服务端模型身份证明接口，记录的是实际提交给调度工具的配置。

如需继续构建验收，可在新会话中使用：

> 在当前 redlamp-cn 工作区继续 docs/i18n/delivery.md 中未运行的构建、测试及 GUI 验收。先确认工具链、构建 Mac、Git 状态和既有验证记录；保留所有现有工作，不重复翻译，不推送。修复本地化引入的问题并更新验收证据。
