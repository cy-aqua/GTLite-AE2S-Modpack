<#
.SYNOPSIS
    GTLite-AE2S 1.2.0 专用服务端可复现组装与打包脚本（Java 21 + RFB + Forge 14.23.5.2860）。

.DESCRIPTION
    只读读取 stage5\full 与 stage5\libraries（严禁修改 stage5\full 或仓库），
    在指定工作目录组装完整无头专用服务端，清理全部测试运行产物后打包生成：
      D:\project\Applied-Rediscovered-Work\dist\release-1.2.0\GTLite-AE2S-1.2.0-Server.zip
    并附带 README-开服说明.txt，输出 SHA256 与文件清单摘要。

.EXAMPLE
    # 组装并直接打包发布（默认 eula=false，自动清理测试运行目录）
    powershell -NoProfile -ExecutionPolicy Bypass -File build-server-pack.ps1

    # 仅组装用于本地开服冒烟测试（临时写入 eula=true，跳过打包）
    powershell -NoProfile -ExecutionPolicy Bypass -File build-server-pack.ps1 -AcceptEulaForTest -SkipZip
#>
param(
    [string]$SourceDir = 'D:\project\Applied-Rediscovered-Work\gtlite-minimal-test\stage5\full',
    [string]$Stage5LibDir = 'D:\project\Applied-Rediscovered-Work\gtlite-minimal-test\stage5\libraries',
    [string]$ServerExtrasDir = 'D:\project\Applied-Rediscovered-Work\gtlite-minimal-test\server-extras',
    [string]$ServerWorkDir = 'D:\project\Applied-Rediscovered-Work\gtlite-minimal-test\server-test-1.2.0',
    [string]$OutDir = 'D:\project\Applied-Rediscovered-Work\dist\release-1.2.0',
    [string]$PackVersion = '1.2.0',
    [switch]$AcceptEulaForTest,
    [switch]$SkipZip
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

foreach ($d in @($SourceDir, $Stage5LibDir)) {
    if (-not (Test-Path -LiteralPath $d -PathType Container)) {
        throw ('Required source directory not found: {0}' -f $d)
    }
}
$SourceDir = (Get-Item -LiteralPath $SourceDir).FullName
$Stage5LibDir = (Get-Item -LiteralPath $Stage5LibDir).FullName
New-Item -ItemType Directory -Force -Path $ServerWorkDir | Out-Null
$ServerWorkDir = (Get-Item -LiteralPath $ServerWorkDir).FullName

# ---------------------------------------------------------------------------
# 0. Clean any runtime artifacts left from previous smoke tests
# ---------------------------------------------------------------------------
$runtimeDirsToClean = @(
    'world',
    'logs',
    'crash-reports',
    'cache',
    'local',
    'backups',
    'ae2',
    'mods\memory_repo'
)
foreach ($rd in $runtimeDirsToClean) {
    $p = Join-Path $ServerWorkDir $rd
    if (Test-Path -LiteralPath $p) {
        Remove-Item -LiteralPath $p -Recurse -Force
    }
}
$runtimeFilesToClean = @(
    'banned-ips.json',
    'banned-players.json',
    'ops.json',
    'usercache.json',
    'usernamecache.json',
    'whitelist.json'
)
foreach ($rf in $runtimeFilesToClean) {
    $p = Join-Path $ServerWorkDir $rf
    if (Test-Path -LiteralPath $p) {
        Remove-Item -LiteralPath $p -Force
    }
}

# ---------------------------------------------------------------------------
# 1. Ensure official minecraft_server.1.12.2.jar (SHA1 verified)
# ---------------------------------------------------------------------------
$mcServerJar = Join-Path $ServerWorkDir 'minecraft_server.1.12.2.jar'
$expectedMcServerSha1 = '886945bfb2b978778c3a0288fd7fab09d315b25f'
$mcServerUrl = 'https://piston-data.mojang.com/v1/objects/886945bfb2b978778c3a0288fd7fab09d315b25f/server.jar'

$needDownload = $true
if (Test-Path -LiteralPath $mcServerJar -PathType Leaf) {
    $actualSha1 = (Get-FileHash -LiteralPath $mcServerJar -Algorithm SHA1).Hash.ToLowerInvariant()
    if ($actualSha1 -eq $expectedMcServerSha1) {
        $needDownload = $false
    }
}
if ($needDownload) {
    Write-Host ('Downloading official minecraft_server.1.12.2.jar from {0} ...' -f $mcServerUrl)
    & curl.exe -fL --retry 3 --connect-timeout 15 --max-time 180 -o $mcServerJar $mcServerUrl
    if ($LASTEXITCODE -ne 0) {
        throw ('Failed to download minecraft_server.1.12.2.jar (curl exit {0})' -f $LASTEXITCODE)
    }
    $actualSha1 = (Get-FileHash -LiteralPath $mcServerJar -Algorithm SHA1).Hash.ToLowerInvariant()
    if ($actualSha1 -ne $expectedMcServerSha1) {
        throw ('minecraft_server.1.12.2.jar SHA1 mismatch: got {0}, expected {1}' -f $actualSha1, $expectedMcServerSha1)
    }
}

# ---------------------------------------------------------------------------
# 2. Copy Forge universal + RFB forgePatches + server runtime libraries
#    (Strictly NO LWJGL3, NO natives, NO paulscode sound, NO jinput/text2speech/realms)
# ---------------------------------------------------------------------------
Copy-Item -LiteralPath (Join-Path $Stage5LibDir 'forgePatches.jar') -Destination (Join-Path $ServerWorkDir 'forgePatches.jar') -Force
Copy-Item -LiteralPath (Join-Path $Stage5LibDir 'forge-1.12.2-14.23.5.2860-universal.jar') -Destination (Join-Path $ServerWorkDir 'forge-1.12.2-14.23.5.2860.jar') -Force

# Ordered classpath entries:
#   ASM 9.9.1/9.8 -> forgePatches.jar -> Gson 2.10.1 / Log4j 2.15.0 -> Forge/Scala/Server libs -> Forge -> MC Server
$serverLibSpecs = @(
    # ASM 9.9.1 / 9.8 (MUST precede forgePatches / Forge)
    @('org\ow2\asm\9.9.1\asm-9.9.1.jar', 'libraries/org/ow2/asm/asm/9.9.1/asm-9.9.1.jar'),
    @('org\ow2\asm\9.9.1\asm-tree-9.9.1.jar', 'libraries/org/ow2/asm/asm-tree/9.9.1/asm-tree-9.9.1.jar'),
    @('org\ow2\asm\9.9.1\asm-commons-9.9.1.jar', 'libraries/org/ow2/asm/asm-commons/9.9.1/asm-commons-9.9.1.jar'),
    @('org\ow2\asm\9.9.1\asm-analysis-9.8.jar', 'libraries/org/ow2/asm/asm-analysis/9.8/asm-analysis-9.8.jar'),
    @('org\ow2\asm\9.9.1\asm-util-9.8.jar', 'libraries/org/ow2/asm/asm-util/9.8/asm-util-9.8.jar'),

    # Updated core dependencies (MUST precede minecraft_server.1.12.2.jar to override bundled Gson 2.8 & Log4j 2.8)
    @('com\google\code\gson\gson\2.10.1\gson-2.10.1.jar', 'libraries/com/google/code/gson/gson/2.10.1/gson-2.10.1.jar'),
    @('org\apache\logging\log4j\log4j-api\2.15.0\log4j-api-2.15.0.jar', 'libraries/org/apache/logging/log4j/log4j-api/2.15.0/log4j-api-2.15.0.jar'),
    @('org\apache\logging\log4j\log4j-core\2.15.0\log4j-core-2.15.0.jar', 'libraries/org/apache/logging/log4j/log4j-core/2.15.0/log4j-core-2.15.0.jar'),

    # Forge / LaunchWrapper / Terminal / Scala 2.11 dependencies
    @('net\minecraft\launchwrapper\1.12\launchwrapper-1.12.jar', 'libraries/net/minecraft/launchwrapper/1.12/launchwrapper-1.12.jar'),
    @('org\jline\jline\3.5.1\jline-3.5.1.jar', 'libraries/org/jline/jline/3.5.1/jline-3.5.1.jar'),
    @('net\java\dev\jna\jna\4.4.0\jna-4.4.0.jar', 'libraries/net/java/dev/jna/jna/4.4.0/jna-4.4.0.jar'),
    @('net\java\dev\jna\platform\3.4.0\platform-3.4.0.jar', 'libraries/net/java/dev/jna/platform/3.4.0/platform-3.4.0.jar'),
    @('org\apache\maven\maven-artifact\3.5.3\maven-artifact-3.5.3.jar', 'libraries/org/apache/maven/maven-artifact/3.5.3/maven-artifact-3.5.3.jar'),
    @('net\sf\jopt-simple\jopt-simple\5.0.3\jopt-simple-5.0.3.jar', 'libraries/net/sf/jopt-simple/jopt-simple/5.0.3/jopt-simple-5.0.3.jar'),
    @('java3d\vecmath\1.5.2\vecmath-1.5.2.jar', 'libraries/java3d/vecmath/1.5.2/vecmath-1.5.2.jar'),
    @('net\sf\trove4j\trove4j\3.0.3\trove4j-3.0.3.jar', 'libraries/net/sf/trove4j/trove4j/3.0.3/trove4j-3.0.3.jar'),
    @('lzma\lzma\0.0.1\lzma-0.0.1.jar', 'libraries/lzma/lzma/0.0.1/lzma-0.0.1.jar'),
    @('com\typesafe\akka\akka-actor_2.11\2.3.3\akka-actor_2.11-2.3.3.jar', 'libraries/com/typesafe/akka/akka-actor_2.11/2.3.3/akka-actor_2.11-2.3.3.jar'),
    @('com\typesafe\config\1.2.1\config-1.2.1.jar', 'libraries/com/typesafe/config/1.2.1/config-1.2.1.jar'),
    @('org\scala-lang\scala-actors-migration_2.11\1.1.0\scala-actors-migration_2.11-1.1.0.jar', 'libraries/org/scala-lang/scala-actors-migration_2.11/1.1.0/scala-actors-migration_2.11-1.1.0.jar'),
    @('org\scala-lang\scala-compiler\2.11.1\scala-compiler-2.11.1.jar', 'libraries/org/scala-lang/scala-compiler/2.11.1/scala-compiler-2.11.1.jar'),
    @('org\scala-lang\plugins\scala-continuations-library_2.11\1.0.2_mc\scala-continuations-library_2.11-1.0.2_mc.jar', 'libraries/org/scala-lang/plugins/scala-continuations-library_2.11/1.0.2_mc/scala-continuations-library_2.11-1.0.2_mc.jar'),
    @('org\scala-lang\plugins\scala-continuations-plugin_2.11.1\1.0.2_mc\scala-continuations-plugin_2.11.1-1.0.2_mc.jar', 'libraries/org/scala-lang/plugins/scala-continuations-plugin_2.11.1/1.0.2_mc/scala-continuations-plugin_2.11.1-1.0.2_mc.jar'),
    @('org\scala-lang\scala-library\2.11.1\scala-library-2.11.1.jar', 'libraries/org/scala-lang/scala-library/2.11.1/scala-library-2.11.1.jar'),
    @('org\scala-lang\scala-parser-combinators_2.11\1.0.1\scala-parser-combinators_2.11-1.0.1.jar', 'libraries/org/scala-lang/scala-parser-combinators_2.11/1.0.1/scala-parser-combinators_2.11-1.0.1.jar'),
    @('org\scala-lang\scala-reflect\2.11.1\scala-reflect-2.11.1.jar', 'libraries/org/scala-lang/scala-reflect/2.11.1/scala-reflect-2.11.1.jar'),
    @('org\scala-lang\scala-swing_2.11\1.0.1\scala-swing_2.11-1.0.1.jar', 'libraries/org/scala-lang/scala-swing_2.11/1.0.1/scala-swing_2.11-1.0.1.jar'),
    @('org\scala-lang\scala-xml_2.11\1.0.2\scala-xml_2.11-1.0.2.jar', 'libraries/org/scala-lang/scala-xml_2.11/1.0.2/scala-xml_2.11-1.0.2.jar'),

    # Pure-Java Mojang / Apache support libraries used by mods
    @('com\mojang\patchy\1.3.9\patchy-1.3.9.jar', 'libraries/com/mojang/patchy/1.3.9/patchy-1.3.9.jar'),
    @('com\ibm\icu\icu4j-core-mojang\51.2\icu4j-core-mojang-51.2.jar', 'libraries/com/ibm/icu/icu4j-core-mojang/51.2/icu4j-core-mojang-51.2.jar'),
    @('org\apache\httpcomponents\httpclient\4.3.3\httpclient-4.3.3.jar', 'libraries/org/apache/httpcomponents/httpclient/4.3.3/httpclient-4.3.3.jar'),
    @('org\apache\httpcomponents\httpcore\4.3.2\httpcore-4.3.2.jar', 'libraries/org/apache/httpcomponents/httpcore/4.3.2/httpcore-4.3.2.jar'),
    @('commons-logging\commons-logging\1.1.3\commons-logging-1.1.3.jar', 'libraries/commons-logging/commons-logging/1.1.3/commons-logging-1.1.3.jar'),
    @('commons-codec\commons-codec\1.10\commons-codec-1.10.jar', 'libraries/commons-codec/commons-codec/1.10/commons-codec-1.10.jar'),
    @('oshi-project\oshi-core\1.1\oshi-core-1.1.jar', 'libraries/oshi-project/oshi-core/1.1/oshi-core-1.1.jar'),
    @('com\google\guava\guava\21.0\guava-21.0.jar', 'libraries/com/google/guava/guava/21.0/guava-21.0.jar'),
    @('it\unimi\dsi\fastutil\7.1.0\fastutil-7.1.0.jar', 'libraries/it/unimi/dsi/fastutil/7.1.0/fastutil-7.1.0.jar'),
    @('io\netty\netty-all\4.1.9.Final\netty-all-4.1.9.Final.jar', 'libraries/io/netty/netty-all/4.1.9.Final/netty-all-4.1.9.Final.jar'),
    @('com\mojang\authlib\1.5.25\authlib-1.5.25.jar', 'libraries/com/mojang/authlib/1.5.25/authlib-1.5.25.jar')
)

$libsDestRoot = Join-Path $ServerWorkDir 'libraries'
if (Test-Path -LiteralPath $libsDestRoot) {
    Remove-Item -LiteralPath $libsDestRoot -Recurse -Force
}

$asmClasspath = New-Object System.Collections.Generic.List[string]
$otherClasspath = New-Object System.Collections.Generic.List[string]
foreach ($spec in $serverLibSpecs) {
    $srcPath = Join-Path $Stage5LibDir $spec[0]
    if (-not (Test-Path -LiteralPath $srcPath -PathType Leaf)) {
        throw ('Required server library not found: {0}' -f $srcPath)
    }
    $relUnix = $spec[1]
    $dstPath = Join-Path $ServerWorkDir ($relUnix -replace '/', '\')
    $dstParent = Split-Path -Path $dstPath -Parent
    if (-not (Test-Path -LiteralPath $dstParent)) {
        New-Item -ItemType Directory -Force -Path $dstParent | Out-Null
    }
    Copy-Item -LiteralPath $srcPath -Destination $dstPath -Force
    if ($relUnix -like 'libraries/org/ow2/asm/*') {
        $asmClasspath.Add($relUnix)
    } else {
        $otherClasspath.Add($relUnix)
    }
}

# Final classpath order: ASM 9.9.1/9.8 -> forgePatches.jar -> server libraries -> forge-1.12.2-14.23.5.2860.jar -> minecraft_server.1.12.2.jar
$classpathEntries = New-Object System.Collections.Generic.List[string]
foreach ($e in $asmClasspath) { $classpathEntries.Add($e) }
$classpathEntries.Add('forgePatches.jar')
foreach ($e in $otherClasspath) { $classpathEntries.Add($e) }
$classpathEntries.Add('forge-1.12.2-14.23.5.2860.jar')
$classpathEntries.Add('minecraft_server.1.12.2.jar')

# ---------------------------------------------------------------------------
# 3. Copy mods/, config/, groovy/, resources/ with strict server exclusions
# ---------------------------------------------------------------------------
$excludedMods = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
foreach ($m in @(
    # 29 client-only mods from SERVER-MOD-EXCLUSIONS.md Section 1
    'Nothirium-1.12.2-0.4.9-beta.jar',
    'RenderLib-1.12.2-1.4.5.jar',
    'Blur-1.0.4-14.jar',
    'SmoothFont-mc1.12.2-2.1.4.jar',
    'fancymenu_forge_2.14.9_MC_1.12-1.12.2.jar',
    'konkrete_forge_1.6.1_MC_1.12-1.12.2.jar',
    'CustomLoadingScreen-1.12.2-1.5.9.jar',
    'FpsReducer-mc1.12.2-1.20.jar',
    'ingameime-1.0.2.jar',
    'ItemBorders-1.12.2-forge-1.2.0.jar',
    'itemzoom_1.12.2-1.11.jar',
    'obscure_tooltips-forge-1.12.2-3.10.2.jar',
    'DuraDisplay-1.7.jar',
    'minieffects-2.3.2.jar',
    'morfonica-in-minecraft-1.12.2-1.0.1.jar',
    'Controlling-3.0.12.4.jar',
    'keywizard-1.12.2-1.7.3.jar',
    'modnametooltip_1.12.2-1.10.1.jar',
    'moreoverlays-1.15.1-mc1.12.2.jar',
    'mousetweaks-1.12.2-3.1.5.jar',
    'PickUpNotifier-v1.1.5-1.12.2.jar',
    'scalingguis-1.12.2-1.0.3.1.jar',
    'hecharacters-1.12.2-1.4.1.jar',
    'jecharacters-1.12.0-3.7.4.jar',
    'fancyoutlines-1.12.2-1.0.3.jar',
    'betterchat-1.4.jar',
    'chatcalculator-1.0.1.jar',
    'catalogue-1.0.8-1.12.2.jar',
    'journeymap-1.12.2-5.7.1p3.jar',
    # Explicitly excluded lighting / core / optional client-helper mods (HEI retained)
    'Alfheim-1.6.jar',
    '!Red-Core-MC-1.8-1.12-0.6.jar',
    'CraftingTweaks_1.12.2-9.0.1.jar',
    'JustEnoughCalculation-1.12.2-3.2.7.jar',
    'CTM-MC1.12.2-1.0.2.31.jar',
    'ResourceLoader-MC1.12.1-1.5.3.jar',
    'shutupmodelloader-1.12.2-1.0.0.jar',
    # Additional pure-client mod discovered in stage5/full/mods (com.kbp.client.* mixins only)
    '[MC-1.12.2] Key Binding Patch v1.3.3.3 - 2024-12-1.jar'
)) {
    [void]$excludedMods.Add($m)
}

$excludedConfigDirs = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
foreach ($d in @(
    'fancymenu',
    'konkrete',
    'customloadingscreen',
    'smoothfont',
    'ScalingGUIs',
    'ingameime',
    'fpsreducer',
    'obscuria',
    'JustEnoughCalculation'
)) {
    [void]$excludedConfigDirs.Add($d)
}

$excludedRelPaths = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
foreach ($p in @(
    # Runtime dirty files
    'config/splash.properties',
    'config/customloadingscreen_timings.nbt',
    'config/gregtech/persistent_data.dat',
    # Client-only Groovy tooltip script (references net.minecraft.client.util.ITooltipFlag)
    'groovy/event/TooltipEventHandler.groovy',
    # Client-only mod configs
    'config/betterchat.cfg',
    'config/blur.cfg',
    'config/catalogue.cfg',
    'config/catalogue_favourites.txt',
    'config/craftingtweaks.cfg',
    'config/ctm.cfg',
    'config/customloadingscreen.cfg',
    'config/customloadingscreen_tips.txt',
    'config/duradisplay.cfg',
    'config/fancyoutlines.cfg',
    'config/HadEnoughCharacters.cfg',
    'config/ingameime.cfg',
    'config/itemborders.cfg',
    'config/itemzoom.cfg',
    'config/journeymap_server.cfg',
    'config/JustEnoughCharacters.cfg',
    'config/key_binding_patch.cfg',
    'config/keywizard.cfg',
    'config/minieffects.cfg',
    'config/modnametooltip.cfg',
    'config/MoreOverlays.cfg',
    'config/morfonica.cfg',
    'config/mousetweaks.cfg',
    'config/nothirium.cfg',
    'config/pickupnotifier.cfg',
    'config/renderlib.cfg'
)) {
    [void]$excludedRelPaths.Add($p)
}

# Clean target content dirs before fresh copy
foreach ($sub in @('mods', 'config', 'groovy', 'resources')) {
    $dstSub = Join-Path $ServerWorkDir $sub
    if (Test-Path -LiteralPath $dstSub) {
        Remove-Item -LiteralPath $dstSub -Recurse -Force
    }
    New-Item -ItemType Directory -Force -Path $dstSub | Out-Null
}

# Copy mods/*.jar and mods/1.12.2/*.jar from stage5/full (read-only) + server-extras/mods/*.jar (server-only ops mods)
$keptMods = New-Object System.Collections.Generic.List[string]
$skippedMods = New-Object System.Collections.Generic.List[string]
$serverExtraMods = New-Object System.Collections.Generic.List[string]
$srcModsDir = Join-Path $SourceDir 'mods'
foreach ($jar in (Get-ChildItem -LiteralPath $srcModsDir -File | Where-Object { $_.Extension -ieq '.jar' } | Sort-Object Name)) {
    if ($excludedMods.Contains($jar.Name)) {
        $skippedMods.Add($jar.Name)
        continue
    }
    Copy-Item -LiteralPath $jar.FullName -Destination (Join-Path $ServerWorkDir ('mods\' + $jar.Name)) -Force
    $keptMods.Add('mods/' + $jar.Name)
}
$srcMods1122 = Join-Path $srcModsDir '1.12.2'
if (Test-Path -LiteralPath $srcMods1122 -PathType Container) {
    $dstMods1122 = Join-Path $ServerWorkDir 'mods\1.12.2'
    New-Item -ItemType Directory -Force -Path $dstMods1122 | Out-Null
    foreach ($jar in (Get-ChildItem -LiteralPath $srcMods1122 -File | Where-Object { $_.Extension -ieq '.jar' } | Sort-Object Name)) {
        if ($excludedMods.Contains($jar.Name)) {
            $skippedMods.Add('1.12.2/' + $jar.Name)
            continue
        }
        Copy-Item -LiteralPath $jar.FullName -Destination (Join-Path $dstMods1122 $jar.Name) -Force
        $keptMods.Add('mods/1.12.2/' + $jar.Name)
    }
}
if ($ServerExtrasDir) {
    $serverExtraModsDir = Join-Path $ServerExtrasDir 'mods'
    if (-not (Test-Path -LiteralPath $serverExtraModsDir -PathType Container)) {
        throw ('Required server-extras mods directory not found: {0}' -f $serverExtraModsDir)
    }
    $extraJars = @(Get-ChildItem -LiteralPath $serverExtraModsDir -File | Where-Object { $_.Extension -ieq '.jar' } | Sort-Object Name)
    if ($extraJars.Count -eq 0) {
        throw ('No server-only extra mod jars found in: {0}' -f $serverExtraModsDir)
    }
    foreach ($jar in $extraJars) {
        Copy-Item -LiteralPath $jar.FullName -Destination (Join-Path $ServerWorkDir ('mods\' + $jar.Name)) -Force
        $keptMods.Add('mods/' + $jar.Name)
        $serverExtraMods.Add($jar.Name)
    }
}

# Copy config/, groovy/, resources/
foreach ($dirName in @('config', 'groovy', 'resources')) {
    $srcSub = Join-Path $SourceDir $dirName
    if (-not (Test-Path -LiteralPath $srcSub -PathType Container)) { continue }
    foreach ($f in (Get-ChildItem -LiteralPath $srcSub -Recurse -File | Sort-Object FullName)) {
        if ($f.Extension -ieq '.tmp') { continue }
        $rel = $f.FullName.Substring($SourceDir.Length).TrimStart('\', '/') -replace '\\', '/'
        if ($dirName -eq 'groovy' -and ($rel -like 'groovy/disabled-old-ae/*')) { continue }
        if ($excludedRelPaths.Contains($rel)) { continue }
        if ($dirName -eq 'config') {
            $parts = $rel.Split('/')
            if ($parts.Length -ge 3 -and $excludedConfigDirs.Contains($parts[1])) { continue }
        }
        $dstPath = Join-Path $ServerWorkDir ($rel -replace '/', '\')
        $dstParent = Split-Path -Path $dstPath -Parent
        if (-not (Test-Path -LiteralPath $dstParent)) {
            New-Item -ItemType Directory -Force -Path $dstParent | Out-Null
        }
        Copy-Item -LiteralPath $f.FullName -Destination $dstPath -Force
    }
}

# ---------------------------------------------------------------------------
# 4. Generate server-args.txt, start-server.bat, start-server.sh, server.properties, eula.txt, README-开服说明.txt
# ---------------------------------------------------------------------------
$jvmFlags = @(
    '-Dfile.encoding=UTF-8',
    '--enable-native-access=ALL-UNNAMED',
    '-Djava.system.class.loader=com.gtnewhorizons.retrofuturabootstrap.RfbSystemClassLoader',
    '--add-opens=java.base/java.io=ALL-UNNAMED',
    '--add-opens=java.base/java.lang.invoke=ALL-UNNAMED',
    '--add-opens=java.base/java.lang.ref=ALL-UNNAMED',
    '--add-opens=java.base/java.lang.reflect=ALL-UNNAMED',
    '--add-opens=java.base/java.lang=ALL-UNNAMED',
    '--add-opens=java.base/java.net.spi=ALL-UNNAMED',
    '--add-opens=java.base/java.net=ALL-UNNAMED',
    '--add-opens=java.base/java.nio.channels=ALL-UNNAMED',
    '--add-opens=java.base/java.nio.charset=ALL-UNNAMED',
    '--add-opens=java.base/java.nio.file=ALL-UNNAMED',
    '--add-opens=java.base/java.nio=ALL-UNNAMED',
    '--add-opens=java.base/java.security=ALL-UNNAMED',
    '--add-opens=java.base/java.text=ALL-UNNAMED',
    '--add-opens=java.base/java.time.chrono=ALL-UNNAMED',
    '--add-opens=java.base/java.time.format=ALL-UNNAMED',
    '--add-opens=java.base/java.time.temporal=ALL-UNNAMED',
    '--add-opens=java.base/java.time.zone=ALL-UNNAMED',
    '--add-opens=java.base/java.time=ALL-UNNAMED',
    '--add-opens=java.base/java.util.concurrent.atomic=ALL-UNNAMED',
    '--add-opens=java.base/java.util.concurrent.locks=ALL-UNNAMED',
    '--add-opens=java.base/java.util.jar=ALL-UNNAMED',
    '--add-opens=java.base/java.util.zip=ALL-UNNAMED',
    '--add-opens=java.base/java.util=ALL-UNNAMED',
    '--add-opens=java.base/jdk.internal.loader=ALL-UNNAMED',
    '--add-opens=java.base/jdk.internal.misc=ALL-UNNAMED',
    '--add-opens=java.base/jdk.internal.ref=ALL-UNNAMED',
    '--add-opens=java.base/jdk.internal.reflect=ALL-UNNAMED',
    '--add-opens=java.base/sun.nio.ch=ALL-UNNAMED',
    '--add-opens=java.desktop/com.sun.imageio.plugins.png=ALL-UNNAMED',
    '--add-opens=java.desktop/sun.awt.image=ALL-UNNAMED',
    '--add-opens=java.desktop/sun.awt=ALL-UNNAMED',
    '--add-opens=java.sql.rowset/javax.sql.rowset.serial=ALL-UNNAMED',
    '--add-opens=jdk.dynalink/jdk.dynalink.beans=ALL-UNNAMED',
    '--add-opens=jdk.naming.dns/com.sun.jndi.dns=ALL-UNNAMED,java.naming'
)
[System.IO.File]::WriteAllText((Join-Path $ServerWorkDir 'server-args.txt'), (($jvmFlags -join "`n") + "`n"), $utf8NoBom)

$cpWin = ($classpathEntries | ForEach-Object { $_ -replace '/', '\' }) -join ';'
$cpUnix = ($classpathEntries) -join ':'

$startBat = @(
    '@echo off',
    'setlocal',
    'cd /d "%~dp0"',
    'if "%JAVA_BIN%"=="" set "JAVA_BIN=java"',
    'if "%JAVA_MEM_MIN%"=="" set "JAVA_MEM_MIN=4G"',
    'if "%JAVA_MEM_MAX%"=="" set "JAVA_MEM_MAX=8G"',
    ('set "SERVER_CP={0}"' -f $cpWin),
    ('echo Starting GTLite-AE2S {0} Dedicated Server (Java 21 + RFB)...' -f $PackVersion),
    '"%JAVA_BIN%" -Xms%JAVA_MEM_MIN% -Xmx%JAVA_MEM_MAX% @server-args.txt -cp "%SERVER_CP%" me.eigenraven.lwjgl3ify.rfb.entry.ServerMain nogui %*',
    'set "EXIT_CODE=%ERRORLEVEL%"',
    'echo Server exited with code %EXIT_CODE%.',
    'exit /b %EXIT_CODE%'
) -join "`r`n"
[System.IO.File]::WriteAllText((Join-Path $ServerWorkDir 'start-server.bat'), ($startBat + "`r`n"), $utf8NoBom)

$startSh = @(
    '#!/usr/bin/env bash',
    'set -euo pipefail',
    'cd "$(dirname "$0")"',
    'JAVA_BIN="${JAVA_BIN:-java}"',
    'JAVA_MEM_MIN="${JAVA_MEM_MIN:-4G}"',
    'JAVA_MEM_MAX="${JAVA_MEM_MAX:-8G}"',
    ('SERVER_CP="{0}"' -f $cpUnix),
    ('echo "Starting GTLite-AE2S {0} Dedicated Server (Java 21 + RFB)..."' -f $PackVersion),
    'exec "$JAVA_BIN" "-Xms${JAVA_MEM_MIN}" "-Xmx${JAVA_MEM_MAX}" @server-args.txt -cp "$SERVER_CP" me.eigenraven.lwjgl3ify.rfb.entry.ServerMain nogui "$@"'
) -join "`n"
[System.IO.File]::WriteAllText((Join-Path $ServerWorkDir 'start-server.sh'), ($startSh + "`n"), $utf8NoBom)

$serverProps = @(
    ('# GTLite-AE2S {0} Dedicated Server Properties' -f $PackVersion),
    'allow-flight=true',
    'allow-nether=true',
    'difficulty=2',
    'enable-command-block=true',
    'enable-query=false',
    'enable-rcon=false',
    'gamemode=0',
    'generate-structures=true',
    'hardcore=false',
    'level-name=world',
    'level-seed=',
    'level-type=DEFAULT',
    'max-build-height=256',
    'max-players=20',
    'max-tick-time=120000',
    'max-world-size=29999984',
    ('motd=GTLite-AE2S {0} Dedicated Server' -f $PackVersion),
    'network-compression-threshold=256',
    'online-mode=true',
    'op-permission-level=4',
    'player-idle-timeout=0',
    'prevent-proxy-connections=false',
    'pvp=true',
    'server-ip=',
    'server-port=25565',
    'snooper-enabled=false',
    'spawn-animals=true',
    'spawn-monsters=true',
    'spawn-npcs=true',
    'spawn-protection=16',
    'view-distance=10',
    'white-list=false'
) -join "`r`n"
[System.IO.File]::WriteAllText((Join-Path $ServerWorkDir 'server.properties'), ($serverProps + "`r`n"), $utf8NoBom)

$eulaVal = if ($AcceptEulaForTest) { 'true' } else { 'false' }
$eulaText = @(
    '# By changing the setting below to TRUE you are indicating your agreement to our EULA (https://account.mojang.com/documents/minecraft_eula).',
    ('eula={0}' -f $eulaVal)
) -join "`r`n"
[System.IO.File]::WriteAllText((Join-Path $ServerWorkDir 'eula.txt'), ($eulaText + "`r`n"), $utf8NoBom)

$serverReadme = @(
    '========================================================================',
    ('GTLite-AE2S {0} 专用服务端开服说明（Java 21 + RFB 无头底座）' -f $PackVersion),
    '========================================================================',
    '',
    '【重要分发声明】',
    '1. 本专用服务端包已内置官方 minecraft_server.1.12.2.jar、Forge 14.23.5.2860、',
    '   RFB / GameFixerUpper forgePatches.jar、ASM 9.9.1/9.8 与全部服务端运行库及模组。',
    '2. 仅限本地自用与亲友内部分享，严禁公开发布或上传至公开平台！',
    '',
    '【运行环境要求】',
    '- Java 版本：必须使用 **Java 21**（64 位，推荐 Eclipse Adoptium Temurin 21 / JDK 21）',
    '- 推荐内存：至少 4G，建议 6G~12G（脚本默认 -Xms4G -Xmx8G，可通过环境变量调整）',
    '- 运行模式：纯无头专用服（已移除 LWJGL3/本地窗口库、全部仅客户端 Mod 与客户端配置）',
    '',
    '【快速开服步骤】',
    '1. 将压缩包解压到不含特殊字符的独立目录。',
    '2. 打开同目录 eula.txt，阅读 Mojang EULA 后将 eula=false 改为 eula=true 并保存。',
    '3. 按需编辑 server.properties（已预设 allow-flight=true、max-tick-time=120000、端口 25565）。',
    '4. 启动服务器：',
    '   - Windows：双击或命令行运行 start-server.bat',
    '     如需指定 Java 21 路径或内存，可在命令行提前设置环境变量：',
    '       set JAVA_BIN=C:\path\to\jdk-21\bin\java.exe',
    '       set JAVA_MEM_MIN=4G',
    '       set JAVA_MEM_MAX=8G',
    '       start-server.bat',
    '   - Linux / macOS：',
    '       chmod +x start-server.sh',
    '       JAVA_BIN=/path/to/jdk-21/bin/java JAVA_MEM_MIN=4G JAVA_MEM_MAX=8G ./start-server.sh',
    '5. 看到控制台输出 Done (...)! For help, type "help" or "?" 即开服成功。',
    '6. 停服时请在控制台输入 stop 并回车，等待世界保存完毕后自然退出，切勿强杀进程。',
    '',
    '【启动入口与核心参数说明】',
    '- 主启动类：me.eigenraven.lwjgl3ify.rfb.entry.ServerMain（自动设置服务端标记并转入 RFB + FMLServerTweaker）',
    '- 参数文件：server-args.txt（包含 -Dfile.encoding=UTF-8、RfbSystemClassLoader 与全部 Java 21 --add-opens 参数）',
    '- 命令行已附带 nogui，完全支持无桌面环境/SSH/Docker 容器运行。',
    '',
    '【服务端 Mod 与脚本说明】',
    ('- 本包包含 {0} 个服务端/双端 Mod Jar（含 mods/1.12.2/ChickenASM 与 {1} 个仅服务端附加运维 Mod：{2}），保留 HEI 以确保 GroovyScript JEI 兼容脚本无报错。' -f $keptMods.Count, $serverExtraMods.Count, ($serverExtraMods -join ', ')),
    '- 仅服务端性能诊断 Mod：已内置官方 Spark（acceptableRemoteVersions=*，客户端无需安装），可在控制台或 OP 聊天执行 spark tps / spark health / spark profiler 等命令排查卡顿。',
    '- 已排除全部仅客户端渲染/界面/按键 Mod（含 29 项仅客户端 Mod、Key Binding Patch、Alfheim/Red-Core 与 5 项客户端辅助 Mod）。',
    '- 已排除仅客户端的 groovy/event/TooltipEventHandler.groovy（引用客户端 ITooltipFlag），其余全部配方与矿辞 Groovy 脚本完整保留。',
    '- 原版 AE2 配方开关位于 config/ae2.cfg（默认 B:enableVanillaAeRecipes=false，与客户端整合包保持一致）。',
    ''
) -join "`r`n"
[System.IO.File]::WriteAllText((Join-Path $ServerWorkDir 'README-开服说明.txt'), $serverReadme, $utf8NoBom)

Write-Host ('Assembled dedicated server in {0}: kept {1} mods (incl. {2} server-only extras: {3}), excluded {4} mods, {5} classpath entries (eula={6}).' -f $ServerWorkDir, $keptMods.Count, $serverExtraMods.Count, ($serverExtraMods -join ', '), $skippedMods.Count, $classpathEntries.Count, $eulaVal)

if ($SkipZip) {
    Write-Host 'SkipZip specified; stopping after assembly.'
    exit 0
}

# ---------------------------------------------------------------------------
# 5. Package GTLite-AE2S-<ver>-Server.zip (strictly excluding build scripts & runtime artifacts)
# ---------------------------------------------------------------------------
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$OutDir = (Get-Item -LiteralPath $OutDir).FullName

$zipName = ('GTLite-AE2S-{0}-Server.zip' -f $PackVersion)
$zipPath = Join-Path $OutDir $zipName
if (Test-Path -LiteralPath $zipPath) {
    Remove-Item -LiteralPath $zipPath -Force
}

# Also place a readable copy of README-开服说明.txt in OutDir alongside the zip
Copy-Item -LiteralPath (Join-Path $ServerWorkDir 'README-开服说明.txt') -Destination (Join-Path $OutDir 'README-开服说明.txt') -Force

$zipExcludeTopFiles = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
foreach ($ef in @(
    'build-server-pack.ps1',
    'banned-ips.json',
    'banned-players.json',
    'ops.json',
    'usercache.json',
    'usernamecache.json',
    'whitelist.json'
)) {
    [void]$zipExcludeTopFiles.Add($ef)
}

$zipExcludeTopDirs = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
foreach ($ed in @(
    'world',
    'logs',
    'crash-reports',
    'cache',
    'local',
    'backups',
    'ae2'
)) {
    [void]$zipExcludeTopDirs.Add($ed)
}

$allServerFiles = @(Get-ChildItem -LiteralPath $ServerWorkDir -Recurse -File | Sort-Object FullName)
$packagedRelPaths = New-Object System.Collections.Generic.List[string]

$zip = [System.IO.Compression.ZipFile]::Open($zipPath, [System.IO.Compression.ZipArchiveMode]::Create)
try {
    foreach ($f in $allServerFiles) {
        $rel = $f.FullName.Substring($ServerWorkDir.Length).TrimStart('\', '/') -replace '\\', '/'
        $topSeg = $rel.Split('/')[0]
        if ($rel.IndexOf('/') -lt 0 -and $zipExcludeTopFiles.Contains($rel)) { continue }
        if ($zipExcludeTopDirs.Contains($topSeg)) { continue }
        if ($rel -like 'mods/memory_repo/*') { continue }

        $entry = [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
            $zip,
            $f.FullName,
            $rel,
            [System.IO.Compression.CompressionLevel]::Optimal
        )
        if ($rel -eq 'start-server.sh') {
            # Set Unix rwxr-xr-x mode (0100755 << 16) for Linux/macOS unzip convenience
            try { $entry.ExternalAttributes = ([int]0x81ED) -shl 16 } catch {}
        }
        $packagedRelPaths.Add($rel)
    }
} finally {
    $zip.Dispose()
}

$zipFi = Get-Item -LiteralPath $zipPath
$zipSha256 = (Get-FileHash -LiteralPath $zipPath -Algorithm SHA256).Hash.ToLowerInvariant()
Write-Host ('Created {0}: {1} bytes ({2:N2} MB), {3} files, SHA256={4}' -f $zipPath, $zipFi.Length, ($zipFi.Length / 1MB), $packagedRelPaths.Count, $zipSha256)
