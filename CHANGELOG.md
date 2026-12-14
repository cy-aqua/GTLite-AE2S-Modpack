# Changelog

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