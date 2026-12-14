# Changelog

## Unreleased (main)

### 升级 GTLiteCore 至上游 Nightly `086be96` / `7b9bb5e` 并同步任务描述
- **上游核心升级**：升级 `mods/gtlitecore-1.0.0.jar` 至上游 `GregTech-Lite-Modpack` Nightly `086be96`（`gtlitecore` `7b9bb5e`，14.60 MB / 15,305,556 B，SHA256 `36460437b6e10bd6708c010e69a707dd3f43f125e9d39d257d9e846b0df6b9f8`），并通过 `AppliedCompatibility` 离线回归与 `verifyProductionBootstrap` 验证。
- **BetterQuesting 任务描述同步**：精准合入上游 `c056017..086be96` 中更新的 21 个 BetterQuesting 任务描述 JSON（`config/betterquesting/DefaultQuests/Quests/...`），严格保留全部自改配置与 Groovy 脚本。
- **清单文档更新**：同步更新 `MOD-INVENTORY-1.0.0.md` 中的 `gtlitecore-1.0.0.jar` 大小、SHA256 与上游基线记录。

### 集成 Applied-Additions-Forge (`v1.0.2-forge.1.0.1`)
- **新增模组集成**：集成 `cy-aqua/Applied-Additions-Forge`（`v1.0.2-forge.1.0.1+9f8dfcb`，含 fastutil 重定位），并与现有 `YM-Additions` 共存。
- **GT 递进配方与评估文档**：新增 `groovy/loader/recipe/AppliedAdditions.groovy`（GTCEu 分阶配方）、更新 `MOD-INVENTORY-1.0.0.md` 与 `docs/applied-additions-evaluation.md`。

---

## v1.0.0 (2026-12-14)

### 初始发布
- **AE2 Supergiant Forge 版（Java 21 + RFB/GameFixerUpper）**：集成 `AppliedEnergistics2-Supergiant`（commit `eb31631d2` / `78a442a83`）与 `AppliedCompatibility`（commit `b6c87c0` / `4a38c57`）。
- **GT 科技树配方重写与清洗**：启用 `enableVanillaAeRecipes=false` 隔离原版科技树配方，全面接入 GTCEu/GTLiteCore 组装机、成型机、化学浸洗机等递进配方，隐藏恩特罗/压印模板/原版机器与共存材料，关闭陨石坑地形与天石生成。
- **GT 样板仓 & 大型量子存储增强**：支持一键退回滞留材料、双 5×4 滞留材料浮窗、只读镜像与 9 秒穿透红框定位、样板编码终端改名与上传，以及大型量子存储阵列 O(1) 增量同步与 4 态权限控制。
- **附属兼容加固**：接入 `ae2gtaddon:circuit_card`（含 `PendingSend / sendStacksOut` 严格先设电路再进料守卫）与 `ymadditions:network_hub`。
- **直装包与界面适配**：提供 `HMCL-PCL2` 与 `Prism-MultiMC` 双格式直装包，预置 RFB/LWJGL3/ASM9 运行库与窗口/全屏主菜单响应式布局。