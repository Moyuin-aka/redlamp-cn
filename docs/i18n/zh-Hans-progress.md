# 简体中文本地化交付进度

## 目标与状态

完整交付可构建、可使用的 zh-Hans 界面，同时保留英文、摄影处理行为、快捷键和存储兼容性。当前处于 Phase A 全量盘点；尚未完成本地化实现或构建验收。

任务来源：`/Users/moyuin/.codex/attachments/f779e53f-9917-4cc1-8d21-62e531899e24/pasted-text-1.txt`。

工作分支：`feat/zh-hans-localization`，从已推送的文档提交 `3f8abc4e` 开始。开始时工作区干净。本任务仅本地提交，不推送、不创建 PR。

## 已确认的事实

- 当前没有 String Catalog 或 strings 本地化资源。SwiftUI 字面量、AppKit 文案、动态字符串、共享参数标签需要分别接入。
- `RedlampUI` 是 Tuist framework，当前 target 未配置资源；应用 target 已收集 `Resources/**`。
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
