# GTLite-AE2S 1.2.0 全量 Mod 清单

> **重要分发声明**：本清单对应直装整合包，包含第三方原版 Mod Jar，**仅限本地自用与亲友内部分享，严禁公开发布或上传至 CurseForge / Modrinth / 公开网盘**。我方 Fork / 自研模组（`Supergiant-Forge`、`AppliedCompatibility`、`Applied-Additions-Forge`）遵循 **LGPL-3.0** 协议。

## 总体统计

- **数据来源**：只读扫描 `stage5\full\mods\*.jar`（外加 `mods\1.12.2\ChickenASM-1.12-1.0.2.7.jar`；按打包规范排除 `mods\memory_repo\` 内部缓存目录）
- **运行环境**：Minecraft `1.12.2` + Forge `14.23.5.2860` + Java `21`（RFB / GameFixerUpper）
- **顶层 `mods/*.jar` 总数**：**96** 个（含 `AppliedEnergistics2-Supergiant-1.1.7-forge.1.0.0+2ba264551-all.jar`、`AppliedCompatibility.jar`（`1.0.0+3660610`）、`ae2additions-1.0.2-forge.1.0.1+9f8dfcb.jar`、`gtlitecore-1.0.0.jar` Nightly `086be96`，以及新增的 Red Core / Alfheim / Nothirium / RenderLib / OreExcavation 5 个优化/连锁 Mod）
- **子目录运行前置 Jar**：**1** 个（`mods/1.12.2/ChickenASM-1.12-1.0.2.7.jar`，打包总计 **97** 个 jar）
- **分类汇总**：A 类 **3** 个 + B 类 **4** 个 + C 类 **8** 个 + D 类 **76** 个 + E 类 **5** 个 = **96** 个顶层 Jar（另加子目录 1 个，共 **97** 个；与 `stage5\full\mods` 严格一致，零遗漏）
- **相对上一版清单**：90 个 Jar（含子目录 `ChickenASM`）SHA256 完全一致；2 个替换更新（AE2S、AppliedCompatibility）；新增 5 个（Red Core、Alfheim、Nothirium、RenderLib、OreExcavation）
- **许可证说明**：优先读取 `mcmod.info` 中的 `license` 字段；若 `mcmod.info` 未填写且 jar 根目录/`META-INF` 含标准许可证文件则附注 `(from LICENSE)`，均未提供则如实标为 `未标注`。

## A. 我方维护 / Fork 修改的 Mod（3 个）

| 文件名 | 大小 | SHA256 | modid | 名称 | 版本 | 作者 | 许可证 |
|---|---:|---|---|---|---|---|---|
| `AppliedEnergistics2-Supergiant-1.1.7-forge.1.0.0+2ba264551-all.jar` | 30.68 MB (32,170,137 B) | `2EFA6BCCB91E9FE2DEC16192DA23FA390A48BBF111B28976D17ACE2E3EA0BCA6` | `ae2` | Applied Energistics 2 Supergiant (Forge Edition) | 1.1.7-forge.1.0.0+2ba264551 | AlgorithmX2, TeamAppliedEnergistics, FormlessDragon, Circulate233, cy-aqua | LGPL-3.0 |
| `AppliedCompatibility.jar` | 747.1 KB (765,001 B) | `30901AAADF8FB901043D22836A1F3DAC5C3D8258D45EFE752E142599B0BF93D4` | `appcompat` | AppliedCompatibility (Forge Edition) | 1.0.0+3660610 | FormlessDragon, cy-aqua | LGPL-3.0 |
| `ae2additions-1.0.2-forge.1.0.1+9f8dfcb.jar` | 528.8 KB (541,445 B) | `7500B935EAF24E88BD8AD8AD2498E4D6B1EF27DCDA0ED4709E29B3E85DCC7A9D` | `ae2additions` | Applied Additions (Forge Edition) | 1.0.2-forge.1.0.1+9f8dfcb | FormlessDragon, cy-aqua | LGPL-3.0 |

### A 类维护与改动要点

- **`AppliedEnergistics2-Supergiant-1.1.7-forge.1.0.0+2ba264551-all.jar`**：独立 Fork 仓库 `https://github.com/cy-aqua/Applied-Energistics-2-Supergiant-Forge`（commit `2ba264551`，**LGPL-3.0**）。核心改动：1) 合入上游 `FormlessDragon/Applied-Energistics-2-Supergiant` v1.1.4..v1.1.7（`da78ceb8b`），涵盖共享合成输入修复与不可用配方路径恢复、运行时热路径优化与扩展世界高度支持、AE 界面 HEI 功能修复（`#142`）、返回上一级 UI 修复（`#141`）及 WUT 界面修复，并保留 Forge 版 `Blitter.beginBatch()` GL 状态恢复与 Java 21 兼容；2) GTCEu EU P2P 隧道重做（保留 5% 固定整体损耗、按隧道去重防重入、动态电压/安培与双向能量网兼容）；3) 供应器选择弹窗 Z-level 渲染穿模修复、GT/样板仓名称与图标解析、石英切割刀改名与全终端中文 UTF-8 显示；4) 新增 `AEConfig.GENERAL.enableVanillaAeRecipes` 原版 AE 配方 A/B 隔离开关（默认 `true`，整合包 `config/ae2.cfg` 设为 `false` 走 GT 科技树，不取消注册物品防坏档）；5) P1 修复（`2ba264551`）修复样板高亮、输出预算、NBT 查询隔离与 GT 机器图标，并包含 `897653558` JEC 调用/字符扫描缓存优化与 `5fa7225a7` 可选拼音匹配支持。
- **`AppliedCompatibility.jar`**：我方自研桥接与无侵入增强模组（独立 Fork 仓库 `https://github.com/cy-aqua/AppliedCompatibility-Forge`，版本 `1.0.0+3660610`，**LGPL-3.0**）。核心功能：1) 旧版 AE2 API (`appeng.api.*`) 到 Supergiant (`ae2.*`) 兼容层与 GTCEu/GTLiteCore 样板输入仓/镜像仓桥接（含多机共用保护、MUI2 退回按钮 + 双 5×4 滞留材料浮窗、镜像只读遮罩与 9 秒穿透红框定位）；2) GTLiteCore 大型量子存储阵列 Phase 1–3 接入（4 态读写权限、粘性模式、Priority Tuner、10,000+ 品种 O(1) 增量同步与超 `Long.MAX_VALUE` 支持）；3) 可选 Mixin 模块 `appcompat.ymadditions.mixin.json`（YMA 跨维防崩守卫与 FML/JDK21 类加载桥接）；4) 可选 Mixin 模块 `appcompat.circuit-card.mixin.json`（`ae2gtaddon` Supergiant ABI/fastutil 适配、编码页红绿编程电路开关持久化、探测零副作用/投料失败回滚/无电路重置为 `NO_CONFIG(-1)`、3→2 越界修复，以及 `PendingSend / sendStacksOut` 补推严格先设电路再进料守卫）；5) P1 修复（`3660610`）保证 ME 装配标签服务端安全并隔离跨会话 IngameIME 回调，另含 `84cb342`/`8132e49`/`cee4254` 的 IngameIME SDL/Win32 桥接与 `19d3b76` 的 RenderLib 键盘钩子到 lwjgl3ify 适配。

- **`ae2additions-1.0.2-forge.1.0.1+9f8dfcb.jar`**：独立 Fork 仓库 `https://github.com/cy-aqua/Applied-Additions-Forge`（commit `9f8dfcb`，tag `v1.0.2-forge.1.0.1`，**LGPL-3.0**）。核心改动：1) Java 21（major 65.0）重编与 `ModType: FML`；2) 全部 `it.unimi.dsi.fastutil.*` 字节码引用统一重定位到 `ae2.shadow.fastutil.*`（与 `Supergiant-Forge` 共享 8.5.18 ABI，彻底根治装配矩阵 `collectRemainders` / 量子计算机 `breakCluster` / 输出卡 `findFuzzy` 的 `ClassCastException`）；3) `WindowsShellNotifier` 反射化兼容 LWJGL3/SDL；4) 补全 `Supergiant-Forge` 无线通用终端及全部无线终端的输入/输出卡插槽与全页签工具栏支持；5) 配套 `groovy/loader/recipe/AppliedAdditions.groovy` 补全 GTCEu 电压阶梯配方（保留无线连接器/集线器与 `YM-Additions` 共存）。

## B. 原包零改动，由我方做外部桥接 / Mixin 增强 / Groovy 配方的 Mod（4 个）

> 以下 4 个 Jar 均为上游原包，**字节级零修改**；所有适配、防崩守卫与配方均落在 `AppliedCompatibility`、`Supergiant-Forge` 或 `groovy/` 外部脚本中。

| 文件名 | 大小 | SHA256 | modid | 名称 | 版本 | 作者 | 许可证 |
|---|---:|---|---|---|---|---|---|
| `gtlitecore-1.0.0.jar` | 14.60 MB (15,305,556 B) | `36460437B6E10BD6708C010E69A707DD3F43F125E9D39D257D9E846B0DF6B9F8` | `gtlitecore` | GregTech Lite Core | 1.0.0 | Magic_Sweepy, GateGuardian, RainyYC, hirrao, Oganesson897, LoseUFaith, llama_wei | 未标注 |
| `gregtech-1.12.2-master-#2901.jar` | 13.40 MB (14,054,011 B) | `B9FEA8AC4599F04348C12611E515D43DC15819A9B11DF9BFBC1495E7E123B317` | `gregtech` | GregTech | 2.8.7-beta | serenibyss, TechLord22, KilaBash, Archengius, Exidex, BloodAsp, Muramasa, GregoriusT | 未标注 |
| `ae2gtaddon-1.1.0-java21.jar` | 162.5 KB (166,377 B) | `0CF2431E1C1D39CCCE4CC72D62C02D475974C6790DE75A8A26164E8BD198F3E7` | `ae2gtaddon` | AE2-GTIntegration | 1.1.0 | FormlessDragon | LGPL-3.0 |
| `ymadditions-0.0.0+61f6c5b.jar` | 204.0 KB (208,922 B) | `EC50F9F9F9DC492D36CBC818F555EC2885EC8DD1EB152D7D3A8FC74CC92F788B` | `ymadditions` | YM-Additions | 0.0.0+61f6c5b | xinyihl | 未标注 |

### B 类外部增强说明（原包未改）

- **`gtlitecore-1.0.0.jar`**：**原包零改动**（上游基线 `GregTech-Lite-Modpack` Nightly `086be96` / `gtlitecore` `7b9bb5e`）。外部增强落点：1) `AppliedCompatibility`（样板输入仓/镜像仓桥接、共享控制器守卫、MUI2 退回与滞留材料浮窗、镜像只读与定位红框、大型量子存储阵列 O(1) 存储适配与 4 态权限 UI）；2) `groovy/loader/recipe/GregTechLiteCore.groovy` 与 `AppliedEnergistics2.groovy`（GT 科技树 AE 递进配方）。
- **`gregtech-1.12.2-master-#2901.jar`**：**原包零改动**。外部增强落点：1) `Supergiant-Forge`（原生 GTCEu EU P2P 隧道、供应器选择列表识别 GT 机器/仓室本地化名称与图标）；2) `AppliedCompatibility`（旧版 `appeng.api.*` ME 仓室/总线桥接、`SerializableFluidList`/`SerializableItemList` 兼容、共享控制器配方缓存刷新、`IGhostSlotConfigurable` 幽灵电路槽时序适配）；3) `groovy/loader/recipe/GregTech.groovy`、`AppliedEnergistics2.groovy`、`JustEnoughItems.groovy`。
- **`ae2gtaddon-1.1.0-java21.jar`**：**原包零改动**（**LGPL-3.0**）。外部增强落点：1) `AppliedCompatibility` 可选模块 `appcompat.circuit-card.mixin.json`（修复 `DimensionalBlockPos.getPos()` 等 Supergiant ABI 差异与 fastutil 重定位、对齐编码页红绿「写入编程电路」开关并持久化、修复探测误改电路/投料失败未回滚/无电路重置为 `NO_CONFIG(-1)`/3→2 数组越界）；2) `groovy/loader/recipe/AppliedEnergistics2.groovy`（`ae2gtaddon:circuit_card` 生存配方）。
- **`ymadditions-0.0.0+61f6c5b.jar`**：**原包零改动**（CI 原包直装）。外部增强落点：1) `AppliedCompatibility` 可选模块 `appcompat.ymadditions.mixin.json` 及 `AppCompatYmAdditionsMixinLoader`（解决 FML 扫描识别与 JDK 21 类文件兼容，补齐 `TileNetworkHub` 跨维断连空指针/维度判定/区块卸载/高频 sync 守卫，修正 `GuiNetworkHubCore` 单位为 `AE/t`）；2) `groovy/loader/recipe/AppliedEnergistics2.groovy`（`ymadditions:network_hub` 生存配方）。

## C. 关键运行前置（原包零改动，8 个顶层 Jar + 1 个子目录核心库）

| 文件名 | 大小 | SHA256 | modid | 名称 | 版本 | 作者 | 许可证 | 作用说明 |
|---|---:|---|---|---|---|---|---|---|
| `gamefixerupper-7abe7d9.dirty.jar` | 16.08 MB (16,859,578 B) | `CFDA9A3C54BF4E6FF4B1086D2C89EE995BAD2279E279C34B5CECDB3EC55CF65B` | `lwjgl3ify` | GameFixerUpper | 7abe7d9.dirty | eigenraven, TwilightFlower | LGPL-3.0 (from LICENSE) | Java 21 + LWJGL 3 + RetroFuturaBootstrap (RFB) 1.12.2 运行时核心底座，Supergiant / AC / ae2gtaddon 等 Java 21 字节码模组运行必需。 |
| `!mixinbooter-10.7.jar` | 2.27 MB (2,383,999 B) | `8BB53080AEDE2D2B1E1C5F713BBF49A38F20ADD8CAA3D52FABCDF8A536B55A18` | `mixinbooter` | MixinBooter | 10.7 | Rongmario | 未标注 | 1.12.2 Mixin 0.8 引导框架，`AppliedCompatibility`、GT/GTLiteCore 及多个功能模组注入必需。 |
| `!configanytime-3.0.jar` | 5.1 KB (5,201 B) | `29FE190F0D1BB0B3841B2B9F315A5D561CAB9F587DF6164A0205440540577575` | `configanytime` | ConfigAnytime | 3.0 | CleanroomMC | 未标注 | 早期配置加载前置，支持 Mixin 插件阶段读取 Forge 配置。 |
| `Forgelin-Continuous-2.4.20.0.jar` | 7.65 MB (8,020,330 B) | `9898D49661EB8F52E8B8EC0D4D8E8FD6AB09C3A068BE9425B55260215406794D` | `forgelin_continuous, forgelin` | Forgelin-Continuous, Shadowfacts' Forgelin (Dummy) | 2.4.20.0 | ChAoS_UnItY, shadowfacts | 未标注 | Kotlin 标准库与 FML 语言适配器，`gtlitecore` 等 Kotlin 模组必需。 |
| `modularui-3.1.6.jar` | 2.23 MB (2,338,491 B) | `4C16829C70B322AAB735E73F53608FCABBF1D14956D5365C0C2B911C4D4DCA54` | `modularui` | ModularUI | 3.1.6 | brachy84, Rongmario, CleanroomMC | 未标注 | ModularUI 2 (MUI2) 界面库，GTCEu / GTLiteCore / AC 样板仓浮窗与量子存储 UI 必需。 |
| `groovyscript-1.4.3.jar` | 16.17 MB (16,954,096 B) | `07617B7CE9170A857199BD61D730A0DB3AF2685CF83D31734A2D4B628FDA7533` | `groovyscript` | GroovyScript | 1.4.3 | CleanroomMC, brachy84, Rongmario | Apache-2.0 (from META-INF/LICENSE) | GroovyScript 配方与事件脚本引擎，驱动 `groovy/` 目录下全部 GT×AE 递进配方与 HEI 隐藏规则。 |
| `loliasm-5.33.jar` | 1.67 MB (1,749,359 B) | `1573E02E488EAC5E72CF02DD0654E1A0A5B252329B2DE9A836714D7FF9A1ADB8` | `loliasm` | LoliASM | 5.33 | Rongmario | 未标注 | 1.12.2 内存占用与模型/类加载性能优化核心前置。 |
| `CodeChickenLib-1.12.2-3.2.3.358-universal.jar` | 687.8 KB (704,330 B) | `5F8499F7EE2590E45110BBF296B2BF101AEC15897E28D5E9759CF8F2387D8A74` | `codechickenlib` | CodeChicken Lib | 3.2.3.358 | ChickenBones, covers1624 | 未标注 | 渲染与底层工具库，依赖子目录离线核心库 `mods/1.12.2/ChickenASM-1.12-1.0.2.7.jar`。 |

### 子目录离线运行前置（`mods/1.12.2/`）

| 相对路径 | 大小 | SHA256 | 说明 |
|---|---:|---|---|
| `mods/1.12.2/ChickenASM-1.12-1.0.2.7.jar` | 54.3 KB (55,622 B) | `54C063E72ABB6AF999D80B94A2F1C9593C6EF0BB7769F3410D2A49F47C1BA3B0` | `CodeChickenLib` 离线运行依赖（不含 `mcmod.info`），必须随 `mods/1.12.2/` 一同打包以支持无网启动。 |

## D. 其余第三方模组全量清单（原包零改动，76 个）

| # | 文件名 | 大小 | SHA256 | modid | 名称 | 版本 | 作者 | 许可证 |
|---:|---|---:|---|---|---|---|---|---|
| 1 | `[MC-1.12.2] Key Binding Patch v1.3.3.3 - 2024-12-1.jar` | 50.4 KB (51,610 B) | `0223A857235E9C0DB492F5D885F22B492638208ABCC041CF5E229696CB77E26D` | `key_binding_patch` | Key Binding Patch | 1.3.3.3 | Giant_Salted_Fish | 未标注 |
| 2 | `_supermartijn642corelib-1.1.18a-forge-mc1.12.jar` | 1.41 MB (1,479,141 B) | `BA6A04D2B6BF5CB962AE650C1C063DEB483317F07B9194F6CA9D6642183808CD` | `supermartijn642corelib` | SuperMartijn642's Core Lib | 1.1.18+a | SuperMartijn642 | 未标注 |
| 3 | `bdlib-1.14.4.1-mc1.12.2.jar` | 2.21 MB (2,313,893 B) | `B385F1A6F3F908673324EF03ED15B6BB5F588CE2E36443ACC7273A6263CCA045` | `bdlib` | BD Lib | 1.14.4.1 | bdew | 未标注 |
| 4 | `BetterBuildersWands-1.12.2-0.13.2.271+5997513.jar` | 76.0 KB (77,866 B) | `0BB50F545B87F19087D9DBDB9930D6BE2D66EE8C76D2A1982EEF9E3D2BB43108` | `betterbuilderswands` | Better Builder's Wands | 0.13.2 | Portablejim | 未标注 |
| 5 | `BetterBuildersWandsFix-1.2.9.jar` | 41.0 KB (41,990 B) | `5E06796D06AC963D9B2F42B802A5D810429FFC0076E51AE9CC58BCDCCA2D3C87` | `betterbuilderswandsfix` | Better Builder's Wands Fix | 1.2.9 | xinyihl | 未标注 |
| 6 | `betterchat-1.4.jar` | 19.7 KB (20,203 B) | `A81DDEF0102809A6B40B483E9A337A4290B5C58B5AB64D63C6715C4C88E962B4` | `betterchat` | Better Chat | 1.4 | LlamaLad7 | 未标注 |
| 7 | `BetterQuestingUnofficial-4.3.2.jar` | 1.95 MB (2,041,719 B) | `73414DE60DF28FA715A059A725AD4EC16CCBBE0BA82AB801717F7D14AB0D4D6B` | `betterquesting` | Better Questing Unofficial | 4.3.2 | Funwayguy, CleanroomMC team | 未标注 |
| 8 | `Blur-1.0.4-14.jar` | 15.8 KB (16,146 B) | `D4647ECB906AAB7848565EBB14BECF6126EE2E19151B9D41DB076608513496B1` | `blur` | Blur | 1.0.4-14 | tterrag | 未标注 |
| 9 | `bogosorter-1.6.4.jar` | 284.0 KB (290,821 B) | `08286CE5971766C02E7AE522357B5EF4AA35B15BF9EE226053932C34582A8A53` | `bogosorter` | Inventory Bogo Sorter | 1.6.4 | brachy84 | 未标注 |
| 10 | `Bubbles-2.4.10.jar` | 334.2 KB (342,223 B) | `8A54CB9ABAFB14CE66BBC61FBFE5846FDEB3A4CF6CA6FF3BBD6BFE7B16F595F2` | `baubles` | Bubbles | 2.4.10 | Surreal | 未标注 |
| 11 | `BuildingGadgets-2.8.4.jar` | 702.6 KB (719,492 B) | `1F130A49DBCDD56EC24DF38710D6FE67E95880294F9941C28A4D4A104D1DDEC5` | `buildinggadgets` | Building Gadgets | 2.8.4 | Direwolf20 | 未标注 |
| 12 | `catalogue-1.0.8-1.12.2.jar` | 326.6 KB (334,442 B) | `7D01CBEEE479CB126F6E6AE317D45495787CA56EA712860708D0265E58388AC2` | `catalogue` | Catalogue | 1.0.8-1.12.2 | MrCrayfish, RuiXuqi | MIT |
| 13 | `chatcalculator-1.0.1.jar` | 11.2 KB (11,512 B) | `4D69D8926081F9A6BF4B80A0C1101BFAFF2A80C83D845045230F53D166A31C07` | `chatcalculator` | Chat Calculator | 1.0.1 | TechLord22 | 未标注 |
| 14 | `Chisel-MC1.12.2-1.0.2.45.jar` | 4.53 MB (4,755,282 B) | `64C62F20A89939DB2C03D47737C7BD371D8BD8C10AE42E2E8C63432AE89DB2C7` | `chisel` | Chisel | MC1.12.2-1.0.2.45 | tterrag, Drullkus, minecreatr | 未标注 |
| 15 | `Controlling-3.0.12.4.jar` | 33.6 KB (34,383 B) | `F5EDD4793F96CD5A6F31AECBD3030093B367A51AFBA5D6F7281756D0F9C03786` | `controlling` | Controlling | 3.0.12.4 | Jaredlll08 | 未标注 |
| 16 | `craftingstation-0.1.8a.jar` | 47.4 KB (48,518 B) | `2B7BC4D6F3472995F467C5C532CE899B740C1EB35F91E599420FC202CEC05AE9` | `craftingstation` | Crafting Station | 0.1.8a | Tfarecmin | 未标注 |
| 17 | `CraftingTweaks_1.12.2-9.0.1.jar` | 99.6 KB (101,956 B) | `FA1AA0AD09E7F240E4AF9AF20A7478CAB93598E468CFDA3A42E46BB65E067DAE` | `craftingtweaks` | dan's Crafting Tweaks | 9.0.1 | CleanroomMC, dan, BlayTheNinth | 未标注 |
| 18 | `CTM-MC1.12.2-1.0.2.31.jar` | 194.4 KB (199,045 B) | `433F441DC9C0AA75A4168DF832900720DDADAC1F22CC3BBA4E4F25CA789B268B` | `ctm` | CTM | MC1.12.2-1.0.2.31 | tterrag, Drullkus, minecreatr | 未标注 |
| 19 | `ctoasmod-1.12.2-1.1.jar` | 22.1 KB (22,616 B) | `2F1DBF60295F163849E5A636DE29FDBDAA7F0FB8C0FDB3242A73DD7D3C688529` | `ctoasmod` | Crafting Table on a Stick | 1.12.2-1.1 | DarthOrdo | 未标注 |
| 20 | `CustomLoadingScreen-1.12.2-1.5.9.jar` | 959.6 KB (982,649 B) | `4A00498619CE464376BC1D0C2A1267128F1955062973B7DB2BB5A8A0F2AFD3BE` | `customloadingscreen` | Custom Loading Screen | 1.12.2-1.5.9 | AlexIIL | GPL-3.0 (from LICENSE) |
| 21 | `DuraDisplay-1.7.jar` | 69.8 KB (71,469 B) | `609E86941F5E138ABEAB48EEEF6DE6BD116CDB02B4AA5BBFA981AD0F1F821B85` | `duradisplay` | DuraDisplay | 1.7 | Caedis, ghostflyby, Irgendwer01 | MIT (from LICENSE) |
| 22 | `ElevatorMod-1.12.2-1.3.14.jar` | 105.9 KB (108,444 B) | `2F4F60A5A5016F1805FCC085B3F490FF51C7CEB5B3C728619C7572B04C027684` | `elevatorid` | Elevator Mod | 1.12.2-1.3.14 | VsnGamer | 未标注 |
| 23 | `EnderCore-1.12.2-0.5.78.jar` | 644.6 KB (660,062 B) | `ADBD309F6C8001C38C4630AA701CDC5EA59FA7EE9FFA770E21F56B160ADB443C` | `endercore` | EnderCore | 1.12.2-0.5.78 | tterrag, CrazyPants, HenryLoenwind | 未标注 |
| 24 | `enderio-1.12.2-5.4.2-all.jar` | 8.44 MB (8,849,705 B) | `81A6FA05E3276982252F267D1F43D9B1114FE709D529CF5A89A8367416715200` | `enderio, enderiobase, enderioeaddons, enderioconduitsappliedenergistics, gasconduits, enderioconduitsopencomputers, enderioconduitsrefinedstorage, enderioconduits, enderiopowertools, enderioendergy, enderiointegrationforestry, enderiointegrationtic, enderiointegrationticlate, enderioinvpanel, enderiomachines, enderioadditions` | Ender IO, Ender IO Base, Ender IO Addons, Ender IO Applied Energistics Conduits, Ender IO Gas Conduits, Ender IO Open Computers Conduits, Ender IO Refined Storage Conduits, Ender IO Conduits, Ender IO Powertools, Ender IO endergy, Ender IO Integration with Forestry, Ender IO Integration with Tinkers' Construct, Ender IO Inventory Panel, Ender IO Machines, Ender IO Additions | 1.12.2-5.4.2 | CrazyPants, tterrag, HenryLoenwind, MatthiasM, CyanideX, EpicSquid, pupnewfster, HypherionSA, bdew, mezz, morphismmc | 未标注 |
| 25 | `enderutilities-1.12.2-0.7.15.jar` | 1.65 MB (1,730,192 B) | `C0A604AAC57853F76F16E21958B02F4D6ADBC543C20DDA67EB1088CA91BA618C` | `enderutilities` | Ender Utilities | 0.7.15 | masa | 未标注 |
| 26 | `entangled-1.3.21-forge-mc1.12.jar` | 115.0 KB (117,798 B) | `BDDC479DBC70E4B142B432A555D899325652E44A17407A54DC328B10FC53C13F` | `entangled` | Entangled | 1.3.21 | SuperMartijn642 | 未标注 |
| 27 | `fancymenu_forge_2.14.9_MC_1.12-1.12.2.jar` | 1.20 MB (1,260,832 B) | `A803FE18E69F4DF03DE1B296F8D3C19848D2424F3435CC5E0ECD481436D5094F` | `fancymenu` | FancyMenu | 2.14.9 | Keksuccino | 未标注 |
| 28 | `fancyoutlines-1.12.2-1.0.3.jar` | 14.3 KB (14,660 B) | `C5C4F29CC4FF5EB4C4AE5AFF32CF59BC7528345A8043D8F61C5C5AF76F13975F` | `fancyoutlines` | Fancy Outlines | 1.12.2-1.0.3 | Invadermonky | 未标注 |
| 29 | `ForgeMultipart-1.12.2-2.6.2.83-universal.jar` | 1.24 MB (1,304,958 B) | `25718BD80799A608C45299D13D86E5D67248F07A3C00657C690948B1821835CE` | `forgemultipartcbe, minecraftmultipartcbe, microblockcbe` | Forge Multipart CBE, Minecraft Multipart Plugin, Forge Microblocks | 2.6.2.83 | ChickenBones | 未标注 |
| 30 | `FpsReducer-mc1.12.2-1.20.jar` | 77.8 KB (79,700 B) | `4C04D17010C77196226BB5F2A64C4C8DC348C144CE6183906D6FF301227780D5` | `fpsreducer` | FPS Reducer | mc1.12.2-1.20 | bre2el | 未标注 |
| 31 | `friendly_chests_nofluid-1.0.2.jar` | 50.7 KB (51,893 B) | `7E82F88CF7CA4C937E2D0662E2FFE8697D709714FF516A553DA2D92592BC9958` | `friendly_chests` | Friendly Chests | 1.0.2 | jbredwards | 未标注 |
| 32 | `FTBBackups-1.1.0.1.jar` | 42.7 KB (43,764 B) | `6B6BCBBF6AC4528657345E1696339528A44643ECB06E6137908EAFB8432BD962` | `ftbbackups` | FTB Backups | 1.1.0.1 | LatvianModder | 未标注 |
| 33 | `FTBLib-5.4.7.2.jar` | 912.5 KB (934,370 B) | `623FC574F0227FEC6CC9E26C3879A605F9B4499C0078FF085291901A5495A6AC` | `ftblib` | FTB Library | 5.4.7.2 | LatvianModder | 未标注 |
| 34 | `ftbq-1.0.1.jar` | 4.2 KB (4,305 B) | `6A9A53837A3CEF060C8F5100EB3818545D688250E2CDA54F5908F31F1D1BE6E7` | `ftbq` | Feed The Better Questing | 1.0.1 | Anomaly <oganesson897@gmail.com> | 未标注 |
| 35 | `FTBUtilities-5.4.1.131.jar` | 415.9 KB (425,832 B) | `E458FE39ABA9BA28122496E54F826E4F61DF515ED1F8D0C70CC9E56F67A5404A` | `ftbutilities` | FTB Utilities | 5.4.1.131 | LatvianModder | 未标注 |
| 36 | `FunctionalStorageLegacy-1.1.3.jar` | 651.5 KB (667,163 B) | `E4F8E5A568C2CE393DCD04EB6CAEE0235D58859BC4E401C53C7B36710E922EA7` | `functionalstoragelegacy` | Functional Storage Legacy | 1.1.3 | xinyihl, Buuz135, Matyrobbrt | 未标注 |
| 37 | `HadEnoughItems_1.12.2-4.38.1.jar` | 1.01 MB (1,056,015 B) | `F61D5387728ADFB36B07FD8426CE43D9E0F0926C9412F5740B2B0F3DBB587998` | `jei` | Had Enough Items | 4.38.1 | mezz, Rongmario | 未标注 |
| 38 | `hecharacters-1.12.2-1.4.1.jar` | 2.17 MB (2,272,498 B) | `42DE8661F780142F2D44F266BDDF4ED06DC2434150AD9505758B2A5C4A7CCA90` | `hecharacters` | Had Enough Characters | ${version} | Towdium, Rongmario | 未标注 |
| 39 | `ingameime-1.0.2.jar` | 3.03 MB (3,176,034 B) | `E6ED3B2A5A83C35E4865DD4DDF6B266F4163FF5051B822C9E87B52356B5FB794` | `ingameime` | IngameIME | 1.0.2 | Windmill_City, DHJComical | LGPL-2.1 |
| 40 | `ItemBorders-1.12.2-forge-1.2.0.jar` | 960.2 KB (983,240 B) | `0350E6E1D4CCAF272D448B0DC41D25EA70845C27D821114D36B6A981476593E5` | `itemborders` | Item Borders | 1.2.0 | Grend | 未标注 |
| 41 | `itemzoom_1.12.2-1.11.jar` | 20.8 KB (21,336 B) | `DA39FD3DB8D7C13519B66AE20E0816A8442BC9049023AE0AA1E17BA8DACF354B` | `itemzoom` | Item Zoom | 1.11 | mezz | 未标注 |
| 42 | `jecharacters-1.12.0-3.7.4.jar` | 2.07 MB (2,166,148 B) | `45953AD7AC999E43755C4C79B39D314A1C57BF7CE07BE735CBFAA5491AC04CDF` | `jecharacters` | Just Enough Characters | 1.12.0-3.7.4 | Towdium | 未标注 |
| 43 | `journeymap-1.12.2-5.7.1p3.jar` | 6.53 MB (6,851,584 B) | `B72C9DD7E6DD0F7438C01EA8E440519BF4A3C0B47674810929A9C899DC98B406` | `journeymap` | JourneyMap | 1.12.2-5.7.1p3 | techbrew, mysticdrew | LGPL-3.0 (from license.txt) |
| 44 | `JustEnoughCalculation-1.12.2-3.2.7.jar` | 291.2 KB (298,222 B) | `5FC2AED14AC29F715AF29EA26016E018F2A734FADFE3FC60D52D07206CF054F4` | `jecalculation` | Just Enough Calculation | 1.12.2-3.2.7 | Towdium | 未标注 |
| 45 | `keywizard-1.12.2-1.7.3.jar` | 36.0 KB (36,891 B) | `68A952FBF89E4476A81F25195EC3FD6A0CA13609705666A250D6790EFFF1057B` | `keywizard` | Keyboard Wizard | 1.12.2-1.7.3 | MrNerdy42 | 未标注 |
| 46 | `KleeSlabs_1.12.2-5.4.12.jar` | 23.4 KB (23,967 B) | `597C21AB6F0D701EC2D7D9E6ABDD9E4E3D949AF1A9635EF018CEF7DF4C126E57` | `kleeslabs` | KleeSlabs | 5.4.12 | BlayTheNinth | 未标注 |
| 47 | `konkrete_forge_1.6.1_MC_1.12-1.12.2.jar` | 603.7 KB (618,150 B) | `5B412639B99DEA3DBC7311CD4BDCF310DBDFD8E9C6EBA4F2ABE839C261AA0C7A` | `konkrete` | Konkrete | 1.6.1 | Keksuccino | 未标注 |
| 48 | `minieffects-2.3.2.jar` | 26.5 KB (27,102 B) | `D5B11E1FD8CFC3AD9B54E9773F37A41060F5B8E98E12139BB7D97876B21A2FBE` | `minieffects` | Mini Effects - Legacy Extended Life | 2.3.2 | 未标注 | 未标注 |
| 49 | `modnametooltip_1.12.2-1.10.1.jar` | 12.4 KB (12,732 B) | `C779C2B7F6105DED36163801C7458BAF677075F862BCABE7B1B29121799A31F6` | `modnametooltip` | Mod Name Tooltip | 1.10.1 | mezz | 未标注 |
| 50 | `MoreFurnaces-Nomifactory-Edition-1.12.2-1.11.0.jar` | 113.4 KB (116,117 B) | `DC1F5C254E1C5A9587DB019747CCAC61880DE87F5C1F5230F7D571F8A92678B2` | `morefurnaces` | More Furnaces: Nomifactory Edition | 1.11.0 | CubeX2, ALongStringOfNumbers, Eutropium, Exa4096, notmywing, dan | 未标注 |
| 51 | `moreoverlays-1.15.1-mc1.12.2.jar` | 50.1 KB (51,284 B) | `428542F8E4E9A683826058FD113D6E74121A3D47C7E796D7CB96CEED801102AD` | `moreoverlays` | MoreOverlays | 1.15.1 | feldim2425 | 未标注 |
| 52 | `morfonica-in-minecraft-1.12.2-1.0.1.jar` | 726.1 KB (743,491 B) | `14F4273FCAF4AAB0EE509D9BF0450B4DF139AC8E88E67ED896D84E914C76FF89` | `morfonica` | Morfonica in Minecraft | 1.0.1 | Magic_Sweepy | 未标注 |
| 53 | `morphismlib-1.12.2-1.0.0.jar` | 135.9 KB (139,150 B) | `39E6271853929D13A73E62DEA72BB13392BF3C35734B37D518FC5D98BBA3B233` | `morphismlib` | Morphism Lib | 1.0.0 | Morphism MC | 未标注 |
| 54 | `mousetweaks-1.12.2-3.1.5.jar` | 196.9 KB (201,591 B) | `4874DC0E614EA47F4C049875FFFFC4A48B79DCEEBB5B76F41945B42DFD624175` | `mousetweaks` | Mouse Tweaks Unofficial | 3.1.5 | CleanroomMC, serenibyss, YaLTeR | 未标注 |
| 55 | `MrTJPCore-1.12.2-2.1.4.43-universal.jar` | 784.6 KB (803,400 B) | `82652F00E513C61C99A791ABF2CBC10FDFB0E3A79E4EB02B305CCCBC2D2F0087` | `mrtjpcore` | MrTJPCore | 2.1.4.43 | MrTJP, covers1624 | 未标注 |
| 56 | `NaturesCompass-1.12.2-1.8.5.jar` | 191.8 KB (196,434 B) | `BD4F556B7E5480687DBC09735DCA05A1CEB3622DC93422ADB5DAB4F68CC9F2D1` | `naturescompass` | Nature's Compass | 1.12.2-1.8.5 | ChaosTheDude | 未标注 |
| 57 | `obscure_tooltips-forge-1.12.2-3.10.2.jar` | 417.4 KB (427,387 B) | `35D694F1E317FCEA5688B3197C80CAC30A4F4D99F1294C1055A6A0FC3643AC9C` | `obscure_tooltips` | Obscure Tooltips | 3.10.2 | Obscuria | 未标注 |
| 58 | `personalworlds-1.12.2-1.0.6.jar` | 82.8 KB (84,815 B) | `44D84DC664F0A7BC8C21ED9AA9E3B3C9B2CF787F3256A83DE7B54070DDB35FBA` | `personalworlds` | Personal Worlds | 1.0.6 | Irgendwer, YoungOnion | LGPL-3.0 (from LICENSE) |
| 59 | `PickUpNotifier-v1.1.5-1.12.2.jar` | 42.4 KB (43,418 B) | `3DCA727DC550230B4B7173D060025EDF40E2321E9A5F0F823EFD61F5F20F4513` | `pickupnotifier` | Pick Up Notifier | 1.1.5 | Fuzs | 未标注 |
| 60 | `ProjectRed-1.12.2-4.9.4.120-Base.jar` | 1.94 MB (2,036,136 B) | `8345E86D84CC38E8017FEF9B20B1160B4A988637E14B8BCB5B817747D8E63570` | `projectred-core` | ProjectRed Core | 4.9.4.120 | MrTJP, ChickenBones, covers1624 | 未标注 |
| 61 | `ProjectRed-1.12.2-4.9.4.120-fabrication.jar` | 1.81 MB (1,894,139 B) | `6F74F0CC3223636BAE0C2A6F61DABDF377DF2E4BD73DB62F12E9C2356492AE9C` | `projectred-fabrication` | ProjectRed Fabrication | 4.9.4.120 | 未标注 | 未标注 |
| 62 | `ProjectRed-1.12.2-4.9.4.120-integration.jar` | 3.74 MB (3,923,751 B) | `659623F496DD457DD689C69DBD7A593453F65F78662A4AF8DC624BFFF33EE2EB` | `projectred-transmission, projectred-integration` | ProjectRed Transmission, ProjectRed Integration | 4.9.4.120 | 未标注 | 未标注 |
| 63 | `ResourceLoader-MC1.12.1-1.5.3.jar` | 16.2 KB (16,612 B) | `5C5EE114DCCAB5CACA1772E3487ECA04E161C494BACA4D53C8FDDF5CF8722E56` | `resourceloader` | Resource Loader | 1.5.3 | lumien | 未标注 |
| 64 | `Retro-Sophisticated-Backpacks-1.1.7.jar` | 822.5 KB (842,217 B) | `85812596442D30D23CA4AD91C1AE4D83211028A2A60C7714396C4803C24F878F` | `retro_sophisticated_backpacks` | Retro Sophisticated Backpacks | 1.1.7 | ChAoS_UnItY | 未标注 |
| 65 | `scalingguis-1.12.2-1.0.3.1.jar` | 49.2 KB (50,370 B) | `48751C832FDD5B5826CF274782B47E5A11D4BFD97AB418AC8DA6D779FAE89592` | `scalingguis` | ScalingGUIs | 1.12.2-1.0.3.1 | Spazley | 未标注 |
| 66 | `shutupmodelloader-1.12.2-1.0.0.jar` | 5.8 KB (5,962 B) | `EC060EE418FC4B1A5150A36F785954305AA8CC4B068F29FBC672304906F35ED3` | `shutupmodelloader` | Shut Up, Model Loader | 1.0.0 | phantamanta44 | 未标注 |
| 67 | `simpletrophies-1.2.2.1.jar` | 50.1 KB (51,327 B) | `DC78EF618154151176D33DA079AE9B046AC8E7E193E0185253E2A43E3C13B522` | `simple_trophies` | Simple Trophies | 1.2.2 | quaternary | 未标注 |
| 68 | `SmoothFont-mc1.12.2-2.1.4.jar` | 277.1 KB (283,749 B) | `986090EF0D56BE1D6F46A9DAE7A3669098C0E3F995ED6BA3D2B01223CE9B129A` | `smoothfont` | Smooth Font | mc1.12.2-2.1.4 | bre2el | 未标注 |
| 69 | `Snad-1.12.1-1.7.09.16a.jar` | 20.8 KB (21,346 B) | `C38DBF3B805DFBD0412DD7AB7D75DAC2A2772A7D26E9A975E39E33074DE83506` | `snad` | Snad | 1.12.1-1.7.09.16a | TheRoBrit | 未标注 |
| 70 | `StellarCore-1.5.22.jar` | 1.28 MB (1,342,013 B) | `E6235C16AB45ED5497B4664B1EB236ABD63CD13EBE4B5D968014478CB7B59403` | `stellar_core` | Stellar Core | 1.5.22 | Kasumi_Nova | 未标注 |
| 71 | `supermartijn642configlib-1.1.8-forge-mc1.12.jar` | 200.0 KB (204,829 B) | `9F15755020A966023EAE8E9D1446441D175A88C09B1E458A47FCB3024D5E57F8` | `supermartijn642configlib` | SuperMartijn642's Config Library | 1.1.8 | SuperMartijn642 | 未标注 |
| 72 | `theoneprobe-1.12-1.4.28.jar` | 294.8 KB (301,893 B) | `F3E5048DBE58F37F98F8130886EDE880AC5B3333EE73CAE2381C337E500C4BD1` | `theoneprobe` | The One Probe | 1.12-1.4.28 | McJty | 未标注 |
| 73 | `topaddons-1.12.2-1.13.0.jar` | 237.9 KB (243,603 B) | `D29F313101F814CAA15C589AD1352579922AC588FC11500AF2FABEEEFBCC70A2` | `topaddons` | TOP Addons | 1.12.2-1.13.0 | DrManganese | GPL-3.0 (from LICENSE) |
| 74 | `Translocators-1.12.2-2.5.2.81-universal.jar` | 436.2 KB (446,678 B) | `F527BA59D8AB56D936B7EDCD9EF0F42232DAC436864603A016B83BFBB53C2384` | `translocators` | Translocators | 2.5.2.81 | ChickenBones | 未标注 |
| 75 | `trashcans-1.0.18-forge-mc1.12.jar` | 147.9 KB (151,409 B) | `776671B7E75EBB7B88E8E6B0B1540918B2F8624A7D4A12F37A3ED1A3B4AC47D5` | `trashcans` | Trash Cans | 1.0.18 | SuperMartijn642 | 未标注 |
| 76 | `UniversalTweaks-1.12.2-1.21.0.jar` | 1.93 MB (2,021,938 B) | `9386ED5A00CC8B86AE5369A8C0D71AE8FA12711AD419767C2A7DA1977C7F7870` | `universaltweaks` | Universal Tweaks | 1.21.0 | ACGaming | 未标注 |

## E. 新增优化 / 连锁功能 Mod（5 个）

| # | 文件名 | 大小 | SHA256 | modid | 名称 | 版本 | 作者 | 许可证 | 说明 |
|---:|---|---:|---|---|---|---|---|---|---|
| 1 | `!Red-Core-MC-1.8-1.12-0.6.jar` | 147.6 KB (151,154 B) | `698A0E74F50E6FA44A34026D95894C2B6608998521BBCEE2A83447C5D208FDE4` | `redcore` | Red Core | 0.6 | Red Studio (credits: Desoroxxx) | 未标注 | 性能优化基础框架（向量、日志与开发工具；Manifest `ModSide: BOTH`，服务端可保留） |
| 2 | `Alfheim-1.6.jar` | 68.9 KB (70,512 B) | `730BB0425C97D394C86712E27F71C93069D5B95877BD54F70FC56235EEEF33EF` | `alfheim` | Alfheim | 1.6 | Red Studio (credits: Desoroxxx, kappa-maintainer, embeddedt, Angeline (@jellysquid)) | 未标注 | 光照引擎替换与性能优化（Manifest `ModSide: BOTH`，双端可用，专用服可保留或按需评估） |
| 3 | `Nothirium-1.12.2-0.4.9-beta.jar` | 203.4 KB (208,286 B) | `A86E5AA4FD09B6FD782DA9D797CA9E4AB32DE4453CF762E1AA3212DFB9E27D12` | `nothirium` | Nothirium | 0.4.9-beta | Meldexun | 未标注 | 区块渲染性能优化（Manifest `ModSide: CLIENT`） |
| 4 | `RenderLib-1.12.2-1.4.5.jar` | 283.5 KB (290,334 B) | `EECA6DC4EF5ACF3069E4B8747E4DBFA253323CC44CD90C8DDB6D70587FE0D35F` | `renderlib` | RenderLib | 1.4.5 | Meldexun | 未标注 | Nothirium 渲染库前置（Manifest `ModSide: CLIENT`） |
| 5 | `OreExcavation-1.4.150.jar` | 180.4 KB (184,743 B) | `535C5A8E2D708FA810687698425F982F16C326C0CC91FA5EEC08194D65EF2C28` | `oreexcavation` | OreExcavation | 1.4.150 | Funwayguy, Darkosto | 未标注 | 连锁挖矿/砍树功能（配合 `config/oreexcavation.cfg` 与 `groovy/loader/GtOreExcavation.groovy`） |

---

- 核对公式：`A(3) + B(4) + C(8) + D(76) + E(5) = 96` 个顶层 `mods/*.jar`（另附 1 个 `mods/1.12.2/ChickenASM-1.12-1.0.2.7.jar`，总计 **97** 个 Jar）。
- 校验说明：本清单所有文件名、字节数与 SHA256 均由 `stage5\full\mods` 实际扫描生成；`mods/memory_repo/` 为 EnderIO 内部 memory repo，不纳入 Mod 清单与打包校验。
