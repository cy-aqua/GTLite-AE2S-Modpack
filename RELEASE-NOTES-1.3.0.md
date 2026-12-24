# GTLite-AE2S 1.3.0 整合包更新内容

> 适用版本：`GTLite-AE2S 1.3.0`（HMCL/PCL2、Prism/MultiMC 客户端直装包与无头专用服务端包）
> 运行环境：Minecraft `1.12.2` + Forge `14.23.5.2860` + 64 位 **Java 21**（GameFixerUpper / RFB + LWJGL 3.4.3）
> 发布内容：`GTLite-AE2S-1.3.0-HMCL-PCL2.zip`、`GTLite-AE2S-1.3.0-Prism-MultiMC.zip`、`GTLite-AE2S-1.3.0-Server.zip`
> 同目录随附文档：`README-启动说明.txt`、`README-玩家测试指南.md`、`MOD-INVENTORY-1.3.0.md`、`SERVER-MOD-EXCLUSIONS.md`、`SHA256SUMS.txt`

本次 **1.3.0** 完整覆盖 GitHub `v1.2.0` 标签（`2d9d73b`）之后的全部正式更新，重点落地 **AE2 Supergiant 合成计算引擎重写（`717d6d356`）与发信器/切换总线崩服修复（`ece7d3612`）**、**AppliedCompatibility（`c390797`）全套双端/GT/合成站/编程电路修复**、**GTLiteCore 原包同步** 以及 **专用服 Mod 裁剪与配置收口**。完整 Mod 文件名、大小、SHA256、许可证与来源见 `MOD-INVENTORY-1.3.0.md`；整包与逐 Mod 校验值见 `SHA256SUMS.txt`。

---

## 一、版本概览

| 模块 | 版本 / 标识 | 核心变化 |
|---|---|---|
| **AE2 Supergiant Forge（AE2S）** | `1.1.7-forge.1.0.0+663349d47` | 合并 `717d6d356`（统一用料计划、混合缺料图局部批量、单机/专服统一 30 秒预算与异常隔离阶段日志、GT 配方暂停放大根治）与 `ece7d3612`（发信器联动切换总线重入崩服修复）；另含扳手拆除、专服安全、互贴接口同步、样板编码/JEI 可合成加号高亮与重载不丢线缆修复（不拉取上游 AE2S 新变更） |
| **AppliedCompatibility（AC）** | `1.0.0+c390797` | 覆盖 `v1.2.0` 标签（`3660610`）后的全部 19 笔正式提交：含 `item:140-145` 兼容与 `@Mixin` 清理、合成站/工作台修复、编程电路与幽灵槽修复、专服类隔离与 `ServerSideSafetyTransformer` 修复、ME 输出容量同步共享 GT 控制器与防误删机器守卫 |
| **GTLiteCore** | `gtlitecore-1.0.0.jar`（原包零改动） | 同步更新至 `15,346,988 B`（SHA256 `612039577A0C2C0B3AF84E03334EEA5AAB3B725FED97B5237B065343A7477A81`），并通过 AC 对齐回归与生产引导校验 |
| **配置 / 脚本 / 专用服包** | `GTLite-AE2S-Modpack v1.3.0` | 关闭旧版 FunctionalStorageLegacy AE2 兼容、修复 Chisel `certus` 组赛特斯石英注册、按字节码实测校准专用服 30 项必排仅客户端 Mod 清单（新增排除 `shutupmodelloader` 与 `ftbq`，保留含真实服务端逻辑的 4 个 Mod），并保持生产调试日志开关全关 |

本版客户端直装包共打包 **94 个顶层 `mods/*.jar` + 1 个子目录运行前置 Jar（`mods/1.12.2/ChickenASM-1.12-1.0.2.7.jar`）= 95 个 Jar**，与 `stage5/full/mods` 逐项一致；专用服务端包自动排除仅客户端 Mod 与客户端 Groovy 脚本，并附带仅服务端运维 Mod `spark-1.5.2-forge-1.12.2.jar`。

---

## 二、模块一：AE2 Supergiant Forge（`1.1.7-forge.1.0.0+663349d47`）

- Jar：`AppliedEnergistics2-Supergiant-1.1.7-forge.1.0.0+663349d47-all.jar`（`30.86 MB` / `32,355,111 B`，SHA256 `975E7258E604361EE0C48FB5E52EECD0BBB395DDF45FA3563EDFAB204BB5F5DF`）
- 合并基线：由 `main` 节点 `ece7d3612` 与合成优化分支 `717d6d3564e49f59127b1ac6958f63a3c5d971d8` 零冲突合并产生（commit `663349d4785e5892ccb4e72b8d0eee6e57bfe0b4`），未拉取上游 AE2S 新提交。

### 1. 合成计算引擎重写与实机提速（`717d6d356`）

- **统一用料计划与循环/共享种子保护**：引入 `AllocationPlan` / `RecipeTransition` / `PlanVersionToken` / `ResumableGridSearch` / `RecipeVersionTracker`，使规划、回放（Replay）与发配遵循一致的资源分配；补齐跨预算续算、库存/样板/配方版本失效取消，以及同 SCC 共享种子与非对称零净环顺序守卫（`2301d730d`），防止共享唯一种子被非循环精确分支提前消耗导致假可行停滞。
- **混合缺料图局部批量与索引视图（`202b02aa9`）**：新增 `IndexedInventory`、`CraftingReplayWakeups`、`ZeroNetCycleHelper`，在包含不可替代根节点、可替代子树与双向零净转换环的混合拓扑下支持局部安全批量、多任务装配批量与就绪唤醒，并修复 `AECraftingPattern.isInputCandidate` 的 3×2-in-3×3 有序槽位匹配边界。
- **单机/专服统一墙钟预算与异常隔离阶段日志（`7d714ec53` / `8012a91f4`）**：修复原先因按物理侧判断导致单机内置服 `wallDeadline=0`（无 30 秒超时保护）的问题，改为单机内置服与专用服统一受 `craftingCalculationLimitSeconds`（默认 30 秒，`0` 禁用）约束；在 `craftingPerformanceLog=true`（生产默认 `false`）时即时输出 `submit`/`run`/`compute`/`repair`/`publish` 阶段日志，并对日志及字段格式化异常做严格隔离（不覆盖正常计划、原异常或 `Future`，且不吞致命 `VirtualMachineError`/`ThreadDeath`）。
- **根治 GT 配方 Replay 暂停放大（`717d6d356`）**：修复 `GTShapedOreRecipe`/`GTShapelessOreRecipe` 重写 `getRemainingItems` 导致装配批量被归零（改为现场返回空剩余物时允许安全批量，耗耐久/返容器仍保守逐次兜底）、`valid` 缓存上限仅 256 导致 GT 多元数据物品频繁抖动切主线程（扩容至 16,384），以及 `repairContents()` 跳过 `runs()` 与 `lacking()` 每次只 +1 的 $O(k^2)$ 重试放大问题；同时完整保留 `handlePausing()` 与每 tick 调度公平性。
- **实机验证效果**：在单机真实 GT 存档下单 1,000 / 10,000 / 100,000 自动维护仓，由原先 30 秒超时 / 103 秒卡顿降至 **0.12–1.92 秒**完成规划与回放。

### 2. 服务器重入崩服修复（`ece7d3612` / `7a2c1c7d8`，`item:206`）

- 修复 AE 网络通电状态变化或合并时，**发信器（`AbstractLevelEmitterPart` / `StorageLevelEmitterPart`）**更新红石信号触发相邻**切换总线（`ToggleBusPart`）**重入 `GridConnection.mergeGrids`，进而导致 `GridEnergyStorage.removeNode` 抛出 `IllegalStateException: Removing a node from energy storage while it has no nodes` 崩服的问题。
- 保障 `Grid.add` 服务注册顺序与 `GridNode` / `GridPropagator` / `GridConnection.mergeGrids` / `ToggleBusPart` 在重入更新下的节点能量存储一致性，并新增 `GridMergeEnergyReentrancyTest`（10 项真实方块/部件集成测试全绿）。

### 3. 功能、专服安全与稳定性修复（`2ba264551..9c7ba72c1`）

- **扳手拆除掉落修复（`1c9f6880c`，`item:151`）**：修复样板供应器拆下时升级卡丢失，以及线缆总线、ME 箱子、IO 口与集群拆除掉落异常。
- **专用服安全隔离（`24818ca94` / `bb954851e`，`item:152`）**：确保 GUI 恢复、显示名解析、渲染逻辑及 Tiny TNT 客户端特效严格与专用服线程隔离，世界卸载保持在服务端线程执行。
- **双网络接口与存储总线互贴同步（`4a735bf02`，`item:172`）**：修复双 AE 网络通过 ME 接口与存储总线互贴时库存视图不刷新或回弹的问题，且不反射循环库存。
- **样板编码终端与 JEI 加号高亮（`0e048c2b1`，`item:173`）**：在样板编码终端与 JEI 界面高亮显示网络中可自动合成的原料。
- **重载/保存后线缆静默消失修复（`9c7ba72c1`，`item:174`）**：修复世界卸载与反复保存过程中线缆宿主及节点数据丢失导致 AE 线缆静默消失的问题。
- **其余细节改进**：修复损坏石英切割刀参与切割配方、优化 Forge 流体渲染与 JEI/HEI 配方转移、补全机器箭头跳转 JEI 配方类别、修复合成残余复用与模糊终端校验等。

---

## 三、模块二：AppliedCompatibility（`1.0.0+c390797`）

- Jar：`AppliedCompatibility-1.0.0+c390797-all.jar`（`949.0 KB` / `971,740 B`，SHA256 `5B3B6011E3B4EAFEF0A32843300BBC9B5418768B7CB107C4A3F4637F2975F3B2`）
- 说明：自 1.3.0 起 Jar 文件名规范为 `AppliedCompatibility-1.0.0+<hash>-all.jar`（手动增量覆盖时务必先删除旧版 `AppliedCompatibility.jar`）。本版已显式对齐 `663349d47-dev.jar` 编译并通过全部 304 项离线测试。

### 1. 兼容修复与运行期清理（`00f82f3..4c4cd07`，`item:140-145`）

- 补齐预标注 `@ObjectHolder` 字段注解并增加客户端空声音播放防崩守卫（`item:140`）；
- 配对 ScalingGUIs 提示框 GL 矩阵 `push/pop`，修复矩阵栈下溢（`item:141`）；
- 桥接旧版 `BlockTinyTNT` 并重定向 GTLite `FlintAndSteelToolBehavior`（`item:142`）；
- 扩展 AE2S 配方转移中的多材质 GregTech 工具候选匹配（`item:143`）；
- 修复 GregTech 工作台与 Crafting Station 审计缺陷并消除运行期 `@Mixin` 引用与 mixin 包内部类（`item:144`）；
- 修复 FunctionalStorageLegacy、AE2Additions `WindowsShellNotifier`、GTLite AE 物品源桥接、GT 终端搜索引擎、CircuitCard 扩展供应器选择与 `appeng.api` 兼容问题（`item:145`）。

### 2. 合成站与工作台修复（`57763c9` / `abb0dd6` / `9592ee6`，`item:144/146/147`）

- 修复 Crafting Station 晚绑定 `player_inventory` 槽位 Shift+点击失效；
- 修复专用服 Crafting Station Shift+点击触发 `Slot.isEnabled` `NoSuchMethodError`；
- 修复 Crafting Station 缺材料红色提示数量与实时库存可用性同步刷新。

### 3. 编程电路、幽灵槽与 HEI 联动修复（`23d18e0` / `29f5b07` / `69ff458` / `69b5c32` / `7f80d04`，`item:148/149/150/153`）

- 修复专用服手持 GregTech 编程电路切换配置回弹（`IntCircuitBehaviour` Shift 判定与同步）；
- 修复老 MUI1 幽灵编程电路槽 Shift+左键选择弹窗异常；
- 修复编程电路卡在专用服的 `MethodHandles` 绑定问题；
- 修复 HEI 编程电路导入开关提前返回绕过问题，并将客户端专用 HEI 转移桥接从 `CircuitCardAbiBridge` 拆出隔离。

### 4. 双端类安全与 GT 共享控制器联动（`d50d566` / `308364e` / `9d8c531` / `c390797`）

- 全面加固 AppliedCompatibility 与第三方桥接的专用服侧类安全隔离（`d50d566`），修复 `ServerSideSafetyTransformer` 在 coremod 引导期的 `ClassCircularityError`（`308364e`）；
- 修复 ME 输出总线/仓容量变化未通知共享 GregTech 多方块控制器（如化学反应釜卡停）的问题（`item:170`）；
- 加固 GT 数量操作守卫并防止孤立 Holder 误删已放置机器/ME 输入总成（`item:171`）。

---

## 四、模块三：GTLiteCore、配置脚本与专用服包收口

- **`gtlitecore-1.0.0.jar`（原包零改动）**：同步更新为 `14.64 MB`（`15,346,988 B`，SHA256 `612039577A0C2C0B3AF84E03334EEA5AAB3B725FED97B5237B065343A7477A81`）。
- **配置与 Groovy 配方修正（`096339e`）**：
  - `config/functionalstoragelegacy.cfg` 关闭旧版 `B:enableAE2Compatibility=false`，避免旧 AE2-EL 兼容路径与 Supergiant 冲突；
  - `groovy/loader/recipe/Chisel.groovy` 清理 Chisel `certus` 组无效 `minecraft:air` 变体，并将 6 个 AE2S 赛特斯石英方块注册至 `certus` 组。
- **专用服 Mod 裁剪校准（`e474749`，`item:152`）**：
  - 经字节码核验，保留含真实服务端逻辑的 `morfonica-in-minecraft-1.12.2-1.0.1.jar`、`chatcalculator-1.0.1.jar`、`CraftingTweaks_1.12.2-9.0.1.jar` 与 `JustEnoughCalculation-1.12.2-3.2.7.jar`；
  - 将纯客户端触发崩服/仅 GUI 的 `shutupmodelloader-1.12.2-1.0.0.jar` 与 `ftbq-1.0.1.jar` 归入 `SERVER-MOD-EXCLUSIONS.md` 与 `build-server-pack.ps1` 强制排除清单（现共 30 项必排仅客户端 Mod）；
  - 专用服包继续自动附带仅服务端运维 Mod `spark-1.5.2-forge-1.12.2.jar`（SHA256 `0454AA68C94B097EF218CE79A65438FD10F5D1F756F86BAD015A78DD4BBD6776`）。
- **生产配置确认**：`config/ae2.cfg`（`craftingPerformanceLog=false`、`debugLogging=false`、`debugEnergy=false`、`blockUpdateLog=false`、`showDebugGuiOverlays=false`）与 `config/AppliedEnergistics2/AppliedEnergistics2.cfg`（`CraftingLog=false`、`DebugLogging=false`）全部保持关闭状态，避免玩家端刷屏写日志。

---

## 五、升级与安装提示

1. **先备份存档**：升级前请备份旧版本的 `saves/`、`options.txt`、`hei_bookmarks.ini` 与 `journeymap/`。
2. **清理旧 Jar，切勿混装**：若手动替换 Jar，请务必同时删除旧版 `AppliedEnergistics2-Supergiant-*.jar` 以及旧文件名 `AppliedCompatibility.jar` / `AppliedCompatibility-*.jar`，再放入 1.3.0 新 Jar（新旧共存会导致启动崩溃）。
3. **必须使用 Java 21**：推荐 Eclipse Adoptium Temurin 21（64 位），内存建议 `6G ~ 8G`；不要使用 Java 8。
4. **导入方式**：
   - **PCL2**：将 `GTLite-AE2S-1.3.0-HMCL-PCL2.zip` 直接拖入 PCL2，并在版本设置中手动指定 Java 21；
   - **HMCL**：直接拖入 `GTLite-AE2S-1.3.0-Prism-MultiMC.zip`，或解压 HMCL-PCL2 包后添加其中的 `.minecraft` 目录；
   - **Prism / MultiMC**：选择「从压缩包导入」导入 `GTLite-AE2S-1.3.0-Prism-MultiMC.zip` 并指定 Java 21；
   - **专用服**：解压 `GTLite-AE2S-1.3.0-Server.zip`，按 `README-开服说明.txt` 同意 EULA 并使用 Java 21 启动。

---

## 六、发版前验证记录

- **AE2 Supergiant Forge（`663349d47`）**：GraalVM JDK 25 离线执行 `verifyNoJavaStreams`、`ae2.crafting.*` + `ae2.me.GridMergeEnergyReentrancyTest` 共 **75 套件 / 1,977 用例全绿（0 失败 / 0 跳过）**，`jar`、`shadowJar`、`reobfShadowJar`、`verifyProductionBootstrap` 全部通过；并通过 Grok 只读交叉复审（`PASS`）。
- **AppliedCompatibility（`c390797`）**：显式对齐 `663349d47-dev.jar` 编译，GraalVM JDK 25 离线执行 `verifyNoJavaStreams` 与全量测试共 **43 套件 / 304 用例全绿（0 失败 / 0 跳过，含 19 项专服守卫回归）**，`shadowJar`、`reobfShadowJar`、`verifyProductionBootstrap` 全部通过。
- **双端整合包打包与校验**：`build-modpack-a.ps1` 与 `build-server-pack.ps1` 自动校验全部 3 个 zip 可打开、必需条目齐全、黑名单/运行期脏文件命中为 0、顶层 Mod 数量与 `stage5/full/mods` 严格一致，全部发布产物与 Mod 哈希统一记入 `SHA256SUMS.txt`。
