# Changelog

## Unreleased (main)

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