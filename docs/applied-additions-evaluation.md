# Applied Additions (`ae2additions` v1.0.2) 兼容性与可用性评估报告

- **评估目标**：`FormlessDragon/Applied-Additions` `v1.0.2`（LGPL-3.0）
- **评估基准环境**：
  - Forge `14.23.5.2860` + RFB `1.1.2` + GameFixerUpper (`lwjgl3ify@7abe7d9.dirty`, LWJGL `3.4.3` SDL) + OpenJDK `21.0.13.1`
  - `AppliedEnergistics2-Supergiant-1.1.3-forge.1.0.0+982812333-all.jar`
  - `AppliedCompatibility` (`1f5d089`)、`ae2gtaddon-1.1.0-java21.jar`、`ymadditions-0.0.0+61f6c5b.jar`、`gregtech-1.12.2-master-#2901.jar`、`gtlitecore-1.0.0.jar`、`HadEnoughItems_1.12.2-4.38.1.jar`、`!mixinbooter-10.7.jar`
- **测试分支**：`feat/test-applied-additions`（独立 worktree `GTLite-AE2S-Modpack-test-aa`，未触碰 `main` 与 `stage5\full\`）

---

## 一、核心结论

**可以高兼容度接入 Java 21 + Forge 1.12.2 环境，且与现有 `Supergiant-Forge` (`982812333`) ABI 100% 兼容、零 Mixin 冲突；但上游原包 `ae2additions-1.0.2.jar` 不能直接拖入 `mods/` 运行，需做极少量适配（仅 3 个文件、约 15 行代码），并需补充 GTCEu 模式配方。**

在独立沙盒客户端（完整复制 `stage5\full\` 90 个模组 + JDK 21 重编版 `ae2additions-1.0.2-java21.jar`）实测启动：**132 秒完整进入主界面，116 个模组全绿加载，零崩溃、零 `ae2additions` 报错/警告**。

---

## 二、字节码、Java 21 与全量 ABI 审计结果

对上游原包 `ae2additions-1.0.2.jar`（SHA256 `D25FC343C13B31694A72715507548DB6FFC51D23C79D7DF5B5790579ACE04144`，581,752 B）及全部 122 个源码文件逐类做 ASM 字节码与 JDK 21 `javac --release 21` 实测，发现 **4 个精确阻断点（无任何隐藏大坑）**：

| 序号 | 阻断项 | 实锤定位 | 严重程度 | 处理方式 |
|---|---|---|---|---|
| 1 | **Java 25 字节码（major 69.0）** | 全包 187/187 个 `.class` 均为 `major version: 69`；Java 21 运行时上限为 65.0，直接加载会抛 `UnsupportedClassVersionError` | 硬阻断 | 源码仅 2 处用了 Java 22 匿名参数 `_`（`GuiAssemblerMatrix.java:69`、`ModGuiHandler.java:44-48,77-81`），**零 Java 23–25 语法或新 JDK API**；改回普通参数名即可 `javac --release 21` 零错误编出 major 65.0 |
| 2 | **`MANIFEST.MF` 标记 `ModType: CRL`** | 原包 `META-INF/MANIFEST.MF` 仅声明 `ModType: CRL`（Cleanroom Loader），标准 Forge 1.12.2 FML 会静默忽略整个 jar | 硬阻断 | 重编改为 `ModType: FML`（或由 `AppliedCompatibility` 类似 `YmAdditionsBootstrapCompat` 放行） |
| 3 | **`fastutil` 8.x vs Forge `7.1.0` ABI 差异** | 原包共调用 21 个 fastutil 类、49 个方法，其中 **仅 1 处** 缺失：`GuiAssemblerMatrix.receiveUpdate`（行 190）调用 `Long2ObjectMap.computeIfAbsent(long, Long2ObjectFunction)`，打开装配矩阵 GUI 时会触发 `NoSuchMethodError` | 运行时崩溃 | 改为 `get`/`put`（或重编对准 `fastutil-7.1.0`）后缺失数为 **0** |
| 4 | **Cleanroom `lwjglx` / GLFW 窗口句柄调用** | `WindowsShellNotifier.java:103` 调用 `GLFWNativeWin32.glfwGetWin32Window(Display.getWindow())`（用于后台合成完成弹 Windows 桌面通知）；`stage5` 使用 LWJGL 3.4.3 SDL 无 GLFW jar，`gamefixerupper` 的 `Display` 无 `getWindow()` | 非致命（已有 `catch (Throwable)` 兜底，但会编译报错/仅桌面通知失效） | 改为反射探测（缺失时静默跳过并返回 `0L`），不影响任何游戏核心功能 |

### 其他关键兼容项审计结论

- **`Supergiant-Forge` (`982812333`) ABI 兼容度**：**100% 兼容**。全包调用的 **135 个 `ae2.*` 类**及全部方法、字段、`GridServices.register`、`ICraftingUnitType`、`CraftingUnitVisualDefinition`、`GuiStyleManager`、13 份 `assets/ae2/screens/*.json` 均零错误通过解析。
- **Gson `JsonObject.deepCopy()`**：`ReactionChamberRecipeFactory.java:82` 依赖较新 Gson，而 `stage5` 底座已带 `gson-2.10.1.jar`，原生包含 `deepCopy()`，无兼容问题。
- **Mixins / Access Transformers**：**0 个 Mixin**（`use_mixins = false`），**0 个有效 AT**（`ae2additions_at.cfg` 仅注释），不与 `Supergiant-Forge`、`AppliedCompatibility`、`ae2gtaddon`、`gtlitecore` 等产生任何字节码注入冲突。
- **CraftTweaker**：纯可选 `compileOnly`（仅 `@ZenRegister` 类在检测到 CraftTweaker 时触发），无 CrT 环境安全运行。
- **本地化**：自带完整 `en_us.lang`（11.6 KB）与 `zh_cn.lang`（11.2 KB）。

---

## 三、模组依赖、与 `YM-Additions` 冲突及 GTCEu 配方缺口核查

### 1. 与 `YM-Additions`（`ymadditions-0.0.0+61f6c5b.jar`）冲突检查

- **技术冲突**：**无**。
  - ModID 不同：`ae2additions` vs `ymadditions`
  - 注册名命名空间独立：`ae2additions:wireless_connect` / `ae2additions:wireless_hub` / `ae2additions:wireless_tool` vs `ymadditions:network_hub_core` 等
  - GUI Handler、SimpleNetworkWrapper 频道、Mixin（两者均 0 Mixin）全部隔离
  - 沙盒实测两者同时启用无任何冲突
- **功能重叠**：两者都提供 ME 无线频道连接器/集线器：
  - `YM-Additions`：多对多/主从无线集线器，支持跨维度连接
  - `Applied-Additions`：1 对 1 `ME无线连接器` + 1 对多 `ME无线集线器`（不支持跨维度，含距离上限配置）
  - 接入时可按需决定：保留双轨并存，或在 GTCEu Groovy 中隐藏其中一套配方（例如保留 `YM-Additions` 无线集线器、隐藏 `ae2additions` 无线方块配方，或反之）。

### 2. GTCEu 模式（`enableVanillaAeRecipes = false`）配方与前置缺口（重点！）

当前 `stage5\full\groovy\JustEnoughItems.groovy` 在 GTCEu 模式下移除并隐藏了 AE 原版机器与材料，导致 `Applied-Additions` 默认配方存在以下**生存获取断链**，正式接入时必须由 Groovy 脚本重写 GT 配方：

1. **量子处理器链（5 条硬编码 `AERecipeTypes.INSCRIBER` 配方）**：
   - `ModContent.registerMachineRecipes()` 注册了 `quantum_infused_dust`、`quantum_processor_press`、`printed_quantum_processor`、`quantum_processor` 的压印器配方；GTCEu 模式下 `ae2:inscriber` 已移除隐藏，需改写为 GT 电路组装机 / 成型机 / 研磨机配方。
2. **装配矩阵 3 大核心（3 条 `ae2:crystal_assembler` JSON 配方）**：
   - `assembler_matrix_crafter`、`assembler_matrix_pattern`、`assembler_matrix_speed` 走 `ae2:crystal_assembler`（GTCEu 模式下已移除隐藏）且消耗 `ae2:purple/blue/red_lumen_paint_ball`（无 GT 配方）；`assembler_matrix_frame` 消耗已隐藏的 `ae2:machine_frame`。
3. **反应仓与量子材料链（5 条 `ae2additions:reaction_chamber` + 工作台配方）**：
   - `reaction_chamber` 本身配方消耗 `ae2:vibration_chamber`（无 GT 配方）；
   - `shattered_singularity` 消耗已隐藏的 `ae2:sky_dust` 与 `ae2:singularity`（当前 groovy 未为奇点补 GT 配方，不过 `ae2:condenser` 已有 GT 配方可产出奇点）；
   - `quantum_structure` 消耗 `ae2:sky_stone_block`（无 GT 配方）。
4. **无限元件（`ae2additions:infinity_cell`）**：
   - 默认内置圆石、水 2 个 NBT 变体，**官方故意不提供任何配方**；且自定义变体脚本接口只做了 CraftTweaker 绑定。
   - **好消息**：`stage5` 使用 GroovyScript，可直接调用公开静态方法 `com.formlesslab.ae2additions.init.ModContent.registerInfinityCell(...)` 注册新变体，并直接用 Groovy 写 GT 终局配方。
5. **输入/输出卡（`import_card` / `export_card`）**：
   - `ModContent.registerUpgrades()` 仅将其注册到 `AEItems.WIRELESS_TERMINAL` 与 `AEItems.WIRELESS_CRAFTING_TERMINAL`（未包含 `Supergiant-Forge` 的无线通用终端），若需无线通用终端插卡，接入时可顺手补 2 行 `Upgrades.add(...)`。

---

## 四、JDK 21 重编与独立沙盒实测结果

- **测试编译产物**：`D:\project\Applied-Rediscovered-Work\Applied-Additions\jdk21-compile-test\ae2additions-1.0.2-java21.jar`
  - 大小：`541,138` bytes
  - SHA256：`0897B629D0297857FDA7F1B28FE83E81A4A45F512FB8751728BDCF9E1CA5F646`
  - 字节码版本：187/187 类全部为 **major 65.0（Java 21）**，`ModType: FML`
  - ASM 全量 ABI 二次校验：非可选依赖（排除 `crafttweaker/*`）缺失类 **0**、缺失方法 **0**、缺失字段 **0**
- **独立沙盒客户端启动测试**（`D:\project\Applied-Rediscovered-Work\Applied-Additions\sandbox-client`，完整复制 `stage5\full\` 的 `mods/`、`config/`、`groovy/`、`resources/`，加入上述 test jar）：
  - 启动耗时：**132 秒**到达主界面，无崩溃（`crash-reports/` 为空）
  - FML 日志关键实锤：
    - `L1393`: `[StellarCore-ParallelModelLoader] Registered model loader: com.formlesslab.ae2additions.client.model.AssemblerGlassModel, AsyncBlackListed: false`
    - `L1394`: `Applied Additions initialized`
    - `L2342–L2397`: HEI/JEI 配方分类、封装器、拼音索引、黑名单全量加载无报错
    - `L2568`: `Forge Mod Loader has successfully loaded 116 mods`（`ae2additions` 与 `ymadditions`、`ae2gtaddon`、`appliedenergistics2`、`ae2`、`gregtech`、`gtlitecore` 全部正常共存）
  - 配置文件自动生成：`config/ae2additions.cfg` 生成正常
  - `stage5\full\` 保持零污染（90 个 jar，无 `ae2additions`）

---

## 五、可选接入方案（供老板拍板）

1. **方案 A（推荐）：建立独立 Forge/JDK 21 Fork 仓库（如 `cy-aqua/Applied-Additions-Forge`，LGPL-3.0）**
   - 仅改 3 处（去 Java 22 `_`、修 `fastutil 7.1.0` `computeIfAbsent`、反射化 Windows GLFW 通知、`ModType: FML` + JDK 21 构建），同步给无线通用终端补 `IMPORT_CARD`/`EXPORT_CARD` 支持；
   - 零运行时字节码黑魔法，稳定可维护，后续升级上游方便；
   - 搭配 GroovyScript 为量子计算机、装配矩阵、反应仓、输入/输出卡、无限元件补齐 GTCEu 电压阶梯配方（并决定是否隐藏与 `YM-Additions` 重叠的无线连接器/集线器）。
2. **方案 B（零改原包）：保留上游原包 `ae2additions-1.0.2.jar` + 在 `AppliedCompatibility` 扩展运行时补丁**
   - 在 `AppliedCompatibility` 增加：① 放行 `ae2additions` 的 `ModType: CRL`；② 字节码版本 69→65 降级；③ ASM 重写 `GuiAssemblerMatrix.receiveUpdate` 的 `Long2ObjectMap.computeIfAbsent` 调用；
   - 优点是上游 jar 零修改（与 `ymadditions` 同策略），缺点是需额外维护 1 条方法重写 ASM 规则且无法顺手给无线通用终端加卡槽。
3. **不推荐方案 C（整包升 Java 25）**：仅为了这 2 处 `_` 语法让整个整合包玩家环境从 JDK 21 迁到 JDK 25 成本过高，且仍无法解决 `ModType: CRL`、`fastutil-7.1.0` 和 GLFW 差异。
