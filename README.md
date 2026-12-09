<p align="center">
  <img src="docs/brand/images/app-icon.png" width="128" height="128" alt="Redlamp 应用图标：钢制边框中发出红光的暗房安全灯">
</p>

<h1 align="center">
  <picture>
    <source media="(prefers-color-scheme: light)" srcset="docs/brand/logo/redlamp-lockup-light.svg">
    <img src="docs/brand/logo/redlamp-lockup.svg" width="288" alt="Redlamp">
  </picture>
</h1>

<p align="center"><b>简体中文</b> · <a href="README.en.md">English</a></p>

<p align="center"><b>面向 Mac、iPad 和 iPhone 的原生开源 RAW 照片编辑器，为熟悉 Lightroom 的摄影师提供熟悉的工作流程。</b></p>

<p align="center">
  <a href="https://github.com/Moyuin-aka/redlamp-cn/releases/latest"><img src="https://img.shields.io/github/v/release/Moyuin-aka/redlamp-cn?include_prereleases&style=flat&label=%E4%B8%AD%E6%96%87%E7%89%88%E4%B8%8B%E8%BD%BD&color=E0402E&labelColor=57504E" alt="中文版最新 DMG 发布"></a>
  <a href="https://github.com/pdcgomes/redlamp/releases/latest"><img src="https://img.shields.io/github/v/release/pdcgomes/redlamp?style=flat&label=upstream&color=57504E&labelColor=1A1414" alt="上游最新版本"></a>
  <a href="#installation"><img src="https://img.shields.io/badge/macOS-26%2B%20%C2%B7%20Apple%20Silicon-1A1414?style=flat&logo=apple&logoColor=white&labelColor=57504E" alt="macOS 26 或更新版本，Apple Silicon"></a>
  <a href="#architecture"><img src="https://img.shields.io/badge/Swift-6.2-1A1414?style=flat&logo=swift&logoColor=white&labelColor=57504E" alt="Swift 6.2"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/Moyuin-aka/redlamp-cn?style=flat&color=1A1414&labelColor=57504E" alt="许可证：MPL-2.0"></a>
  <br>
  <a href="https://redlamp.app"><img src="https://img.shields.io/badge/upstream-redlamp.app-1A1414?style=flat&labelColor=57504E" alt="Redlamp 上游官网"></a>
  <a href="https://discord.gg/4VZpxpgRCA"><img src="https://img.shields.io/badge/Discord-join-5865F2?style=flat&logo=discord&logoColor=white&labelColor=57504E" alt="加入 Redlamp 的 Discord 社区"></a>
  <a href="https://ko-fi.com/pdcgomes"><img src="https://img.shields.io/badge/support%20upstream-Ko--fi-E0402E?style=flat&logo=kofi&logoColor=white&labelColor=57504E" alt="通过 Ko-fi 支持 Redlamp 上游作者"></a>
</p>

> **关于本仓库（`redlamp-cn`）：** 本仓库是开源项目 [pdcgomes/redlamp](https://github.com/pdcgomes/redlamp) 的**持续维护简体中文汉化版本**（非官方社区本地化分支），与上游保持相同的 **MPL-2.0** 开源协议并持续同步上游最新功能与修复。
>
> - **完整中文界面**：已覆盖 macOS 应用全模块（菜单栏、图库、显影、蒙版、修复、导出、SD 卡导入、Apple 照片与 Lightroom 迁移、命令面板、快捷键与设置等，共 4,650+ 条本地化词条），统一采用国内摄影与 Lightroom / 暗房常见专业术语（如暗角、去边、明度/色彩降噪、红/绿/蓝原色、原照设置、背阴、景深堆栈、锉边片夹、正片负冲、跳漂等），并保留中英文双语搜索与中文输入法兼容。
> - **直接下载 DMG**：可前往本仓库 [Releases 页面](https://github.com/Moyuin-aka/redlamp-cn/releases/latest)下载最新简体中文版 `.dmg` 安装包（见下方[安装说明](#installation)）。
> - **独立维护与反馈说明**：本项目与上游 Redlamp 作者无从属关系。如遇到**汉化文案、术语建议或本中文版构建问题**，请在 [Moyuin-aka/redlamp-cn/issues](https://github.com/Moyuin-aka/redlamp-cn/issues) 提交，请勿将汉化相关问题提交给上游仓库。
> - **上游同步状态**：当前已同步至上游 `pdcgomes/redlamp` 最新 `main` 分支（含导出输出锐化、显影背景颜色切换及近期导入/图库改进）。

Redlamp 使用 Swift 和 Metal，从零为 Apple Silicon 构建。它专注于照片的*显影与调整*，以原生体验和快速响应为目标。

![Redlamp 编辑 Sony α7R V 的 RAW 文件](docs/images/hero.png)

<p align="center"><a href="https://www.youtube.com/watch?v=lvdLOtdbUX4"><b>观看介绍影片：Introducing Redlamp</b></a>（YouTube，1 分 42 秒）</p>

> **当前状态：Alpha，第 2 轮迭代（macOS）。** RAW 核心管线和显影工作区已经可用，包括基本调整（含纹理、清晰度和去朦胧）、色调曲线、混色器、颜色分级、细节（降噪与锐化）、效果、镜头校正、裁剪与 Upright 透视校正；支持带局部调整的**蒙版**（渐变、画笔、颜色与明亮度范围、主体、天空、背景、人物及其部位、物体、风景和深度范围）、**修复与移除**（修复、仿制、内容识别或生成式移除、除尘）、**焦点堆栈**，以及 Redlamp 对配置文件与预设的命名——**基础外观（Base Looks）**和**配方（Recipes）**。部分外观来自相机自身成像的实测拟合；另有根据厂商数据表构建的 **[胶片模拟](#film-simulations)**，覆盖 30 种胶片的 36 种外观。下一步是 AI 降噪及其余显影功能，随后是 1.0 和 iPad、iPhone 应用。详见[当前进展](#where-we-are)、[路线图](#roadmap)和[与 Lightroom 的对比](docs/lightroom-comparison.md)。
>
> 英文 README 是项目的主要状态页，随功能落地持续更新。*英文原文最后更新：2026 年 11 月 2 日。*

<p align="center">
  <a href="https://redlamp.app/performance">
    <picture>
      <source media="(prefers-color-scheme: light)" srcset="docs/images/performance-card-light.svg">
      <img src="docs/images/performance-card.svg" width="880" alt="Apple M1 Ultra 上 Release 构建的实测性能，2026 年 9 月 29 日至 11 月 2 日：滑块变化渲染 1.8 ms；打开 2400 万像素 RAW 160 ms；浏览 5 万张照片时峰值内存 317 MB（有其他负载）；1:1 降噪时 GPU 内存 1.3 GB；下载 31.2 MB，安装后 69.2 MB。">
    </picture>
  </a>
</p>

---

## 目录

- [为什么做 Redlamp](#why-redlamp)
- [项目目标](#goals)
- [当前进展](#where-we-are)
- [胶片模拟](#film-simulations)
- [截图](#screenshots)
- [路线图](#roadmap)
- [安装](#installation)
- [开发入门](#getting-started)
- [组件测试应用](#component-harness)
- [使用 Redlamp](#using-redlamp)
- [架构](#architecture)
- [参与贡献](#contributing)
- [支持 Redlamp](#support-redlamp)
- [许可证与致谢](#license-and-acknowledgements)

---

<a id="why-redlamp"></a>

## 为什么做 Redlamp

**红灯（red lamp）**是暗房里的安全灯，让你可以在不使相纸灰雾的情况下工作。这也是项目的理念：自由查看和调整照片，同时始终保护原片。

Lightroom 塑造了数百万摄影师的编辑习惯，但作为跨平台应用，它在 Mac、iPad 和 iPhone 上并不总像原生应用，而且与订阅和云服务绑定。Redlamp 保留摄影师熟悉的流程，包括面板布局、滑块名称与范围、键盘快捷键，再以原生、GPU 优先、开源的方式重新构建底层。

**Redlamp 直接使用你的文件夹。** 它像 Lightroom Classic 的 Folders 面板一样记住一组工作文件夹，将调整保存在照片旁的小型附属文件（sidecar）中。图库也沿用这一组织方式：磁盘上的文件夹仍是照片的组织结构，评分、关键词和收藏集随照片保存；Mac 上的索引只负责加速，按百万张照片的规模设计。Apple 照片中的相簿也能加入，既可保留在照片图库中，也可复制到文件夹。后续计划见[路线图](#roadmap)。

<a id="goals"></a>

## 项目目标

1. **让 Lightroom 用户容易上手。** 沿用显影模块的布局、面板顺序、滑块名称、范围、默认值和单键快捷键，只借鉴操作惯例，不使用 Adobe 的素材。配置文件与预设仍然分开：配置文件、胶片或 LUT 称为 **Base Look（基础外观）**，预设称为 **Recipe（配方）**；配方可以指定基础外观。Base Looks 位于左栏 Recipes 之前，先选外观，再做调整。工具提示和搜索仍支持 Lightroom 的术语。
2. **完善蒙版能力。** 从一开始就将蒙版纳入架构。每次编辑由调整与蒙版构成图层；组件按 Lightroom 的方式相加、相减、相交，并利用 Apple Vision 和 SAM 类模型在设备上生成 AI 蒙版。
3. **原生界面与直接操作。** 遵循 macOS 和 iOS 26 的设计语言，Liquid Glass 只用于悬浮界面，编辑区域保持中性灰，避免干扰色彩判断。以直接操作为主，操作可以撤销，编辑时不弹出模态对话框。
4. **快速响应。** 严格分离渲染与界面，滑块变化应在一帧内显示（低于 16 ms），界面线程不等待引擎、磁盘或 GPU。
5. **严谨的色彩处理。** 色调曲线之前使用线性、场景参照管线：白平衡、曝光、色调、去朦胧、细节及相应局部调整处理相机记录的光；颜色控制、点曲线、暗角和颗粒作用于之后的色调映射图像，见[架构](#architecture)。支持 DNG 内嵌相机配置文件、LUT、镜头配置文件和自有外观，部分外观通过相机实测拟合。
6. **将计算摄影融入编辑流程。** 降噪结合基于噪声模型的传统算法与直接处理 RAW 数据的设备端 AI；一键焦点堆栈从包围序列检测直达可编辑结果，并提供合成策略与修饰工具；在蒙版、移除和放大等适合的场景使用 AI，无需云端或点数。
7. **Mac 优先，同一引擎扩展到 iPad 和 iPhone。** 平台无关引擎之上是轻量原生界面。先完成 Mac 核心功能，再通过 iCloud Drive、“文件”和“照片”在设备间传递编辑。
8. **采用 MPL-2.0 开源。** 许可证兼容 App Store；算法根据论文和规范独立实现。

<a id="where-we-are"></a>

## 当前进展

### 已可用的功能（macOS）

**RAW 管线（自行实现，GPU 优先）**

- [x] 使用 LibRaw 解包 RAW，黑电平、白平衡、去马赛克和颜色处理均由 Redlamp 在 GPU 上完成。
- [x] Bayer 使用带后验决策的方向滤波去马赛克（Menon、Andriani、Calvagno，2007）；双遍处理在相邻像素仅有噪声差异时使用普通绿色插值。支持 Markesteijn X-Trans 去马赛克（按 CDDL 许可证从 LibRaw 移植），以及 iPhone ProRAW 等线性 DNG。
- [x] 去马赛克之前按每张照片自身的噪声水平修复热像素。
- [x] 在传感器遮光边缘测量行列条纹，与黑电平一并扣除；仅在测得条纹超过边缘自身噪声时处理。
- [x] 去马赛克前应用 **DNG 增益图**（OpcodeList2），例如手机镜头阴影校正；降噪强度相应适配其放大的噪声。
- [x] **高光重建：** 白平衡后不再将通道截断在 1；已饱和的感光点利用周围未饱和的明亮像素重建颜色，完全过曝区域保持中性。从处理版本 15 起，单通道或双通道饱和的高光被 Highlights 或 Exposure 拉回白点以下时，保留周边颜色，避免蓝天变紫；所有通道都饱和的区域平滑过渡到中性。
- [x] **相机亮度匹配：** 新编辑（处理版本 16）通过 576 款相机的测量表，使 RAW 初始亮度接近机内 JPEG。测量来自相机测试平台的 CC0 文件，不使用 Adobe 数据；缺少机型时采用厂商值，色卡校准可覆盖它。留出验证中，各厂商照片的亮度与 JPEG 的差异中位数在 0.1 档以内；原默认值最多偏暗 0.6 档（CAM-29）。
- [x] 已测试 Sony **ARW**、Canon **CR3**、Nikon **NEF**、Fujifilm **RAF**（X-Trans）、Apple **ProRAW DNG**、Google **Pixel DNG**，以及 JPEG、HEIC、TIFF、PNG。
- [x] 去马赛克结果缓存为完整的 mip 金字塔，交互渲染按缩放级别选择分辨率。
- [x] 单个融合 Metal 内核执行所有逐像素调整，通过 IOSurface 交付画面，引擎和界面之间不复制像素。
- [x] 渲染调度只保留最新滑块请求。静态图像使用两条队列，外观缩略图预览优先于导出；分块之间让出 GPU，导出最多阻塞画布一个分块的时间。取消在下一分块生效，Mac 过热时在分块间休息。
- [x] 拖动滑块时渲染不占用主线程；画面直接送到画布，由专用显示同步线程呈现，各视图只观察自身显示的值。
- [x] 两侧面板均使用 AppKit：右侧直方图、工具栏、显影与蒙版面板，以及左侧导航、文件夹、基础外观、配方、快照和历史记录共用面板组件。右侧与原 SwiftUI 面板逐像素对齐，使用[组件测试应用](#component-harness)开发与检查。
- [x] 色温和色调采用结合相机颜色矩阵的 Robertson 白平衡模型，支持 As Shot（拍摄时设置）、Auto（自动）和光源预设。

**已参与渲染的显影调整**

- [x] **白平衡（White Balance）：** 色温、色调、预设、自动和吸管。
- [x] **基本（Basic）：** 曝光、对比度、高光、阴影、白色色阶、黑色色阶、自然饱和度、饱和度，以及 Auto 按钮。
- [x] **处理方式与基础外观：** Treatment 选择彩色或黑白；Base Looks 对应 Lightroom 的配置文件，带 0–200 的 Amount 滑块和当前照片上的实时浏览预览。内置 Redlamp Color、Neutral、Vivid、Landscape、Portrait、Monochrome 六种基础外观，以及 15 种由 3D 外观表构建的胶片风格；其中四种来自相机实测，见[配方与外观](#recipes-and-looks)。菜单还列出 Redlamp Reproduction、照片自带的相机外观；RAW 可读取摄影师已安装或自行选择的 Adobe 相机配置文件，仅在该 Mac 使用（TON-51、TON-52）。胶片和导入 LUT 仅在当前照片使用时优先出现在菜单中（DEC-74）。
  Base Looks 面板位于左栏 Recipes 之前，按 Favorites、In This Photo、相机配置文件、Redlamp、Film Styles、Film Stocks、Fujifilm LUTs、Imported、Reproduction 等分组，可按名称、简介、厂商和种类搜索，悬停预览、点击应用。**+** 菜单可导入 LUT、选择相机配置文件或打开富士 LUT 网页。导入的外观可在 Finder 中显示或移到废纸篓；未被配方使用的已安装外观可移除，已有照片仍能正常渲染。内置分组可右键隐藏，面板标题右键菜单可恢复（UX-55）。选择胶片会应用其颗粒、光晕和柔光，黑白胶片还会切换为黑白，其他设置不变；改选非胶片外观会撤掉这些胶片效果，从黑白胶片改为彩色外观会切回彩色（UX-54）。
- [x] **色调曲线（Tone Curve）：** 带分割点的参数曲线，以及带预设的点曲线；支持 RGB 整体及红、绿、蓝独立通道。
- [x] **混色器（Color Mixer）：** 色相、饱和度、明亮度、全部和逐色模式，使用 OKLCh 色彩空间。
- [x] **颜色分级（Color Grading）：** 三向与独立色轮、混合和平衡，也可给黑白照片分离色调。
- [x] **效果（Effects）：** 裁剪后暗角（数量、中点、圆度、羽化和高光保护）及缩放稳定的胶片颗粒。
- [x] **降噪（Detail 面板）：** 明亮度降噪带细节和对比度，颜色降噪带细节和平滑度。优先读取 DNG NoiseProfile，其次采用相机对应 ISO 的标定噪声，否则在打开时从 RAW 测量；若 RAW 明显比相机模型干净，视为机内已降噪，以测量为准。小波收缩按邻域判断细节，在 1:1 与导出时再以其结果引导非局部均值处理，恢复重复纹理。该阶段在融合内核之前缓存，导出按块处理。新编辑（处理版本 16）在降噪后才截去黑电平以下数值，让深阴影噪声回到真实均值，避免高 ISO 阴影发亮、偏紫（DN-12）。
- [x] **锐化（Detail 面板）：** 数量、半径、细节和蒙版，与降噪共用缓存阶段。以降噪后的明亮度副本测量细节，再应用到未修改图像，避免锐化噪声和颗粒。Detail 从限制光晕的反差锐化逐渐过渡到按 Radius 模糊核做 Richardson–Lucy 反卷积，抑制强边缘光晕；Masking 保护平坦区域。明亮度细节以曝光档位增强，不依赖曝光且不改颜色。
- [x] **纹理与清晰度（Texture、Clarity，全局）：** 在缓存细节阶段中，从图像金字塔提取中尺度（约 2–8 px）和较大尺度（约 8–64 px）的明亮度细节，保证分块和缩放一致，负值柔化。从处理版本 9 起 Clarity 识别边缘，避免天际线或树木周围出现明暗条带。从版本 11 起 Texture、Clarity 和锐化共用降噪图像的分解，保留纹理强度而不勾勒强边缘，减少噪声，并与缩小导出保持一致；1:1 拖动相关滑块仅需不到 1 ms 的处理时间。
- [x] **去朦胧（Dehaze，全局和蒙版）：** 使用暗通道先验（He、Sun、Tang，2009），打开照片时估计大气光和雾图，负值加雾。新编辑（处理版本 8）让雾图跟随边缘，减少树木或山脊旁的浅色光晕。版本 18 起，负值依据雾图向略冷的雾幕过渡，远处和明亮低饱和区域起雾，近处深色、高饱和物体保留对比度（TON-55）。

**蒙版（沿用 Lightroom 的组件模型）**

- [x] 每个蒙版是独立图层，由局部调整和蒙版组件构成。组件支持 **Add（添加）**、**Subtract（减去）**、**Intersect（相交）**；组件和整个蒙版都可反转。
- [x] **线性和径向渐变：** 直接在照片上绘制，拖动控制点移动、缩放和旋转；径向渐变带羽化，通过图钉选择其他蒙版。
- [x] **画笔（`K`）：** A、B 两套画笔及按住 Option 的橡皮擦，支持大小、羽化、流量、密度、自动蒙版和笔压。笔画以矢量保存，在最长 4096 px 的 GPU 蒙版空间绘制，只重绘当前笔画。`[`、`]` 或 ⌘-滚动调整大小，加 Shift 调羽化；圆环随面板滑块同步显示尺寸，按住空格拖动画面，各工具均支持滚轮和捏合缩放。
- [x] **明亮度范围（`⇧Q`）与颜色范围（`⇧J`）：** 吸管取样后，用四个控制点调整明亮度范围（可显示明亮度图），或细化最多五个颜色样本。选择依据应用全局调整后的照片，随白平衡和曝光变化。
- [x] **AI 蒙版：** Subject（主体）、Background（背景）、People（人物，支持逐人或面部皮肤、眉毛、眼白、虹膜、嘴唇、牙齿，以及 iPhone 蒙版中的头发）使用 Apple Vision 内置模型，无需下载。Objects（物体）支持悬停预览、点击、框选或涂画，再次操作可添加，Option 可减去；使用首次下载 80 MB 的 Segment Anything 2.1。Depth Range（深度范围）读取 iPhone 自带深度图，或用 Depth Anything 3 / V2 Small 估计。
  Landscape（风景）列出水、植被、山体、建筑、自然与人工地面、雪等区域及面积比例，可合并或分别生成蒙版，并提供 Brighten Snow 等自适应预设；使用转换为 Core ML 的 SAM 3（988 MB，附 Meta SAM License；后加入的雪地提示随应用及许可证提供，无需重新下载模型）。它也为 People 增加任意照片的头发、面部毛发、身体皮肤和衣物。
  Sky（天空）在传统天空估计内向 Segment Anything 提示，结合 Core ML 版 Depth Anything 3（336 MB）；首次使用会提示下载两者（合计 416 MB）。没有模型时使用传统估计，可能漏掉被物体隔断、与画面顶部不相连的天空。边缘按天空颜色在原尺寸逐像素求解，保留细枝、叶间空隙和电线的覆盖率。主体、背景、人物和物体也使用闭式抠图细化边缘，恢复散发与卷曲胡须，见[对比评测](docs/research/notes/MSK-17-sky-bakeoff.md)。在 Settings › Models 下载 ViTMatte（111 MB）后，主体、背景和人物可恢复更多边缘外发丝。
- [x] AI 蒙版基于未编辑照片计算，以位图随编辑保存，调整照片时不会漂移，跨设备渲染一致。**Update AI Masks** 用当前模型重算，粘贴到新照片时重新生成；**Refine Edges** 按当前算法重做边缘；**Refine Edge Brush** 在涂画处逐发丝求解，笔画保存后会在更新 AI 蒙版时重用；**Feather** 和 **Edge** 控制柔化与向内、向外扩展。从处理版本 13 起，低分辨率蒙版按显示分辨率再次细化；版本 14 起，天空调整只作用于边缘像素中的天空部分，压暗或暖化天空不改变细枝和树叶自身的颜色亮度，羽化和边缘调整也会保留散发。
- [x] **蒙版预设：** Blue Sky、Brighten Subject、Darken Background、Smooth Skin、Even Skin Tone、Whiten Teeth、Pop Eyes、Brighten Snow、Enhance Vegetation，支持对单张或全部选中照片分别计算；可从任意蒙版保存自定义预设。
- [x] **扩展蒙版能力：** Detail 仅保留蒙版内有纹理或平坦区域；任意蒙版可通过 Existing Mask 作为另一蒙版的添加、减去或相交组件。
- [x] **局部调整：** 色温、色调、曝光、对比度、高光、阴影、白色色阶、黑色色阶、纹理、清晰度、去朦胧、色相、饱和度、锐度、噪声、染色，以及 RGB 和各通道曲线，蒙版总量为 0–200%。Effects 可一次设置局部滑块与曲线，包含 Dodge、Burn、Warm、Cool、Add Detail、Reduce Haze、Smooth Skin、Whiten Teeth、Pop Eyes，参数由 Redlamp 自行定义，也可自存。
- [x] **蒙版管理：** 创建及添加、减去、相交共用选择器，在原处提示下载缺少的模型。列表显示覆盖缩略图；悬停蒙版、组件或图钉时显示叠加。蒙版及组件支持显示/隐藏、重命名、复制、复制并反转、反转、重置和删除，可拖动排序，Option-点眼睛可单独查看。People 用人物裁剪图与部位选项进行选择，可逐人生成蒙版。按 `O` 切换叠加，支持 Lightroom 的彩色、黑白底彩色、黑/白底图像、黑白、黑白底图像等模式，以及颜色和不透明度。
- [x] **性能：** 渐变与范围在同一融合 GPU 内核中逐像素求值，画笔和 AI 蒙版读取 GPU 纹理。Fit 视图下最多 16 个蒙版的额外耗时远低于 1 ms。
- [x] **按需模型：** Settings › Models 显示可下载模型、大小并支持删除；所有模型在 Mac 上运行，不上传照片，下载附带许可证。仍在许可证审查中的模型仅在启用 evaluation models 后提供。

**焦点堆栈（独立 Stack 工作区）**

- [x] **自动检测：** 相同拍摄参数、时间相近且清晰区域逐帧移动的序列会显示“Focus stack detected: N frames”和 Merge 按钮，并短暂展开胶片条。不会将普通连拍、延时和摇摄作为堆栈推荐。菜单 **Photo › Merge to Focus Stack…**、**Edit Focus Stack…** 和命令面板也可打开 Stack 工作区。
- [x] **结果像 RAW 一样显影：** 在任何编辑之前，以去马赛克后的相机 RGB 合成，白平衡等所有显影滑块仍可使用。小型 `.redlampstack` 文档保存在源照片旁，合成像素缓存并在需要时重建。
- [x] 对齐补偿呼吸效应、旋转与位移，匹配帧间亮度，并生成各位置最清晰帧的深度图。
- [x] **Auto、Smooth、Detail：** Auto 从深度图取色调与颜色，从其附近最清晰帧取细节；Smooth 平滑融合以保持表面干净；Detail 从任意位置提取最清晰细节，适合头发和刚毛。
- [x] **Stack 工作区：** 可排除帧、切换并缓存不同合成方法、查看深度图，或将光标下的帧、指定帧、其他方法的合成结果涂画到当前结果上进行修饰。
- [x] 内存中一次只载入一帧，命令行 `redlamp stack` 提供相同功能。

**工作区**

- [x] Lightroom 风格布局：左侧是可折叠的 Navigator、Folders、Base Looks、Recipes、Snapshots、History，中间为照片和胶片条，右侧为直方图、工具栏及按 Lightroom 顺序排列的显影面板。指针到窗口底部时胶片条滑入，离开时隐藏；固定图钉或关闭 **Hide Automatically** 后常驻，照片适应其上方空间。可在 View › Filmstrip、右键菜单或 Settings › Appearance 设置；`F6` 完全隐藏。显影面板标题有灰色 Edited 标记和已变更设置组数量，如“Edited · 2”，悬停查看详情。
- [x] **文件夹：** 用 **+**、`⌘O` 或拖入窗口添加，通过书签跟踪移动和重命名。树状列表显示含子文件夹的照片数；点击显示该文件夹及子文件夹，关闭 **Show Photos in Subfolders** 后只显示本层，不移动或改写磁盘文件。新增、删除、重命名与改写会自动反映在胶片条，复制中的照片等待完成后出现，删除当前照片时选中下一张。离线磁盘显示问号，**Locate…** 可重新定位，磁盘重新连接时自动恢复，每个文件夹记住上次照片。
- [x] **大规模照片：** 列目录无需读 sidecar，标记随后轻量读取并优先处理可见照片。各 CPU 核心按缩略图所需尺寸并行解码，LibRaw 选择够用的最小内嵌预览（Sony、Canon、Nikon 上比 ImageIO 全尺寸预览快 3–11 倍）；内存预算 128 MB，每个文件夹一个磁盘缓存文件，总预算 1 GB，空闲时后台预热。AppKit 胶片条复用单元格，5 万张照片与一屏照片的界面成本相近；按文件夹后台检测并记住焦点堆栈。见[实测性能](#measured-performance)与[设计说明](docs/plans/2026-10-02-folders-design.md)。
- [x] **滑块：** 点击跳转、拖动调整、Shift 微调、双击重置；点击数值输入或拖动数值调整，Shift 微调；Option-拖动色调滑块显示剪切。颜色分级的色相/饱和度/明亮度、曲线分割点和选中点的 Input/Output、基础外观强度、蒙版叠加不透明度、边缘细化画笔大小，以及明亮度/深度范围的四个端点也有可编辑数值。
- [x] **面板：** 双击面板或组标题重置，Option-点标题切换 Solo Mode；左侧也可点击折叠、Option-点仅显示一个。
- [x] **面板开关：** 除 Basic 外的显影面板标题右侧眼睛图标可启停该面板，每次操作记入历史。关闭后保留并灰显设置，但不参与渲染；例如关闭 Detail 会禁用锐化与降噪，关闭 Lens Corrections 会忽略文件内镜头校正。修改或重置任一设置会重新启用，开关随编辑保存，并随设置复制、粘贴、同步。
- [x] **直方图：** 剪切指示，可拖动不同区域调整黑色、阴影、曝光、高光和白色。指针在照片上时显示该点 RGB 百分比；右键、View 或 `⌘K` 的 **Show L\*a\*b\* Values** 可显示 D50 参照的 L\*a\*b\*，从不含叠加层的渲染结果取值。
- [x] **配方：** 左栏 Recipes 在 Base Looks 之后，内置 77 个配方、10 个文件夹，其中 39 个分为八组（含富士风格配方卡）、Mood 20 个、Borders 18 个，见[边框](#borders)。悬停预览、点击应用，面板顶部可调 Amount（0–200）。右键 **Apply Base Look Only** 只应用外观，突出显示时也仅预览外观。自有与安装配方可在 Finder 显示，或将全部版本移到废纸篓，已编辑照片保留设置。内置文件夹可隐藏并从标题右键恢复；Favorites、My Recipes、自有列表和 Installed 不能隐藏。指定基础外观的配方会应用它，并在行图标和工具提示中注明。
  支持搜索（兼容 Lightroom 术语）、收藏、按设置清单保存当前编辑（`⇧⌘N`）、导入导出 `.redrecipe`。从 Base Looks 的 **+** 菜单或向两个面板拖入 `.cube`、`.3dl`、HaldCLUT 可导入基础外观，支持相机 Log LUT 并指定输入色彩空间，Recipe Lab 亦可。Lightroom `.xmp` 显影预设支持单个、多个或整文件夹导入，并报告准确、近似和未导入项目，见[映射说明](docs/recipes/lightroom-presets.md)。也支持快照。
- [x] **历史记录：** 完整撤销与重做，步骤显示操作图标及前后值，如“Exposure 0.00 → +0.50”。每次打开照片开始新会话，保留最近 20 次会话；选择旧会话步骤会将该编辑作为新步骤恢复。
- [x] **相机配方控制：** Effects 面板包含 Dynamic Range、Color Chrome、Chrome FX Blue，以及红、蓝白平衡偏移。
- [x] **查看：** Fit、Fill、1:1、2:1，点击缩放、平移、捏合及剪切叠加。可缩小到 Fit 的四分之一模拟远看或小屏；滚轮和捏合在 Fit 附近会停留几步以便停准。**传感器剪切（`⌥J`）**按饱和通道颜色标记感光点，三个通道全饱和显示黑色，不受后续编辑影响。**色彩评估视图（`⇧L`）**在中灰背景中加白框（ISO 12646）。**Before/After（`\`）**提供全图、并排与对角分割，`Y` / `⇧Y` 切换；原图渲染一次后缓存。
- [x] **主题：** 默认中性灰，另有 Redlamp 主题及 20 组深浅主题，可调色调强度。工具栏 Theme 按钮或 **Settings（`⌘,`）**中选择，设置含 About；命令面板可跟随应用或独立设主题。
- [x] **快捷键：** 186 个动作、135 个绑定来自同一注册表，同时驱动菜单和应用内 `⌘/` 参考。Settings › Shortcuts 支持自定义，以及 Photo Mechanic、Bridge 键位，见[快捷键](#keyboard-shortcuts)。
- [x] **命令面板（`⌘K`）：** 包含所有动作及快捷键、所有显影滑块，以及白平衡、处理方式、基础外观、配方、前后对比、快照和历史选择器。滑块上按回车缩成浮于照片上的滑块条：左右步进，Shift ×10，Option 微调，上下换滑块；可输入数值或 `x+0.3`，连续按键只记一步历史。输入 `exposure 0.7`、`temp 5600k` 可直接设置；选择器逐项预览，Esc 返回上层。提示栏显示当前可用按键，每次打开提供提示。`⌘F` 只搜索滑块，兼容常用说法和 Lightroom 旧术语。
- [x] **手动微调：** 在滑块上 ⌘-滚动调整，Shift 粗调、Option 微调，数值框接受 `x+10` 等算式。
- [x] **边显影边选片：** 星级、选中/拒绝旗标、颜色标签显示在胶片条；支持信息叠加（`I`）、熄灯（`L`）、全屏预览（`F`）及粘贴上一张设置（`⌥⌘V` / Previous）。
- [x] **复制、粘贴、同步：** Copy Settings…（`⇧⌘C`）打开记住勾选项的完整设置与蒙版清单，Paste（`⇧⌘V`）应用并为新照片重算 AI 蒙版。⌘/⇧-点击多选胶片条照片，Sync…（`⇧⌘S`）和粘贴后台作用于全部选择，支持撤销；Auto Sync（`⌥⇧⌘A`）同步每次修改。右键胶片条照片可不打开直接复制或粘贴，已选照片菜单提供同样的复制、粘贴、同步项。
- [x] 非破坏编辑，自动保存到照片旁的 sidecar，如 `IMG_1234.ARW.redlamp`。
- [x] **导出（`⇧⌘E`）：** JPEG、HEIC、AVIF、JPEG XL 有损（质量与可选文件大小限制），或 PNG、TIFF、JPEG XL 无损（TIFF 可选压缩），支持 8/10/16 位、sRGB / Display P3。按长边、短边、宽高、百万像素数或百分比缩放；保留全部元数据、去掉位置或全部移除，前两种还会将编辑配方嵌入 XMP，见[格式](docs/recipes/sidecar-format.md)。可选目录与命名，支持内置/自存预设，**Export with Previous（`⌥⇧⌘E`）**重复上次导出。
- [x] **报告问题与反馈：** 工具栏 Feedback、Help、命令面板或错误旁 Report… 可创建 GitHub issue，无需 GitHub 账户。按与应用对应的区域（如 Masking › Objects）分类，根据当前操作推荐。附最近操作、相机与编辑、Mac 信息，发送前可完整查看，见[反馈内容](#reporting-bugs-and-feedback)。Help › Your Reports 显示已发送报告、状态和回复。
- [x] **Test Your Camera：** Help 或命令面板打开相机测试平台，在本机检查 RAW 解码，并与 RAW 内嵌机内 JPEG 对比。按相机和 RAW 模式分组、抽样、并排显示并询问一个问题，只上传事先展示的测量结果，以补充[相机页面](https://redlamp.app/cameras)。见[工作方式](docs/camera-bench.md)；`redlamp camera-bench` 提供相同检查。
- [x] **What's New：** 更新后以欢迎窗口样式展示一次版本要点，每项配截图及打开功能的按钮。Help › What's New in Redlamp 可重看近期内容。内容来自 redlamp.app，发布后也可更新；无法获取时不打开，下次启动重试。
- [x] 无界面的 `redlamp` 命令行渲染与导出。小尺寸导出先全分辨率显影，再缩小，保证锐化、降噪与纹理在不同尺寸下保持一致。

**图库（采用 Lightroom Classic 的模型）**

- [x] **同窗图库与显影：** `G`、`E`、`C`、`N` 对应网格、放大、比较和筛选视图，`D` 进入显影；`R`、`Q`、`⇧W` 直接进入裁剪、修复、蒙版。`⌥⌘1` / `⌥⌘2` 切模块，`⌥⌘↑` 返回上一个；工具栏、View 和 `⌘K` 也可切换。保留选择、来源、筛选、排序及胶片条，两个模块共享撤销，`⌘Z` 撤回最近修改。
- [x] **百万张索引：** 在 Mac 本地索引所添加文件夹中的照片，每个文件读一次，随磁盘更新。保留缩略图和预览以浏览慢速、网络及离线磁盘，索引可从照片和 sidecar 重建。编辑与元数据在照片旁；不可写目录存于本机 Redlamp，通过文件夹菜单 **Move Edits and Metadata…** 在两处迁移。百万张时搜索首页及计数约 2 ms，重新启动后半秒内可搜索，见[测量](docs/plans/2026-10-05-library-design.md#results)。
- [x] **网格与放大视图：** 缩略图 80–400 pt（`=` / `-` 或滑块），三种单元格样式（`J`）；支持点击、⌘/⇧-点击、框选。回车、空格、双击打开放大视图，`Z` 切 Fit / 1:1。各来源记住大小、样式、位置和选择；先显示内嵌预览，再替换为后台预渲染的编辑结果，编辑变化时更新。
- [x] **比较与筛选：** Compare（`C`）并排显示当前照片和下一张，左右换候选，上键设为选定，下键交换；缩放与平移同步，可解锁。Survey（`N`）尽量放大排列选中照片，点 × 移出。按住方向键浏览网格、放大视图和显影时无空白帧，并按前进方向预读。
- [x] **判断工具：** 放大与比较视图提供传感器剪切（`⌥J`）、RAW 通道剪切直方图、峰值对焦、相机记录的自动对焦点（Canon、Nikon Z、Sony、Fujifilm、Panasonic、iPhone）及指针放大镜，避免内嵌预览掩盖传感器过曝。
- [x] **批量选片：** 对全部选择设置评分、旗标、颜色标签（含紫色）、自定义名称/颜色标签及标记。`B` 标记照片，若设置了目标收藏集则添加到该收藏集，类似 Lightroom Quick Collection。支持按键、单元格星级/旗标/标签、菜单、`⌘K`，可撤销重做；Auto Advance 在放大视图默认开启，网格默认关闭。
- [x] **拍摄时刻、堆叠与模糊帧：** 可按拍摄间隔划分时刻，或按日期、文件夹、相机、镜头、方向分组，调整分组宽松程度，显示数量和已选照片，折叠展开，`⌥←` / `⌥→` 换组，并可只看未选出照片的时刻。自动堆叠 RAW/JPEG 配对与连拍，推荐焦点堆栈；也可 `⌘G` 手动堆叠、`S` 展开/折叠、拆分排序，顺序存 sidecar。筛选栏按相机焦点推荐每个连拍或时刻的最清晰帧，不覆盖用户已决定的照片；阈值仍需真实拍摄调校。
- [x] **搜索与筛选栏：** 网格上方搜索框将查询项显示为词块，输入时从关键词、相机、镜头、文件夹、标签、收藏集补全，旁有 Search All Photographs。`\` 展开 Attribute 行（旗标、星级、标签、已编辑、RAW、JPEG/HEIC、原片/版本、缺失/离线）和最多八列依次收窄的 Metadata 计数，`⌘L` 启停筛选。支持七种排序、保存筛选、逐来源记忆；筛选栏、智能收藏集、`⌘K` 和 CLI 共用查询语言。忽略重音符号，如 sao 可找到 São Paulo；无结果时提示阻碍结果的条件并允许移除，或建议拼写相近的名字。`⌘K` 可搜文件夹、收藏集、关键词、相机、镜头、地点和照片名。
- [x] **关键词：** Keywording / Keyword List 面板支持补全、计数、`⌥1`–`⌥9` 关键词集、**Keyword Painter（`⌥⌘K`）**及拖拽关键词到照片；支持同义词、导出开关、单步合并和 Lightroom Classic 关键词文件双向导入导出。完整关键词路径随照片存 sidecar。
- [x] **元数据：** 批量设置标题、说明、创作者、版权、位置，预设可替换/追加/前缀，支持代码替换和含相机时区的 **Edit Capture Time…**，可撤销并写入导出。读取其他应用 XMP/IPTC 中的评分、标签、关键词、说明，并合并后续变化；仅在 Settings › Library 开启 **Write .xmp sidecars for other apps** 后写标准 `.xmp`，不改原片。
- [x] **收藏集与智能收藏集：** 左栏包含 All Photographs、Previous Import、Marked、Rejected，支持收藏集与集合组（`⌘N`）、拖入照片、目标收藏集及与查询文本一致的规则编辑器。照片所属收藏集存于 sidecar，移动照片不丢失。
- [x] **版本：** 类似 Lightroom 虚拟副本，通过 Develop 或胶片条菜单 **Create Version（`⌘'`）**创建。版本有独立评分、旗标、标签、关键词和收藏集，在展开堆叠中与原片并排；可按 Originals / Versions 筛选，独立比较、同步和导出。
- [x] **文件操作：** **Rename Photos…（`F2`）**提供命名模板（含 Lightroom 九种）和实时预览；移动、复制、拖入文件夹（Option 复制）、新建文件夹支持撤销与中途停止，RAW 配对 JPEG、sidecar 和其他应用 `.xmp` 一同处理。**Move to Trash（`⌫` / `⌘⌫`）**可撤销，撤销失效后仍可通过 Recently Trashed 恢复。
- [x] **Library Health：** 检测完整哈希确认的重复、损坏或命名错误文件，以及 RAW/JPEG 配对规则；仅有发现时显示，经确认才移入废纸篓，支持撤销和 Keep Anyway。缺失照片可 Locate… 重新定位或从图库移除。
- [x] **存储卡/相机导入：** **Import Photos…（`⇧⌘I`）**或插卡自动打开（可在 Settings › Import 关闭）。复制前浏览预览选片、跳过已导入项，支持目录/命名模板、元数据预设和备份；回读每份副本并核对大小与 SHA-256 后才提示可安全清卡。
- [x] **Lightroom Classic 迁移：** **Import from Lightroom Classic…**只读目录库，不改写它，导入文件夹、评分、旗标、标签、关键词、标题、说明、收藏集和可映射智能收藏集；一次转换显影设置及快照，虚拟副本转为版本。写入前报告，支持 Undo Import，窗口显示阶段速度与剩余时间。尚不迁移蒙版、修复点、Upright、面板开关、Lightroom 内旋转，以及 2003/2010 处理版本的色调。
- [x] **Apple 照片相簿：** **Add Albums from Apple Photos…** 默认 **Keep in Photos** 不复制，相簿显示在 Folders 旁的 Apple Photos 区域，使用照片图库的缩略图/预览；仅在全尺寸查看、编辑、导出时从 iCloud 下载原片，初始缓存 20 GB，跟踪照片图库变化，将个人收藏作为选中旗标。**Copy to Folder…** 可将其照片连同 Redlamp 编辑、元数据、历史复制到自选目录；**Copy into a Folder** 则以导入方式复制相簿，每个相簿为收藏集，并提示新增照片。Redlamp 只读照片图库，限制见[已知限制](#known-limitations)。
- [x] 命令行 **`redlamp library`**可索引、搜索、计数、重命名、移动、复制、移至废纸篓、找堆叠与重复、检查图库健康、读取 Lightroom 目录库，输出文本或 JSON。

<a id="recipes-and-looks"></a>

### 配方与外观

- [x] **统一 `.redrecipe` 格式：** 预设、配置文件和 LUT 共用，明确列出设置组，可按内容哈希固定 Base Look，版本不可变，使用带命名空间的 ID 便于分享。见[格式](docs/recipes/recipe-format.md)及 [JSON Schema](docs/recipes/recipe-format.schema.json)。
- [x] **相机配方卡：** 富士风格的胶片模拟、动态范围、高光/阴影、颜色、Color Chrome、白平衡偏移和颗粒可按卡片逐项输入，见[映射](docs/recipes/camera-card-mapping.md)。
- [x] **富士官方 LUT：** 从[下载页](https://www.fujifilm-x.com/global/support/download/lut/)获取（Base Looks 的 **+ › Get Fujifilm's LUTs…**可打开），解压后拖入 Base Looks。自动识别文件，以其标注的 F-Log、F-Log2、F-Log2 C 输入空间读取，每种模拟导入一个外观（GFX ETERNA 55 包有十种），存入 Fujifilm LUTs，适用于任意相机 RAW。富士条款仅允许个人使用，因此外观只留在本机，导出配方只带引用，见[详情](docs/recipes/recipe-format.md#fujifilms-published-luts)。
- [x] **实测外观：** 拟合相机对同一 RAW 的机内 JPEG，富士 RAW 内嵌了该渲染结果。在未参与拟合的照片上：

  | 基础外观 | 类似风格 | 测量样本 | 与相机的 ΔE（越低越接近） |
  | --- | --- | --- | --- |
  | Standard v3 | Provia | 120 张照片，50 台机身 | 3.26（Redlamp Color：5.38） |
  | Vivid Slide v2 | Velvia | 10 台机身 | 3.39（4.45） |
  | Chrome v3 | Classic Chrome | 18 张照片，5 台机身 | 4.61（5.72） |
  | Soft Slide v2 | Astia | 5 张照片，3 台机身，暂定 | 4.57（12.84） |

  其他外观在有数据前由人工设计，保持 Redlamp 自有名称，见[外观开发](docs/recipes/look-development.md#measured-base-looks-the-profiler)。
- [x] **胶片模拟：** 根据厂商数据表物理建模，30 种胶片、36 种外观，含增感、过曝、跳漂、交叉冲洗变体，以及光晕、柔光、颗粒、Film Looks 窗口和胶片图标，见[详情](#film-simulations)。
- [x] **外观开发工具：** 合成测试图上的中性轴、肤色色相、明亮度单调性、色带、剪切检查；各配方版本黄金参考渲染、风格指纹、拟合器，以及[组件测试应用](#component-harness)的 Recipe Lab。
- [x] **Agent 配方工作室：** 策展、调色和评论 agent 通过 `redlamp mcp`，按公有领域参考制定的简报协作。人类批准简报并在 Recipe Lab 选结果；评论 agent 需在留出配对上与人类选择一致后才受信任，见[文档](docs/recipes/agent-studio.md)。

### 正在进行

- **焦点堆栈：** 对齐前镜头校正、光晕处理、利用厂商包围对焦标签检测、输出 DNG。
- **Remove / Heal / Clone（`Q`）：** 点击添加修复点。Remove 根据邻域逐块填补，延续进入区域的边缘；Click picks 选择 Person / Object 后点击移除整个人或物体，按其蒙版塑形。Object 支持框选和涂画，与 Objects 蒙版共用 Rectangle / Brush 选择；遗漏的杯柄等可补画到该选择。**Find** 通过 Settings › Models 中的 OWLv2，按名称找垃圾、塑料袋、瓶罐、烟头、电线电缆、标志、交通锥、车辆、人物和鸟，点击移除或 **Remove All**。Heal / Clone 自动找邻近来源，可拖动目标/来源、调整尺寸、模式、羽化、不透明度；Heal 将来源纹理与目标周围光照匹配。拖动画笔处理划痕、电线、细枝。`H` 或 **Show Spots** 隐藏/显示修复点与轮廓、图钉，不影响当前选择和候选填充。
  **Remove Dust** 检测天空、墙、水等平坦区域中柔和无色的传感器灰尘并一次修复。多选时将在至少两张照片中出现在传感器同处的灰尘应用到全部照片；灰尘周围场景相同的帧（如三脚架连拍）只计一份，单次撤销可恢复其他照片。**Visualize Spots** 以白色边缘突出污点。修复点随编辑保存、通过 Copy Settings 粘贴；CLI 支持 `redlamp render --remove x,y,radius`、`--heal`、`--clone`，以及 `--remove-brush` 等多点笔画、`--remove-dust 50` 和 `--remove-found car`。
- **尚未工作的工具：** Red Eye 当前只展示未来功能和预计阶段。

<a id="measured-performance"></a>

### 实测性能

数据来自 Apple M1 Ultra 上的 Release 构建。2026 年 9 月 29 日以来的每次测量、基准测试记录和性能变化，见 [redlamp.app/performance](https://redlamp.app/performance)，源数据为 [`docs/performance/history.jsonl`](docs/performance/history.jsonl)，由 `scripts/perf-record.sh` 记录。README 顶部性能卡片由 `scripts/perf-card.py` 从同一历史中提取各指标最近一次安静环境记录生成；卡片落后于历史时 CI 失败。

每次发布从 GitHub zip 记录下载和安装大小（`scripts/perf-history.py release`）。0.3.5 下载 31.2 MB，安装后 69.2 MB，AI 模型在首次需要时下载。0.2.5 因生成式移除与 MLX 框架增至 115.6 MB；0.2.6 去除调试符号、隐藏 LibRaw 符号以裁掉无用代码、让解码服务共享框架（AUD-11），小于 0.2.4；0.2.7 压缩 69 个基础外观表，首次用到时读取，安装体积比 0.2.6 小 17%。0.3.0 加入图库后比 0.2.9 大 17.8 MB（图库框架 10.3 MB、界面 6.1 MB），预算提高至 64,000 KB，ARC-18 目标回到 60,000 KB 以下。0.3.1 加入约 2 MB 的 libjxl，却因外观表的 LZMA 二进制差分及 MLX 仅导出 C API，比 0.3.0 小 1.8 MB。0.3.2 增加 1.0 MB（界面 0.6、配方 0.2）；0.3.3 增加 3.0 MB（界面 1.4、图库 0.5），预算 66,000 KB；0.3.4 增加 2.1 MB（界面 1.1、图库 0.7、文档 0.2），预算 68,000 KB；0.3.5 增加 1.8 MB（图库 1.2、界面 0.5），预算 70,000 KB。`scripts/check-release-bundle.sh` 会拒绝含 Intel 架构、调试符号或超预算的发布包。

| 操作 | 耗时 |
| --- | --- |
| 打开 2400–2600 万像素 RAW（解码、GPU 上传、去马赛克、金字塔） | 70–250 ms |
| Fit 交互渲染（融合全部调整） | 0.6–3 ms |
| Fit 交互渲染，两个渐变蒙版 | 约 1.3 ms |
| 1:1 交互渲染（完整 2600 万像素画面） | 约 13 ms |
| 全分辨率导出渲染（2400–2600 万像素） | 约 45 ms |
| 含降噪的全分辨率导出渲染（2400 万像素，分块） | 约 100 ms |
| 25 张 1700 万像素 Canon CR3 焦点堆栈（解码、对齐、深度、融合） | 约 8 s |
| 109 张 400 万像素 JPEG 焦点堆栈 | 约 15 s |
| 从缓存重开已合成堆栈 | 约 0.1 s |
| 1:1 区域细节阶段（约 1000 万金字塔纹素）的 GPU 耗时：降噪；纹理与清晰度 | 约 5 ms；约 1 ms |
| 2400 万像素照片在 2560 × 1600 的 1:1 视图中，依次为仅明亮度降噪 50、默认锐化首帧、拖动 Radius、拖动 Amount/Detail/Masking（缓存分析）、拖动 Luminance 的 GPU 耗时 | 约 3.6 / 7.2 / 5.5 / 2.2 / 4.3 ms |

开启降噪和锐化时，2400 万像素照片的 1:1 细节阶段占约 1.3 GB GPU 内存，6000 万像素约 2.3 GB；[内存审计](docs/research/research-tracker.md) AUD-03 前分别为 3.1 / 7.5 GB。大视图在预算内分块渲染，停止渲染半秒后不再保留这些资源。

500 个文件夹、5 万张照片的文件夹与胶片条测试（`scripts/make-folder-fixture.sh`，随后 `--folders-perf`），测量时 Mac 同时处理其他工作，平均负载约 18：

| 操作 | 耗时 / 速度 |
| --- | --- |
| 开启子文件夹照片显示后，首批照片出现在胶片条 | 14 ms |
| 有序并行列出全部 5 万张照片 | 209 ms |
| 从 RAW 解码可见缩略图 | 33 ms |
| 从 RAW 后台预热 | 705 张/秒 |
| 从磁盘缓存读取缩略图 | 6,210 张/秒 |
| 列目录、解码、预热期间主线程 p99 | 0.15 ms |
| 胶片条从头滚到尾期间主线程 p99 | 1.4 ms |
| 峰值内存（打开前 152 MB） | 317 MB；[内存预算](docs/plans/2026-10-02-folders-design.md#memory-budgets)前 531 MB；内存压力回收后空闲 207 MB |

全部面板打开，每秒 120 个滑块事件（`scripts/perf-sweep.sh`）：

| 拖动期间主线程指标 | 第 2 轮迭代 | 渲染移出主线程后 | AppKit 面板 |
| --- | --- | --- | --- |
| 忙碌占比 | 100% | 约 54% | 约 34% |
| 典型运行循环耗时（中位数） | — | 2.3 ms | 0.17 ms |
| 最慢 5% 的循环 | 157 ms | 约 8 ms | 约 5 ms |
| 最慢 1% 的循环 | — | 约 13 ms | 约 8 ms |

两侧均改为 AppKit 后，主要余量来自 Core Animation 提交重绘图层和引擎交付画面，SwiftUI 占主线程约 2%。

<a id="known-limitations"></a>

### 已知限制

- 新编辑（处理版本 7）的 Highlights / Shadows 已能保护区域纹理、识别边缘，旧编辑保留逐像素版本；尚未与 Lightroom 自身导出对比。
- 富士 RAW 曝光与相机差异依机身最高可达 ±0.9 EV，外观拟合时已去除该差异，引擎修复由 TON-14 跟踪。
- 非 DNG RAW 使用 LibRaw 中源自 Adobe 的单光源矩阵。DNG 按白平衡插值两个校准，从处理版本 4 起应用内嵌 HueSatMap，但色温/色调模型仍用一个矩阵。配置文件的 LookTable 和色调曲线作为 In This Photo 基础外观提供；Apple ProRAW 外观包含增益表映射（Apple 局部色调映射），以接近 iPhone 成像。导入 `.dcp` 暂缓。
- 风景区域和面部之外的人物部位来自 Meta SAM License 下的 SAM 3；尚无使用 Redlamp 有权使用的数据训练的替代模型，见[计划](docs/plans/2026-10-01-masking-plan.md#m8-trained-heads-msk-12-msk-13-only-if-m7-says-so)。
- 物体、深度范围与天空使用的开放模型（SAM 2.1、Depth Anything V2 Small / 3）部分训练数据无法由 Redlamp 自行使用，根据项目所有者决定向所有人提供（DEC-24、DEC-02）。Vision 的点击分割随 macOS 27 提供。
- AI 蒙版生成时最长边最多 4096 px，更大照片在 100% 下边缘稍软。新编辑（处理版本 13）按显示分辨率再次用引导滤波细化更粗糙的蒙版（iPhone 蒙版、面部部位、旧蒙版）；该方案的自由实施（FTO）评估尚未完成，由 DEC-05 跟踪。照片没有可跟随边缘时保留原有柔边。
- 应用尚未启用沙盒（未来 Mac App Store 需要），但照片和堆栈帧通过无文件访问权限的沙盒服务 `RedlampDecoder.xpc` 解码，只传文件字节，损坏文件不会因解码而使编辑器崩溃。胶片条缩略图、肖像蒙版/深度、堆栈检测、导出元数据、HALD 外观导入和 Camera Bench 仍在应用内解析。iPad / iPhone 属于阶段 5。
- Sidecar 通过文件协调读写，支持 iCloud Drive 安全同步及冲突合并：最新编辑获胜，其余成为快照，评分/旗标/标签各取最近设置它的副本。当前打开照片不会因另一台 Mac 修改而自动重载，但下次保存会合并而非覆盖。
- Apple 照片相簿带入个人收藏（作为选中）、日期和原始名称。保留在照片图库中的照片，其 Redlamp 数据和编辑只存在本机，不在其他 Mac 可见。读取评分、说明、关键词需要 macOS 27 及其 SDK 构建，目前使用 macOS 26.5 SDK，因此即使运行在 27 也无法带入。标题、人物、宠物、回忆不通过 Photos 框架提供。
- 生成式移除仅在内存至少 16 GB 的 Mac 测试过，更小内存会提示尚未测试，可能较慢或不可用（RM-15）。
- Nikon HE / HE\* NEF 支持 Z 9、Z 8、Z f、Z 6III、Z5 II、Z50 II，使用 Redlamp 的 LibRaw 分支（CAM-12、CAM-30）；包括 ZR 在内的其他机型需验证样本后开放。Z5 II / Z50 II 的 HE 或无损 NEF 目前缺少颜色矩阵（CAM-21）。

**第 2 轮迭代已修复：**

- Phase One IIQ 扣除后背黑电平并应用校准，修复偏紫。
- Hasselblad FFF（Phocus 格式）可作为 RAW 打开。
- 修复 iPhone ProRAW 等线性 DNG 的白平衡。
- Navigator 显示缩放视口范围。
- 照片解码时显示加载占位。
- 拖动滑块不再卡顿；过去每次变化都会重绘所有面板并在主线程等待画布 drawable。

<a id="film-simulations"></a>

## 胶片模拟

Redlamp 的胶片外观是根据厂商数据表构建的**物理模拟**：将特性曲线、光谱感光度和染料光谱数字化，保存在 [`research/film-data/`](research/film-data/)。常见胶片预设通常依靠肉眼调校。

<table>
  <tr>
    <td align="center" width="16%"><a href="#portra-160"><img src="docs/images/film/icon-portra-160.png" width="72" alt="Portra 160 图标"></a><br><b>Portra 160</b><br><sub>彩色负片</sub></td>
    <td align="center" width="16%"><a href="#portra-400"><img src="docs/images/film/icon-portra-400.png" width="72" alt="Portra 400 图标"></a><br><b>Portra 400</b><br><sub>彩色负片</sub></td>
    <td align="center" width="16%"><a href="#portra-800"><img src="docs/images/film/icon-portra-800.png" width="72" alt="Portra 800 图标"></a><br><b>Portra 800</b><br><sub>彩色负片</sub></td>
    <td align="center" width="16%"><a href="#ektar-100"><img src="docs/images/film/icon-ektar-100.png" width="72" alt="Ektar 100 图标"></a><br><b>Ektar 100</b><br><sub>彩色负片</sub></td>
    <td align="center" width="16%"><a href="#gold-200"><img src="docs/images/film/icon-gold-200.png" width="72" alt="Gold 200 图标"></a><br><b>Gold 200</b><br><sub>彩色负片</sub></td>
    <td align="center" width="16%"><a href="#ultramax-400"><img src="docs/images/film/icon-ultramax-400.png" width="72" alt="UltraMax 400 图标"></a><br><b>UltraMax 400</b><br><sub>彩色负片</sub></td>
  </tr>
  <tr>
    <td align="center" width="16%"><a href="#superia-400"><img src="docs/images/film/icon-superia-400.png" width="72" alt="Superia 400 图标"></a><br><b>Superia 400</b><br><sub>彩色负片</sub></td>
    <td align="center" width="16%"><a href="#pro-400h"><img src="docs/images/film/icon-pro-400h.png" width="72" alt="Pro 400H 图标"></a><br><b>Pro 400H</b><br><sub>彩色负片</sub></td>
    <td align="center" width="16%"><a href="#cinestill-800t"><img src="docs/images/film/icon-cinestill-800t.png" width="72" alt="CineStill 800T 图标"></a><br><b>CineStill 800T</b><br><sub>Tungsten negative</sub></td>
    <td align="center" width="16%"><a href="#cinestill-50d"><img src="docs/images/film/icon-cinestill-50d.png" width="72" alt="CineStill 50D 图标"></a><br><b>CineStill 50D</b><br><sub>Daylight negative</sub></td>
    <td align="center" width="16%"><a href="#vision3-500t-2383"><img src="docs/images/film/icon-vision3-500t-2383.png" width="72" alt="Vision3 500T 图标"></a><br><b>Vision3 500T</b><br><sub>电影印片</sub></td>
    <td align="center" width="16%"><a href="#vision3-250d-2383"><img src="docs/images/film/icon-vision3-250d-2383.png" width="72" alt="Vision3 250D 图标"></a><br><b>Vision3 250D</b><br><sub>电影印片</sub></td>
  </tr>
  <tr>
    <td align="center" width="16%"><a href="#vision3-50d-2383"><img src="docs/images/film/icon-vision3-50d-2383.png" width="72" alt="Vision3 50D 图标"></a><br><b>Vision3 50D</b><br><sub>电影印片</sub></td>
    <td align="center" width="16%"><a href="#eterna-vivid-250d-2383"><img src="docs/images/film/icon-eterna-vivid-250d-2383.png" width="72" alt="Eterna Vivid 图标"></a><br><b>Eterna Vivid</b><br><sub>电影印片</sub></td>
    <td align="center" width="16%"><a href="#provia-100f"><img src="docs/images/film/icon-provia-100f.png" width="72" alt="Provia 100F 图标"></a><br><b>Provia 100F</b><br><sub>反转片</sub></td>
    <td align="center" width="16%"><a href="#velvia-50"><img src="docs/images/film/icon-velvia-50.png" width="72" alt="Velvia 50 图标"></a><br><b>Velvia 50</b><br><sub>反转片</sub></td>
    <td align="center" width="16%"><a href="#velvia-100"><img src="docs/images/film/icon-velvia-100.png" width="72" alt="Velvia 100 图标"></a><br><b>Velvia 100</b><br><sub>反转片</sub></td>
    <td align="center" width="16%"><a href="#ektachrome-e100"><img src="docs/images/film/icon-ektachrome-e100.png" width="72" alt="Ektachrome 图标"></a><br><b>Ektachrome</b><br><sub>反转片</sub></td>
  </tr>
  <tr>
    <td align="center" width="16%"><a href="#kodachrome-64"><img src="docs/images/film/icon-kodachrome-64.png" width="72" alt="Kodachrome 64 图标"></a><br><b>Kodachrome 64</b><br><sub>反转片</sub></td>
    <td align="center" width="16%"><a href="#tri-x-400"><img src="docs/images/film/icon-tri-x-400.png" width="72" alt="Tri-X 400 图标"></a><br><b>Tri-X 400</b><br><sub>黑白</sub></td>
    <td align="center" width="16%"><a href="#t-max-100"><img src="docs/images/film/icon-t-max-100.png" width="72" alt="T-Max 100 图标"></a><br><b>T-Max 100</b><br><sub>黑白</sub></td>
    <td align="center" width="16%"><a href="#t-max-400"><img src="docs/images/film/icon-t-max-400.png" width="72" alt="T-Max 400 图标"></a><br><b>T-Max 400</b><br><sub>黑白</sub></td>
    <td align="center" width="16%"><a href="#hp5-plus"><img src="docs/images/film/icon-hp5-plus.png" width="72" alt="HP5 Plus 图标"></a><br><b>HP5 Plus</b><br><sub>黑白</sub></td>
    <td align="center" width="16%"><a href="#delta-100"><img src="docs/images/film/icon-delta-100.png" width="72" alt="Delta 100 图标"></a><br><b>Delta 100</b><br><sub>黑白</sub></td>
  </tr>
  <tr>
    <td align="center" width="16%"><a href="#delta-3200"><img src="docs/images/film/icon-delta-3200.png" width="72" alt="Delta 3200 图标"></a><br><b>Delta 3200</b><br><sub>黑白</sub></td>
    <td align="center" width="16%"><a href="#fp4-plus"><img src="docs/images/film/icon-fp4-plus.png" width="72" alt="FP4 Plus 图标"></a><br><b>FP4 Plus</b><br><sub>黑白</sub></td>
    <td align="center" width="16%"><a href="#pan-f-plus"><img src="docs/images/film/icon-pan-f-plus.png" width="72" alt="Pan F Plus 图标"></a><br><b>Pan F Plus</b><br><sub>黑白</sub></td>
    <td align="center" width="16%"><a href="#tri-x-multigrade"><img src="docs/images/film/icon-tri-x-multigrade.png" width="72" alt="暗房放大 图标"></a><br><b>暗房放大</b><br><sub>2 号相纸</sub></td>
    <td align="center" width="16%"><a href="#tri-x-multigrade-soft"><img src="docs/images/film/icon-tri-x-multigrade-soft.png" width="72" alt="低反差放大 图标"></a><br><b>低反差放大</b><br><sub>1 号相纸</sub></td>
    <td align="center" width="16%"><a href="#tri-x-multigrade-hard"><img src="docs/images/film/icon-tri-x-multigrade-hard.png" width="72" alt="高反差放大 图标"></a><br><b>高反差放大</b><br><sub>4 号相纸</sub></td>
  </tr>
  <tr>
    <td align="center" width="16%"><a href="#portra-400-overexposed"><img src="docs/images/film/icon-portra-400-overexposed.png" width="72" alt="Portra 400 · +2 图标"></a><br><b>Portra 400 · +2</b><br><sub>过曝</sub></td>
    <td align="center" width="16%"><a href="#portra-800-1600"><img src="docs/images/film/icon-portra-800-1600.png" width="72" alt="Portra 800 · 1600 图标"></a><br><b>Portra 800 · 1600</b><br><sub>增感</sub></td>
    <td align="center" width="16%"><a href="#tri-x-1600"><img src="docs/images/film/icon-tri-x-1600.png" width="72" alt="Tri-X · 1600 图标"></a><br><b>Tri-X · 1600</b><br><sub>增感</sub></td>
    <td align="center" width="16%"><a href="#vision3-2383-bleach-bypass"><img src="docs/images/film/icon-vision3-2383-bleach-bypass.png" width="72" alt="2383 跳漂 图标"></a><br><b>2383 跳漂</b><br><sub>电影印片</sub></td>
    <td align="center" width="16%"><a href="#velvia-50-cross"><img src="docs/images/film/icon-velvia-50-cross.png" width="72" alt="Velvia 50 · Cross 图标"></a><br><b>Velvia 50 · Cross</b><br><sub>交叉冲洗</sub></td>
    <td align="center" width="16%"><a href="#provia-100f-cross"><img src="docs/images/film/icon-provia-100f-cross.png" width="72" alt="Provia 100F · Cross 图标"></a><br><b>Provia 100F · Cross</b><br><sub>交叉冲洗</sub></td>
  </tr>
</table>

### 胶片引擎的工作方式

数据表驱动离线模型，将每种胶片烘焙为基础外观表和效果参数。应用仅附带这些结果，编辑时由 GPU 执行：

```mermaid
flowchart LR
    pdf["厂商数据表<br/>Kodak · Fujifilm · Ilford"] --> data["research/film-data<br/>曲线 · 感光度 · 染料 · 颗粒度"]
    subgraph model["胶片模型（离线）"]
        direction LR
        spectrum["场景颜色<br/>转为光谱"] --> layers["分层曝光<br/>光谱感光度"]
        layers --> density["染料密度<br/>曲线 · 层间效应 · 掩蔽"]
        density --> view["印片、扫描<br/>或灯箱"]
        view --> eye["可见颜色<br/>CIE 观察者"]
    end
    data --> model
    eye --> table["基础外观<br/>场景参照 33³ 表"]
    data -- 颗粒度 --> effects["颗粒 · 光晕 · 柔光"]
    table --> recipe["内置胶片配方"]
    effects --> recipe
    recipe --> engine["显影内核（Metal）<br/>光晕与柔光 → 胶片表 → 颗粒"]
```

[胶片模型](docs/plans/2026-09-30-film-looks-design.md)追踪场景光线穿过胶片的过程：
1. 将每种颜色转换为光谱。
2. 胶片三层乳剂按各自感光度记录光谱。
3. 特性曲线将曝光转换为染料密度，包含层间效应与颜色掩蔽。
4. 负片在相应印片材料上印制，或按冲扫店扫描仪的方式读取；反转片在灯箱上透射照明。
5. 通过人眼的颜色匹配函数得到可见颜色。

每个外观都以场景参照的 Base Look 提供，替代 Redlamp 的色调曲线，让胶片自身的趾部、肩部和通道交叉特征作用于照片。Effects 面板还带有该胶片的**颗粒（Grain）、光晕（Halation）和柔光（Bloom）**。颗粒遵循厂商公开的颗粒度，去掉防光晕层的 CineStill 光晕最强。

![Film Looks 窗口：每种胶片下的当前照片，已应用 Portra 400](docs/images/film-catalog.png)

**使用方法：**
- **Window ▸ Film Looks（`⇧⌘L`）**在每种胶片下展示当前照片。悬停卡片在编辑器中预览，点击连同颗粒、光晕、柔光一起应用，与 Base Looks 面板一致；悬停时按住 `⌥` 查看应用前照片。加星后显示在窗口 Favourites 和面板 Favorites 中。当前外观卡片提供 Grain、Halation、Bloom 滑块，窗口标题区提供基础外观 Amount，与 Basic 一致。标签页按彩色负片、电影胶片、反转片和黑白筛选。
- 侧栏 **Base Looks ▸ Film Stocks** 按种类列出每种胶片及图标，变体紧邻原胶片。悬停预览、点击应用外观及颗粒/光晕/柔光，保持原有暗角、漏光、灰尘和边框。右键 **Apply Without Grain, Halation and Bloom** 可仅应用颜色，类似 Lightroom 配置文件，高亮该菜单项时也可预览。右键 Film Stocks 文件夹可打开 Film Looks 窗口。
- **Basic ▸ Base Look** 仅在照片当前使用某胶片时将其置于菜单首位，其余胶片留在 Base Looks 面板中（DEC-74）。
- **Effects ▸ Grain**（含按染料层模拟颗粒的 Color 滑块）、**Halation** 和 **Bloom** 可用于任何照片。蒙版有独立的 Halation / Bloom，可让招牌发光或抑制面部光晕。

![编辑器应用 CineStill 800T，Effects 面板显示颗粒、光晕、柔光](docs/images/film-editor.png)

### 胶片目录

| | 外观 | 胶片 | 呈现方式 | 颗粒 / 光晕 |
| --- | --- | --- | --- | --- |
| <img src="docs/images/film/icon-portra-160.png" width="32" alt=""> | [Portra 160](#portra-160) | Kodak · 彩色负片 · ISO 160 | 扫描，Frontier 风格 | 15 / 7 |
| <img src="docs/images/film/icon-portra-400.png" width="32" alt=""> | [Portra 400](#portra-400) | Kodak · 彩色负片 · ISO 400 | 扫描，Frontier 风格 | 20 / 8 |
| <img src="docs/images/film/icon-portra-800.png" width="32" alt=""> | [Portra 800](#portra-800) | Kodak · 彩色负片 · ISO 800 | 扫描，Frontier 风格 | 27 / 9 |
| <img src="docs/images/film/icon-portra-800-1600.png" width="32" alt=""> | [Portra 800 · 增感至 1600](#portra-800-1600) | Kodak · 彩色负片 · ISO 800 增感至 1600 | 扫描，Frontier 风格 | 32 / 9 |
| <img src="docs/images/film/icon-ektar-100.png" width="32" alt=""> | [Ektar 100](#ektar-100) | Kodak · 彩色负片 · ISO 100 | 扫描，Frontier 风格 | 8 / 6 |
| <img src="docs/images/film/icon-gold-200.png" width="32" alt=""> | [Gold 200](#gold-200) | Kodak · 彩色负片 · ISO 200 | 扫描，Frontier 风格 | 23 / 9 |
| <img src="docs/images/film/icon-ultramax-400.png" width="32" alt=""> | [UltraMax 400](#ultramax-400) | Kodak · 彩色负片 · ISO 400 | 扫描，Frontier 风格 | 25 / 9 |
| <img src="docs/images/film/icon-superia-400.png" width="32" alt=""> | [Superia 400](#superia-400) | Fujifilm · 彩色负片 · ISO 400 | 扫描，Frontier 风格 | 24 / 8 |
| <img src="docs/images/film/icon-pro-400h.png" width="32" alt=""> | [Pro 400H](#pro-400h) | Fujifilm · 彩色负片 · ISO 400 （已停产） | 扫描，Frontier 风格 | 24 / 8 |
| <img src="docs/images/film/icon-cinestill-800t.png" width="32" alt=""> | [CineStill 800T](#cinestill-800t) | CineStill · 灯光型彩色负片 · ISO 800 | 扫描，Noritsu 风格 | 26 / 70，柔光 8 |
| <img src="docs/images/film/icon-cinestill-50d.png" width="32" alt=""> | [CineStill 50D](#cinestill-50d) | CineStill · 日光型彩色负片 · ISO 50 | 扫描，Noritsu 风格 | 12 / 60，柔光 6 |
| <img src="docs/images/film/icon-vision3-500t-2383.png" width="32" alt=""> | [Vision3 500T · 2383](#vision3-500t-2383) | Kodak · 电影负片印片 · ISO 500 | 2383 印片后放映 | 24 / 14，柔光 6 |
| <img src="docs/images/film/icon-vision3-250d-2383.png" width="32" alt=""> | [Vision3 250D · 2383](#vision3-250d-2383) | Kodak · 电影负片印片 · ISO 250 | 2383 印片后放映 | 20 / 12，柔光 6 |
| <img src="docs/images/film/icon-vision3-50d-2383.png" width="32" alt=""> | [Vision3 50D · 2383](#vision3-50d-2383) | Kodak · 电影负片印片 · ISO 50 | 2383 印片后放映 | 12 / 10，柔光 5 |
| <img src="docs/images/film/icon-eterna-vivid-250d-2383.png" width="32" alt=""> | [Eterna Vivid 250D · 2383](#eterna-vivid-250d-2383) | Fujifilm · 电影负片印片 · ISO 250 （已停产） | 2383 印片后放映 | 21 / 12，柔光 6 |
| <img src="docs/images/film/icon-provia-100f.png" width="32" alt=""> | [Provia 100F](#provia-100f) | Fujifilm · 反转片 · ISO 100 | 灯箱查看反转片 | 8 / 4 |
| <img src="docs/images/film/icon-velvia-50.png" width="32" alt=""> | [Velvia 50](#velvia-50) | Fujifilm · 反转片 · ISO 50 | 灯箱查看反转片 | 9 / 4 |
| <img src="docs/images/film/icon-velvia-100.png" width="32" alt=""> | [Velvia 100](#velvia-100) | Fujifilm · 反转片 · ISO 100 | 灯箱查看反转片 | 8 / 4 |
| <img src="docs/images/film/icon-ektachrome-e100.png" width="32" alt=""> | [Ektachrome E100](#ektachrome-e100) | Kodak · 反转片 · ISO 100 | 灯箱查看反转片 | 8 / 4 |
| <img src="docs/images/film/icon-kodachrome-64.png" width="32" alt=""> | [Kodachrome 64](#kodachrome-64) | Kodak · 反转片 · ISO 64 （已停产） | 灯箱查看反转片 | 10 / 4 |
| <img src="docs/images/film/icon-tri-x-400.png" width="32" alt=""> | [Tri-X 400](#tri-x-400) | Kodak · 黑白负片 · ISO 400 | 扫描 | 37 / 5 |
| <img src="docs/images/film/icon-t-max-100.png" width="32" alt=""> | [T-Max 100](#t-max-100) | Kodak · 黑白负片 · ISO 100 | 扫描 | 18 / 4 |
| <img src="docs/images/film/icon-t-max-400.png" width="32" alt=""> | [T-Max 400](#t-max-400) | Kodak · 黑白负片 · ISO 400 | 扫描 | 22 / 5 |
| <img src="docs/images/film/icon-hp5-plus.png" width="32" alt=""> | [HP5 Plus](#hp5-plus) | Ilford · 黑白负片 · ISO 400 | 扫描 | 40 / 5 |
| <img src="docs/images/film/icon-delta-100.png" width="32" alt=""> | [Delta 100](#delta-100) | Ilford · 黑白负片 · ISO 100 | 扫描 | 16 / 4 |
| <img src="docs/images/film/icon-delta-3200.png" width="32" alt=""> | [Delta 3200](#delta-3200) | Ilford · 黑白负片 · ISO 3200 | 扫描 | 52 / 6 |
| <img src="docs/images/film/icon-fp4-plus.png" width="32" alt=""> | [FP4 Plus](#fp4-plus) | Ilford · 黑白负片 · ISO 125 | 扫描 | 24 / 5 |
| <img src="docs/images/film/icon-pan-f-plus.png" width="32" alt=""> | [Pan F Plus](#pan-f-plus) | Ilford · 黑白负片 · ISO 50 | 扫描 | 12 / 4 |
| <img src="docs/images/film/icon-tri-x-multigrade.png" width="32" alt=""> | [Tri-X · 暗房放大](#tri-x-multigrade) | Kodak · Ilford · 黑白放大 · 2 号反差 | 相纸放大 | 34 / 5 |
| <img src="docs/images/film/icon-portra-400-overexposed.png" width="32" alt=""> | [Portra 400 · +2](#portra-400-overexposed) | Kodak · 彩色负片 · ISO 400 按 ISO 100 拍摄 | 扫描，Frontier 风格 | 16 / 8 |
| <img src="docs/images/film/icon-tri-x-1600.png" width="32" alt=""> | [Tri-X 400 · 增感至 1600](#tri-x-1600) | Kodak · 黑白负片 · ISO 400 增感至 1600 | 扫描 | 46 / 6 |
| <img src="docs/images/film/icon-tri-x-multigrade-soft.png" width="32" alt=""> | [Tri-X · 低反差放大](#tri-x-multigrade-soft) | Kodak · Ilford · 黑白放大 · 1 号反差 | 相纸放大 | 34 / 5 |
| <img src="docs/images/film/icon-tri-x-multigrade-hard.png" width="32" alt=""> | [Tri-X · 高反差放大](#tri-x-multigrade-hard) | Kodak · Ilford · 黑白放大 · 4 号反差 | 相纸放大 | 34 / 5 |
| <img src="docs/images/film/icon-vision3-2383-bleach-bypass.png" width="32" alt=""> | [Vision3 500T · 2383 跳漂](#vision3-2383-bleach-bypass) | Kodak · 电影负片印片，跳漂 · ISO 500 | 2383 印片后放映 | 26 / 12，柔光 6 |
| <img src="docs/images/film/icon-velvia-50-cross.png" width="32" alt=""> | [Velvia 50 · 交叉冲洗](#velvia-50-cross) | Fujifilm · 反转片按 C-41 冲洗 · ISO 50 | C-41 冲洗后扫描 | 12 / 5 |
| <img src="docs/images/film/icon-provia-100f-cross.png" width="32" alt=""> | [Provia 100F · 交叉冲洗](#provia-100f-cross) | Fujifilm · 反转片按 C-41 冲洗 · ISO 100 | C-41 冲洗后扫描 | 11 / 5 |

同一张照片应用所有胶片外观：

![同一照片的全部胶片外观](docs/images/film/overview.jpg)

### 示例

每个示例使用[外观开发数据集](docs/recipes/look-development.md#the-look-development-set)中的三张 CC0 照片：风景、花卉和夜间街景。上排是 Redlamp 默认渲染，下排是含颗粒、光晕和柔光的胶片外观。

<a id="portra-400"></a>

#### <img src="docs/images/film/icon-portra-400.png" width="24" alt=""> Portra 400

温暖柔和，肤色自然，绿色柔软，高光略暖，模拟 Frontier 冲扫效果。

![Portra 400: 上排为原图，下排为胶片外观](docs/images/film/look-portra-400.jpg)

<a id="portra-160"></a>

#### <img src="docs/images/film/icon-portra-160.png" width="24" alt=""> Portra 160

Portra 的低感版本：颗粒更细、成像更柔和，适合光线充足的人像。

![Portra 160: 上排为原图，下排为胶片外观](docs/images/film/look-portra-160.jpg)

<a id="portra-800"></a>

#### <img src="docs/images/film/icon-portra-800.png" width="24" alt=""> Portra 800

高感 Portra：颜色更暖更浓，颗粒更多，对比度略高。

![Portra 800: 上排为原图，下排为胶片外观](docs/images/film/look-portra-800.jpg)

<a id="portra-800-1600"></a>

#### <img src="docs/images/film/icon-portra-800-1600.png" width="24" alt=""> Portra 800 · 增感至 1600

将 Portra 800 按 ISO 1600 拍摄并增感一档，依据柯达公开的增感曲线：阴影更浓、对比与颗粒更强。

![Portra 800 · 增感至 1600: 上排为原图，下排为胶片外观](docs/images/film/look-portra-800-1600.jpg)

<a id="ektar-100"></a>

#### <img src="docs/images/film/icon-ektar-100.png" width="24" alt=""> Ektar 100

柯达细颗粒彩色负片，红色更浓，色彩比 Portra 更深。

![Ektar 100: 上排为原图，下排为胶片外观](docs/images/film/look-ektar-100.jpg)

<a id="gold-200"></a>

#### <img src="docs/images/film/icon-gold-200.png" width="24" alt=""> Gold 200

偏暖的消费级胶片，金黄的黄色、略偏绿的树叶，以及更明显的颗粒。

![Gold 200: 上排为原图，下排为胶片外观](docs/images/film/look-gold-200.jpg)

<a id="ultramax-400"></a>

#### <img src="docs/images/film/icon-ultramax-400.png" width="24" alt=""> UltraMax 400

柯达日常胶片：暖色、高饱和，略带颗粒。

![UltraMax 400: 上排为原图，下排为胶片外观](docs/images/film/look-ultramax-400.jpg)

<a id="superia-400"></a>

#### <img src="docs/images/film/icon-superia-400.png" width="24" alt=""> Superia 400

比柯达胶片偏冷，带有富士的绿色风格。

![Superia 400: 上排为原图，下排为胶片外观](docs/images/film/look-superia-400.jpg)

<a id="pro-400h"></a>

#### <img src="docs/images/film/icon-pro-400h.png" width="24" alt=""> Pro 400H

富士已停产的婚礼胶片，采用第四感色层：柔和对比、粉彩肤色和薄荷绿。

![Pro 400H: 上排为原图，下排为胶片外观](docs/images/film/look-pro-400h.jpg)

<a id="cinestill-800t"></a>

#### <img src="docs/images/film/icon-cinestill-800t.png" width="24" alt=""> CineStill 800T

去掉防光晕背层的 Vision3 500T，明亮灯光呈红橙色光晕，适合夜街与霓虹。

![CineStill 800T: 上排为原图，下排为胶片外观](docs/images/film/look-cinestill-800t.jpg)

<a id="cinestill-50d"></a>

#### <img src="docs/images/film/icon-cinestill-50d.png" width="24" alt=""> CineStill 50D

去掉防光晕背层的 Vision3 50D：极细颗粒、日光色彩，以及发光的高光。

![CineStill 50D: 上排为原图，下排为胶片外观](docs/images/film/look-cinestill-50d.jpg)

<a id="vision3-500t-2383"></a>

#### <img src="docs/images/film/icon-vision3-500t-2383.png" width="24" alt=""> Vision3 500T · 2383

电影外观：电影负片印在发行正片上，柔和浓郁，阴影偏冷、高光偏暖。

![Vision3 500T · 2383: 上排为原图，下排为胶片外观](docs/images/film/look-vision3-500t-2383.jpg)

<a id="vision3-250d-2383"></a>

#### <img src="docs/images/film/icon-vision3-250d-2383.png" width="24" alt=""> Vision3 250D · 2383

柯达日光电影负片印在 2383 上，呈现长片外景的明亮质感。

![Vision3 250D · 2383: 上排为原图，下排为胶片外观](docs/images/film/look-vision3-250d-2383.jpg)

<a id="vision3-50d-2383"></a>

#### <img src="docs/images/film/icon-vision3-50d-2383.png" width="24" alt=""> Vision3 50D · 2383

细颗粒电影负片印在 2383 上，日光色彩干净饱满。

![Vision3 50D · 2383: 上排为原图，下排为胶片外观](docs/images/film/look-vision3-50d-2383.jpg)

<a id="eterna-vivid-250d-2383"></a>

#### <img src="docs/images/film/icon-eterna-vivid-250d-2383.png" width="24" alt=""> Eterna Vivid 250D · 2383

富士已停产的鲜艳日光电影负片印在 2383 上，饱和度比 Vision3 更高。

![Eterna Vivid 250D · 2383: 上排为原图，下排为胶片外观](docs/images/film/look-eterna-vivid-250d-2383.jpg)

<a id="provia-100f"></a>

#### <img src="docs/images/film/icon-provia-100f.png" width="24" alt=""> Provia 100F

干净自然的反转片，高对比、深蓝天空与浓重阴影，适合按高光曝光。

![Provia 100F: 上排为原图，下排为胶片外观](docs/images/film/look-provia-100f.jpg)

<a id="velvia-50"></a>

#### <img src="docs/images/film/icon-velvia-50.png" width="24" alt=""> Velvia 50

风景反转片：饱满的绿、黄、蓝色，更强的对比。

![Velvia 50: 上排为原图，下排为胶片外观](docs/images/film/look-velvia-50.jpg)

<a id="velvia-100"></a>

#### <img src="docs/images/film/icon-velvia-100.png" width="24" alt=""> Velvia 100

Velvia 的高感版本，同样高饱和，阴影稍柔和。

![Velvia 100: 上排为原图，下排为胶片外观](docs/images/film/look-velvia-100.jpg)

<a id="ektachrome-e100"></a>

#### <img src="docs/images/film/icon-ektachrome-e100.png" width="24" alt=""> Ektachrome E100

柯达现代反转片：干净、中性略冷，颗粒细腻。

![Ektachrome E100: 上排为原图，下排为胶片外观](docs/images/film/look-ektachrome-e100.jpg)

<a id="kodachrome-64"></a>

#### <img src="docs/images/film/icon-kodachrome-64.png" width="24" alt=""> Kodachrome 64

依据柯达存档数据表构建的 K-14 反转片：暖红、深蓝和浓重阴影。

![Kodachrome 64: 上排为原图，下排为胶片外观](docs/images/film/look-kodachrome-64.jpg)

<a id="tri-x-400"></a>

#### <img src="docs/images/film/icon-tri-x-400.png" width="24" alt=""> Tri-X 400

经典黑白，明亮清脆，颗粒清晰明显。

![Tri-X 400: 上排为原图，下排为胶片外观](docs/images/film/look-tri-x-400.jpg)

<a id="t-max-100"></a>

#### <img src="docs/images/film/icon-t-max-100.png" width="24" alt=""> T-Max 100

柯达细颗粒黑白胶片，平滑锐利，色调层次绵长。

![T-Max 100: 上排为原图，下排为胶片外观](docs/images/film/look-t-max-100.jpg)

<a id="t-max-400"></a>

#### <img src="docs/images/film/icon-t-max-400.png" width="24" alt=""> T-Max 400

现代高感黑白，颗粒比 Tri-X 紧密，色调范围更宽。

![T-Max 400: 上排为原图，下排为胶片外观](docs/images/film/look-t-max-400.jpg)

<a id="hp5-plus"></a>

#### <img src="docs/images/film/icon-hp5-plus.png" width="24" alt=""> HP5 Plus

比 Tri-X 更柔和、颗粒更明显，肩部过渡更平缓。

![HP5 Plus: 上排为原图，下排为胶片外观](docs/images/film/look-hp5-plus.jpg)

<a id="delta-100"></a>

#### <img src="docs/images/film/icon-delta-100.png" width="24" alt=""> Delta 100

伊尔福现代细颗粒黑白胶片。

![Delta 100: 上排为原图，下排为胶片外观](docs/images/film/look-delta-100.jpg)

<a id="delta-3200"></a>

#### <img src="docs/images/film/icon-delta-3200.png" width="24" alt=""> Delta 3200

伊尔福高感胶片，以粗粝大颗粒和高对比适应弱光。

![Delta 3200: 上排为原图，下排为胶片外观](docs/images/film/look-delta-3200.jpg)

<a id="fp4-plus"></a>

#### <img src="docs/images/film/icon-fp4-plus.png" width="24" alt=""> FP4 Plus

经典中感黑白胶片，肩部过渡柔和。

![FP4 Plus: 上排为原图，下排为胶片外观](docs/images/film/look-fp4-plus.jpg)

<a id="pan-f-plus"></a>

#### <img src="docs/images/film/icon-pan-f-plus.png" width="24" alt=""> Pan F Plus

低感、超细颗粒黑白胶片，对比丰富。

![Pan F Plus: 上排为原图，下排为胶片外观](docs/images/film/look-pan-f-plus.jpg)

<a id="tri-x-multigrade"></a>

#### <img src="docs/images/film/icon-tri-x-multigrade.png" width="24" alt=""> Tri-X · 暗房放大

暗房放大效果：更深的黑色和相纸自身的对比。

![Tri-X · 暗房放大: 上排为原图，下排为胶片外观](docs/images/film/look-tri-x-multigrade.jpg)

### 曝光与冲洗变体

同一数据表还描述不同曝光和冲洗方式下的胶片表现，模型据此模拟：
- **曝光：** 冲扫店按标称感光度校准扫描仪，再逐张调亮或调暗使中灰正确。过曝高光挤入胶片肩部，欠曝阴影在片基处堵塞。
- **增感冲洗：** 使用数据表中延长显影时间的曲线。
- **相纸反差等级：** 使用 Ilford 对每种 Multigrade 滤镜公开的曲线。
- **跳漂：** 将显影银留在染料中，在形成染料的位置增加中性密度。
- **交叉冲洗：** 将反转片乳剂作为负片显影，镜像其曲线且没有橙色掩蔽。反转片数据表没有 C-41 曲线，因此这部分是近似模拟。

<a id="portra-400-overexposed"></a>

#### <img src="docs/images/film/icon-portra-400-overexposed.png" width="24" alt=""> Portra 400 · +2

常见的过曝 Portra 效果：多曝两档使高光进入肩部，呈现轻盈、粉彩、柔和的质感。

![Portra 400 · +2: 上排为原图，下排为胶片外观](docs/images/film/look-portra-400-overexposed.jpg)

<a id="tri-x-1600"></a>

#### <img src="docs/images/film/icon-tri-x-1600.png" width="24" alt=""> Tri-X 400 · 增感至 1600

增感两档：欠曝两档再延长显影，使用数据表中最长时间的 D-76 曲线，阴影堵塞，颗粒和对比增强。

![Tri-X 400 · 增感至 1600: 上排为原图，下排为胶片外观](docs/images/film/look-tri-x-1600.jpg)

<a id="tri-x-multigrade-soft"></a>

#### <img src="docs/images/film/icon-tri-x-multigrade-soft.png" width="24" alt=""> Tri-X · 低反差放大

柔和、通透的低反差暗房放大，采用 Ilford 公开的 1 号曲线。

![Tri-X · 低反差放大: 上排为原图，下排为胶片外观](docs/images/film/look-tri-x-multigrade-soft.jpg)

<a id="tri-x-multigrade-hard"></a>

#### <img src="docs/images/film/icon-tri-x-multigrade-hard.png" width="24" alt=""> Tri-X · 高反差放大

高反差相纸效果：深黑与亮白，采用 Ilford 公开的 4 号曲线。

![Tri-X · 高反差放大: 上排为原图，下排为胶片外观](docs/images/film/look-tri-x-multigrade-hard.jpg)

<a id="vision3-2383-bleach-bypass"></a>

#### <img src="docs/images/film/icon-vision3-2383-bleach-bypass.png" width="24" alt=""> Vision3 500T · 2383 跳漂

跳漂印片：银保留在染料中，使图像低饱和、浓重、高对比，常见于战争片风格。

![Vision3 500T · 2383 跳漂: 上排为原图，下排为胶片外观](docs/images/film/look-vision3-2383-bleach-bypass.jpg)

<a id="velvia-50-cross"></a>

#### <img src="docs/images/film/icon-velvia-50-cross.png" width="24" alt=""> Velvia 50 · 交叉冲洗

反转片按负片工艺冲洗，高对比，带有无橙色掩蔽乳剂产生的色偏。

![Velvia 50 · 交叉冲洗: 上排为原图，下排为胶片外观](docs/images/film/look-velvia-50-cross.jpg)

<a id="provia-100f-cross"></a>

#### <img src="docs/images/film/icon-provia-100f-cross.png" width="24" alt=""> Provia 100F · 交叉冲洗

Provia 交叉冲洗：高对比，阴影偏冷绿青色。

![Provia 100F · 交叉冲洗: 上排为原图，下排为胶片外观](docs/images/film/look-provia-100f-cross.jpg)

### 氛围外观

借鉴 Prequel 滤镜思路的一键氛围外观，以胶片及其颗粒、光晕、柔光为起点，叠加 **Light Leak**（强度、暖度、变化）和 **Dust & Scratches**。位于 **Recipes ▸ Mood**，这些效果也可用于任意照片。氛围配方不会设置或移除边框，边框有独立的 [Borders](#borders) 配方。

| 氛围配方 | 基础外观 | 叠加效果 |
| --- | --- | --- |
| Golden Leak | Portra 400 · +2 | 暖色漏光与柔光 |
| Lost Roll | Gold 200 | 漏光、灰尘、划痕 |
| Summer '98 | UltraMax 400 | 暖色漏光 |
| Night Glow | CineStill 800T | 强光晕、柔光、少量灰尘 |
| Blue Hour | Pro 400H | 冷色漏光与轻雾 |
| Mist | Portra 160 | 柔焦滤镜的发光感与柔和对比 |
| Home Movie | Vision3 50D · 2383 | 放映机划痕、灰尘与暗边 |
| Slide Show | Kodachrome 64 | 投影幻灯片般的少量灰尘 |
| Contact Sheet | Tri-X · 高反差放大 | 暗房灰尘 |
| Neon Rain | Provia 100F · 交叉冲洗 | 光晕与冷色漏光 |

![三张照片上的十种氛围外观，与原图对照](docs/images/film/moods.jpg)

Lost Roll、Summer '98、Home Movie、Slide Show、Contact Sheet 过去直接在照片边缘绘制边框；新版本交给 [Borders](#borders)，旧版本编辑仍保留原边框。

另有十种根据**真实胶片拍摄照片调校**的外观。`redlamp recipe film --fit-moods` 使用配方工作室拟合器，匹配每种胶片 20 张参考照片的风格指纹，在胶片外观之上调整色调、饱和度、颜色分级和颗粒；拟合值固定在源码中。共享扫描图通常明亮通透，这些氛围外观延续该特征。拟合不调逐色色相/饱和度，因为它们更多反映拍摄对象而非胶片。

| 氛围配方 | 基础外观 | 拟合目标 |
| --- | --- | --- |
| Portra Days | Portra 400 | 明亮轻盈的扫描 |
| Ektar Colour | Ektar 100 | 暖而鲜艳的色彩、通透阴影 |
| Gold Summer | Gold 200 | 阳光暖调、柔和对比、更多颗粒 |
| Superia Snapshots | Superia 400 | 明亮偏冷的快照 |
| Wedding Day | Pro 400H | 柔和粉彩婚礼扫描 |
| CineStill Nights | CineStill 800T | 深邃阴影与冷色分离色调 |
| Velvia Landscapes | Velvia 50 | 通透阴影与浓郁颜色 |
| Kodachrome Memories | Kodachrome 64 | 明亮反转片与冷色阴影 |
| Tri-X Street | Tri-X 400 | 通透明亮的街头放大照片 |
| HP5 Documentary | HP5 Plus | 明亮中间调与深黑 |

![三张照片上的十种拟合氛围外观，与原图对照](docs/images/film/moods-fitted.jpg)

<a id="borders"></a>

### 边框

边框加在照片**外围**，扩展画布而不遮挡照片，类似 Lightroom Classic 的 Print to JPEG 或导出插件。Lightroom 的 Develop 没有边框功能；Redlamp 在显影末尾提供 **Border** 面板和独立 **Recipes ▸ Borders** 文件夹，因此氛围配方不影响边框，边框配方也不改外观。

- **纯色边框：** Even 等宽，或 1:1、4:5、3:4、2:3、9:16、5:7、11:14、A 系纸张、自定义画布；方向可随照片或固定横/竖，让横竖照片共用同一个 4:5 画布。Size 是最窄侧留白占照片长边的百分比，1080 px 与全尺寸效果一致；Vertical 上移照片，形成装裱卡纸般较厚的下边距。Color 有 White、Paper、Grey、Black 和可用放大镜从照片取色的颜色框；Keyline 添加可调宽度、间隔、颜色的细线。
- **胶片与拍立得边框：** 按格式公开比例缩放，包括带片边、齿孔、点阵边印的 35 mm 胶片（帧号随文件编号，使用胶片外观时带胶片名），中画幅、方形/mini/wide 即时成像卡片、纸质/塑料幻灯片框、磨扩底片夹的粗黑边。Crop to Format 将照片裁成边框格式。
- **编辑时：** 直方图和剪切警告只计照片，白边不会被视为过曝；蒙版、修复点、取样器忽略边框；裁剪与色彩评估视图（`⇧L`）不显示边框；可用面板开关暂时移除边框判断色调，避免白色卡纸造成照片显暗的视觉影响。
- **Recipes ▸ Borders：** White 4:5、Black 4:5、White 3:4、White Square、Black Square、Story 9:16、Thin White、Thin Black、Gallery Mat、Gallery Mat with Keyline、Print 8×10，以及胶片/拍立得边框，悬停即预览。Create Recipe 与 Copy Settings 默认不勾选 Border，如同裁剪设置。
- **导出：** Border 菜单可选 As Edited、None（交给冲印店或客户），或为所有导出照片应用某个边框配方，并随预设保存。尺寸含边框，例如 Long Edge 1350 + White 4:5 输出 1080 × 1350；`redlamp export --border` 相同。

TON-25 中直接覆盖照片边缘的旧边框继续按原样渲染，Effects 仅在使用这些编辑时显示，并提供 Move to Border。

![同一照片的边框配方](docs/images/borders.jpg)

### 与真实胶片照片对照验证

`research/film-references/` 记录 Wikimedia Commons 上 477 张页面注明胶片的照片，每种 8–20 张，许可证为 CC0、CC BY 或 CC BY-SA；仅作参考，不随应用发布或提交。`redlamp recipe film --validate` 在开发数据集上渲染外观，`research/film-references/analyse.py` 在 OKLab 中比较对比、饱和度，以及植被、天空、皮肤、近中性阴影/高光的颜色。

两组照片场景不同，因此有意义的是相对比较：
- **排序：** 模拟中各种胶片的相对顺序是否与参考照片一致？
- **同场景比较：** 相比 Redlamp 对同一照片的默认渲染，各外观改变了什么？

检查发现并修复了一个明显错误：模拟反转片的饱和度曾低于默认渲染，而实拍中反转片最高。反转片很大一部分饱和度来自强烈层间效应，旧模型却与负片一样温和。按参考照片的相对排序加强后（反转片外观版本 2），相对默认渲染的饱和度变化为：

| 外观 | 饱和度变化 |
| --- | --- |
| Velvia 50 | +31% |
| Velvia 100 | +20% |
| Provia 100F | +10% |
| Ektachrome E100 | +10% |
| Kodachrome 64 | +7% |

彩色负片饱和度与默认值相差几个百分点，对比略柔，接近冲扫效果。参考照片的题材差异太大，难以给出更细结论：Pro 400H 多为婚礼，CineStill 多为夜街，Velvia 多为风景。

### 模拟有多准确？

- **颜色来自数据表。** 遵循各胶片曲线、感光度和染料，保持公开的对比与颗粒相对顺序。
- **扫描或印片校光决定其余表现。** 负片由灰阶校准的模拟冲扫扫描仪读取；Frontier / Noritsu 风格来自冲扫店对设备的描述，未对真实扫描仪实测。2383 印片像调色师一样部分校回中性。
- **部分数据来自拟合或存在不确定性。** Portra 160/400/800、Ektar、Gold、UltraMax、Superia、Pro 400H、Eterna Vivid 九种彩色负片未公开独立染料曲线，使用 Vision3 的曲线形状，拟合至共同匹配各胶片公开的中阶中性密度。Kodak 2383 感光度重新描绘，两种 2383 外观已到版本 2。Kodachrome 64、Eterna Vivid 来自 Internet Archive 保存的厂商网页；Ilford 只公开相对刻度，由模型灰平衡补偿。
- **CineStill 按无防光晕层建模，** 与其销售描述一致。柯达当前 Vision3 数据表描述防光晕底涂取代旧 rem-jet 背层，但尚无文件明确现有 CineStill 究竟使用哪种。
- **颗粒遵循胶片尺度**（处理版本 2，TON-19），按画幅尺寸确定，任意相机分辨率下观感一致，在较暗中间调和阴影最强。适应窗口预览显示的就是导出颗粒效果。

Kodak、Portra、Ektar、Gold、Vision3、Tri-X、Fujifilm、Superia、Provia、Velvia、Ilford、HP5、Multigrade、CineStill 均为各自所有者的商标。Redlamp 与这些厂商无关联，外观依据公开技术数据构建。

**重新生成：** `redlamp recipe film --all --install --readme` 根据数据表构建全部外观，安装应用内置的外观表，并重生成本页图标和图片。内置外观按版本管理，发布后不再修改；若数据表或模型在同一版本下生成不同外观，测试会失败。

<a id="screenshots"></a>

## 截图

**命令面板（⌘K）。** 一次搜索所有动作（附快捷键）、显影滑块（附数值），以及白平衡、处理方式、基础外观、配方、前后对比、快照和历史选择器。

![在 Sony α7R V RAW 上搜索 white 的命令面板，显示选择器、滑块和动作快捷键](docs/images/hero-palette.png)

**键盘调整。** 在滑块上按回车缩为照片上的滑块条：左右步进，Shift ×10、Option 微调，上下换滑块，也可输入数值或 `x+0.3`；连续按键只记一步历史。

![曝光 +0.85 的键盘滑块条与操作提示](docs/images/hero-slider.png)

**红色叠加的主体蒙版。** Apple Vision 在本机生成，无需下载，独立设置曝光和清晰度；Masks 面板列出可相加、相减、相交的组件。

![红色主体蒙版选中舞者，右侧增加局部曝光和清晰度](docs/images/hero-masks.png)

**Sony A7 III ARW 上的蒙版。** 线性渐变压暗并冷化天空，羽化径向渐变暖化并提亮树木，红色叠加显示所选蒙版覆盖。

![蒙版](docs/images/masking.png)

**Canon EOS R6 CR3 上的颜色分级。** 用三向色轮为阴影与高光分离色调。

![颜色分级](docs/images/color-grading.png)

**Fujifilm X-T3 RAF 上的相机配方。** Chrome Street 根据富士风格配方卡构建，使用实测 Chrome 基础外观。左栏 Base Looks 在 Recipes 之上，配方的色调、Color Chrome、颗粒像其他编辑一样进入 Basic / Effects。

![相机配方](docs/images/recipes.png)

**Sony A7 III ARW 的黑白。** Selenium 配方加暗角与颗粒，每一步记入 History。

![黑白](docs/images/black-and-white.png)

**Canon EOS R6 CR3 的 1:1 细节。** 降噪按照片实测噪声缩放，锐化在降噪副本上测细节，避免增强颗粒。

![1:1 细节](docs/images/detail.png)

**Nikon Z 6 NEF 的并排前后对比。** 曝光、高光、阴影、去朦胧、清晰度、自然饱和度；原图渲染一次后缓存。

![前后对比](docs/images/before-after.png)

**Fujifilm X-T3 X-Trans RAF 的 1:1 视图。** 全分辨率画面约 13 ms 渲染，混色器显示 HSL 模式。

![X-Trans 100% 视图](docs/images/zoom-xtrans.png)

**iPhone 12 Pro ProRAW（线性 DNG）。** 竖向照片，高光恢复，并在混色器调整蓝色。

![ProRAW](docs/images/proraw.png)

<a id="the-recipe-lab"></a>

### 配方实验室（Recipe Lab）

Recipe Lab 位于[组件测试应用](#component-harness)，在 40 张 CC0 外观开发照片上渲染所有配方、基础外观和导入 LUT。

**图库与分割对比。** 按种类、分组、标签和检查结果筛选当前照片上的所有缩略图；右侧以可拖动分割线对比选中配方 Chrome Street 与原图。

![Recipe Lab 图库与分割比较](docs/images/lab-gallery.png)

**同一配方遍历数据集。** 同时查看 Gritty Street 在风景、动物、夜街、植被、室内的效果，发现只适合单一题材的外观。

![同一配方应用于整个开发数据集](docs/images/lab-across-set.png)

**A/B 对比。** 在同一照片上比较 Chrome Street 与 Bright Slide 两种相机配方。

![两个配方并排比较](docs/images/lab-side-by-side.png)

**检查。** 列出设置及键名、原始相机配方卡、基础外观表统计与检查结果。

![检查配方](docs/images/lab-inspect.png)

**Agent 工作室记录。** 展示简报、公有领域参考及候选的来源关系、检查、参考距离；候选可全尺寸比较，配对与最终选择用于评论 agent 的评估。

![Recipe Lab 的 Agent 工作室记录](docs/images/lab-runs.png)

<sub>页首主图与前三张截图来自上游作者的照片，由 `scripts/capture-hero.sh` 在默认 Neutral 主题截取。其他示例来自 [raw.pixls.us](https://raw.pixls.us) 的 CC0 文件，简报参考来自 Wikimedia Commons 的公有领域/CC0 照片。通过 `mise run screenshots` 生成这些截图。</sub>

<a id="roadmap"></a>

## 路线图

Mac 优先：阶段 1–4 在 macOS 构建编辑器与引擎，核心功能完成后在阶段 5 扩展到 iPad / iPhone。引擎始终平台无关，移植只需新界面。各 Lightroom 功能的已完成、进行中、计划或不纳入状态见[功能对比](docs/lightroom-comparison.md)，也可在 [redlamp.app/compare](https://redlamp.app/compare) 查看；[Lightroom 功能清单](docs/lightroom-feature-inventory.md)提供详细参考。

每项通过注释关联[追踪表](docs/research/research-tracker.md)，`scripts/roadmap-sync.py` 据此同步英文路线图的勾选状态。以下勾选保留英文原文状态；部分大项虽然已有可用部分，仍因未全部完成而保持未勾选。

### 阶段 0：基础设施（大部分完成）
- [x] mise / Tuist 工作区、强制模块边界与引擎纯净性检查
- [x] 固定版本、静态 XCFramework 形式的 LibRaw（macOS、iOS、模拟器，仅 arm64）
- [x] 引擎 API 契约、无界面 CLI、单元与引擎冒烟测试
- [x] Lightroom 功能清单
- [x] GitHub Actions CI：纯净性、SwiftFormat、构建、测试，缓存 LibRaw 与样本
- [x] 基准测试工具与[性能历史](https://redlamp.app/performance) <!-- internal -->
- [ ] 性能实验室：Apple Silicon CI 运行器及阻止合并的回归门禁，iPhone / iPad 档位随阶段 5 <!-- internal; tracker: ARC-06 -->
- [x] 通过按键、菜单、点击、拖动覆盖所有功能的端到端回归，检测崩溃、挂起、变慢并约束发布 <!-- internal; tracker: ARC-07, ARC-08 -->
- [x] 相机文件的 ΔE2000 黄金图像色彩回归，以及每个内置配方版本的参考渲染
- [ ] 书面独立实现政策与 CI 许可证审计门禁 <!-- internal -->

### 阶段 1：初始可用（已完成）
- [x] RAW 核心管线、融合显影内核、缓存金字塔、最新请求优先渲染
- [x] macOS 显影工作区、Basic、直方图、前后对比、sidecar、撤销、导出
- [x] 图层与蒙版引擎、线性/径向渐变、局部调整、蒙版面板
- [x] 沙盒 XPC 解码服务
- [x] 优先队列、分块取消与温度感知的渲染调度
- [x] 支持 iCloud Drive 的协调 sidecar 读写

### 阶段 2：显影功能对齐（进行中）
- [x] 全局与蒙版纹理、清晰度、去朦胧，以及蒙版内摩尔纹和去边 <!-- tracker: MSK-03, TON-27 -->
- [x] Lightroom 式设置清单、对胶片条选择同步及自动同步 <!-- tracker: EDT-08, EDT-17, EDT-18, EDT-19, EDT-20 -->
- [x] 细节面板：按照片噪声缩放的降噪、噪声感知锐化和 Lightroom 式控制 <!-- tracker: DN-02, SHP-01 -->
- [x] Menon Bayer 去马赛克、平坦噪声区域双遍处理、热像素修复、保留过曝天空颜色的高光重建 <!-- tracker: CAM-05, CAM-06, CAM-08, CAM-31 -->
- [x] **配方：**统一预设/配置文件/LUT 格式、基础外观表、相机配方卡、`.cube` / `.3dl` / HaldCLUT 导入（含 S-Log3、LogC3、V-Log、Apple Log），39 个内置配方及 Recipe Lab <!-- tracker: EDT-07, TON-11, TON-28 -->
- [x] 前后对比布局、主题与设置窗口
- [x] **导出对话框：**JPEG、HEIC、AVIF、PNG、TIFF，大小限制、8/10/16 位、sRGB / Display P3、缩放、元数据、预设、重复上次导出，先全尺寸显影后缩小 <!-- tracker: EDT-15, EDT-13 -->
- [x] **命令面板（⌘K）：**键盘访问全部动作、显影滑块和选择器，键盘滑块条 <!-- tracker: UX-07 -->
- [x] **文件夹：**记住树状目录与计数，胶片条随磁盘变化并适配大量照片 <!-- tracker: UX-08 -->
- [x] 类似 Lightroom 虚拟副本的照片版本，保存在同一个 sidecar <!-- tracker: EDT-09 -->
- [x] 识别边缘的高光/阴影和边缘细化的去朦胧 <!-- tracker: TON-05, TON-27 -->
- [x] 色调曲线的红、绿、蓝独立通道曲线 <!-- tracker: TON-40 -->
- [x] **配方胶片效果：**红色光晕、柔光/漫射、随密度与输出尺寸变化的颗粒，以及漏光、灰尘、划痕、旧式边框和相应 Mood 配方 <!-- tracker: TON-17, TON-18, TON-19, TON-25 -->
- [x] **胶片模拟：**厂商数据表物理建模的 30 种胶片、36 种外观，含增感、过曝、跳漂、交叉冲洗，Film Looks 窗口及面板胶片图标 <!-- tracker: TON-26 -->
- [x] DNG 双光源颜色、内嵌 HueSatMap，以及作为基础外观的配置文件外观 <!-- tracker: CAM-04 -->
- [ ] 读取已安装或自行选择的 Adobe Standard、Camera Matching、Adobe Color 等配置文件及其 Amount，仅在本机使用；缺少时用 Redlamp 同名外观替代 <!-- tracker: TON-51, TON-52 -->
- [x] 校准面板：阴影色调、RGB 原色色相/饱和度、处理版本；仅在主动选择时升级渲染
- [x] 从镜头配置或照片边缘消除色差，以及 Lightroom 式紫/绿去边数量与色相 <!-- tracker: LNS-09 -->
- [x] DNG、Sony、Fujifilm RAW 内嵌镜头校正及手动畸变/暗角，共用几何映射
- [x] 读取 Redlamp Lens Profiles 文件夹中的 Adobe LCP，并在面板显示名称 <!-- tracker: LNS-04, LNS-11 -->
- [x] 原位读取 Lightroom / Camera Raw 的镜头配置，适配覆盖传感器范围的其他机身配置，提供 Setup / Make / Model / Profile 手选菜单 <!-- tracker: LNS-14, LNS-15, LNS-16 -->
- [x] **裁剪与拉直：**比例预设/锁定、构图叠加、角度与拉直、限制到图像、旋转翻转、手动变换，共用蒙版跟随的几何映射 <!-- tracker: LNS-06 -->
- [x] 裁剪自定义比例、横竖切换按钮，以及在裁剪框外拖动旋转 <!-- tracker: LNS-12, LNS-13 -->
- [x] Upright 自动、水平、垂直、完整、引导校正；根据线段检测，仅在边缘一致时应用，风景/静物最多调平，Auto 部分保留强透视 <!-- tracker: LNS-07 -->
- [x] 画笔、颜色范围、明亮度范围与 Vision AI 主体/天空/背景/人物蒙版 <!-- tracker: MSK-05, MSK-08, MSK-16 -->
- [x] 逐设置导入 Lightroom XMP 预设并提供报告
- [ ] **RAW 传统降噪：**按机型/ISO 建模，在去马赛克前清理马赛克数据并保持深阴影真实 <!-- tracker: DN-01, DN-05, DN-10, DN-12, DN-13 -->
- [x] 改进 X-Trans 去马赛克（Markesteijn） <!-- tracker: CAM-07 -->
- [x] **相机测试平台：**本机比较 RAW 与机内 JPEG，只上传测量，为相机页面积累证据 <!-- tracker: CAM-14, CAM-15, CAM-16, CAM-17 -->
- [x] 通过 Redlamp 的 LibRaw 分支支持 Nikon HE NEF、Sony A7 V 等新机型 <!-- tracker: CAM-12, CAM-13, CAM-30 -->
- [ ] ICC 输入配置文件 <!-- tracker: TON-10 -->
- [x] **Point Color：**全局与局部点颜色，以及 Capture One 式均匀化肤色 <!-- tracker: TON-29 -->
- [ ] lensfun 数据库镜头校正（等待法律意见） <!-- tracker: LNS-03 -->
- [ ] 对照 Lightroom 渲染拟合滑块响应曲线 <!-- tracker: EDT-11 -->
- [ ] 照片图库集成与照片编辑扩展 <!-- tracker: EXT-04 -->
- [x] 各工具统一缩放/平移，画笔可通过键盘和指针调尺寸并显示变化 <!-- tracker: UX-15 -->
- [x] 胶片条自动隐藏或通过图钉/设置常驻，照片适应上方空间 <!-- tracker: UX-19, UX-43 -->
- [x] 胶片条滚动条、可调缩略图、Home / End 首尾跳转、可选信息行 <!-- tracker: UX-42 -->
- [x] 统一外观位置：每种胶片仅列一次并附图标，保持 Base Look 菜单简短 <!-- tracker: UX-45 -->
- [x] Recipes 之前的 Base Looks 可统一搜索外观/胶片/LUT；配方作为预设，自有配方和导入外观可在 Finder 显示或移至废纸篓，支持隐藏内置分组 <!-- tracker: UX-54, UX-55 -->
- [x] 直方图下方显示指针位置的 RGB 百分比或 L\*a\*b\* <!-- tracker: UX-32 -->
- [ ] 在显影右栏和图库 Photo 面板显示镜头、曝光、ISO 等相机设置 <!-- tracker: UX-58 -->
- [x] 面板开关，所有可量化控件均有可输入（支持算式）或拖动的数值 <!-- tracker: UX-30, UX-01, UX-28, UX-29 -->
- [x] 传感器剪切标记与色彩评估视图 <!-- tracker: UX-05 -->
- [x] 首次欢迎、更新要点、无需 GitHub 账户的应用内反馈，以及下次启动时提供崩溃/挂起报告 <!-- tracker: UX-09, UX-10, UX-11, UX-14 -->
- [x] 蒙版/组件排序、全部叠加模式与不透明度 <!-- tracker: MSK-21 -->
- [x] 蒙版染色色块 <!-- tracker: MSK-23 -->
- [x] 局部白色/黑色色阶作为真实端点 <!-- tracker: MSK-24 -->
- [x] 蒙版 Detail 保留纹理/平坦区域，支持在其他蒙版内重用 <!-- tracker: MSK-04, MSK-06 -->
- [ ] **可靠蒙版边缘：**只调整边缘像素中天空/主体自身颜色，避免细枝与头发亮边；逐像素细化天空、主体、人物，并结合 ViTMatte 发丝，适应雾、逆光和散发 <!-- tracker: MSK-27, MSK-28, MSK-29, MSK-31, MSK-32 -->

### 阶段 3：专业蒙版、修复、AI 降噪、焦点堆栈与外观（进行中）
- [x] SAM 类物体/面部蒙版、深度范围、边缘细化、蒙版预设、粘贴时重算 AI 蒙版 <!-- tracker: MSK-10, MSK-14, MSK-17 -->
- [x] 批量更新 AI 蒙版 <!-- tracker: EDT-17 -->
- [x] 自动寻找来源的修复/仿制点及画笔笔画 <!-- tracker: RM-01 -->
- [x] 内容识别移除，点击去除人物/物体/按名称找到的对象及其投影和反射 <!-- tracker: RM-07, RM-08, RM-13 -->
- [x] 框选或涂画移除物体 <!-- tracker: RM-19 -->
- [x] 单张与整组拍摄除尘及污点可视化 <!-- tracker: RM-02 -->
- [x] **焦点堆栈：**胶片条检测、呼吸效应对齐、Auto/Smooth/Detail 深度融合、修饰画笔、RAW 式显影结果
- [x] `redlamp-profiler` 以相机 JPEG 黑盒测量拟合外观，已提供四种实测外观
- [x] 设备端生成式填充，用于内容识别不适合的大区域 <!-- tracker: RM-10 -->
- [ ] **可靠生成式移除：**大面积填充与原图同样清晰，水面/建筑干净，以及玻璃后拍摄照片的 Remove Reflections <!-- tracker: RM-20, RM-21, RM-22 -->
- [ ] 以有权使用的数据训练风景和身体部位蒙版模型 <!-- tracker: MSK-13 -->
- [x] AI 蒙版逐像素边缘求解、低分辨率蒙版全尺寸细化、Feather / Edge <!-- tracker: MSK-07, MSK-18, MSK-26 -->
- [x] 框选或涂画物体 <!-- tracker: MSK-19 -->
- [x] 蒙版内曲线 <!-- tracker: MSK-20 -->
- [x] 雪地及自适应风景预设 <!-- tracker: MSK-22 -->
- [x] 重设计蒙版面板：统一选择器、可见操作、悬停预览、整体反转、单独显示、人物/风景选择器、批量预设 <!-- tracker: UX-20, UX-21, UX-22, UX-23, UX-24, UX-25, UX-26 -->
- [x] 局部效果菜单：Dodge、Burn、Smooth Skin、Whiten Teeth 等，支持从蒙版自存 <!-- tracker: UX-27 -->
- [ ] **AI 降噪：**直接处理 RAW 的设备端模型、快速 1:1 预览、非破坏结果，目标达到或超过商用降噪器 <!-- tracker: DN-06, DN-07, DN-08, DN-17 -->
- [ ] 堆栈对齐前镜头校正、光晕、厂商包围对焦标签、输出 DNG <!-- tracker: FS-01, FS-02, FS-03 -->
- [x] 处理版本 16 起应用 Panasonic / OM System RAW 内嵌畸变校正 <!-- tracker: LNS-02 -->
- [ ] Panasonic / OM System RAW 内嵌色差和暗角，以及富士 1.25× 裁剪模式 <!-- tracker: LNS-18 -->
- [ ] 其余相机胶片模拟（Eterna、Classic Negative、Nostalgic Negative、Pro Neg、Acros、Reala Ace）需更多 RAW/JPEG 对；目前可从富士下载十种官方 LUT 一步导入用于配方卡，并在 Settings 主动启用实验性相机处理模型，覆盖二十种模拟及高光/阴影、Color、D-Range <!-- tracker: TON-14, TON-20, TON-35, TON-43, TON-44, TON-45, TON-49, TON-50 -->
- [x] **照片外围边框：**Instagram / Stories / 纸张画布、卡纸、胶片/拍立得框、独立 Borders 配方及导出时添加/移除 <!-- tracker: TON-53, TON-54, EDT-35 -->
- [ ] **实物胶片：**胶片与数码并拍色卡、扫描后用拟合器校准，逐种匹配光晕/柔光/颗粒 <!-- tracker: TON-21 -->
- [ ] **扩大 Agent 配方工作室：**评论 agent 与约 200 组人类配对判断一致后，大规模按简报开发配方 <!-- internal -->
- [x] 以自行测量的 576 机型表匹配 RAW 初始亮度与机内 JPEG，不使用 Adobe 数据 <!-- tracker: CAM-29 -->
- [ ] **翻拍工作：**无色调曲线/外观的场景参照渲染，按机型测光校准曝光档位，在照片固定读数点，导出 Adobe RGB、ProPhoto、eciRGB v2 <!-- tracker: TON-39, CAM-28, UX-40, EDT-26 -->
- [ ] **大规模测量其他应用滤镜：**用 iPhone Redlamp Bench 获取参考，在 Recipe Lab 拟合并排序候选 <!-- internal; tracker: TON-36, TON-37, TON-38 -->

### 阶段 4：1.0（进行中）
- [ ] **迁移 Lightroom 编辑：**从 XMP 或 Classic 目录库一次转换显影设置并报告，覆盖早期处理版本，虚拟副本转为版本 <!-- tracker: EDT-12, EDT-23, EDT-31 -->
- [ ] HDR / EDR 编辑与导出 <!-- tracker: TON-42 -->
- [x] 批量导出 <!-- tracker: EDT-16 -->
- [x] JPEG XL 有损/无损导出 <!-- tracker: EDT-30 -->
- [x] 导出文件内嵌编辑 <!-- tracker: EDT-14 -->
- [ ] 导出水印：文字或标志、拍摄日期等，可设位置、大小、不透明度、横竖排 <!-- tracker: EDT-25 -->
- [ ] Share…：按预设导出选择，再交给 macOS 共享菜单中的邮件、信息、AirDrop 等 <!-- tracker: EDT-36 -->
- [ ] **AI 辅助焦点堆栈：**学习式融合和光晕抑制、遮挡与运动处理、较少帧或手持合成 <!-- tracker: FS-14 -->
- [ ] **AI 超分辨率（2× / 4×）：**忠实放大，不虚构细节 <!-- tracker: SR-01, SR-02 -->
- [ ] **百万张图库：**本地索引跟踪磁盘，保留缩略图/预览以浏览慢速、网络、离线盘；编辑与元数据在照片旁或本机存储，可迁移，多台 Mac 可共享文件夹 <!-- tracker: LIB-05, LIB-07, LIB-08, LIB-09, LIB-10, LIB-11, LIB-37 -->
- [ ] 通过 Tailscale 等私有网络远程编辑家中磁盘上的照片，先研究 <!-- tracker: LIB-47 -->
- [ ] **同窗图库/显影：**按键或点击切换，保留选择、来源、胶片条，第二屏支持独立窗口 <!-- tracker: LIB-13, LIB-20 -->
- [ ] **搜索筛选：**边输入边出结果，共用查询语言及条件计数，长曝光/全景/全开光圈/长焦/超广角等特征，无结果时提示阻碍条件或近似拼写 <!-- tracker: LIB-06, LIB-12, LIB-18, LIB-19 -->
- [ ] **网格与选片：**方向键流畅浏览、拍摄时刻/日期/相机/镜头分组、Compare/Survey、剪切/RAW 直方图/峰值对焦、编辑缩略图、可撤销的批量评分/旗标/颜色/标记 <!-- tracker: LIB-14, LIB-15, LIB-16, LIB-17, LIB-38, LIB-41 -->
- [ ] **连拍清晰度：**按相机焦点推荐最清晰帧，由用户接受 <!-- tracker: LIB-42 -->
- [x] **自定义快捷键：**任意动作绑定，支持 Lightroom Classic、Photo Mechanic、Bridge 键位 <!-- tracker: LIB-36 -->
- [ ] **关键词、元数据、收藏集：**关键词集/画笔、IPTC、预设、拍摄时间修正、目标/智能收藏集与规则编辑器，随照片保存并进入导出；读取其他应用 XMP，设置开启后写入 <!-- tracker: LIB-21, LIB-22, LIB-23, LIB-24 -->
- [x] **图库版本：**同一文件的各版本独立显示、评分、标签和收藏，类似 Classic 虚拟副本 <!-- tracker: LIB-48 -->
- [ ] **磁盘文件：**模板、批量重命名、可撤销/中断的移动复制与建目录、移至废纸篓、带备份的卡导入、堆叠、重复/损坏/错名/配对健康检查、缺失文件定位或移除 <!-- tracker: LIB-25, LIB-26, LIB-27, LIB-28, LIB-39, LIB-40, LIB-46 -->
- [ ] **Lightroom 迁移：**Classic 评分、关键词、收藏集及进度窗口，其他应用图库 <!-- tracker: LIB-29, LIB-30, LIB-52, LIB-53 -->
- [ ] **Apple 照片迁移：**复制所选相簿及个人收藏/日期/原名，macOS 27 上带评分/说明/关键词，相簿转收藏集，已编辑照片与编辑版本堆叠，提示或自动导入相簿新增照片 <!-- tracker: LIB-54, LIB-55 -->
- [ ] **不复制的 Apple 照片：**相簿与目录并列，原片留在照片图库，查看/编辑/导出时才从 iCloud 下载 <!-- tracker: LIB-57, LIB-58, LIB-59, LIB-60, LIB-61, LIB-62, LIB-63, LIB-64, LIB-65 -->
- [ ] 图库研究：模拟旋转/网络磁盘、最多 200 万张压力测试、性能预算回归门禁 <!-- internal; tracker: LIB-01, LIB-02, LIB-03, LIB-04 -->
- [ ] 启用 Mac App Store 要求的 App Sandbox，仅访问用户授予的文件 <!-- internal; tracker: ARC-17 -->
- [ ] 无障碍、可用性测试和 Mac App Store 发布 <!-- internal; tracker: ARC-22, ARC-23, ARC-24, ARC-25, ARC-26, ARC-27, UX-50, UX-51, UX-52 -->

### 阶段 5：iPad 与 iPhone
- [ ] 先研究手机编辑习惯，在 Mac 测试应用及 iPhone 验证概念，再实现 iPhone 设计 <!-- internal; tracker: MOB-01, MOB-02, MOB-03, MOB-04 -->
- [ ] 同一引擎的 iPad / iPhone 原生界面（紧凑布局、触控、Apple Pencil），进程内解码 <!-- tracker: MOB-05, MOB-07, MOB-08, MOB-09, MOB-10 -->
- [ ] 通过“文件”协调 sidecar 读写及设备间传递编辑 <!-- tracker: MOB-06 -->
- [ ] iPhone / iPad 内存预算下的大图分块导出 <!-- internal; tracker: ARC-05 -->
- [ ] iPhone / iPad AI 模型实机测量和对应性能实验室档位 <!-- internal; tracker: DN-04 -->
- [ ] iPad / iPhone App Store 发布 <!-- tracker: MOB-11 -->

### 更后续的计划
- CloudKit 同步与轻量 RAW 代理文件
- 全景与 HDR 合成 <!-- tracker: OTH-04 -->
- **图库 AI 与地图：**辅助选片、相似照片、关键词建议/文本搜索、自然语言搜索、人物、地图、跨拍摄跟踪传感器灰尘 <!-- tracker: OTH-02, LIB-31, LIB-32, LIB-33, LIB-34, LIB-35, LIB-43 -->
- **联机拍摄：**拍摄会话与后续拍摄设置、任意相机热文件夹；随后是 Canon/Nikon/Sony/Fujifilm 控制、Live View、无线，以及包围对焦直达堆栈，见[研究](docs/research/tethering-findings.md) <!-- tracker: TET-01, TET-02, TET-04, TET-06, TET-07, TET-08, TET-09, TET-11, TET-13, TET-14 -->
- 导入自有 `.dcp` 相机配置文件（2026 年 10 月暂缓）
- 根据研究增加镜头模糊、干扰移除、个性化自动设置 <!-- tracker: OTH-03, AUT-03, AUT-04 -->
- **云处理：**将 Mac 难以承担的生成式填充，随后蒙版/降噪交给自带密钥的服务商、第三方或 ComfyUI，见[暂停中的研究](docs/research/notes/INF-11-README.md) <!-- tracker: INF-11, INF-13, RM-17 -->

### 研究

[AI 与计算摄影研究简报](docs/research/ai-and-computational-photography-brief.md)覆盖降噪、放大、蒙版、移除、自动设置和焦点堆栈。首轮[研究结果](docs/research/ai-findings.md)给出各方向结论、候选模型/数据集许可证矩阵、引擎 AI 架构，以及 Core ML 和堆栈原型的实测（见 [`research/prototypes/`](research/prototypes/README.md)），并提出上述阶段的修改建议。

[darktable 研究](docs/research/darktable-findings.md)覆盖相机、色彩、模块、蒙版、预设、sidecar、镜头、性能和体验，分析 Redlamp 应采用、改进或略过的方案。[Topaz 类放大与锐化研究](docs/research/notes/H-topaz-upscale-sharpen.md)包括开放模型实测对比。[RapidRAW 研究](docs/research/rapidraw-findings.md)比较内置、个人 ComfyUI 和付费云 AI，导向局域网服务填充、AI-Free 模式及 8 GB Mac 的生成式移除。各建议的决策、阶段和状态均记录于[研究追踪表](docs/research/research-tracker.md)。

<a id="installation"></a>

## 安装

Redlamp 运行于 **macOS 26 或更新版本的 Apple Silicon Mac**。

### 下载简体中文版 DMG（推荐）

前往本仓库的 **[GitHub Releases](https://github.com/Moyuin-aka/redlamp-cn/releases/latest)** 下载最新的简体中文版 `.dmg` 安装包（基于 Release 构建，随上游版本持续跟进更新）：

1. 打开下载的 `.dmg`，将 `Redlamp.app` 拖入「应用程序（`/Applications`）」文件夹。
2. 由于本社区汉化构建采用本地 ad-hoc 签名（未经 Apple 公证），首次打开前请在终端执行以下命令解除 macOS 隔离属性：

```bash
xattr -cr /Applications/Redlamp.app
```

3. 启动 `Redlamp.app`。当 macOS 系统语言为简体中文时会自动显示中文界面；如需单独切换中文/英文，可在「系统设置 → 通用 → 语言与地区 → 应用程序」中为 Redlamp 指定 **简体中文** 或 **English**。

> **说明：** 中文版构建默认不启用上游 Sparkle 自动更新（避免被上游英文版覆盖）；后续有新版中文构建时，在本仓库 Releases 下载新 `.dmg` 覆盖安装即可。你的照片编辑全部保存在原片旁的 `.redlamp` 附属文件中，升级或卸载不会影响原片与编辑记录。

### 上游英文原版（Homebrew / 官方 Release）

如需安装上游作者官方签名公证的英文版，可前往上游[最新发布版](https://github.com/pdcgomes/redlamp/releases/latest)或通过 Homebrew 安装：

```bash
brew tap pdcgomes/redlamp https://github.com/pdcgomes/redlamp
brew install --cask pdcgomes/redlamp/redlamp
```

安装最新上游签名公证版到 `/Applications`，并将 [`redlamp` 命令行工具](#command-line-tool)加入 `PATH`。Tap 就是上游仓库，首次需显式 URL。Homebrew 7 起，非官方 tap 的 cask 需信任后加载，使用上述完整名称即表示信任；若以前添加过而无法加载，执行一次 `brew trust --cask pdcgomes/redlamp/redlamp`。

```bash
brew upgrade --cask redlamp          # update to the latest release
brew uninstall --cask redlamp        # remove the app and the CLI
brew uninstall --zap --cask redlamp  # also remove your recipes, looks and preferences
```

以上分别为更新、卸载应用与 CLI、以及连同个人配方/外观/偏好一起移除。照片编辑保存在原片旁的 sidecar，卸载不会触碰它们，见[编辑存储位置](#where-edits-are-stored)。

### 更新

从 0.2.0-prealpha 起，上游 Redlamp 无论通过何种方式安装，均用 [Sparkle](https://sparkle-project.org)自更新。第二次启动询问是否自动检查；**Redlamp › Check for Updates…**可手动检查，**Settings › About**可切换自动检查。0.1.0 / 0.1.1-prealpha 不支持自更新，需重新下载或运行 `brew upgrade --cask redlamp`。源码构建不检查更新。

更新后，新版本第一次启动会从 redlamp.app 获取 What's New，之后最多每天一次；请求不发送用户、Mac 或照片信息，下载完整列表后在本地按版本选择。Settings › About 可关闭；源码构建只从 Help 菜单显示。

### 从源码构建中文版

需要 **Xcode 26** 或更新版本及 [**mise**](https://mise.jdx.dev)。构建本简体中文版可克隆本仓库，若已在本仓库目录中则直接从 `mise install` 开始：

```bash
git clone https://github.com/Moyuin-aka/redlamp-cn.git && cd redlamp-cn
mise install                                   # Tuist, SwiftFormat, SwiftLint at pinned versions
mise run generate                              # builds vendored LibRaw, then generates Redlamp.xcworkspace
CONFIGURATION=Release mise run build           # the app
SCHEME=redlamp CONFIGURATION=Release mise run build   # the CLI
```

`mise install` 安装固定版本工具，`generate` 构建随仓库管理的 LibRaw 并生成工作区，后两行构建应用和 CLI。产物都在 `build/DerivedData/Build/Products/Release/`。将应用复制到 `/Applications`，将 CLI 链接到 `PATH` 中的目录；CLI 会加载旁边的框架，因此用符号链接，不直接复制可执行文件：

```bash
ditto build/DerivedData/Build/Products/Release/Redlamp.app /Applications/Redlamp.app
mkdir -p ~/.local/bin && ln -sf "$PWD/build/DerivedData/Build/Products/Release/redlamp" ~/.local/bin/redlamp
```

默认使用项目开发团队签名。要用自己的团队，将 `Tuist/ProjectDescriptionHelpers/Module.swift` 中的 `redlampDevelopmentTeam` 改为自己的 Team ID，再运行 `mise run generate`。

<a id="getting-started"></a>

## 开发入门

本节面向参与开发的读者；仅使用应用请看[安装](#installation)。

### 环境要求

- 运行 **macOS 26** 或更新版本的 Apple Silicon Mac。
- **Xcode 26** 或更新版本。
- [**mise**](https://mise.jdx.dev)，负责安装固定版本 Tuist、SwiftFormat、SwiftLint。

### 构建与运行

参与本 fork 开发时，请将下面的克隆地址替换为本 fork 的地址；已在本仓库中则直接从 `mise install` 开始。

```bash
git clone https://github.com/pdcgomes/redlamp.git && cd redlamp
mise install              # Tuist, SwiftFormat, SwiftLint at pinned versions
mise run generate         # builds vendored LibRaw, then generates Redlamp.xcworkspace
mise run fixtures         # optional: downloads CC0 sample raw files (about 1.4 GB) into tests/fixtures
mise run fixtures-shoots  # optional: about 800 MB more, for the dust evaluation
mise run run -- tests/fixtures/raw    # build and launch, opening a folder
```

样本下载可选：`fixtures` 约 1.4 GB，存入 `tests/fixtures`；除尘评估另需 `fixtures-shoots` 约 800 MB。也可直接 `mise run run`，再 **File → Open Folder…（⌘O）**或向窗口拖入文件夹/文件。文件夹加入 Folders，下次启动恢复上次的文件夹、收藏集或图库条目及照片。

<a id="command-line-tool"></a>

### 命令行工具

`redlamp` CLI 与应用使用相同的引擎 API，适合脚本、快速检查与复现渲染。

```bash
mise run render -- info ~/Pictures/DSC01234.ARW
mise run render -- render ~/Pictures/DSC01234.ARW -o out.jpg --size 2048 \
  --set exposure=0.5 --set shadows=30 --wb auto --base-look vivid
```

`redlamp export <photos or folders…> --to <folder>` 逐张批量导出，读取各自 sidecar，没有编辑则按拍摄时设置导出；文件夹按名称顺序处理。`--name` 接受重命名模板，默认 `{name}-redlamp`，`"Trip {sequence:2}"` 得到 Trip 01、Trip 02；`--text` / `--start` 设置模板文本和起始序号，`--existing number|overwrite|skip` 决定同名导出的处理，绝不覆盖照片。格式、质量、文件大小上限、TIFF 压缩、尺寸、位深、色彩空间、元数据均可设置，见 `redlamp export --help`。逐项打印输出与失败原因，失败后继续；任一照片未导出则退出码为 1。

`redlamp stack <frames or folder> -o out.jpg [--strategy auto|smooth|detail] [--depth depth.png]` 合成焦点堆栈；`--save stack.redlampstack` 改为写堆栈文档，可由 `render` 或应用像照片一样打开；`--detect <folder>` 列出图库会推荐的堆栈。

`redlamp library photos` 与 **File › Add Albums from Apple Photos…**一致，只读照片图库，首次请求 macOS 授权。`--keep` 将 `--album` 指定相簿保留在 Photos，不复制；`--list` 列出已保留相簿及索引照片，`--originals` 显示从 iCloud 下载的原片占用，`--evict` 清缓存。`--albums` 列出相簿、文件夹、智能/共享相簿及估计数量、ID。`--census` 只报告 `--album` 会导入什么，不写入；相簿可按标题、`Trips/Lisbon` 等路径或 ID 指定，重复以选择多个，文件夹代表其下相簿，不指定则选择所有普通相簿。`--apply --destination <folder>` 按 `--folders` / `--names` 导入（`--folders {album}` 按照片第一个相簿建目录），`--undo` 撤回上次导入并将副本移入废纸篓。`--include-hidden` 包含隐藏照片，`--index` 指定图库，`--simulated <manifest>` 用模拟图库，`--json` 输出 JSON，见 `redlamp library photos --help`。

`redlamp recipe …` 提供列出、检查、渲染、接触印样、`.cube` / `.3dl` / HaldCLUT 导入（相机 Log 用 `--space`）、导出、风格指纹与拟合、黄金参考及内置外观重建。`redlamp mcp` 以 MCP 服务向 agent 提供引擎与配方库，见[外观开发](docs/recipes/look-development.md)和 [Agent 工作室](docs/recipes/agent-studio.md)。

`redlamp camera-bench <raws or folders…>` 检查解码并比较默认渲染与机内 JPEG，每种相机模式最多选八张（`--all` 全部），输出与应用相同的报告（`-o`）及并排图片（`--pairs`）。`scripts/camera-bench-seed.py` 从 raw.pixls.us 为未验证机型各取一张 CC0 文件测试，`scripts/camera-bench.py` 将报告生成相机页面证据，见[说明](docs/camera-bench.md)。

`redlamp noise calibrate <frames…>` 根据每个 ISO 的多亮度成对平场及偏置帧拟合噪声模型，`redlamp noise check <photos…>` 显示每张照片使用文件噪声、相机模型还是实测值。模型随应用存于 `packages/RedlampServices/Resources/NoiseProfiles`。

### 开发任务

| 任务 | 作用 |
| --- | --- |
| `mise run setup` | 每次克隆执行一次，启用 git hooks：提交前 SwiftFormat 检查已暂存 Swift，向 main 推送前运行门禁 |
| `mise run generate` (`g`) | 构建 LibRaw 并生成 Xcode 工作区 |
| `mise run build` (`b`) | 构建 macOS 应用 |
| `mise run run` (`r`) | 构建并启动，`--` 后可传文件夹 |
| `mise run test` (`t`) | 引擎纯净性门禁、全部单元与引擎测试 |
| `mise run gate` | 推送门禁：在主检出旁独立 worktree 中检查已提交内容，默认 HEAD，也可 `-- <commit>`。运行 CI 快检，代码变化另跑 SwiftFormat、全构建和参考测试（黄金图像、处理版本、报告、sidecar schema、场景覆盖），通常数分钟；仅文档、网站、视频、研究或工具则数秒。失败阻止推送，已通过内容不重复检查。`-- --suite` 跑完整套件，`-- --full` 加 CI Release 构建 |
| `mise run e2e` (`e`) | 默认 smoke 回归；可用 `-- --tier full`、`release`、`performance`、`soak`，见[回归套件](#regression-suite) |
| `mise run lint` (`l`) | 纯净性、焦点环、SwiftFormat lint、SwiftLint |
| `mise run vendor` (`v`) | 构建固定版本与 SHA 记录在 `config/vendored-libs.json` 的 C/C++ 库 |
| `mise run fixtures` | 下载 CC0 RAW：开发样本至 `tests/fixtures/raw`，相机覆盖样本至 `tests/fixtures/cameras`，校验清单为 `tests/decode/samples.json` |
| `mise run lookdev` | 下载并校验 40 张 CC0 外观开发照片至 `build/look-dev` |
| `mise run profile-data` | 下载拟合用 CC0 富士 RAW / 机内 JPEG 对 |
| `mise run render` | 构建运行 CLI |
| `mise run screenshots` | 在临时样本副本上重生成应用/测试应用截图，需要屏幕录制权限、样本及外观开发集 |
| `scripts/capture-hero.sh <folder>` | 从自有照片以 Neutral 主题生成 README 和官网主图 `docs/images/hero*.png`，经 `scripts/capture-promo.sh`，其头部说明 `promo.txt`，需要屏幕录制权限和 Debug 构建 |
| `mise run harness` (`h`) | 构建启动组件测试应用 |
| `mise run release` | 在干净 worktree 构建 `origin/main`，必要时升补丁版本，签名、公证、发布 GitHub release 及更新源；`DRY_RUN=1` 不推送、签名后停止发布流程，配合 `REF=<commit>` 可构建指定提交，见[发布](#releasing) |
| `mise run notarize -- <path>` | 公证已签名 `.app` / `.dmg` / `.zip`，附加票据并用 Gatekeeper 检查 |
| `scripts/test-update.sh [--auto]` | 从本机 127.0.0.1 更新源测试旧副本经 Sparkle 升级到演练构建，见[发布](#releasing) |
| `scripts/perf-sweep.sh [Debug\|Release] [parameter] [script]` | 默认全开面板（`select=3,panel=all`），拖滑块 3 秒，报告主线程、请求到画面耗时和 CPU；`REPORT_DIR` 指定报告目录，`IDLE=<seconds>` 追加空闲 CPU/唤醒/内存测量，`PROFILE=1` 加主线程采样，`PANELS=swiftui` 测原面板 |
| `scripts/perf-card.py [--apply\|--check]` | 从 `docs/performance/history.jsonl` 重绘 `docs/images/performance-card*.svg`；添加性能记录时自动调用 |
| `scripts/make-folder-fixture.sh <folder> [folders] [per-folder]` | 用一个 RAW 的 APFS 克隆建立目录树，默认 500 × 100 张，无需为副本另占数据空间；目录以 `.noindex` 结尾可避免 Spotlight 索引 |
| `--folders-perf <folder> [--folders-perf-warm N] [--folders-perf-quit]`（开发构建） | 独立编辑器测目录列举、缩略图、预热、磁盘缓存、滚动主线程、核心和内存，写 `/tmp/redlamp-perf.txt`，或 `--perf-report <directory>` 下 `perf.txt` |
| `scripts/photos-census-kit.sh [--app <Redlamp.app>]` | 为有照片图库的 Mac 打包 LIB-57 调研工具：独立 bundle ID 开发构建，以 `--photos-census <step>` 测优化 Mac 存储情况下 PhotoKit 行为，附 `run.sh`（measure、recovered、offline、一周后 week），zip 可 AirDrop；`read <census.json>` 检查无名称信息后输出 |
| `scripts/harness-capture.sh <scene> <png> [mode]` | 截组件场景；side 模式可用 `swift scripts/parity-diff.swift <png>` 打分，`scripts/parity-rows.swift` 逐行比较 |

<a id="regression-suite"></a>

### 回归套件

`mise run e2e` 通过按键、菜单、点击和拖动操作真实应用，检查功能是否缺失、未接通、行为错误、崩溃、主线程停顿或变慢。像素是否正确由引擎和黄金参考测试负责，本套件验证功能真实可用，见[设计](docs/plans/2026-10-05-regression-suite-design.md)。

- **运行方式：** `scripts/e2e.py` 将 `packages/RedlampAutomation` 驱动编入仅 Debug/性能分析构建的副本，bundle ID 为 `app.redlamp.mac.e2e`。使用独立 `CFFIXED_USER_HOME`、克隆样本与已下载模型，反馈及相机测试指向 127.0.0.1 桩服务，后台启动；除非传 `--focus`，不占用鼠标键盘，菜单展开时也会过滤用户输入。前后检查个人文件与偏好未改变。不同检出目录的测试轮流占用测试应用。驱动持续写 `events-*.jsonl`；监督器停止无进展启动、收集崩溃、在新应用重试失败场景一次（重试通过标为 flaky）。结果写入 `build/e2e/<commit>-<time>/report.md` / `report.json`，包含失败窗口截图及超过 2 秒的主线程停顿堆栈。
- **档位：** `smoke` 默认约 2–3 分钟，覆盖格式打开、所有动作的按键/菜单、显影滑块变化/重置、导出及重启恢复。`full` 开启 Metal 验证层跑所有场景。`soak` 默认 5 分钟，以固定种子随机走动作、滑块、蒙版、撤销，检查错误、历史一致性、编辑持久化与缓存稳定后内存，`--soak-seconds` 调时间，失败保存种子/步骤，`--replay <soak-steps.jsonl>` 重放。`performance` 在关闭验证层的优化测试构建测启动、打开、拖动、导出、命令面板、内存，对照 `tests/e2e/budgets.json`。仅负载平均值 ≤8 时评判预算；忙碌时最多等 15 分钟（`--quiet-wait`），再询问是否接受不判分结果，`--accept-busy` 自动接受；`--record` 以 `e2e` 来源记录性能历史。`release` 依次执行 full、soak、performance，见[发布](#releasing)。
- **选项：** `--scenario <id>` / `--step <name>` 跑局部，`--focus` 允许需要画布手势或菜单的步骤前置应用，`--app <path>` 复用构建，`--scenario diagnostics.identifiers` 列出屏幕标识。使用 `--focus` 时不要操作 Mac，点击其他应用会使步骤失败；锁屏时不启动。
- **覆盖契约：** `RedlampAutomationTests` 在单元测试和 CI 中要求每个动作、参数、左右面板、工具、蒙版种类、反馈功能都有场景，或在 `tests/e2e/exemptions.json` 有理由充分的豁免。无场景的新功能会使 PR 失败。已知失败见 `tests/e2e/known-issues.json`，报告会列出并标记恢复通过的项目。

<a id="releasing"></a>

### 发布版本

本节说明上游发布流程，需相应团队凭据。发布在钥匙串含 Developer ID Application 证书的 Mac 构建与公证。`mise.toml` 中 `REDLAMP_NOTARY_PROFILE` 指定 notarytool 配置，默认 `driftstation-notarize`，凭据属于团队 Apple ID 而非某个应用。没有配置时用[应用专用密码](https://support.apple.com/102654)创建；若使用其他名称，在 `.mise.local.toml` 覆盖：

```bash
xcrun notarytool store-credentials driftstation-notarize --apple-id <apple-id> --team-id 3JP75Z3F98
```

更新使用仅保存在发布 Mac 登录钥匙串的 EdDSA 密钥签名，安装副本通过 `apps/RedlampMac/Project.swift` 的 `SUPublicEDKey` 公钥验证。用 `mise run generate` 安装的 Sparkle `generate_keys` 创建一次，将备份存入密码管理器：

```bash
Tuist/.build/artifacts/sparkle/Sparkle/bin/generate_keys --account redlamp      # create it, or print its public half
Tuist/.build/artifacts/sparkle/Sparkle/bin/generate_keys --account redlamp -x redlamp-sparkle.key   # export a backup, then delete the file
```

第一行创建密钥或显示公钥，第二行导出备份，备份后删除该文件。其他 Mac 用 `-f` 导入。丢失密钥后须在下一版本附新公钥，Sparkle 只接受同一 Developer ID 团队签名应用中的更换。

版本遵循 semver，1.0 之前用 `-prealpha`、`-alpha`、`-beta` 后缀，如 `0.1.0-prealpha`；构建号为 main 提交数，单调增长。

发布时推送 main 后运行 `mise run release`。若 `Version.xcconfig` 版本已发布，任务自动升补丁版本、单独提交并推送 main，随后再次推送前先拉取。次/主版本需先自行改 `MARKETING_VERSION` 并推送。始终在干净 worktree 构建 `origin/main`，不带入未提交和未跟踪文件；构建应用和 CLI，将 CLI 放入 `Redlamp.app/Contents/Helpers`，签名所有内容（含 Sparkle 辅助程序），然后通过 `mise run notarize` 公证并附票据。

zip 去除构建产生的扩展属性，否则 Finder 解压后恢复这些属性会让 macOS 26 Gatekeeper 拒绝应用。`scripts/check-release-zip.sh` 检查无扩展属性，且普通 `unzip` 解出的应用签名和票据有效。更新和 Homebrew 使用 zip，官网下载提供磁盘映像，内含应用与 `/Applications` 链接。`scripts/release-dmg.sh` 复制到读写映像，清除 `com.apple.provenance` 等扩展属性，再压缩、签名、公证、附票据。背景由 `scripts/dmg/background.sh` 从 `background.html` 生成 `background.tiff`；布局由终端运行 `scripts/dmg/layout.sh`，经 Finder 排列后保留 `scripts/dmg/DS_Store`，供后续映像复用。`scripts/check-release-dmg.sh` 检查多余内容、窗口、扩展属性、签名和票据。两脚本需挂载映像，agent 沙盒拒绝时可通过 `SKIP_DMG="<why>"` 记录原因并跳过，下载按钮改为 zip。

任务打 `v<version>` 标签，发布 `Redlamp-<version>.zip`、`.dmg` 与 `appcast.xml`。安装副本从 `https://redlamp.app/appcast.xml` 获取重定向至最新 release 的更新源，源中没有新构建则发布失败。更新窗口与 GitHub release 使用同一说明：存在 `docs/releases/<version>.md` 时先列其要点，再列上次发布以来提交标题；超过 GitHub 的 125,000 字符上限时，以版本比较链接替代标题列表（如 0.3.0 的 1,020 次提交），由 `scripts/release-notes.sh` 处理，演练也运行。随后 Update cask 工作流更新 `Casks/redlamp.rb`，Homebrew 可升级，官网约一小时内指向新映像。

批准发布前，该提交必须在无未提交改动的发布检出中通过 `mise run e2e -- --tier release --focus`，允许必要场景前置，并保持 Mac 无人操作。`mise run release-checks` 先跑该回归再跑全部套件，优先使用构建 Mac（`scripts/build-mac.py`），取回报告到本机 `build/e2e`；构建 Mac 无响应才本机执行。发布任务不会自行跑完整套件，构建前查找当前提交（或仅版本号变化前一提交）的通过报告，没有则停止。`E2E_TIER` 可指定其他档位，如演练用 smoke。

签名后再黑盒检查：签名、不含自动化驱动代码、应用副本打开照片并正常退出且无崩溃、内置 CLI 渲染、Sparkle 更新旧副本（`scripts/test-update.sh --auto`）。失败阻止发布；`SKIP_E2E="<why>"` 带原因跳过报告要求及黑盒检查。演练完整走流程，缺报告时提示而非停止。

磁盘映像不能带 `com.apple.provenance`：由有此标记的二进制（如 Homebrew 的 mise）启动的进程会给新文件加标记，使从映像拖出的应用被 Gatekeeper 拒绝（#333）。任务发现写入仍带标记时拒绝生成映像，并打印用无属性的新副本替换 mise 二进制的命令；只删属性不够，Homebrew 每次更新后可能需重做。

main 之前测试发布或更新流程可用 `REF=HEAD DRY_RUN=1 mise run release` 构建最新本地提交，再用 `scripts/test-update.sh` 从 127.0.0.1 的独立 bundle ID 更新源升级旧副本；在打开的副本选择 Check for Updates…，或 `--auto` 让 Sparkle 在应用退出时安装。

<a id="component-harness"></a>

## 组件测试应用

`mise run harness` 打开 **Redlamp Harness**，像设计系统工作台一样隔离开发和审阅真实 UI。它链接真实框架、承载编辑器，将样本复制到临时目录，避免审阅写入原样本 sidecar。左侧按类别列场景，中间舞台可切面板底色、画布灰、黑色（右上），场景列表下可切主题、深浅外观和色调强度。

| 分区 | 场景 | 用途 |
| --- | --- | --- |
| Foundations | Tokens、Theme gallery | 颜色、SwiftUI / AppKit 并排字体、尺寸、全部主题 |
| Controls | Slider row、Panel chrome | 各组件关键状态及问题说明 |
| Panels | Basic、History、Folders | 连接真实编辑器；History 展示全部步骤、重开后的旧会话、正常/最窄宽度；Folders 用真实目录（`--folders-root`，默认样本）展示面板与胶片条 |
| Parity | Slider rows、Basic、Tone Curve、Histogram、Color Mixer、Color Grading、Detail、Effects、Lens Corrections、Transform、Calibration、Masks、Inspector column、Navigator、侧栏列表 | 同宽 SwiftUI 原版与 AppKit 版并排、差值混合（相同像素黑色）、洋葱皮或闪烁比较；检查器可调绘制常量并 Copy values |
| Performance | Basic panel drag | 各实现每秒 120 事件拖动，报告主线程占用 |
| Recipes | Recipe Lab | 开发数据集与检查图上的全部配方、基础外观和 LUT |
| Command Palette | Live、States | 真实编辑器上的命令面板、状态/按键日志、交互清单、照片/剪贴板/工具/透明度/主题/提示条件、时间控制与自动演示；States 展示静态状态 |
| Export | Live、States | 真实导出对话框输出到临时目录、重复上次导出；States 展示各种格式、尺寸模式和错误 |

![测试应用中的颜色、字体和尺寸](docs/images/harness-tokens.png)

![SwiftUI Basic 面板与 AppKit 版对比](docs/images/harness-parity.png)

AppKit 与 SwiftUI 的平均灰阶差为 0.05（Tone Curve）至 0.12（Basic），至少 99.97% 像素差异在 24 灰阶以内，其余来自滑块圆点抗锯齿。

**Recipe Lab**（[截图](#the-recipe-lab)）有四个标签页：

- **Compare：** 可拖分割线、前后、A/B、闪烁，或一个配方遍历数据集；双击比较图隐藏图库。
- **Inspect：** 设置与键名、相机卡、基础外观表统计、各检查测量。
- **Create：** 从真实显影面板（Edit in Develop 后 Capture）、相机卡或导入 `.cube` / `.3dl` / HaldCLUT 创建配方，相机 Log 可指定输入空间，保存到 My Recipes。
- **Runs：** 对照参考批准简报、比较候选、大图配对判断、选择最终结果或加入 My Recipes。

**启动选项：** `--scene <id>`、`--background panel|canvas|black`、`--parity-mode`、`--theme <id>`、`--appearance dark|light`、`--tint <0…1>`、`--stage-only`（无侧栏/检查器）、`--window <width>x<height>`（pt，有 Retina 屏时用 Retina）、`--history-height <points>`、`--folders-root <path>`。Lab 有 `--lab-tab`、`--lab-select <recipe id>`、`--lab-compare <recipe id>`、`--lab-mode split|beforeAfter|sideBySide|flicker|acrossSet`、`--lab-image <camera>`、`--lab-run <run>`、`--lab-hide-gallery`。`--probe` 逐元素测 SwiftUI / AppKit 尺寸写 `/tmp/redlamp-probe.txt`；`scripts/harness-capture.sh <scene> <png> [mode] [options…]` 截场景，`scripts/theme-sweep.sh` 遍历所有主题截图。

新增组件时，在 `apps/RedlampHarness/Sources/Scenes/` 编写场景并在 `BuiltInScenes.swift` 注册。

<a id="using-redlamp"></a>

## 使用 Redlamp

### 支持的文件

- **RAW：** 使用 Redlamp 分支的 LibRaw 0.22（[redlamp-libraw](https://github.com/pdcgomes/redlamp-libraw)，CAM-30），覆盖多数 Canon、Nikon、Sony、Fujifilm（X-Trans / GFX）、Panasonic、OM System / Olympus、Pentax / Ricoh、Leica、Hasselblad（3FR / FFF）、Phase One（IIQ）、Sigma（fp / fp L，不含 Foveon X3F）、Samsung、DJI 及 DNG（含 Apple ProRAW）。支持未压缩、压缩、无损压缩，及上述六款 Nikon 机身的 HE / HE\* NEF，由分支解码器在 28 个 CC0 样本上验证。LibRaw 0.22 未列出的机型需更新 LibRaw。
  CC0 样本进入 `tests/decode/cameras.json` 解码回归后才标为已验证，每次检查布局、裁剪、黑白电平、白平衡、颜色矩阵、方向和传感器数据，并将默认渲染颜色与参考比较。已验证 35 款（Nikon Z5 II / Z50 II 尚无颜色矩阵，CAM-21），包括 Hasselblad X2D 100C（3FR / FFF）、X1D II 50C、Phase One IQ4 150MP、富士 GFX100 II 及其他主要品牌。样本见 `tests/decode/samples.json`，`mise run fixtures` 下载。[相机列表](docs/cameras.md)及[官网](https://redlamp.app/cameras)列出可读与已验证机型，添加样本或更新 LibRaw 后由 `scripts/camera-list.py --apply` 重生成。
- **位图：** JPEG、HEIC、TIFF、PNG。

<a id="keyboard-shortcuts"></a>

### 键盘快捷键

沿用 Lightroom Classic 显影模块快捷键。应用内按 **⌘/** 查看由同一注册表生成、始终与应用一致的完整列表；未到阶段的工具已预留快捷键，灰显并标注阶段。

| 区域 | 按键 |
| --- | --- |
| **查看** | `\` 前后对比；`Z` / `Space` 切 Fit / 100%；各工具中滚轮或捏合缩放；按住空格拖动平移；`⌘=` / `⌘-` 放大/缩小；`J` 剪切；`⌥J` 传感器剪切；`⇧L` 色彩评估；`I` 信息；`L` 熄灯；`F` 全屏预览；`T` / `F5` 工具栏；`Y`、`⌥Y`、`⇧Y` 前后并排布局（阶段 2） |
| **面板** | `Tab` 隐藏侧栏；`⇧Tab` 全部隐藏；`F6` 胶片条；`F7` 左栏；`F8` 右栏；`⌘1`–`⌘9` 切 Basic、Tone Curve、Color Mixer、Color Grading、Detail、Lens Corrections、Transform、Effects、Calibration |
| **导航** | `←` / `→` 或 `⌘←` / `⌘→` 上一张/下一张 |
| **图库** | `⌥⌘1` / `⌥⌘2` 图库/显影；`⌥⌘↑` 上个模块；`G` 网格；`E` 放大；`C` 比较（左右换候选，上键设选定，下键交换）；`N` 筛选；`=` / `-` 缩略图大小；`J` 单元格样式；`\` 筛选栏；`⌘L` 筛选开关；`⌘R` Finder 显示选择；`S` 展开/折叠堆叠；`⌘G` 堆叠；`⇧⌘G` 解散；`⇧S` 堆顶；`⇧[` / `⇧]` 在展开堆叠中移动照片 |
| **显影** | `,` / `.` 上/下个设置；`-` / `=` 减少/增加（Shift 大步）；`V` 黑白；`W` 白平衡吸管；`⌘U` 自动；`⇧⌘U` 自动白平衡；`⇧⌘C` / `⇧⌘V` 复制/粘贴；`⌥⌘V` 上一张设置；`⇧⌘R` 全重置；`⌘N` 快照；`⌘Z` / `⇧⌘Z` 撤销/重做；按住 Option 将组标题变为 Reset… |
| **工具** | `D` 编辑；`⇧W` 蒙版；`M` 线性渐变；`⇧M` 径向；`K` 画笔；`⇧J` 颜色范围；`⇧Q` 明亮度范围；`⇧Z` 深度范围；`R` 裁剪；`A` 锁裁剪比例；`⌘[` / `⌘]` 左/右旋转；`Q` 修复；`[` / `]` 或 ⌘-滚动调画笔大小（Shift 羽化）；`H` 隐藏/显示修复点；`⌫` 删除选中修复点 |
| **蒙版** | `O` 叠加；`⇧O` 叠加颜色；`H` 图钉；`⌫` 删除选中蒙版；`Esc` 完成绘制/离开工具；画笔用 `[` / `]` 或 ⌘-滚动调大小（Shift 羽化），Option 擦除；物体按面板选项框选/涂画，Option-点击/涂画减去 |
| **评分与旗标** | `0`–`5` 星级；`[` / `]` 减/增星；`P` 选中；`X` 拒绝；`U` 取消旗标；`6`–`9` 红/黄/绿/蓝标签；`B` 标记；加 Shift 同时前进下一张（图库 `⇧[` / `⇧]` 用于堆叠排序）。图库作用于全部选择；紫色、无标签、Auto Advance 在 Photo 菜单，自动前进按视图记忆，放大默认开、网格默认关 |
| **文件** | `⌘O` 打开文件夹；`⇧⌘E` 导出；`⌥⇧⌘E` 重复上次导出；`⌘/` 快捷键参考；`⇧⌘L` Film Looks；`⌘K` 命令面板（`⌘F` 仅滑块）；`⌘Q` 确认后退出，可在 Settings › Shortcuts 关闭确认 |

评分、旗标、颜色标签保存在照片 sidecar 并显示于胶片条。

**滑块操作：**

- 双击标签或滑块圆点重置。
- Shift-拖动微调。
- Option-拖动曝光、高光、阴影、白色、黑色查看剪切。
- 点击数值输入，方向键步进，Shift 十倍步长。
- 左右拖动数值调整，Shift 微调，一次拖动记一步历史。

<a id="where-edits-are-stored"></a>

### 编辑存储位置

编辑保存在照片旁的 `IMG_1234.ARW.redlamp` 包（Finder 显示为单个文件）。`edit.json` 保存配方与快照，`masks/` 保存以 SHA-256 命名的 8 位 PNG AI 蒙版，JSON 引用它们；画笔笔画和范围蒙版直接存 JSON。仅保存偏离默认的值。`history/` 每次会话一个文件，先保存第一步完整编辑，之后用相对前一步的 [JSON Patch](https://www.rfc-editor.org/rfc/rfc6902)，滑块一步只存一个值。完全重置时删除 sidecar，除非仍有历史。缩略图单独缓存于 `~/Library/Caches/app.redlamp/Thumbnails`，每文件夹一个文件。格式及 JSON Schema 见[文档](docs/recipes/sidecar-format.md)。

Sidecar 有两种版本号：

- **格式版本（format）：** 描述文件语法，读取旧版时自动迁移。
- **处理版本（process）：** 描述创建编辑时的渲染行为。已有编辑保持原效果，升级始终由用户主动选择。各版本变化如下，旧编辑仍保留创建时行为。

| 处理版本 | 渲染变化 |
| --- | --- |
| 2（2026 年 10 月） | 颗粒按画幅缩放，阴影最明显 |
| 3 | JPEG / HEIC / PNG / TIFF 默认设置还原文件自身；光晕额外发光仅作用于小光源 |
| 4 | DNG 应用内嵌相机 HueSatMap |
| 5 | 应用 DNG 畸变/暗角 opcode、Sony 内嵌镜头校正，可由 Enable Profile Corrections 控制 |
| 6 | 增加富士内嵌镜头校正 |
| 7 | 高光/阴影识别边缘 |
| 8 | 去朦胧雾图跟随图像边缘 |
| 9 | 清晰度识别边缘 |
| 10 | 在移除/修复/仿制之后的图像上计算高光、阴影、清晰度、去朦胧和发光，去掉对象不留分析痕迹 |
| 11 | 纹理、清晰度、锐化共用降噪图像分解 |
| 12 | 移除仅从编辑保留区域取样，不从其他移除点或之后的修复点取样，避免多物体互相复制 |
| 13 | 按显示尺寸引导细化粗 AI 蒙版，局部 Whites / Blacks 像全局一样移动端点 |
| 14 | 天空边缘只调整像素中的天空份额，避免细枝亮边；Feather / Edge 保留散发 |
| 15 | 用周边颜色重建一/二通道饱和高光，全部饱和时转中性，避免过曝天空拉回后变紫 |
| 16 | 去马赛克和降噪保留黑电平以下 RAW 值，防高 ISO 深阴影偏紫/抬亮；各相机 RAW 初始亮度接近 JPEG；应用 Panasonic / OM System 内嵌畸变 |
| 17 | 无内嵌校正时读取可按传感器缩放的其他机身镜头配置，或原位读取 Lightroom / Camera Raw 的配置 |
| 18 | 负去朦胧按雾图加雾；Sony YCbCr ARW / Nikon sRAW NEF 已机内白平衡，仅处理一次，避免偏粉 |
| 19 | 富士 DR200 / DR400 RAW 与 DR100 等亮，X-E5 使用颜色矩阵 |
| 20 | 15 款 Canon 的 sRAW / mRAW 亮度与全 RAW 一致 |
| 21 | 饱和度、自然饱和度、混色器、点颜色能增强超出输出可表现范围的明亮颜色，让亮黄/红更饱和、略暗，而非保持苍白 |

新版写入而本版不认识的设置会在编辑的各层原样保留并写回。如果保存会以其他方式改变 sidecar，或格式/处理版本更新、文件不可读，则以只读打开，绝不覆盖删除，并说明原因。iCloud 尚未下载等暂时不可读文件持续重试，此时评分、同步、粘贴也不会覆盖。截断或非 JSON 的损坏文件可重新开始，旧文件在包内改名保留，再创建新编辑；iCloud 冲突副本仅在全部可合并时合并。

内容变化才重写 sidecar，保存按顺序单次执行，编辑后最多 2 秒或拖动暂停时保存，退出先保存。失败显示 Retry 并持续重试，重开照片也会恢复未保存编辑；仍有保存失败时退出需确认。另一应用或 Mac 同时修改时合并双方变化，同一设置冲突则保留另一份为快照。中断保存/删除不留半写入文件。应用和 CLI 导出绝不替换原照片、RAW 或非 Redlamp 导出的图像。格式 2 将 `profile` 改名 `baseLook`，仍读格式 1；格式 3 增加画笔、范围、AI 蒙版及包结构，旧单文件可读，下次保存转为包。

### 配方存储位置

配方是单个 `.redrecipe` JSON 文件，见[格式](docs/recipes/recipe-format.md)。个人配方在 `~/Library/Application Support/Redlamp/Recipes/`，安装配方在其下 `Installed/`，安装过的基础外观按内容存于同级 `Looks/`。应用配方时将解析后的值写入照片编辑，外观表用 SHA-256 固定，因此删除/更新配方不改变旧照片。

Move to Trash 将配方所有版本移到废纸篓，外观仍留在 `Looks/` 为旧照片渲染；其他配方不再使用的外观记入 `Recipes/unlisted-looks.json`，不再列出，从 Base Looks 移除的外观同理。隐藏内置文件夹记入 `Recipes/hidden-folders.json`。固定外观缺失时，照片不应用它并提示。配方始终是数据而非代码，读取时验证所有值。

<a id="architecture"></a>

## 架构

渲染引擎与 UI 完全分离，只通过 `RedlampEngineAPI` 的小型、消息式值类型 API 通信。渲染帧以 IOSurface 返回，边界之间不复制像素。

```mermaid
flowchart LR
    subgraph ui [界面 - macOS；iPad 和 iPhone 属于阶段 5]
        Views["AppKit 面板 + RedlampDesign"] --> Model["EditorModel"]
        Canvas["Metal 画布"]
    end
    subgraph api [RedlampEngineAPI - 仅值类型]
        Req["RenderRequest / EditRecipe"]
        Frame["RenderedFrame：IOSurface + 直方图"]
    end
    subgraph engine [引擎 - 平台无关，不导入 UI]
        Sched["最新请求优先的渲染循环"] --> Kernels["融合 Metal 显影内核"]
        Pyramid["去马赛克 mip 金字塔"] --> Kernels
        Pyramid --> Detail["缓存细节阶段：降噪、锐化、局部对比"] --> Kernels
        Decode["LibRaw / ImageIO 解码"] --> Pyramid
    end
    Model --> Req --> Sched
    Kernels --> Frame --> Canvas
```

**处理管线：**

1. LibRaw 解包传感器数据。
2. GPU 应用黑白电平与拍摄白平衡，修热像素、重建饱和高光。
3. 去马赛克并缓存 mip 金字塔，从文件读取或从 RAW 实测噪声。
4. 开启降噪时，对渲染区域背后的金字塔纹素进行空间处理：在噪声稳定化的对立色空间做 à-trous 小波分解，各尺度中不可区分于噪声的细节被收缩。锐化用固定强度降噪副本获取干净明亮度，以对数细节（反差锐化与四次 Richardson–Lucy 按 Detail 混合）缩放未修改 RGB，避免锐化噪声；按区域/Radius 缓存分析。随后纹理/清晰度增强金字塔层间对数明亮度频段，结果按区域、金字塔级别、设置缓存。
5. 融合显影内核先计算每像素蒙版覆盖，各局部滑块与全局对应项在同一阶段参与。在线性场景光中依次应用去朦胧、白平衡比、相机矩阵转线性 Rec.2020、曝光、光晕、柔光，以及对数空间明亮度增益形式的对比/高光/阴影。保色相色调曲线将中灰以上 +4 EV 的高光平滑滚向白色，以 Whites / Blacks 为端点（场景参照基础外观替代曲线），转为显示参照。之后应用显示参照基础外观表、OKLCh 颜色处理（自然饱和度、饱和度、混色器、分级）、色调曲线查找、暗角、颗粒，仍保持 Rec.2020 原色，最后保色相地映射到 sRGB / Display P3 输出色域并编码。颜色处理是否应移到色调曲线前仍待 A/B 决定（TON-31）。

**模块**位于 `packages/`，依赖关系以 `Tuist/ProjectDescriptionHelpers/Module.swift` 为唯一来源：

| 模块 | 职责 |
| --- | --- |
| `RedlampEngineAPI` | 公共契约：`EditRecipe`、参数 schema、渲染请求/帧、`EditingEngine` |
| `RedlampKernels` | 去马赛克、显影、直方图 Metal 着色器及参数布局 |
| `RedlampColor` | 色彩空间、Robertson 色温、相机颜色模型、OKLab |
| `RedlampServices` | LibRaw / ImageIO 解码与缩略图 |
| `RedlampDocument` | Sidecar、快照、图库扫描、导出写入 |
| `RedlampRecipes` | 配方/基础外观格式与验证、库与存储、相机配方卡、含 Log 空间的 LUT 导入、检查、风格指纹/拟合器、Agent 工作记录；平台无关无 UI，由应用、CLI、未来配套应用共享 |
| `RedlampEngine` | 会话、GPU 金字塔、渲染循环、自动白平衡/色调/吸管分析 |
| `RedlampCanvas` | 直接采样 IOSurface 的 Metal 画布，独立显示同步线程，缩放平移 |
| `RedlampDesign` | SwiftUI / AppKit 共用颜色、字体、尺寸及 AppKit 滑块行、面板、控件行 |
| `RedlampUI` | 显影面板、侧栏、胶片条、`EditorModel` |

**应用**位于 `apps/`：`RedlampMac` 是 macOS 应用和组合入口，`RedlampCLI` 是无界面工具，`RedlampHarness` 是[组件测试应用](#component-harness)。

**AppKit 面板以 SwiftUI 为像素参考。** SwiftUI 在每次小变化时重新遍历视图树，导致满面板窗口拖动一个滑块也占满主线程。AppKit 组件通过基于 Swift Observation 的小型 Tracker 只观察自身值、只重绘自身。菜单和分段选择等原生控件仍由各自独立承载的 SwiftUI 提供。保留 SwiftUI 原版用于对比，`--swiftui-panels` 可切回。

**工程原则：**

- CPU 侧使用 Swift，像素处理使用 Metal；C/C++ 仅存在于随项目管理的第三方库。
- Swift 6 语言模式，警告视为错误，仅 arm64。
- CI 用 `scripts/check-engine-purity.sh` 强制边界：引擎不得导入 UI 框架，UI 不得导入引擎内部。
- 参数 schema 共用：名称、范围、默认值、是否已参与渲染在 `RedlampEngineAPI` 定义一次，引擎和 UI 共同读取。

<a id="reporting-bugs-and-feedback"></a>

### 报告问题与反馈

工具栏 Feedback 或 **Help › Report a Bug or Send Feedback…**通过 redlamp.app 的 Redlamp Feedback bot 创建公开 [GitHub issue](https://github.com/pdcgomes/redlamp/issues)，无需 GitHub 账户。首次提醒友善交流，**Preview the Report** 显示确切发布内容。

选择区域，如 Develop › Noise Reduction、Masking › Objects、Export › Formats and Quality（完整列表见 [docs/feedback/areas.json](docs/feedback/areas.json)），默认推荐最近使用区域。除非关闭，报告随附：Redlamp 版本与 Mac 型号/芯片/内存/GPU/显示器/macOS；当前照片格式/相机/镜头/曝光/尺寸/磁盘类型；编辑设置、蒙版及生成方式、配方、本次历史；最近 15 分钟打开照片、工具、面板、动作、编辑、消息、导出、慢渲染；Redlamp 日志。`diagnostics.json` 保存完整内容，编辑采用 sidecar 格式，便于在同机型照片复现。

不包含路径、文件夹名、位置、序列号或原照片。照片默认称 Photo A、Photo B，可主动包含文件名；只有勾选才发送 Redlamp 窗口截图，添加图片先移除元数据。截图与 `diagnostics.json` 存在公开 [redlamp-feedback](https://github.com/pdcgomes/redlamp-feedback) 仓库。视频可发送后在 GitHub issue 添加。

**Help › Your Reports** 列出本机报告（存于 `~/Library/Application Support/Redlamp/Feedback`），可在 GitHub 查看公开回复。发送后每隔几小时向 redlamp.app 查询状态，Feedback 按钮显示回复/变化数量，可在 Your Reports 关闭。无法发送时排队重试，也可保存文件或转 GitHub 页面提交。Debug 构建发送演练报告，本地中继测试见 [web/README.md](web/README.md)。

<a id="contributing"></a>

## 参与贡献

Redlamp 仍在早期，更新较快。欢迎问题与讨论，应用内反馈会带上排查所需信息；提问或关注进展可加入 [Discord](https://discord.gg/4VZpxpgRCA)。

- **独立实现政策：** 不使用 GPL / LGPL 代码或数据。按公开论文、规范实现；可阅读 darktable、RawTherapee 理解思想，但不移植、翻译、改写其代码，也不复制配置文件、表格、预设数据。
- **第三方组件：** LibRaw 采用 CDDL-1.0 选项，移植的 Markesteijn X-Trans 文件 `DemosaicXTrans.metal`、`XTransDemosaic.swift` 也按 CDDL-1.0（`LICENSES/CDDL-1.0.txt`）。libjxl 用 BSD-3-Clause（含 Google 专利授权），与 Highway（BSD 选项）、Brotli（MIT）、skcms（BSD）共同导出 JPEG XL。MLX Swift（MIT）及 MLX、MLX C、metal-cpp、{fmt}、JSON for Modern C++、PocketFFT，和 Swift Numerics（Apache-2.0）负责设备端生成式模型。许可证在 `LICENSES/`，Help › Acknowledgements 列组件、模型许可及商标。未来计划 lcms2（MIT）和 lensfun 数据库（CC-BY-SA，仅数据）。
- **代码约定：** 每次克隆先 `mise run setup`；提交改动前 `mise run lint`、`mise run test`；引擎不导入 UI；新参数加入 `RedlampEngineAPI/Sources/ParameterSpec.swift`。
- **与 Agent 协作：** 大部分代码由 AI agent 编写，所有贡献接受同样检查。[协作说明](docs/working-with-agents.md)描述质量、成本和预算习惯，[工作室说明](docs/rooms.md)介绍发布、反馈、博客、媒体与支持工作方式。
- **测试样本：** `mise run fixtures` 下载 CC0 文件，请勿提交 RAW 文件。

<a id="support-redlamp"></a>

## 支持 Redlamp

Redlamp 免费，无订阅，无需云服务。可以通过 [Ko-fi](https://ko-fi.com/pdcgomes) 支持上游开发。

<a id="license-and-acknowledgements"></a>

## 许可证与致谢

Redlamp 采用 **Mozilla Public License 2.0**，见 [LICENSE](LICENSE)。

项目基于以下工作：

- [LibRaw](https://www.libraw.org)：RAW 解包（CDDL-1.0）。
- [libjxl](https://github.com/libjxl/libjxl)：JPEG XL 参考库与导出（BSD-3-Clause），以及 [Highway](https://github.com/google/highway)（BSD-3-Clause）、[Brotli](https://github.com/google/brotli)（MIT）、[skcms](https://skia.googlesource.com/skcms)（BSD-3-Clause）。
- [raw.pixls.us](https://raw.pixls.us)：CC0 测试样本。
- Björn Ottosson 的 [OKLab](https://bottosson.github.io/posts/oklab/) 色彩空间。
- Robertson 相关色温方法。
- Malvar–He–Cutler 去马赛克论文，以及 Menon、Andriani、Calvagno 的方向滤波去马赛克（2007）。
- Zhang、Brainard 的饱和像素估计（2004），用于高光重建。
- He、Sun、Tang 暗通道先验（2009），用于去朦胧；Liu、Tanaka、Okutomi 基于图块的噪声估计（2013）。
- He、Sun、Tang 引导滤波（2010）与 He、Sun 快速引导滤波（2015），用于蒙版边缘、高光/阴影和雾图，以及 Vincent 灰度重建（1993）。
- à-trous 小波与广义 Anscombe 变换相关降噪文献。
- Krzysztof Narkowicz 的电影感曲线拟合。

Redlamp 与 Adobe 无关联。Lightroom 是 Adobe Inc. 的商标，仅用于描述熟悉的工作流程。
