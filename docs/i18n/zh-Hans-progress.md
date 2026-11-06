# 简体中文本地化进度

当前状态：源码、资源与可运行的静态/隔离验证已完成，**待最终构建与运行验收**。完整应用类型检查、构建、测试套件、资源编译与 GUI 尚未运行，不标为通过。交付详情见 [delivery.md](delivery.md)。

目标来源：`/Users/moyuin/.codex/attachments/d4f4a575-6b98-41e3-8858-545f65fa1ed7/pasted-text-1.txt`。目录和 Git 根目录为 `/Users/moyuin/Desktop/redlamp-cn`，继续使用 `feat/zh-hans-localization`。恢复时已有的未提交设置、快捷键、资源和 IME 工作已保留并整合，没有重置或清理用户工作。

## 源码模块

- [x] 菜单、工具栏、窗口、快捷键、命令面板与双语搜索。
- [x] 图库、集合、筛选、元数据、关键词、选片、分组、版本与健康检查。
- [x] 导入、导出、Apple 照片、Lightroom 迁移与错误显示投影。
- [x] 显影、曝光、白平衡、曲线、颜色、细节、镜头、裁剪、蒙版与修复。
- [x] 基础外观、配方、景深堆栈、设置、欢迎、更新界面、反馈、关于和相机测试。
- [x] 已知动态文案、工具提示、无障碍、框架资源及 InfoPlist 文案。
- [x] 输入法标记文本保护、名称/诊断/历史显示与持久化值分离。
- [x] 源码覆盖、动态域、资源/占位符、原生格式化与语义复核。
- [ ] SwiftFormat、Tuist、完整构建与测试、真实中文/英文 GUI 和拼音候选窗验收。

这些勾选表示源码实施与审查状态，不是运行成功证明。历史中无法确定语义的旧文本、用户/导入名称、原始诊断/协议数据、官方法律正文和外部发行内容保持原文。

## 当前证据

11 个 catalog 共 4,513 个 table+key，全部有 en/zh-Hans；4,428 项文案不同，85 项名称、符号或格式按原样保留。资源覆盖 100%，不等同于 GUI 覆盖。[资源统计](resource-coverage.json) 与 [512 文件覆盖索引](coverage-index.json) 已保存。

严格动态检查覆盖 44 个域、1,583 个键和 236 个已审查调用点，无缺失或漂移；原生 Swift 字面量键检查无缺失。最终语法扫描覆盖 293 个变更 Swift 文件。Foundation 执行了 1,858 次双语格式化；纯度、焦点环、Python 和空白检查通过。独立命名/查询/搜索/元数据探针及各自局限见 [verification-report.md](verification-report.md)。116 个量词候选经过源上下文复核，确认的修正写入 [reviewed-corrections.json](reviewed-corrections.json)。

## 模型与所有权记录

均通过 `spawn_agent(model:..., fork_turns:"none")` 显式配置，没有默认继承主模型；最多 3 个 Worker 同时运行。

| Worker | 配置 | 交付 |
| --- | --- | --- |
| shell_engineering | gpt-6.1-sol | Shell/Palette、Library/Export、解析错误元数据、搜索与 e2e；见 library-progress.md |
| inspector_engineering | gpt-6.1-sol | Inspector/Editor/Sidebar/Design/Auxiliary/Model、内置名称和诊断显示；见 inspector-handoff.json |
| library_tail | gpt-6.1-sol | 4 个图库尾部文件、迁移展示与类型化迁移错误；见 library-tail-progress.md、migration-tail-progress.md |
| translation | gpt-6-luna | 术语与独立翻译批次，已由主 Agent 合并并复核 |

Worker 已交回源文件和资源所有权。模型配置由工具接口选择；没有独立的服务端模型身份证明接口。没有调用额外付费 API、安装包或上传照片。

## 本地提交

- `705c224b`：设置、快捷键、资源基础和 IME 初始保护。
- `f028e1a0`：验证脚本与验收/盘点文档。
- `b91611e1`：编辑器和共享控件显示接入，保留规范数据。
- `0d337b0c`：完整中文资源与语境术语审校。
- `2c913413`：剩余工作流、中文输入、错误/历史显示投影和回归检查。

没有推送、创建 PR、合并或 rebase main。

## 构建阻塞与下一步

构建 Mac `build-mac` 无法解析。本机 `xcode-select -p` 为 CommandLineTools，没有 Xcode/mise；`vendor/build`、`vendor/cache`、`Tuist/.build`、测试 RAW 夹具与生成工作区也缺失。build-Mac-first 的目标测试与完整套件尝试在生成阶段退出，没有运行测试。所有 NOT RUN 详见 [delivery.md](delivery.md) 和 [acceptance.md](acceptance.md)。

下一步是准备既有工具链/构建输入，格式化变更、生成、构建并运行全部受影响套件和双语 e2e/GUI。恢复时先核实当前 Git/环境与证据，不从零扫描/翻译，也不以已安装旧版 Redlamp.app 代替本次构建。可在新会话使用 delivery.md 末尾的恢复提示。
