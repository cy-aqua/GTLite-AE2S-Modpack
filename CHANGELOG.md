# Changelog

## v1.3.0 (2026-12-24)

> 完整更新说明见 [RELEASE-NOTES-1.3.0.md](RELEASE-NOTES-1.3.0.md)。

### AE2 Supergiant Forge 升级至 `v1.1.7-forge.1.0.0+663349d47`
- Jar：`mods/AppliedEnergistics2-Supergiant-1.1.7-forge.1.0.0+663349d47-all.jar`（32,355,111 B，SHA256 `975E7258E604361EE0C48FB5E52EECD0BBB395DDF45FA3563EDFAB204BB5F5DF`），基于 `2ba264551` 向前演进并合并合成计算引擎重写（`717d6d356`）与发信器/切换总线重入崩服修复（`ece7d3612`，`item:206`），不拉取上游 AE2S 新变更。
- **合成计算性能与稳定性重写（`717d6d356`）**：引入统一用料计划 `UnifiedPlan`、跨预算续算与版本失效取消、循环 SCC/共享种子顺序守卫（`2301d730d`）、混合缺料图索引库存视图与局部/多任务装配批量及零净转换环加速（`202b02aa9`）、单机内置服与专用服统一的 30 秒墙钟预算及异常隔离即时阶段日志（`7d714ec53`/`8012a91f4`），并修复 GT 配方重写 `getRemainingItems` 误杀装配批量、`valid` 缓存扩容（256→16384）及 `repairContents`/`lacking` 暂停放大问题。
- **服务器重入崩服与核心稳定性修复**：修复发信器联动切换总线触发 `GridConnection.mergeGrids` 重入导致 `GridEnergyStorage.removeNode` 崩服（`ece7d3612`，`item:206`）；补齐扳手拆除掉落（`1c9f6880c`，`item:151`）、专用服 GUI/名称/渲染安全隔离（`24818ca94`，`item:152`）、双网络 ME 接口与存储总线互贴实时同步不回弹（`4a735bf02`，`item:172`）、样板编码终端与 JEI 可合成原料加号高亮（`0e048c2b1`，`item:173`）以及存档反复保存/卸载后线缆宿主与节点静默消失修复（`9c7ba72c1`，`item:174`）。

### AppliedCompatibility 升级至 `1.0.0+c390797`
- Jar：`mods/AppliedCompatibility-1.0.0+c390797-all.jar`（971,740 B，SHA256 `5B3B6011E3B4EAFEF0A32843300BBC9B5418768B7CB107C4A3F4637F2975F3B2`，由旧文件名 `AppliedCompatibility.jar` 规范化），对齐最新 `663349d47-dev.jar` 编译并全量通过 304 项离线测试与生产引导校验。
- 完整覆盖 GitHub `v1.2.0` tag（`3660610`）之后的全部更新：包含 `item:140-145`（`4c4cd07`）FunctionalStorageLegacy/ScalingGUIs/TinyTNT/GT 工具转移与运行期 `@Mixin` 清理；合成站与工作台晚绑定 Shift+点击、专服 `Slot.isEnabled` `NoSuchMethodError` 与实时缺料同步（`item:144/146/147`）；编程电路专服切换回弹、老 MUI1 幽灵编程电路槽弹窗、编程电路卡专服 `MethodHandles` 绑定与 HEI 电路导入开关隔离（`item:148/149/150/153`）；专服双端类隔离与 `ServerSideSafetyTransformer` `ClassCircularityError` 修复（`d50d566`/`308364e`）；ME 输出容量变化通知共享 GT 控制器及数量操作/孤立 Holder 防误删守卫（`9d8c531`/`c390797`）。

### GTLiteCore、专用服裁剪与发布产物
- `mods/gtlitecore-1.0.0.jar`（上游原包零改动）同步更新至 15,346,988 B（SHA256 `612039577A0C2C0B3AF84E03334EEA5AAB3B725FED97B5237B065343A7477A81`）。
- 涵盖 GitHub `v1.2.0` tag（`2d9d73b`）后全部整合包脚本与专用服修正（`096339e`、`e474749`）：关闭 `functionalstoragelegacy.cfg` 旧版 AE2 兼容、修复 Chisel `certus` 组赛特斯石英注册、专用服必排清单调整为 30 项仅客户端 Mod（保留 `morfonica`/`chatcalculator`/`CraftingTweaks`/`JustEnoughCalculation`，新增必排 `shutupmodelloader` 与 `ftbq`），并确认生产配置调试日志开关均为 `false`。
- `build-modpack-a.ps1` 与 `build-server-pack.ps1` 升版至 `1.3.0`，产出 `GTLite-AE2S-1.3.0-HMCL-PCL2.zip`、`GTLite-AE2S-1.3.0-Prism-MultiMC.zip` 与 `GTLite-AE2S-1.3.0-Server.zip`（附带仅服务端 `spark-1.5.2-forge-1.12.2.jar`），同步新增 `RELEASE-NOTES-1.3.0.md`、`MOD-INVENTORY-1.3.0.md` 并全量刷新 `SHA256SUMS.txt`。

---

## v1.2.0 (2026-12-16)

> 完整更新说明见 [RELEASE-NOTES-1.2.0.md](RELEASE-NOTES-1.2.0.md)。

### AE2 Supergiant Forge 升级至 `v1.1.7-forge.1.0.0+2ba264551`
- 在 `1.1.7-forge.1.0.0+02979b24b` 基础上合入拼音搜索与 P1 修复（`5fa7225a7` / `897653558` / `2ba264551`），Jar：`mods/AppliedEnergistics2-Supergiant-1.1.7-forge.1.0.0+2ba264551-all.jar`（32,170,137 B，SHA256 `2EFA6BCCB91E9FE2DEC16192DA23FA390A48BBF111B28976D17ACE2E3EA0BCA6`）。
- 各 AE 终端/样板/星图/JEI 界面支持可选 JEC 拼音搜索并优化快路径（跳过无用 JEC 调用、缓存字符扫描）；P1 修复样板终端高亮、模糊输出总线 0 搬运不扣额度、`NetworkAmount` 精确与去 NBT 缓存分离、`PatternContainerGroup` GT 机器图标 NPE。

### AppliedCompatibility 升级至 `1.0.0+4c4cd07`
- `mods/AppliedCompatibility.jar`（914,001 B，SHA256 `3184DE1C0196B2E6C3CDB54BB024E7F2818D3C6CB9153367BCFFEB3A0F0E4F14`）：在 `1.0.0+3660610`（F9 区块边界按键双触发修复、EnderIO 普通/致密 ME 导管适配、IngameIME 1.0.2 适配、RenderLib 1.4.5 启动崩溃兼容、专用服 ME 组装机 I18n 崩溃修复与 IME 回调隔离清理）基础上，合入 `item:140-145`（`4c4cd07`）FunctionalStorageLegacy、CraftingStation、GT 终端/工作台/工具转移与 ScalingGUIs 等兼容修复与防崩守卫。

### 优化 Mod 与连锁挖矿
- 新增 `Nothirium 0.4.9-beta` + `RenderLib 1.4.5`（仅客户端）与 `OreExcavation 1.4.150`（配合 `GtOreExcavation.groovy` 实现 GT 混合矿脉整脉连锁）；关闭 RenderLib OpenGL 调试输出（`crashOnError=false`）并清理测试期脏配置、解除三个运行时文件跟踪。

### 任务书、配方、配置与发布文档
- BetterQuesting AE 章节（49 页 / 全量 669 JSON）按 AE2 Supergiant 物品与命名空间重构，同步 `ACMEAssemblyRecipes.groovy` 与 `AppliedAdditions.groovy` 等 Groovy 配方；新增 `SERVER-MOD-EXCLUSIONS.md` 专用服客户端排除清单，新增 `MOD-INVENTORY-1.2.0.md`（94 顶层 + 1 子目录 = 95 个 Jar）并全量刷新 `SHA256SUMS.txt`。
- `item:140-145` 配置/脚本/专服排除修复（`096339e`）：`config/functionalstoragelegacy.cfg` 关闭旧版 `enableAE2Compatibility`；`groovy/loader/recipe/Chisel.groovy` 清理 Chisel `certus` 组无效 `minecraft:air` 并将 6 个 AE2S 赛特斯石英方块注册至内置 `certus` 组（`groovy/loader/recipe/AppliedEnergistics2.groovy` 仅同步更新注释）；`SERVER-MOD-EXCLUSIONS.md` 与 `build-server-pack.ps1` 将 `shutupmodelloader-1.12.2-1.0.0.jar` 归为专用服必排仅客户端 Mod（必排清单共 31 项）。
- `build-modpack-a.ps1` 与 `build-server-pack.ps1` 产出 `dist/release-1.2.0/` 下 `GTLite-AE2S-1.2.0-HMCL-PCL2.zip`、`GTLite-AE2S-1.2.0-Prism-MultiMC.zip` 与 `GTLite-AE2S-1.2.0-Server.zip`（专用服附带仅服务端 Spark 1.5.2），客户端包随附 `RELEASE-NOTES-1.2.0.md`、`MOD-INVENTORY-1.2.0.md`、`SERVER-MOD-EXCLUSIONS.md` 并排除运行时脏文件；同步更新 `README.md`、`README-玩家测试指南.md` 与 `README-启动说明.txt`。

---

## v1.1.0 (2026-12-14)

### 升级 AE2 Supergiant Forge 版至 `v1.1.7-forge.1.0.0+02979b24b`
- **合入上游 v1.1.4..v1.1.7 (`da78ceb8b`)**：升级 `mods/AppliedEnergistics2-Supergiant-1.1.7-forge.1.0.0+02979b24b-all.jar`（30.68 MB / 32,166,279 B，SHA256 `5CEDF934860DB1D207F1AD17EE92F089F42974DC10FDF61B9921C278599F0448`）。
- **核心改进与修复**：
  - 修复共享合成输入计算与不可用配方路径恢复（`da78ceb8b`）；
  - 优化运行时热路径并支持扩展世界高度（`003e5ab9d`）；
  - 修复 AE 界面中 HEI 客户端功能失效（`#142`）、返回上一级 UI 异常（`#141`）及无线通用终端（WUT）界面更新问题（`ff4422e1c`）；
  - 保留 Forge 版 `Blitter.beginBatch()` GL 状态恢复、GTCEu EU P2P（5% 固定损耗）、GT 样板仓名称/图标解析与 `enableVanillaAeRecipes` 隔离开关，并保持 Java 21 兼容。

### 集成 Applied-Additions-Forge (`v1.0.2-forge.1.0.1+9f8dfcb`)
- **新增模组集成**：集成 `cy-aqua/Applied-Additions-Forge`（`mods/ae2additions-1.0.2-forge.1.0.1+9f8dfcb.jar`，528.8 KB / 541,445 B，SHA256 `7500B935EAF24E88BD8AD8AD2498E4D6B1EF27DCDA0ED4709E29B3E85DCC7A9D`），完成 fastutil 全量重定位至 `ae2.shadow.fastutil.*`、`WindowsShellNotifier` LWJGL3/SDL 反射适配及无线通用终端全页签工具栏补全，并与现有 `YM-Additions` 共存。
- **GT 递进配方与配置**：新增 `groovy/loader/recipe/AppliedAdditions.groovy`（GTCEu 分阶配方）、同步 `config/ae2additions.cfg` 与 `config/ae2.cfg`（`wirelessTerminalSelectorExpanded`），并完善 `docs/applied-additions-evaluation.md`。

### 升级 GTLiteCore 至上游 Nightly `086be96` / `7b9bb5e` 并同步 21 个 BQ 任务描述
- **上游核心升级**：升级 `mods/gtlitecore-1.0.0.jar` 至上游 `GregTech-Lite-Modpack` Nightly `086be96`（`gtlitecore` `7b9bb5e`，14.60 MB / 15,305,556 B，SHA256 `36460437B6E10BD6708C010E69A707DD3F43F125E9D39D257D9E846B0DF6B9F8`），并通过 `AppliedCompatibility` 离线回归与 `verifyProductionBootstrap` 验证。
- **BetterQuesting 任务描述同步**：精准合入上游 `c056017..086be96` 中更新的 21 个 BetterQuesting 任务描述 JSON（`config/betterquesting/DefaultQuests/Quests/...`），严格保留全部自改配置与 Groovy 脚本。

### 打包、文档与合规整理
- **打包脚本与清单更新**：`build-modpack-a.ps1` 升级至 `1.1.0`（输出至 `dist/release-1.1.0/`，产出 `GTLite-AE2S-1.1.0-HMCL-PCL2.zip` 与 `GTLite-AE2S-1.1.0-Prism-MultiMC.zip`），新增 `MOD-INVENTORY-1.1.0.md` 精确记录全部 91 个顶层 Jar + 1 个子目录 Jar（总计 92 个 Jar）的大小与 SHA256。
- **文档清理**：移除历史冗余表述，更新 `README.md`、`README-玩家测试指南.md` 与 `README-启动说明.txt`。

---

## v1.0.0 (2026-12-14)

### 初始发布
- **AE2 Supergiant Forge 版（Java 21 + RFB/GameFixerUpper）**：集成 `AppliedEnergistics2-Supergiant`（commit `eb31631d2` / `78a442a83`）与 `AppliedCompatibility`（commit `b6c87c0` / `4a38c57`）。
- **GT 科技树配方重写与清洗**：启用 `enableVanillaAeRecipes=false` 隔离原版科技树配方，全面接入 GTCEu/GTLiteCore 组装机、成型机、化学浸洗机等递进配方，隐藏恩特罗/压印模板/原版机器与共存材料，关闭陨石坑地形与天石生成。
- **GT 样板仓 & 大型量子存储增强**：支持一键退回滞留材料、双 5×4 滞留材料浮窗、只读镜像与 9 秒穿透红框定位、样板编码终端改名与上传，以及大型量子存储阵列 O(1) 增量同步与 4 态权限控制。
- **附属兼容加固**：接入 `ae2gtaddon:circuit_card`（含 `PendingSend / sendStacksOut` 严格先设电路再进料守卫）与 `ymadditions:network_hub`。
- **直装包与界面适配**：提供 `HMCL-PCL2` 与 `Prism-MultiMC` 双格式直装包，预置 RFB/LWJGL3/ASM9 运行库与窗口/全屏主菜单响应式布局。