# 简体中文本地化交付进度

## 目标与状态

完整交付可构建、可使用的 zh-Hans 界面，同时保留英文、摄影处理行为、快捷键和存储兼容性。当前处于恢复后的工程接入与分模块翻译阶段；尚未完成全量覆盖或构建验收。

当前任务来源：`/Users/moyuin/.codex/attachments/d4f4a575-6b98-41e3-8858-545f65fa1ed7/pasted-text-1.txt`。

工作分支：`feat/zh-hans-localization`，从已推送的文档提交 `3f8abc4e` 开始。开始时工作区干净。本任务仅本地提交，不推送、不创建 PR。

## 已确认的事实

- 恢复时已有未提交的 Settings、Shortcuts 和 InfoPlist String Catalog，以及设置、快捷键、IME 防护和资源接入修改。已保留这些修改；资源存在不等于完整覆盖或编译通过。
- `RedlampUI` 是 Tuist framework，未提交修改已将 `Resources/**` 接入 target；应用 target 已收集 `Resources/**`，并声明 en/zh-Hans。
- 菜单键盘路由存在英文显示标题查找，不能只翻译 SwiftUI 菜单而保留路由标题。
- `HistoryStep` 保存标题和前后值；历史展示与持久存储需分离，不能批量改写既有历史。
- 配方、基础外观及文件夹名称存在稳定标识与显示名称混用，需要按 ID 映射而非修改用户内容。
- 命令面板需保留英文搜索词并增加中文搜索；输入法组合文本期间不能触发面板动作。
- 远端 What's New 正文没有语言协议，需明确处理静态 UI 和远端内容的边界，不能假称本地 catalog 能翻译任意未来远端内容。

## 架构约束与术语

- 使用 Apple 本地化资源和 Bundle 语言选择，语言为 en / zh-Hans，英文回退。
- 不做运行时全局字符串替换、AppKit swizzling 或联网翻译。
- 资源必须在 macOS 应用及 UI 框架测试中可定位；SwiftUI 隐式使用主 bundle 的调用与显式框架查找需一致。
- 参数 ID、enum 持久化 rawValue、搜索语法、文件格式键、相机与镜头型号、用户输入和标准名称保持不变。
- Base Look 译为“基础外观”，Recipe 译为“配方”，Profile 视上下文译为“配置文件”；LUT 保留缩写。摄影参数遵循任务文件中的术语表。

## 覆盖清单

- [ ] 菜单、工具栏、快捷键与窗口。
- [ ] 图库、文件夹、搜索、集合、元数据、选片。
- [ ] 导入、Lightroom 迁移、Apple 照片、导出。
- [ ] 显影参数、曲线、颜色、细节、镜头、裁剪与几何。
- [ ] 蒙版、AI 选择、画笔、修复与堆栈。
- [ ] 基础外观、配方、快照、历史与内置资源显示名称。
- [ ] 设置、欢迎、帮助、关于、更新、反馈及相机测试。
- [ ] 进度、计数、错误、权限说明、无障碍与工具提示。
- [ ] 英文/中文回归、资源/占位符审计、实际运行与最终报告。

## 环境与验证记录

初次检查：2026-11-07。

- `xcode-select -p` 返回 `/Library/Developer/CommandLineTools`；`/Applications` 中没有 Xcode。
- `swift --version`：Apple Swift 6.4，目标 arm64-apple-macosx27.0.0。
- PATH 及常用安装路径未找到 mise；尚不能执行要求的 Tuist 生成、SwiftFormat、构建和完整测试。
- `scripts/build-mac.py status`：无法解析 `build-mac`，构建 Mac 不可达。
- `/Applications/Redlamp.app` 是现有安装，不能作为本任务修改构建成功的证据。
- 尚无本次应用构建、Lint、测试或中文运行通过结果。后续可以继续代码与静态资源工作，环境限制不代表本地化已完成。

## 下一步

1. 集成 `ui-inventory.md` 和 `behavior-audit.md`，按实际入口明确每批路径所有权。
2. 建立资源 bundle、en/zh-Hans 配置和占位符检查，先用菜单、设置、AppKit 参数行验证同一方案。
3. 分批迁移全部显示文案及翻译，避免持久化值和显示文字耦合。
4. 修复输入法和双语搜索/菜单路由，添加对应行为回归。
5. 完成全量遗漏审计；在具备 Xcode/mise 或可达构建 Mac 后执行真实生成、格式化、构建、测试、启动验收。

任何后续轮次均需先检查当前 Git 和文件状态，再从这里继续；不要以已安装应用或仅翻译文件代替交付验证。

## 2026-11-07 恢复批次与文件所有权

恢复检查：当前目录与 Git 根目录均为 `/Users/moyuin/Desktop/redlamp-cn`，分支继续使用 `feat/zh-hans-localization`，最近提交 `b1104556`。恢复时已有 14 个修改文件与资源、测试等未跟踪文件；未重置或清理。

当前工具明确支持 `spawn_agent` 的 `model` 参数。本轮均使用 `fork_turns=none` 并显式配置模型，没有默认继承主模型的 Worker。模型配置由工具接口选择；未取得服务端独立模型身份证明。

| Worker | 配置模型 | 文件所有权与当前任务 |
| --- | --- | --- |
| shell_engineering | gpt-6.1-sol | 应用 Sources、UI CommandPalette/Shortcuts、Localization helper、EditorModel+Shortcuts、Shell/Palette catalogs、本地化验证脚本。菜单路由、双语搜索、IME 与资源检查。 |
| inspector_engineering | gpt-6.1-sol | UI Inspector/Editor/Sidebar、ParameterNames/AdjustmentSearch、Develop catalog。显示层国际化，保留历史与参数存储。 |
| translation | gpt-6-luna | 术语表与独立翻译 JSON、语义审校记录。首批审查既有 Settings/Shortcuts；随后翻译工程 Worker 提取批次。 |
| orchestrator | 当前主会话 | 进度、环境、跨模块审查与资源集成；不与 Worker 同时修改其资源。 |

后续队列仍包含图库/导入/导出、蒙版与堆栈的跨包显示值、配方/历史、欢迎/反馈/帮助、共享控件和非 UI 包传来的消息。当前批次没有覆盖这些模块，不计为完成。

本轮环境复核：`python3 scripts/build-mac.py status` 返回主机名 `build-mac` 无法解析；`command -v mise` 未找到工具；`xcode-select -p` 仍为 CommandLineTools，Applications 没有 Xcode。构建、Tuist、SwiftFormat、完整测试和 GUI 均为 NOT RUN。继续完成可执行的源码/资源验证。

阶段提交：`705c224b`（i18n: add Chinese settings, shortcuts and resource foundation）。Settings/Shortcuts/InfoPlist 331 条通过 catalog 检查；Shell/Palette 新增 174 条已集成，当前已验证 505 条。此计数是资源条目数，并非全 UI 覆盖率。全量可翻译文本的分母尚未完成审计。

审查已纠正两类提取风险：SF Symbols 机器标识误提取、SwiftUI 富文本不能转为 String(describing:)。动态语句中的英文分支和 API 机器键继续由工程 Worker 清理。Luna 的“Open”修改建议经调用上下文检查被否决（此处是图库状态，非按钮动作）。

所有权扩展：shell_engineering 继续 Library/Export/Filmstrip/Modules；inspector_engineering 增加 UI DesignSystem 及 RedlampDesign 显示资源（Project 资源登记由主 Agent 负责）。Luna 按固定独立批次输出翻译，集成时按键差集核验，避免活动提取文件改变批次边界。

新增可执行验证：`scripts/check-localization-literals.py` 使用本机 Swift 解析无插值的显式本地化字符串，再核对 catalog 键。首轮覆盖 1,435 个调用，发现两处反斜杠资源键转义不一致，已修正。该检查不覆盖动态插值、手动 bundle lookup 或尚未本地化的 UI；不能代替全量覆盖审计。Foundation 插值探针确认动态百分号必须转义为 `%%`，相关 Develop 键已修正。

新增 `LocalizationResourceTests` 检查真实编译产物中的 en/zh-Hans framework 资源及百分号插值。2026-11-07 执行 build-mac-first 命令，远端 DNS 不通，回退本机后因缺少 mise 在生成项目阶段退出；测试未运行。源文件语法解析通过。

当前继续处理：图库/导出动态屏幕文案、辅助界面和内置预设的 ID 显示映射；翻译按固定批次进行，Develop/Design 资源由主 Agent 单独集成，Library/Auxiliary/BuiltIns 的提取 Worker 尚未交出资源写权限。

第二个本地提交：`f028e1a0`，保存资源校验、Swift 原生字面量键检查、集成脚本及验收记录。

编辑器接入阶段检查：Develop/Design/Shell/Palette 共 1,105 条资源通过校验（Settings/Shortcuts/InfoPlist 另有 331 条）。内置名称映射及 Auxiliary/BuiltIns 资源结构已接入，但这些批次翻译仍在队列中，不能视为模块翻译完成。历史的 Treatment/WhiteBalance/Upright 已知枚举值也只在显示层转换；配方、自定义名称、未知历史及数值保持原值。Base Looks 中文类型关键词与英文关键词并存，新增对应回归断言；运行仍受工具链阻塞。

剩余工作细分：Library/Export 的命名模板错误增加结构化显示元数据以保留原错误文本；辅助 Model 计数/错误/同步报告仍在补齐。Metadata/Keywording/PhotoPanel/RawHistogram 五个显示文件移交 inspector_engineering，其他 Library 文件仍归 shell_engineering。新键使用各自 delta，避免写入共享 catalog 的冲突。
