# GTLite-AE2S-Modpack (Unofficial Fork)

> **Unofficial Fork / 非官方衍生版声明：**
> 本整合包为基于 [GregTechLite/GregTech-Lite-Modpack](https://github.com/GregTechLite/GregTech-Lite-Modpack) 与 [FormlessDragon/Applied-Energistics-2-Supergiant](https://github.com/FormlessDragon/Applied-Energistics-2-Supergiant) 打造的 **AE2 Supergiant 重写分支（Unofficial Fork）**。
>
> **问题反馈声明：** 如遇崩溃、配方问题或兼容性异常，**请在本仓库 [Issues](https://github.com/cy-aqua/GTLite-AE2S-Modpack/issues) 提交反馈，请勿前往 GTLite 官方仓库或社群打扰原版作者。**

---

## 运行环境要求

- **Minecraft：** `1.12.2`
- **Forge：** `14.23.5.2860`
- **Java：** **必须使用 64 位 Java 21**（推荐 Eclipse Adoptium Temurin 21；**禁止使用 Java 8**）
- **内存建议：** 分配 `6 GB ~ 8 GB`
- **启动器：** 支持 **PCL2 / HMCL** 与 **Prism Launcher / MultiMC** 直装包（见 [Releases](https://github.com/cy-aqua/GTLite-AE2S-Modpack/releases)）

详细安装与排错步骤请参阅 [README-玩家测试指南.md](README-玩家测试指南.md) 与 [README-启动说明.txt](README-启动说明.txt)；本版本更新内容见 [RELEASE-NOTES-1.3.0.md](RELEASE-NOTES-1.3.0.md)。

---

## 相关开源项目与组件

本整合包核心 AE2 重写与兼容层已独立开源（LGPL-3.0）：

- **[cy-aqua/Applied-Energistics-2-Supergiant-Forge](https://github.com/cy-aqua/Applied-Energistics-2-Supergiant-Forge)** — AE2 Supergiant 1.12.2 Forge + GameFixerUpper (Java 21) 适配分支
- **[cy-aqua/AppliedCompatibility-Forge](https://github.com/cy-aqua/AppliedCompatibility-Forge)** — GTCEu / GTLiteCore / AE2GTAddon / YM-Additions 兼容与增强桥接模组
- **[cy-aqua/Applied-Additions-Forge](https://github.com/cy-aqua/Applied-Additions-Forge)** — Applied Additions Forge 适配版（`v1.0.2-forge.1.0.1`，提供流体/通用 ME 扩展设备与 GT 递进配方）

---

## 仓库目录说明

- `config/`：整合包全部配置文件（含 `ae2.cfg`、`gregtech/`、`fancymenu/`、`ScalingGUIs/` 等）
- `groovy/`：GroovyScript 配方清洗、GT 科技树递进、JEI/HEI 隐藏与矿辞脚本
- `resources/`：整合包自定义资源与贴图
- `overrides/`：面向发行直装包的默认干净覆盖配置（窗口缩放与 FancyMenu 布局）
- `build-modpack-a.ps1`：双格式直装包（HMCL/PCL2 & Prism/MultiMC）自动化打包脚本
- `build-server-pack.ps1`：无头专用服务端包（`Server.zip`）自动化组装与打包脚本
- `RELEASE-NOTES-1.3.0.md`：整合包 1.3.0 更新内容文档（AE2S、AppliedCompatibility、GTLiteCore 与专用服修复及升级说明）
- `MOD-INVENTORY-1.3.0.md`：Mod 清单、版本、许可证与 SHA256 校验记录
- `SERVER-MOD-EXCLUSIONS.md`：专用服部署时需排除的仅客户端 Mod 清单，以及 stage3b 最小客户端调试子集说明

> 本仓库仅对文本配置、Groovy 脚本、资源与打包脚本做版本控制；不包含任何 `.jar`、`.zip`、个人存档或运行日志。完整成品压缩包请在 [Releases](https://github.com/cy-aqua/GTLite-AE2S-Modpack/releases) 下载。

---

## 致谢与上游来源

- **[GregTechLite/GregTech-Lite-Modpack](https://github.com/GregTechLite/GregTech-Lite-Modpack)** — 原整合包与 GTCEu/GTLite 配方体系
- **[FormlessDragon/Applied-Energistics-2-Supergiant](https://github.com/FormlessDragon/Applied-Energistics-2-Supergiant)** & **[AppliedCompatibility](https://github.com/FormlessDragon/AppliedCompatibility)** — Cleanroom 版 AE2 Supergiant 与兼容层上游
- **[AppliedEnergistics/Applied-Energistics-2](https://github.com/AppliedEnergistics/Applied-Energistics-2)** — AE2 原项目