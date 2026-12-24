# 专用服 Mod 排除清单（仅客户端 Mod）

> 适用范围：基于 `stage5\full` 搭建 **Minecraft 1.12.2 + Forge 14.23.5.2860 专用服务器** 时，从 `mods\` 目录中移除以下仅客户端 Mod。  
> 本清单按当前 `stage5\full\mods\` 实际 Jar 文件名整理，只说明客户端/服务端部署边界；最终 mod 版本与 SHA256 仍以 [MOD-INVENTORY-1.3.0.md](MOD-INVENTORY-1.3.0.md) / `SHA256SUMS.txt` 统一更新结果为准。

## 1. 必须从专用服 `mods\` 移除的仅客户端 Mod

下列 Mod 负责渲染、界面、字体、按键、菜单、提示框、地图客户端显示或客户端启动画面；专用服无需加载，建议一律不要放入服务端 `mods\` 目录（客户端整合包内保持原样即可）。

| # | Jar 文件名 | modid | 类型 / 说明 |
|---:|---|---|---|
| 1 | `Nothirium-1.12.2-0.4.9-beta.jar` | `nothirium` | 区块渲染器；Manifest `ModSide: CLIENT`，仅客户端 |
| 2 | `RenderLib-1.12.2-1.4.5.jar` | `renderlib` | 渲染工具库；Manifest `ModSide: CLIENT`，Nothirium 依赖 |
| 3 | `Blur-1.0.4-14.jar` | `blur` | 主菜单/界面背景模糊 |
| 4 | `SmoothFont-mc1.12.2-2.1.4.jar` | `smoothfont` | 字体渲染优化 |
| 5 | `fancymenu_forge_2.14.9_MC_1.12-1.12.2.jar` | `fancymenu` | 主菜单与界面定制（仅客户端） |
| 6 | `konkrete_forge_1.6.1_MC_1.12-1.12.2.jar` | `konkrete` | FancyMenu 的客户端前置库 |
| 7 | `CustomLoadingScreen-1.12.2-1.5.9.jar` | `customloadingscreen` | 自定义加载画面 |
| 8 | `FpsReducer-mc1.12.2-1.20.jar` | `fpsreducer` | 客户端帧率限制/降低 |
| 9 | `ingameime-1.0.2.jar` | `ingameime` | 游戏内输入法（IME）支持 |
| 10 | `ItemBorders-1.12.2-forge-1.2.0.jar` | `itemborders` | 物品稀有度边框提示 |
| 11 | `itemzoom_1.12.2-1.11.jar` | `itemzoom` | JEI/物品栏缩放预览 |
| 12 | `obscure_tooltips-forge-1.12.2-3.10.2.jar` | `obscure_tooltips` | 提示框外观定制 |
| 13 | `DuraDisplay-1.7.jar` | `duradisplay` | 耐久显示 |
| 14 | `minieffects-2.3.2.jar` | `minieffects` | 客户端视觉效果 |
| 15 | `Controlling-3.0.12.4.jar` | `controlling` | 按键冲突搜索界面 |
| 16 | `keywizard-1.12.2-1.7.3.jar` | `keywizard` | 按键绑定向导 |
| 17 | `modnametooltip_1.12.2-1.10.1.jar` | `modnametooltip` | 物品 Mod 名称提示 |
| 18 | `moreoverlays-1.15.1-mc1.12.2.jar` | `moreoverlays` | 区块/光照等客户端叠加显示 |
| 19 | `mousetweaks-1.12.2-3.1.5.jar` | `mousetweaks` | 鼠标拖拽/批量移动增强 |
| 20 | `PickUpNotifier-v1.1.5-1.12.2.jar` | `pickupnotifier` | 拾取物品提示 |
| 21 | `scalingguis-1.12.2-1.0.3.1.jar` | `scalingguis` | 界面缩放（客户端 HUD/GUI） |
| 22 | `hecharacters-1.12.2-1.4.1.jar` | `hecharacters` | Had Enough Characters：中日韩字符渲染/拼音搜索客户端侧 |
| 23 | `jecharacters-1.12.0-3.7.4.jar` | `jecharacters` | Just Enough Characters：JEI/HEI 拼音搜索客户端侧 |
| 24 | `fancyoutlines-1.12.2-1.0.3.jar` | `fancyoutlines` | 方块轮廓渲染 |
| 25 | `betterchat-1.4.jar` | `betterchat` | 聊天界面增强 |
| 26 | `catalogue-1.0.8-1.12.2.jar` | `catalogue` | Mod 列表界面（仅客户端） |
| 27 | `journeymap-1.12.2-5.7.1p3.jar` | `journeymap` | JourneyMap 客户端包；专用服不需要客户端地图渲染。若需要服务端 WebMap/共享地图，请另行按 JourneyMap 官方服务端方式部署，不要直接把完整客户端包当作服务端必需 Mod |
| 28 | `[MC-1.12.2] Key Binding Patch v1.3.3.3 - 2024-12-1.jar` | `key_binding_patch` | 按键绑定补丁；仅含 `com.kbp.client.*` 客户端类与客户端 Mixin（`FMLCorePlugin: com.kbp.client.EarlyMixinInit`），实机专用服验证必须移除 |
| 29 | `shutupmodelloader-1.12.2-1.0.0.jar` | `shutupmodelloader` | 抑制客户端模型加载日志；`@Mod` 未声明 `clientSideOnly=true` 且在 `preInit` 直接引用客户端专用类 `net.minecraftforge.client.model.ModelLoaderRegistry$LoaderException`，专用服加载会触发启动崩溃，必须移除 |
| 30 | `ftbq-1.0.1.jar` | `ftbq` | 纯客户端任务书快捷按钮；仅含 `FTBQ` 与 `@EventBusSubscriber(Side.CLIENT)` 的 `FTBQ$EventHandler`，监听 FTBLib `CustomClickEvent` 打开 BetterQuesting `GuiScreen`，零服务端逻辑 |

> 说明：第 5、6 项（FancyMenu 与 Konkrete）必须成对移除；第 1、2 项（Nothirium 与 RenderLib）也必须成对移除。  
> 字节码核验补充：`morfonica-in-minecraft-1.12.2-1.0.1.jar`（注册 5 个玩偶方块/物品与合成配方，且 `@SidedProxy` 正确分离客户端代理）、`chatcalculator-1.0.1.jar`（仅订阅 `ServerChatEvent`，无任何 `net.minecraft.client.*` 引用）与 `CraftingTweaks_1.12.2-9.0.1.jar`（注册 6 个 `Side.SERVER` 数据包及服务端网格提供器）均含真实服务端玩法逻辑，已从必排清单移出并保留在专用服包中；`ftbq-1.0.1.jar` 为纯客户端 GUI 按钮 Mod，已补入本清单强制排除。  
> 以上仅客户端 Mod 对应的 `config\fancymenu`、`config\konkrete`、`config\customloadingscreen`、`config\smoothfont`、`config\scalingguis`、`config\ingameime`、`config\fpsreducer`、`config\obscuria`、`config\duradisplay`、`config\itemborders`、`config\itemzoom`、`config\keywizard`、`config\key_binding_patch.cfg`、`config\MoreOverlays`、`config\mousetweaks`、`config\pickupnotifier`、`config\betterchat`、`config\catalogue`、`config\HadEnoughCharacters`、`config\JustEnoughCharacters`、`config\fancyoutlines` 等客户端配置，以及 `fancymenu_setups\`、`fontfiles\`、`resourcepacks\`（客户端资源）在专用服均可省略。

### 1.1 必须从专用服排除的仅客户端 GroovyScript 脚本（实机开服验证）

- `groovy/event/TooltipEventHandler.groovy`：监听 Forge `ItemTooltipEvent` 并引用客户端专用类 `net.minecraft.client.util.ITooltipFlag`，在无头专用服 `preInit` 阶段会触发 `java.lang.NoClassDefFoundError: net/minecraft/client/util/ITooltipFlag`。搭建专用服时必须从服务端 `groovy/` 目录中移除该文件（客户端整合包保留不变）；其余 `groovy/event/MaterialEventHandler.groovy`、`groovy/loader/` 配方与矿辞脚本在专用服均 0 报错通过。
- 本仓库已提供一键可复现服务端打包脚本 [`build-server-pack.ps1`](build-server-pack.ps1)，会自动应用上述全部仅客户端 Mod、配置与脚本排除规则，并将 `server-extras\mods\` 中的仅服务端运维 Mod（见第 3.1 节）一并打包。

## 2. 可选排除的客户端辅助 Mod（不影响服务端玩法）

以下 Mod 主要面向客户端界面/查询，也可从专用服 `mods\` 移除以减小服务端依赖面；若某些客户端整合包要求与服务器 Mod 列表严格一致，可按需保留（它们通常不会导致服务端启动失败）：

| Jar 文件名 | modid | 说明 |
|---|---|---|
| `HadEnoughItems_1.12.2-4.38.1.jar` | `jei` | HEI/JEI 物品与配方查询界面（客户端辅助；服务端包为 GroovyScript JEI 兼容脚本保留） |
| `ResourceLoader-MC1.12.1-1.5.3.jar` | `resourceloader` | 客户端 GUI 资源包加载器（客户端辅助，`build-server-pack.ps1` 默认排除） |
| `CTM-MC1.12.2-1.0.2.31.jar` | `ctm` | 连接纹理渲染（客户端辅助，`build-server-pack.ps1` 默认排除） |

> 注：`JustEnoughCalculation-1.12.2-3.2.7.jar` 与 `CraftingTweaks_1.12.2-9.0.1.jar` 经字节码核验分别注册了服务端物品 `jecalculation:item_calculator`/玩家能力/`Side.SERVER` 数据包和 6 个 `Side.SERVER` 合成网格数据包，已不再列为可选排除项，改为与第 3 节核心玩法 Mod 一起保留在专用服包中；`config\JustEnoughCalculation\` 与 `config\craftingtweaks.cfg` 也一并保留。

## 3. 专用服必须保留的核心 Mod（不得按客户端排除）

- 玩法与核心前置：`AppliedEnergistics2-Supergiant-*.jar`、`AppliedCompatibility-*.jar`、`ae2additions-*.jar`、`ae2gtaddon-*.jar`、`gtlitecore-*.jar`、`gregtech-*.jar`、`ymadditions-*.jar`、`gamefixerupper-*.jar`、`!mixinbooter-*.jar`、`!configanytime-*.jar`、`Forgelin-Continuous-*.jar`、`modularui-*.jar`、`groovyscript-*.jar`、`loliasm-*.jar`、`CodeChickenLib-*.jar` 以及 `mods\1.12.2\ChickenASM-1.12-1.0.2.7.jar`。
- 玩法内容 Mod（GT/EIO/ProjectRed/任务/实用设备等）需按服务端玩法完整保留；`config\betterquesting\`、`config\gregtech\`、`config\ae2.cfg`、`groovy\`、`resources\` 等服务端/整合包玩法数据也不能因为“客户端清理”而删除。
- 经字节码核验含服务端玩法逻辑而必须保留的 Mod：`morfonica-in-minecraft-1.12.2-1.0.1.jar`（5 个玩偶方块/物品与配方）、`chatcalculator-1.0.1.jar`（`ServerChatEvent` 聊天计算器）、`CraftingTweaks_1.12.2-9.0.1.jar`（6 个服务端合成网格数据包）、`JustEnoughCalculation-1.12.2-3.2.7.jar`（计算器物品、玩家能力与 `Side.SERVER` 数据包）。
- 专用服部署时应从完整 `stage5\full` 出发，仅按第 1 节（以及按需第 2 节）移除客户端 Jar；不要把客户端 `options.txt`、`saves\`、`logs\`、`screenshots\` 等运行目录复制到服务端。

### 3.1 仅服务端运维 Mod（不放入 `stage5\full\mods` 与客户端整合包）

以下 Mod 仅面向专用服运维与卡顿诊断，由 `build-server-pack.ps1` 从 `gtlite-minimal-test\server-extras\mods\` 自动并入 `GTLite-AE2S-1.3.0-Server.zip` 的 `mods\` 目录，**不放入 `stage5\full\mods` 或任何客户端发布包**：

| Jar 文件名 | modid | 版本 | 官方来源 / 服务端兼容性说明 |
|---|---|---|---|
| `spark-1.5.2-forge-1.12.2.jar` | `spark` | `1.5.2` | 官方 lucko/spark 1.12.2 Forge 版（CurseForge Project `361579` / File `3245793`，原名 `spark-forge1122.jar`，SHA256: `0454AA68C94B097EF218CE79A65438FD10F5D1F756F86BAD015A78DD4BBD6776`）；选择 `1.5.2` 以严格匹配 `loliasm-5.33.jar` 声明的 `after:spark@[1.5.2]` 依赖约束（使用 `1.6.3` 会触发 FML `MissingModsException`）；`@Mod(acceptableRemoteVersions="*")`，支持**仅服务端安装**（客户端无需安装），提供 `spark tps`、`spark health`、`spark profiler` 等性能分析命令。 |

## 4. Stage3b 说明（重要）

`gtlite-minimal-test\stage3b\full` **仅是最小客户端调试子集，不是服务端包，也不能直接充当专用服**：

- 实际内容为 **20 个 Jar**（`mods\` 下另有 1 个非 Jar 的 `BRIDGE-PLACEMENT.txt` 说明文件）：AE2 Supergiant、AppliedCompatibility、AppliedAdditions、AE2GTAddon、YM-Additions、GregTech、GTLiteCore、HEI、ScalingGUIs、The One Probe、TOP Addons、Universal Tweaks、MorphismLib、GroovyScript、ModularUI、Forgelin、CodeChickenLib、ConfigAnytime、MixinBooter 与 GameFixerUpper，仅用于早期 AE2S/AC 客户端兼容性调试。
- **0 份 BQ 任务书**（`config\` 下无 `betterquesting\` 目录）、**113 个 config 文件**（仅含最小调试所需配置：`gregtech\`、`gtlitecore\`、`jei\`、`ScalingGUIs\` 与 `ae2.cfg`、`appcompat.cfg`、`forge.cfg`、`Universal Tweaks` 等，缺少完整整合包的大量玩法配置）。
- `groovy\` 仅 4 个文件：`postInit\ACMEAssemblyRecipes.groovy`、`postInit\main.groovy`、`runConfig.json` 与 `sideOnlyGenerated.json`，即仅含最小调试所需脚本（已包含 `ACMEAssemblyRecipes.groovy`），缺少完整整合包的其余 Groovy 配方与隐藏脚本。
- 其中仍包含纯客户端 Mod（如 `HadEnoughItems_1.12.2-4.38.1.jar`、`scalingguis-1.12.2-1.0.3.1.jar`、`topaddons-1.12.2-1.13.0.jar` 等），并缺少完整整合包的其它玩法 Mod，因此不具备专用服运行条件。
- 专用服请使用完整 `stage5\full` 并按本清单排除客户端 Mod；`stage3b` 仅保留作历史调试证据与最小客户端复现环境。

## 5. 维护约定

- 本清单随 `stage5\full\mods` 变化人工维护；新增仅客户端 Mod 时请同步补充到第 1 节。
- 仅服务端/通用 Mod 与客户端 Mod 的归属以 Mod 实际 `ModSide`/功能为准；`Nothirium` 与 `RenderLib` 在 Jar Manifest 中声明 `ModSide: CLIENT`（见第 1 节）。
- 本清单已按 AE2S `663349d47` 与 AppliedCompatibility `c390797` 更新后的 `stage5\full\mods` 实际文件名核对；后续新增/移除 Mod 时，请同步更新本清单、`MOD-INVENTORY-1.3.0.md` 与 `SHA256SUMS.txt`。
