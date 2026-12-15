# Changelog

## v1.1.0 (2026-12-15)

> 完整更新说明见 [RELEASE-NOTES-1.1.0.md](RELEASE-NOTES-1.1.0.md)。

### AE2 Supergiant Forge 升级至 `v1.1.7-forge.1.0.0+2ba264551`
- 合入上游 v1.1.4..v1.1.7 (`da78ceb8b`) 及拼音搜索与 P1 修复（`5fa7225a7` / `897653558` / `2ba264551`），Jar：`mods/AppliedEnergistics2-Supergiant-1.1.7-forge.1.0.0+2ba264551-all.jar`（32,170,137 B，SHA256 `2EFA6BCCB91E9FE2DEC16192DA23FA390A48BBF111B28976D17ACE2E3EA0BCA6`）。
- 各 AE 终端/样板/星图/JEI 界面支持可选 JEC 拼音搜索并优化快路径（跳过无用 JEC 调用、缓存字符扫描）；P1 修复样板终端高亮、模糊输出总线 0 搬运不扣额度、`NetworkAmount` 精确与去 NBT 缓存分离、`PatternContainerGroup` GT 机器图标 NPE。

### AppliedCompatibility 升级至 `1.0.0+3660610`
- `mods/AppliedCompatibility.jar`（765,001 B，SHA256 `30901AAADF8FB901043D22836A1F3DAC5C3D8258D45EFE752E142599B0BF93D4`）：修复 F9 区块边界按键双触发；适配 EnderIO 普通/致密 ME 导管；完成 IngameIME 1.0.2 适配（SDL3 HWND 桥接、MainThreadExec 主线程派发、GameFixerUpper textBuffer 吞字修复）；兼容 RenderLib 1.4.5 启动崩溃；修复专用服 ME 组装机 I18n 崩溃并隔离清理跨会话 IME 回调。

### 优化 Mod 与连锁挖矿
- 新增 `Nothirium 0.4.9-beta` + `RenderLib 1.4.5`（仅客户端）、`Alfheim 1.6` + `Red Core 0.6`（双端 `ModSide: BOTH`）与 `OreExcavation 1.4.150`（配合 `GtOreExcavation.groovy` 实现 GT 混合矿脉整脉连锁）；关闭 RenderLib OpenGL 调试输出（`crashOnError=false`）并清理测试期脏配置、解除三个运行时文件跟踪。

### 集成 Applied-Additions-Forge (`v1.0.2-forge.1.0.1+9f8dfcb`) 与 GTLiteCore Nightly `086be96`
- 集成 `cy-aqua/Applied-Additions-Forge`（`mods/ae2additions-1.0.2-forge.1.0.1+9f8dfcb.jar`，541,445 B，SHA256 `7500B935EAF24E88BD8AD8AD2498E4D6B1EF27DCDA0ED4709E29B3E85DCC7A9D`），完成 fastutil 全量重定位至 `ae2.shadow.fastutil.*`、`WindowsShellNotifier` LWJGL3/SDL 适配与无线终端工具栏补全，并同步 `groovy/loader/recipe/AppliedAdditions.groovy` GTCEu 递进配方。
- 升级 `mods/gtlitecore-1.0.0.jar` 至上游 Nightly `086be96`（`gtlitecore` `7b9bb5e`，15,305,556 B，SHA256 `36460437B6E10BD6708C010E69A707DD3F43F125E9D39D257D9E846B0DF6B9F8`），同步 21 个上游 BetterQuesting 任务描述。

### 任务书、配方与发布文档
- BetterQuesting AE 章节（49 页 / 全量 669 JSON）按 AE2 Supergiant 物品与命名空间重构，同步 `ACMEAssemblyRecipes.groovy` 等 Groovy 配方；新增 `SERVER-MOD-EXCLUSIONS.md` 专用服客户端排除清单，更新 `MOD-INVENTORY-1.1.0.md`（96 顶层 + 1 子目录 = 97 个 Jar）与 `SHA256SUMS.txt`。
- `build-modpack-a.ps1` 升级至 `1.1.0`（输出至 `dist/release-1.1.0/`，产出 `GTLite-AE2S-1.1.0-HMCL-PCL2.zip` 与 `GTLite-AE2S-1.1.0-Prism-MultiMC.zip`），发布包附带 `RELEASE-NOTES-1.1.0.md`、`MOD-INVENTORY-1.1.0.md`、`SERVER-MOD-EXCLUSIONS.md` 并排除运行时脏文件；同步更新 `README.md`、`README-玩家测试指南.md` 与 `README-启动说明.txt`。

---

## v1.0.0 (2026-12-14)

### 初始发布
- **AE2 Supergiant Forge 版（Java 21 + RFB/GameFixerUpper）**：集成 `AppliedEnergistics2-Supergiant`（commit `eb31631d2` / `78a442a83`）与 `AppliedCompatibility`（commit `b6c87c0` / `4a38c57`）。
- **GT 科技树配方重写与清洗**：启用 `enableVanillaAeRecipes=false` 隔离原版科技树配方，全面接入 GTCEu/GTLiteCore 组装机、成型机、化学浸洗机等递进配方，隐藏恩特罗/压印模板/原版机器与共存材料，关闭陨石坑地形与天石生成。
- **GT 样板仓 & 大型量子存储增强**：支持一键退回滞留材料、双 5×4 滞留材料浮窗、只读镜像与 9 秒穿透红框定位、样板编码终端改名与上传，以及大型量子存储阵列 O(1) 增量同步与 4 态权限控制。
- **附属兼容加固**：接入 `ae2gtaddon:circuit_card`（含 `PendingSend / sendStacksOut` 严格先设电路再进料守卫）与 `ymadditions:network_hub`。
- **直装包与界面适配**：提供 `HMCL-PCL2` 与 `Prism-MultiMC` 双格式直装包，预置 RFB/LWJGL3/ASM9 运行库与窗口/全屏主菜单响应式布局。