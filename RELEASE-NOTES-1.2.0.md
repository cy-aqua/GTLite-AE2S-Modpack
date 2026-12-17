# GTLite-AE2S 1.2.0 整合包更新内容

> 适用版本：`GTLite-AE2S 1.2.0`（HMCL/PCL2 与 Prism/MultiMC 双格式直装包）
> 运行环境：Minecraft `1.12.2` + Forge `14.23.5.2860` + 64 位 **Java 21**（GameFixerUpper / RFB + LWJGL 3.4.3）
> 发布内容：`GTLite-AE2S-1.2.0-HMCL-PCL2.zip`、`GTLite-AE2S-1.2.0-Prism-MultiMC.zip`、`GTLite-AE2S-1.2.0-Server.zip`
> 同目录随附文档：`README-启动说明.txt`、`README-玩家测试指南.md`、`MOD-INVENTORY-1.2.0.md`、`SERVER-MOD-EXCLUSIONS.md`、`SHA256SUMS.txt`

本次 1.2.0 是整合包的一次大版本更新，围绕 **AE2 Supergiant（AE2S）**、**AppliedCompatibility（AC）**、**性能优化与连锁挖矿**、**任务书与配方/文档校验体系** 四条主线完成收口。完整 Mod 文件名、大小、SHA256、许可证与来源见 `MOD-INVENTORY-1.2.0.md`；整包与逐 Mod 校验值见 `SHA256SUMS.txt`。

---

## 一、版本概览

| 模块 | 版本 / 标识 | 核心变化 |
|---|---|---|
| **AE2 Supergiant Forge（AE2S）** | `1.1.7-forge.1.0.0+2ba264551` | 全终端拼音搜索及快路径优化；P1 修复（样板终端高亮、模糊输出总线 0 搬运不扣额度、NetworkAmount 精确查询与去 NBT 缓存分离、PatternContainerGroup GT 机器图标 NPE 修复） |
| **AppliedCompatibility（AC）** | `1.0.0+4c4cd07` | F9 区块边界按键双触发修复；EnderIO 普通/致密 ME 导管适配；IngameIME 1.0.2 适配（SDL3 HWND 桥接、主线程派发、textBuffer 吞字修复）；RenderLib 1.4.5 启动崩溃兼容；专服 ME 组装机 I18n 崩溃修复与 IME 回调隔离清理；`item:140-145`（`4c4cd07`）FunctionalStorageLegacy/CraftingStation/GT 终端与工作台/ScalingGUIs 等兼容修复 |
| **优化 Mod 与连锁挖矿** | Nothirium `0.4.9-beta` + RenderLib `1.4.5`、OreExcavation `1.4.150` | 新增区块渲染优化与 GT 混合矿脉整脉连锁；关闭 RenderLib OpenGL 调试输出并清理测试期脏配置 |
| **任务书 / 配方 / 文档** | BetterQuesting AE 章节 `49 页` / 全量 `669 JSON` | AE 章节任务书按 Supergiant 现状重构；Groovy 配方同步；`SHA256SUMS.txt` / `MOD-INVENTORY-1.2.0.md` 全量更新；新增专用服客户端排除清单 `SERVER-MOD-EXCLUSIONS.md` |

本版共打包 **94 个顶层 `mods/*.jar` + 1 个子目录运行前置 Jar（`mods/1.12.2/ChickenASM-1.12-1.0.2.7.jar`）= 95 个 Jar**，与 `stage5/full/mods` 实际清单逐项一致（按打包规范排除 EnderIO 内部缓存目录 `mods/memory_repo/`）。

---

## 二、模块一：AE2 Supergiant Forge（`1.1.7-forge.1.0.0+2ba264551`）

- Jar：`AppliedEnergistics2-Supergiant-1.1.7-forge.1.0.0+2ba264551-all.jar`（32,170,137 B，SHA256 `2EFA6BCCB91E9FE2DEC16192DA23FA390A48BBF111B28976D17ACE2E3EA0BCA6`）
- 上游与分支：在 `1.1.7-forge.1.0.0+02979b24b` 基础上合入本轮拼音搜索与 P1 修复（`5fa7225a7`、`897653558`、`2ba264551`）。

### 1. 各界面拼音搜索及快路径优化

- 新增 `PinyinSearchSupport`，为 AE2S 客户端各搜索入口统一补上**可选（取决于是否安装 Just Enough Characters / JEC）拼音匹配**能力，覆盖：
  - 物品/流体终端与无线终端搜索、合成 CPU 搜索、合成请求终端（Requester）搜索；
  - 样板管理终端 / 样板访问显示（Pattern Access）搜索与高亮过滤；
  - 星图（Starmap）搜索、合成卡（Advanced Memory Card）筛选逻辑；
  - Mod 名称搜索、物品名称搜索与 Tooltip 搜索。
- 快路径优化（`897653558`）：在未安装 JEC 或搜索文本无需拼音匹配时**跳过不必要的 JEC 调用**；对重复搜索文本缓存字符扫描结果，减少高频搜索时重复遍历与 GC 压力。
- 不安装 JEC 时行为与原有搜索保持一致；安装 JEC 后自动获得拼音/首字母匹配体验。

### 2. P1 修复（`2ba264551`）

- **样板终端高亮修复**：修正样板管理终端按输入/输出过滤时的匹配判定——空过滤词不再被误判为“全部匹配”，仅在过滤词实际命中样板输入/输出时高亮对应样板，解决高亮错位/全亮问题。
- **模糊输出总线 0 搬运不扣额度**：`ExportBusPart` 仅在本次实际搬运数量 `moved > 0` 时扣减操作额度；模糊输出总线空转/搬运 0 个物品时不再被白白扣掉工作额度。
- **NetworkAmount 精确查询与去 NBT 缓存分离**：客户端网络存量查询将“带 NBT 精确查询”与“去 NBT 合并查询”拆成两套缓存（`QUERIES` / `TOTALS`），服务端回包显式携带 `useNBT` 标记并写回对应缓存，查询/刷新链路按缓存隔离失效，避免两类结果互相污染。
- **PatternContainerGroup GT 机器图标 NPE 修复**：解析样板供应器/容器目标显示图标时，对 GTCEu/GTLiteCore 机器优先使用 `MetaTileEntity` 的堆叠形式，避免目录扫描等无玩家上下文场景调用 GT `getPickBlock` 时解引用空玩家导致 NPE；同时保留非机器方块的 `pickBlock`/`getItem` 回退逻辑。

---

## 三、模块二：AppliedCompatibility（`1.0.0+4c4cd07`）

- Jar：`AppliedCompatibility.jar`（914,001 B，SHA256 `3184DE1C0196B2E6C3CDB54BB024E7F2818D3C6CB9153367BCFFEB3A0F0E4F14`）
- 说明：本版 AC 在 `1.0.0+3660610`（含 `49a552e`、`7579c2f`、`f84918f`、`e1606c4`、`a305d62`、`cee4254`、`8132e49`、`84cb342`、`19d3b76`、`3660610` 等提交）基础上进一步合入 `item:140-145` 兼容修复（`4c4cd07`）。

### 1. F9 区块边界按键双触发修复

- 修复 Minecraft `runTickKeyboard` 与 `KeyBinding.onTick` 重复转发导致的 **F9 区块边界（Chunk Borders）按键一次按下触发两次**问题：
  - 重定向 `runTickKeyboard` 的 `KeyBinding.onTick` 调用，屏蔽重复触发；
  - 保留界面内（GUI Screen）以及非正键码场景的 `onTick` 转发；
  - 在 GUI 回调与 Esc 菜单打开前采样按键入口界面状态，避免状态判断错位。
- 效果：F9 区块边界开关每次按键只切换一次，不再出现“按一下开、立刻又关”的现象。

### 2. EnderIO 普通/致密 ME 导管适配

- 恢复并加固 EnderIO Applied Energistics Conduits 桥接：
  - 注册旧版 `appeng.api` 标记，使 EnderCore 正常应用 `MEMixin`；
  - 将 **EnderIO 普通 ME 导管与致密 ME 导管**桥接到 AE2S 托管节点（managed node）与实时网格发现逻辑；
  - 将 EnderIO Mixin 移入独立的晚加载配置，并按 Forge 实际 Mod 表与配置开关门控；
  - 修复存档中待处理托管节点 NBT 在首次 tick 前未被保留的问题。
- 效果：EnderIO 的普通/致密 ME 导管可在 AE2S 网络中正常连接、传输与保存。

### 3. IngameIME 1.0.2 适配

- **SDL3 HWND 桥接**：新增可选、仅客户端的晚加载 Mixin 配置 `appcompat.ingameime.mixin.json`，仅在客户端且安装 `ingameime` 时生效。`IngameImeHwndBridge` 按 `org.lwjglx.opengl.Display.getWindow()` → `Display.sdlWindow` → `SDL_GL_GetCurrentWindow()` 顺序取得 SDL3 主窗口指针，再通过 `SDL_GetWindowProperties` + `SDL_GetPointerProperty("SDL.window.win32.hwnd")` 取回真实 Win32 HWND，补上 IngameIME 1.0.2 在 lwjgl3ify/SDL3 下拿不到窗口句柄的问题（纯反射探测，不产生 IngameIME/SDL/lwjgl3ify 类链接，缺库自动降级）。
- **MainThreadExec 主线程派发**：`ImeThreadBridge` 将 IngameIME 的 JNI 调用派发到 SDL 窗口线程执行，UI 回调排队到客户端 tick 统一 drain，避免跨线程直接操作界面导致的不稳定。
- **GameFixerUpper textBuffer 吞字修复**：为每个 IngameIME 合成按键限定 lwjgl3ify 文本输入作用范围（`ImeTextBridge`），避免合成按键文本被重复写入/吞掉，修复中文输入提交丢字、多字问题。
- 兼容边界：IngameIME 仍只作为编译期校验目标，不会被打入 `AppliedCompatibility.jar`。

### 4. RenderLib 1.4.5 启动崩溃兼容

- RenderLib 1.4.5 自带的核心插件会排除 `meldexun.renderlib.asm` 的 LaunchWrapper 转换，其键盘 Hook（`AsyncKeyboardTransformer$Hook`）在 lwjgl3ify/Java 21 环境下会尝试初始化已不存在的 LWJGL2 `keyDownBuffer`，引发启动期兼容问题。
- AC 在核心插件注入阶段将该 Hook 定义桥接到 lwjgl3ify 的 `org.lwjglx.input.Keyboard.isKeyDown`（无效键码安全返回 false），不再解析旧 LWJGL2 缓冲；修复仅在客户端、且检测到 RenderLib 时安装，失败只记录警告不影响启动。
- 配合 `config/renderlib.cfg` 关闭 OpenGL 调试输出（`opengldebugoutput.enabled=false`）并保留 `crashOnError=false`，降低 RenderLib 在各类驱动下的启动/运行风险。

### 5. 专服 ME 组装机 I18n 崩溃修复与 IME 回调隔离清理

- **专服 ME 组装机 I18n 崩溃修复**：ME 输入/输出组装机的网络状态标签改为服务端安全的 `TextComponentTranslation`（`MEAssembly.networkStatus()`），不再引用仅客户端存在的 `net.minecraft.client.resources.I18n`，两个组装机 `createUI` 统一走该实现，修复专用服务器加载/访问 ME 组装机时的类缺失崩溃。
- **IME 回调隔离清理**：
  - `ImeThreadBridge.drainCallbacks()` 对单个回调的普通异常捕获并记录警告后继续处理后续回调（致命 `VirtualMachineError`/`ThreadDeath` 照常抛出），避免一个坏回调中断整个客户端 tick；
  - 新增客户端事件订阅 `ImeCallbackCleanup`：在断开服务器连接（`ClientDisconnectionFromServerEvent`）与客户端世界卸载（`WorldEvent.Unload`）时清空待处理回调，并保留 `destroyInputCtx` 返回时的清理，防止旧会话候选文本串入新会话/新世界。

### 6. `item:140-145` 兼容修复与整合包配置/脚本/专服排除收口（`4c4cd07` & `096339e`）

- **AppliedCompatibility（`00f82f3..4c4cd07`）**：
  - `item:140`（`00f82f3`）：补齐预标注 `@ObjectHolder` 字段注解并增加客户端空声音播放防崩守卫；
  - `item:141`（`642a5f5`）：配对 ScalingGUIs 提示框矩阵 `push/pop`，修复 GL 矩阵栈下溢；
  - `item:142`（`7e8d928`）：桥接旧版 `BlockTinyTNT` 并重定向 GTLite `FlintAndSteelToolBehavior`；
  - `item:143`（`4247cba`）：扩展 AE2S 配方转移中的多材质 GregTech 工具候选匹配；
  - `item:144`（`d9c1957` / `4c4cd07`）：修复 GregTech 工作台与 Crafting Station 审计缺陷，并消除运行期 `@Mixin` 引用与 mixin 包内部类；
  - `item:145`（`9e9470b`）：修复 7 项模组兼容问题（FunctionalStorageLegacy AE2 兼容守卫、AE2Additions `WindowsShellNotifier`、GTLite AE 物品源桥接、GT 终端搜索引擎、CircuitCard 扩展供应器选择与 `appeng.api` 兼容补齐）。
- **配置与 Groovy 修复（`096339e`）**：
  - `config/functionalstoragelegacy.cfg` 关闭旧版 `B:enableAE2Compatibility=false`，避免旧版 AE2-EL 兼容路径与 Supergiant 冲突；
  - `groovy/loader/recipe/Chisel.groovy` 清理 Chisel 内置 `certus` 组中残留的无效 `minecraft:air` 变体，并将 6 个 AE2S 赛特斯石英系列方块（含 `ae2:smooth_quartz_block`）注册至内置 `certus` 组（`groovy/loader/recipe/AppliedEnergistics2.groovy` 仅同步更新注释）；
  - `SERVER-MOD-EXCLUSIONS.md` 与 `build-server-pack.ps1` 将 `shutupmodelloader-1.12.2-1.0.0.jar` 归入专用服必排仅客户端 Mod（必排清单更新至 31 项）。

---

## 四、模块三：优化 Mod 与连锁挖矿

### 1. 新增性能优化 Mod

| Mod | 版本 / Jar | Manifest ModSide | 说明 |
|---|---|---|---|
| **Nothirium** | `0.4.9-beta` / `Nothirium-1.12.2-0.4.9-beta.jar` | `CLIENT`（仅客户端） | 区块渲染性能优化；默认 `config/nothirium.cfg` 使用 `renderEngine=AUTOMATIC`，按 OpenGL 能力自动选择渲染后端 |
| **RenderLib** | `1.4.5` / `RenderLib-1.12.2-1.4.5.jar` | `CLIENT`（仅客户端） | Nothirium 渲染库前置；`config/renderlib.cfg` 关闭 `opengldebugoutput.enabled`，保留 `crashOnError=false` |

- 相应配置与冲突处理：
  - `Universal Tweaks - Bugfixes.cfg` 中 `B:"Banner Bounding Box"` 设为 `false`（该选项注释明确标注与 RenderLib 不兼容）；
  - `loliasm.cfg` 保持 `B:onDemandAnimatedTextures=false`，其余被测试期改动的缓存/清单选项恢复默认值；
  - `itemzoom.cfg` 恢复默认 `toggled.enabled=true`；
  - `ae2.cfg` 保留 `B:wirelessTerminalSelectorExpanded=true`；
  - `config/jei/worldSettings.cfg` 清理测试期残留的 `S:filterText=输入zc`；
  - 运行时脏文件 `config/splash.properties`、`config/customloadingscreen_timings.nbt`、`config/gregtech/persistent_data.dat` 不再纳入版本控制，也不再打进发布 zip，首次启动由游戏按本机环境自动重新生成。

### 2. OreExcavation 1.4.150 与 GT 混合矿脉整脉连锁

- 新增 `OreExcavation-1.4.150.jar`（184,743 B，SHA256 `535C5A8E2D708FA810687698425F982F16C326C0CC91FA5EEC08194D65EF2C28`）及配套配置：
  - `config/oreexcavation.cfg`：连锁极限 `Limit=64`、每 tick `Speed=16`、`Mode=0`（按键触发，默认 `Must Hold=true`）、`Use Side Hit=true`、`TPS Guard=true` 等；
  - `config/oreexcavation_groups.json` / `oreexcavation_overrides.json` / `oreexcavation_shapes.json`；
  - 新增 `groovy/loader/GtOreExcavation.groovy`：在 `postInit` 阶段把所有格雷 `BlockOre`（含 GTLite 新增的各类母岩变种，按 metadata 通配）统一注册进 `oreGtAll` 矿辞组，并做了重复注册去重。
- 效果：使用连锁挖矿挖掘 GT 混合矿脉时，可把整条矿脉（同一矿脉内的全部矿石方块）一次连锁挖完，不再按单一母岩/元数据中断。

---

## 五、模块四：BetterQuesting 任务书、Groovy 配方与清单文档

### 1. BetterQuesting AE 章节任务书重构（49 页 / 669 JSON）

- 按 AE2 Supergiant 当前注册表与本地化名称重构 AE 章节（QuestLine `717308044`，§5§l应用能源）：
  - AE 章节共 **49 页任务**；整本 BetterQuesting 任务书共 **669 个 JSON 文件**，`stage5/full` 与仓库 `config/betterquesting/` 逐文件一致；
  - 批量替换旧版 `appliedenergistics2:*` / `ae2stuff` / `extendedae` / `ae2fc` 等物品引用为现行 `ae2:*` 与 `ae2additions:*` 物品（共 117 处、76 组映射），移除已不存在模组的物品要求；
  - 删除已无对应物的“网络安全”任务（`626519854`）并重连其后继前置；
  - 合并/去重样板访问终端要求、无线终端要求列表与可选任务项；修正标题与描述文字（如“更好的内存卡”→“高级内存卡”、“队列无线设置”→“无线连接器升级”等）；
  - 校验结果：JSON 全部合法、UTF-8 无 BOM，未知 `ae2` / `ae2additions` 物品 0，断链前置 0，旧命名空间引用 0。

### 2. Groovy 配方同步

- `groovy/loader/recipe/AppliedAdditions.groovy`：同步 Applied Additions 的 GTCEu 递进配方，其中无限圆石单元改用 `rock_breaker.hv`（GTCEu HV 造石机）、无限水单元改用 `cover.infinite_water`（GTCEu 无限水覆盖板），保留无线连接器/集线器配方与 `YM-Additions` 共存。
- 新增 `groovy/loader/recipe/ACMEAssemblyRecipes.groovy`：为 AppliedCompatibility 的 ME 输入/输出组装机补充无序合成配方（分别由 GTCEu 物品/流体输入仓与物品/流体输出仓合成）。
- 新增 `groovy/loader/GtOreExcavation.groovy`：注册 `oreGtAll` 矿辞组，支撑 OreExcavation 对 GT 混合矿脉的整脉连锁。

### 3. 清单、校验和与专用服排除文档

- `SHA256SUMS.txt`：逐项更新 95 个客户端/双端 Jar、仅服务端 `spark-1.5.2-forge-1.12.2.jar` 与 6 个本地 RFB/ASM 运行库的 SHA256，并以本次重新构建的客户端/服务端发布 zip 实际 SHA256 更新三条 zip 校验行。
- `MOD-INVENTORY-1.2.0.md`：A 类 3 个 + B 类 4 个 + C 类 8 个 + D 类 76 个 + E 类 3 个 = 94 个顶层 Jar（另加子目录 1 个，共 95 个）；A 类补充 AE2S `2ba264551` / AC `4c4cd07` 改动要点，E 类列出 3 个新增优化/连锁 Mod。
- `SERVER-MOD-EXCLUSIONS.md`：专用服部署清单——
  - 第 1 节列出 31 个必须移除的仅客户端 Mod（含 `Nothirium`、`RenderLib`、`IngameIME`、`Key Binding Patch`、`shutupmodelloader` 等）；
  - 第 2 节列出可选排除的客户端辅助 Mod；第 3 节列出专用服必须保留的核心 Mod；
  - 第 4 节说明 `gtlite-minimal-test/stage3b/full` 仅为最小客户端调试子集（20 个 Jar、0 份 BQ 任务书、113 个 config 文件），**不能充当专用服**，专用服应从完整 `stage5/full` 按清单裁剪客户端 Mod。

---

## 六、随包其他内容

- **Applied-Additions-Forge** `v1.0.2-forge.1.0.1+9f8dfcb`：继续提供无线连接器/集线器、装配矩阵、量子计算机、无限单元与无线通用终端等扩展，并将 fastutil 统一重定位到 `ae2.shadow.fastutil.*`，与 AE2S 共用 ABI。
- **GTLiteCore** Nightly `086be96` / `7b9bb5e`：保持上游原包零改动，附带同步的 21 个上游 BetterQuesting 任务描述；GTCEu/GTLiteCore 的 AE 递进配方与配方清洗由 `groovy/` 外部脚本维护。
- **打包脚本 `build-modpack-a.ps1` 1.2.0**：继续产出 HMCL/PCL2 与 Prism/MultiMC 两种直装 zip；本版新增将 `RELEASE-NOTES-1.2.0.md`、`MOD-INVENTORY-1.2.0.md`、`SERVER-MOD-EXCLUSIONS.md` 一并打入两个发布包（包根目录与游戏版本目录/.minecraft 各一份），并在打包后校验中强制检查运行期脏文件未被打入、zip 内顶层 Mod 数量与源目录一致。

---

## 七、升级与安装提示

1. **先备份存档**：升级前请备份旧版本的 `saves/`、`options.txt`、`hei_bookmarks.ini` 与 `journeymap/`。
2. **清理旧 Jar，勿混装**：请使用新的 1.2.0 直装 zip 安装新实例，或至少删除旧版本中的 `AppliedEnergistics2-Supergiant-*.jar` 与 `AppliedCompatibility.jar` 后再放入新 Jar，**新旧两个 AE2S/AC Jar 同时存在会导致启动崩溃**。
3. **必须使用 Java 21**：仍推荐 Eclipse Adoptium Temurin 21（64 位），内存建议 6G~8G；不要使用 Java 8。
4. **导入方式**：
   - PCL2：将 `GTLite-AE2S-1.2.0-HMCL-PCL2.zip` 拖入 PCL2；
   - HMCL：拖入 `GTLite-AE2S-1.2.0-Prism-MultiMC.zip`，或解压 HMCL-PCL2 包后添加其中的 `.minecraft`；
   - Prism / MultiMC：从压缩包导入 `GTLite-AE2S-1.2.0-Prism-MultiMC.zip`。
5. **专用服部署**：请从完整 `stage5/full` 出发，按 `SERVER-MOD-EXCLUSIONS.md` 第 1 节移除仅客户端 Mod（`Nothirium`、`RenderLib` 必须成对移除）；不要把 `stage3b` 当作服务端包。

---

## 八、验证状态与重点实机复核项

- 发布前已完成：AE2S/AC 离线单元测试与回归测试、专服安全相关字节码/单测检查、`stage5/full` 与仓库配置/任务书/Groovy 逐文件 SHA256 比对、`MOD-INVENTORY-1.2.0.md` 与 `SHA256SUMS.txt` 全量哈希核对、打包脚本自动校验（zip 可打开、必需条目齐全、黑名单/脏文件命中 0、顶层 Mod 数与源目录一致）。
- 按发布流程约束，本次打包未启动 Minecraft 客户端；首次实机运行建议重点核对：
  - 各 AE 终端/样板终端/星图/JEI 搜索的中文与拼音匹配、样板终端过滤高亮；
  - 模糊输出总线空转不再消耗额度、样板供应器组显示 GT 机器图标不再报错；
  - F9 区块边界只触发一次；EnderIO 普通/致密 ME 导管可正常联网；
  - IngameIME 中文输入与候选框、焦点切换正常（日志可出现 `Successfully obtained window handle` / `InputContext has created!`）；
  - 专用服加载 ME 输入/输出组装机无 I18n 崩溃，跨存档/断线重连无旧 IME 候选残留；
  - Nothirium + RenderLib 启动无崩溃，进入世界后区块渲染正常。
