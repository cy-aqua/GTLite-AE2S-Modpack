========================================================================
GTLite-AE2S 1.1.0 整合包启动说明（内置 RFB/Java 21 底座）
========================================================================

【重要分发声明】
1. 本整合包已完整内含第三方 Mod Jar 及 RFB/LWJGL3/ASM9 运行库。
2. 仅限本地自用与亲友内部分享，严禁公开上传至 CurseForge、Modrinth、MCBBS 或任何公开网盘！
3. 我方维护/自研模组（Supergiant-Forge、AppliedCompatibility、Applied-Additions-Forge）遵循 LGPL-3.0 协议；
   完整 Mod 列表、来源、版本、许可证与 SHA256 见同目录 MOD-INVENTORY-1.1.0.md。
   本次更新内容详见同目录 RELEASE-NOTES-1.1.0.md；专用服部署请参阅同目录 SERVER-MOD-EXCLUSIONS.md。

【运行环境要求（已完整内置 GameFixerUpper / RetroFuturaBootstrap 底座）】
- Minecraft 版本：1.12.2
- Forge 版本：14.23.5.2860（已集成 GameFixerUpper 7abe7d9.dirty forgePatches + RFB 1.1.2 + ASM 9.9.1/9.8 + LWJGL 3.4.3）
- 主启动类：com.gtnewhorizons.retrofuturabootstrap.MainStartOnFirstThread（已写入版本 JSON / 补丁，无需手动修改）
- Java 版本要求：必须使用 **Java 21**（推荐 Eclipse Adoptium Temurin 21 / JDK 21，64 位）
- 推荐内存分配：最小 4096 MB / 最大 8192 MB（建议 6G~12G）

【导入方式（按启动器选择，均已内置全部 RFB 库，导入即可启动）】

1. PCL2 用户（推荐）：
   - 直接将 GTLite-AE2S-1.1.0-HMCL-PCL2.zip 拖入 PCL2 主窗口；
   - 按 PCL2 提示选择一个空文件夹安装（PCL2 会自动解压 .minecraft 并添加游戏目录，完整保留 RFB 版本 JSON 与全部 libraries，已自动开启版本隔离并禁用冲突的 JavaWrapper）；
   - 进入版本 GTLite-AE2S-1.1.0 的「版本设置 -> 设置 -> 游戏 Java」手动选择本机 Java 21（注：PCL2 对 1.12+Forge 自动选择默认上限为 Java 8，故需在版本设置里指定一次 Java 21）；
   - 无需手动填 JVM 参数（已全部固化在版本 JSON 中），直接点击启动即可！

2. HMCL 用户（两种方式任选其一）：
   - 方式 A（直接拖拽）：直接将 GTLite-AE2S-1.1.0-Prism-MultiMC.zip 拖入 HMCL（HMCL 原生完整解析 MultiMC patches/ 与本地 RFB libraries），导入后在实例设置选择 Java 21 并开启「不检查 JVM 兼容性」即可启动；
   - 方式 B（解压直连）：将 GTLite-AE2S-1.1.0-HMCL-PCL2.zip 解压到本地空目录，在 HMCL 中「版本列表 -> 添加游戏目录」指向其中的 .minecraft 文件夹（已内置 hmclversion.cfg 开启版本隔离与跳过 JVM 检查），指定 Java 21 即可启动。

3. Prism Launcher / MultiMC 用户：
   - 点击「添加实例」->「从压缩包导入」-> 选择 GTLite-AE2S-1.1.0-Prism-MultiMC.zip；
   - 已完整内置 patches/（net.morphismmc.gamefixerupper、org.lwjgl3、net.minecraft、net.minecraftforge）与 libraries/（ASM 9.9.1/9.8 + forgePatches.jar），以及全部 JVM 参数；
   - 在实例设置中指定 Java 21 路径后即可直接启动。

【必需 JVM 参数参考（已自动内置，通常无需手动输入）】
-Dfile.encoding=UTF-8 --enable-native-access=ALL-UNNAMED -Djava.system.class.loader=com.gtnewhorizons.retrofuturabootstrap.RfbSystemClassLoader --add-opens=java.base/java.io=ALL-UNNAMED --add-opens=java.base/java.lang.invoke=ALL-UNNAMED --add-opens=java.base/java.lang.ref=ALL-UNNAMED --add-opens=java.base/java.lang.reflect=ALL-UNNAMED --add-opens=java.base/java.lang=ALL-UNNAMED --add-opens=java.base/java.net.spi=ALL-UNNAMED --add-opens=java.base/java.net=ALL-UNNAMED --add-opens=java.base/java.nio.channels=ALL-UNNAMED --add-opens=java.base/java.nio.charset=ALL-UNNAMED --add-opens=java.base/java.nio.file=ALL-UNNAMED --add-opens=java.base/java.nio=ALL-UNNAMED --add-opens=java.base/java.text=ALL-UNNAMED --add-opens=java.base/java.time.chrono=ALL-UNNAMED --add-opens=java.base/java.time.format=ALL-UNNAMED --add-opens=java.base/java.time.temporal=ALL-UNNAMED --add-opens=java.base/java.time.zone=ALL-UNNAMED --add-opens=java.base/java.time=ALL-UNNAMED --add-opens=java.base/java.util.concurrent.atomic=ALL-UNNAMED --add-opens=java.base/java.util.concurrent.locks=ALL-UNNAMED --add-opens=java.base/java.util.jar=ALL-UNNAMED --add-opens=java.base/java.util.zip=ALL-UNNAMED --add-opens=java.base/java.util=ALL-UNNAMED --add-opens=java.base/jdk.internal.loader=ALL-UNNAMED --add-opens=java.base/jdk.internal.misc=ALL-UNNAMED --add-opens=java.base/jdk.internal.ref=ALL-UNNAMED --add-opens=java.base/jdk.internal.reflect=ALL-UNNAMED --add-opens=java.base/sun.nio.ch=ALL-UNNAMED --add-opens=java.desktop/com.sun.imageio.plugins.png=ALL-UNNAMED --add-opens=java.desktop/sun.awt.image=ALL-UNNAMED --add-opens=java.desktop/sun.awt=ALL-UNNAMED --add-opens=java.sql.rowset/javax.sql.rowset.serial=ALL-UNNAMED --add-opens=jdk.dynalink/jdk.dynalink.beans=ALL-UNNAMED --add-opens=jdk.naming.dns/com.sun.jndi.dns=ALL-UNNAMED,java.naming

【原版 AE2 配方开关（enableVanillaAeRecipes）】
- 配置文件路径：config/ae2.cfg（[general] 节下 B:enableVanillaAeRecipes）
- 整合包默认值为 false：关闭原版 AE2 科技树/机器/基础材料配方，统一走 GTCEu × GTLiteCore 递进科技树
  （实用机制配方如拆盘/装卡/洗色/染色/方块与面板互转/量子奇点爆炸等保持常开，所有物品 ID 保留不坏档）。
- 如需临时恢复原版 AE2 配方，将 B:enableVanillaAeRecipes=false 改为 true 并重启游戏即可。
