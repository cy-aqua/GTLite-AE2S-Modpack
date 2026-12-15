<#
.SYNOPSIS
    GTLite-AE2S 1.1.0 一键可复现打包与校验脚本（含完整 RFB + LWJGL 3.4.3 + ASM 9.9.1 + forgePatches 启动底座）。

.DESCRIPTION
    只读读取 stage5\full 与 stage5\libraries（及 gtlite-minimal-test\libraries 下的 Windows natives），
    一次运行同时生成两套可直接启动的 Java 21 + RFB 直装整合包：
      1. GTLite-AE2S-1.1.0-HMCL-PCL2.zip
         标准便携 .minecraft/ 结构（.minecraft/versions/GTLite-AE2S-1.1.0/GTLite-AE2S-1.1.0.json + .jar + PCL/Setup.ini + hmclversion.cfg + .minecraft/libraries/）。
         - PCL2：直接拖入窗口，PCL2 按标准客户端压缩包（InstallPackCompress）识别解压并保留完整自定义 RFB version.json 与全部本地 libraries，不覆写为原版 Forge/LaunchWrapper！
         - HMCL：解压后「版本列表 -> 添加游戏目录」选择 .minecraft 即可；或直接拖入下方的 Prism-MultiMC.zip（HMCL 原生支持 MultiMC patches/ + local libraries）。
      2. GTLite-AE2S-1.1.0-Prism-MultiMC.zip
         完整 MultiMC / Prism / HMCL 兼容实例（instance.cfg + mmc-pack.json + patches/*.json + libraries/ + .minecraft/）。
         包含本地补丁：net.morphismmc.gamefixerupper（ASM 9.9.1/9.8 + forgePatches.jar + MainStartOnFirstThread + 36 项 JVM 参数）、org.lwjgl3（3.4.3）、net.minecraft（1.12.2，剔除 LWJGL2/Gson2.8）、net.minecraftforge（14.23.5.2860，剔除 ASM 5.2）。
      3. README-启动说明.txt
      4. SHA256SUMS.txt（覆盖两个 zip、全部打包 mod jar 及核心 RFB/ASM/LWJGL 运行库）
      5. 发布文档随包附带：RELEASE-NOTES-<版本>.md、MOD-INVENTORY-<版本>.md、SERVER-MOD-EXCLUSIONS.md
      6. 严格排除运行期脏文件（config/splash.properties、config/customloadingscreen_timings.nbt、
         config/gregtech/persistent_data.dat）及备份/JDK/rollback/candidate-mods 等非发布内容

    严禁修改源目录；严禁将本直装整合包公开发布或上传至公开平台。
#>
param(
    [string]$SourceDir = 'D:\project\Applied-Rediscovered-Work\gtlite-minimal-test\stage5\full',
    [string]$Stage5LibDir = 'D:\project\Applied-Rediscovered-Work\gtlite-minimal-test\stage5\libraries',
    [string]$BaseLibDir = 'D:\project\Applied-Rediscovered-Work\gtlite-minimal-test\libraries',
    [string]$OverridesDir = '',
    [string]$OutDir = 'D:\project\Applied-Rediscovered-Work\dist\release-1.1.0',
    [string]$PackVersion = '1.1.0'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

foreach ($d in @($SourceDir, $Stage5LibDir, $BaseLibDir)) {
    if (-not (Test-Path -LiteralPath $d -PathType Container)) {
        throw ('Required source directory not found: {0}' -f $d)
    }
}
$SourceDir = (Get-Item -LiteralPath $SourceDir).FullName
$Stage5LibDir = (Get-Item -LiteralPath $Stage5LibDir).FullName
$BaseLibDir = (Get-Item -LiteralPath $BaseLibDir).FullName
if ([string]::IsNullOrWhiteSpace($OutDir)) {
    $OutDir = (Get-Location).Path
}
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$OutDir = (Get-Item -LiteralPath $OutDir).FullName
if ([string]::IsNullOrWhiteSpace($OverridesDir)) {
    $candidateOutOverrides = Join-Path $OutDir 'overrides'
    $candidateScriptOverrides = Join-Path $PSScriptRoot 'overrides'
    if (Test-Path -LiteralPath $candidateOutOverrides -PathType Container) {
        $OverridesDir = $candidateOutOverrides
    } else {
        $OverridesDir = $candidateScriptOverrides
    }
}
$overrideMap = @{}
if (Test-Path -LiteralPath $OverridesDir -PathType Container) {
    $OverridesDir = (Get-Item -LiteralPath $OverridesDir).FullName
    foreach ($of in (Get-ChildItem -LiteralPath $OverridesDir -Recurse -File | Sort-Object FullName)) {
        $oRel = $of.FullName.Substring($OverridesDir.Length).TrimStart('\', '/') -replace '\\', '/'
        $overrideMap[$oRel] = $of.FullName
    }
}

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$versionId = ('GTLite-AE2S-{0}' -f $PackVersion)

# ---------------------------------------------------------------------------
# 0. Release documents bundled with both distribution zips
# ---------------------------------------------------------------------------
$releaseNotesName = ('RELEASE-NOTES-{0}.md' -f $PackVersion)
$modInventoryName = ('MOD-INVENTORY-{0}.md' -f $PackVersion)
$serverExclusionsName = 'SERVER-MOD-EXCLUSIONS.md'
$companionDocs = New-Object System.Collections.Generic.List[object]
foreach ($docName in @($releaseNotesName, $modInventoryName, $serverExclusionsName)) {
    $candidateRepo = Join-Path $PSScriptRoot $docName
    $candidateOut = Join-Path $OutDir $docName
    if (Test-Path -LiteralPath $candidateRepo -PathType Leaf) {
        $docPath = (Get-Item -LiteralPath $candidateRepo).FullName
    } elseif (Test-Path -LiteralPath $candidateOut -PathType Leaf) {
        $docPath = (Get-Item -LiteralPath $candidateOut).FullName
    } else {
        throw ('Required release document not found: {0}' -f $docName)
    }
    if (-not [string]::Equals($docPath, $candidateOut, [System.StringComparison]::OrdinalIgnoreCase)) {
        Copy-Item -LiteralPath $docPath -Destination $candidateOut -Force
    }
    $companionDocs.Add([pscustomobject]@{ Name = $docName; SourcePath = $docPath })
}

# ---------------------------------------------------------------------------
# 1. Verified GameFixerUpper / RFB Java 21 JVM flags
#    (Fixed typo: java.util.concurrent.atomics -> java.util.concurrent.atomic)
# ---------------------------------------------------------------------------
$jvmArgs = @(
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
$jvmArgsJoined = ($jvmArgs -join ' ')

# ---------------------------------------------------------------------------
# 2. Define exact verified runtime library stack (order matches stage5/args-stage5-21.txt!)
#    Order: ASM 9.9.1/9.8 -> forgePatches (RFB) -> LWJGL 3.4.3 -> MC 1.12.2 deps -> Forge 14.23.5.2860 & Scala
# ---------------------------------------------------------------------------
function New-LibSpec {
    param(
        [string]$Group,       # 'rfb', 'lwjgl3', 'mc', 'forge'
        [string]$Name,        # Maven coordinates
        [string]$SrcPath,     # Local file path
        [string]$MavenPath,   # Relative path under libraries/
        [string]$Url = '',    # Optional upstream URL
        [bool]$WinOnly = $false,
        [bool]$IsNativeExtract = $false,
        [bool]$MmcLocal = $false
    )
    if (-not (Test-Path -LiteralPath $SrcPath -PathType Leaf)) {
        throw ('Required runtime library jar not found: {0}' -f $SrcPath)
    }
    $fi = Get-Item -LiteralPath $SrcPath
    $sha1 = (Get-FileHash -LiteralPath $SrcPath -Algorithm SHA1).Hash.ToLowerInvariant()
    return [pscustomobject]@{
        Group           = $Group
        Name            = $Name
        SrcPath         = $fi.FullName
        MavenPath       = ($MavenPath -replace '\\', '/')
        Url             = $Url
        Size            = $fi.Length
        Sha1            = $sha1
        WinOnly         = $WinOnly
        IsNativeExtract = $IsNativeExtract
        MmcLocal        = $MmcLocal
        FileName        = [System.IO.Path]::GetFileName($MavenPath)
    }
}

$runtimeLibs = New-Object System.Collections.Generic.List[object]

# --- Group 1: RFB + ASM 9.9.1/9.8 (MUST be first on classpath before Forge!) ---
$runtimeLibs.Add((New-LibSpec -Group 'rfb' -Name 'org.ow2.asm:asm:9.9.1' `
    -SrcPath (Join-Path $Stage5LibDir 'org\ow2\asm\9.9.1\asm-9.9.1.jar') `
    -MavenPath 'org/ow2/asm/asm/9.9.1/asm-9.9.1.jar' `
    -Url 'https://repo1.maven.org/maven2/org/ow2/asm/asm/9.9.1/asm-9.9.1.jar' -MmcLocal $true))
$runtimeLibs.Add((New-LibSpec -Group 'rfb' -Name 'org.ow2.asm:asm-tree:9.9.1' `
    -SrcPath (Join-Path $Stage5LibDir 'org\ow2\asm\9.9.1\asm-tree-9.9.1.jar') `
    -MavenPath 'org/ow2/asm/asm-tree/9.9.1/asm-tree-9.9.1.jar' `
    -Url 'https://repo1.maven.org/maven2/org/ow2/asm/asm-tree/9.9.1/asm-tree-9.9.1.jar' -MmcLocal $true))
$runtimeLibs.Add((New-LibSpec -Group 'rfb' -Name 'org.ow2.asm:asm-commons:9.9.1' `
    -SrcPath (Join-Path $Stage5LibDir 'org\ow2\asm\9.9.1\asm-commons-9.9.1.jar') `
    -MavenPath 'org/ow2/asm/asm-commons/9.9.1/asm-commons-9.9.1.jar' `
    -Url 'https://repo1.maven.org/maven2/org/ow2/asm/asm-commons/9.9.1/asm-commons-9.9.1.jar' -MmcLocal $true))
$runtimeLibs.Add((New-LibSpec -Group 'rfb' -Name 'org.ow2.asm:asm-analysis:9.8' `
    -SrcPath (Join-Path $Stage5LibDir 'org\ow2\asm\9.9.1\asm-analysis-9.8.jar') `
    -MavenPath 'org/ow2/asm/asm-analysis/9.8/asm-analysis-9.8.jar' `
    -Url 'https://repo1.maven.org/maven2/org/ow2/asm/asm-analysis/9.8/asm-analysis-9.8.jar' -MmcLocal $true))
$runtimeLibs.Add((New-LibSpec -Group 'rfb' -Name 'org.ow2.asm:asm-util:9.8' `
    -SrcPath (Join-Path $Stage5LibDir 'org\ow2\asm\9.9.1\asm-util-9.8.jar') `
    -MavenPath 'org/ow2/asm/asm-util/9.8/asm-util-9.8.jar' `
    -Url 'https://repo1.maven.org/maven2/org/ow2/asm/asm-util/9.8/asm-util-9.8.jar' -MmcLocal $true))
$runtimeLibs.Add((New-LibSpec -Group 'rfb' -Name 'net.morphismmc:gamefixerupper:7abe7d9.dirty:forgePatches' `
    -SrcPath (Join-Path $Stage5LibDir 'forgePatches.jar') `
    -MavenPath 'net/morphismmc/gamefixerupper/7abe7d9.dirty/gamefixerupper-7abe7d9.dirty-forgePatches.jar' `
    -Url '' -MmcLocal $true))

# --- Group 2: LWJGL 3.4.3 (8 base jars + 8 Windows x64 natives jars on classpath) ---
$lwjglModules = @('lwjgl', 'lwjgl-freetype', 'lwjgl-jemalloc', 'lwjgl-openal', 'lwjgl-opengl', 'lwjgl-stb', 'lwjgl-tinyfd', 'lwjgl-sdl')
foreach ($mod in $lwjglModules) {
    $runtimeLibs.Add((New-LibSpec -Group 'lwjgl3' -Name ('org.lwjgl:{0}:3.4.3' -f $mod) `
        -SrcPath (Join-Path $Stage5LibDir ('{0}-3.4.3.jar' -f $mod)) `
        -MavenPath ('org/lwjgl/{0}/3.4.3/{0}-3.4.3.jar' -f $mod) `
        -Url ('https://repo1.maven.org/maven2/org/lwjgl/{0}/3.4.3/{0}-3.4.3.jar' -f $mod)))
    $runtimeLibs.Add((New-LibSpec -Group 'lwjgl3' -Name ('org.lwjgl:{0}-natives-windows:3.4.3' -f $mod) `
        -SrcPath (Join-Path $Stage5LibDir ('{0}-3.4.3-natives-windows.jar' -f $mod)) `
        -MavenPath ('org/lwjgl/{0}/3.4.3/{0}-3.4.3-natives-windows.jar' -f $mod) `
        -Url ('https://repo1.maven.org/maven2/org/lwjgl/{0}/3.4.3/{0}-3.4.3-natives-windows.jar' -f $mod) `
        -WinOnly $true))
}

# --- Group 3: Clean MC 1.12.2 core dependencies (with Gson 2.10.1 & Log4j 2.15.0, NO LWJGL 2 / Gson 2.8) ---
$mcLibDefs = @(
    @('com.mojang:patchy:1.3.9', 'com/mojang/patchy/1.3.9/patchy-1.3.9.jar', 'https://libraries.minecraft.net/com/mojang/patchy/1.3.9/patchy-1.3.9.jar'),
    @('com.mojang:realms:1.10.22', 'com/mojang/realms/1.10.22/realms-1.10.22.jar', 'https://libraries.minecraft.net/com/mojang/realms/1.10.22/realms-1.10.22.jar'),
    @('org.apache.httpcomponents:httpclient:4.3.3', 'org/apache/httpcomponents/httpclient/4.3.3/httpclient-4.3.3.jar', 'https://libraries.minecraft.net/org/apache/httpcomponents/httpclient/4.3.3/httpclient-4.3.3.jar'),
    @('commons-logging:commons-logging:1.1.3', 'commons-logging/commons-logging/1.1.3/commons-logging-1.1.3.jar', 'https://libraries.minecraft.net/commons-logging/commons-logging/1.1.3/commons-logging-1.1.3.jar'),
    @('org.apache.httpcomponents:httpcore:4.3.2', 'org/apache/httpcomponents/httpcore/4.3.2/httpcore-4.3.2.jar', 'https://libraries.minecraft.net/org/apache/httpcomponents/httpcore/4.3.2/httpcore-4.3.2.jar'),
    @('java3d:vecmath:1.5.2', 'java3d/vecmath/1.5.2/vecmath-1.5.2.jar', 'https://libraries.minecraft.net/java3d/vecmath/1.5.2/vecmath-1.5.2.jar'),
    @('net.sf.trove4j:trove4j:3.0.3', 'net/sf/trove4j/trove4j/3.0.3/trove4j-3.0.3.jar', 'https://libraries.minecraft.net/net/sf/trove4j/trove4j/3.0.3/trove4j-3.0.3.jar'),
    @('com.ibm.icu:icu4j-core-mojang:51.2', 'com/ibm/icu/icu4j-core-mojang/51.2/icu4j-core-mojang-51.2.jar', 'https://libraries.minecraft.net/com/ibm/icu/icu4j-core-mojang/51.2/icu4j-core-mojang-51.2.jar'),
    @('net.sf.jopt-simple:jopt-simple:5.0.3', 'net/sf/jopt-simple/jopt-simple/5.0.3/jopt-simple-5.0.3.jar', 'https://libraries.minecraft.net/net/sf/jopt-simple/jopt-simple/5.0.3/jopt-simple-5.0.3.jar'),
    @('com.paulscode:codecjorbis:20101023', 'com/paulscode/codecjorbis/20101023/codecjorbis-20101023.jar', 'https://libraries.minecraft.net/com/paulscode/codecjorbis/20101023/codecjorbis-20101023.jar'),
    @('com.paulscode:codecwav:20101023', 'com/paulscode/codecwav/20101023/codecwav-20101023.jar', 'https://libraries.minecraft.net/com/paulscode/codecwav/20101023/codecwav-20101023.jar'),
    @('com.paulscode:libraryjavasound:20101123', 'com/paulscode/libraryjavasound/20101123/libraryjavasound-20101123.jar', 'https://libraries.minecraft.net/com/paulscode/libraryjavasound/20101123/libraryjavasound-20101123.jar'),
    @('com.paulscode:librarylwjglopenal:20100824', 'com/paulscode/librarylwjglopenal/20100824/librarylwjglopenal-20100824.jar', 'https://libraries.minecraft.net/com/paulscode/librarylwjglopenal/20100824/librarylwjglopenal-20100824.jar'),
    @('com.paulscode:soundsystem:20120107', 'com/paulscode/soundsystem/20120107/soundsystem-20120107.jar', 'https://libraries.minecraft.net/com/paulscode/soundsystem/20120107/soundsystem-20120107.jar'),
    @('io.netty:netty-all:4.1.9.Final', 'io/netty/netty-all/4.1.9.Final/netty-all-4.1.9.Final.jar', 'https://libraries.minecraft.net/io/netty/netty-all/4.1.9.Final/netty-all-4.1.9.Final.jar'),
    @('commons-codec:commons-codec:1.10', 'commons-codec/commons-codec/1.10/commons-codec-1.10.jar', 'https://libraries.minecraft.net/commons-codec/commons-codec/1.10/commons-codec-1.10.jar'),
    @('net.java.jinput:jinput:2.0.5', 'net/java/jinput/jinput/2.0.5/jinput-2.0.5.jar', 'https://libraries.minecraft.net/net/java/jinput/jinput/2.0.5/jinput-2.0.5.jar'),
    @('net.java.jutils:jutils:1.0.0', 'net/java/jutils/jutils/1.0.0/jutils-1.0.0.jar', 'https://libraries.minecraft.net/net/java/jutils/jutils/1.0.0/jutils-1.0.0.jar'),
    @('com.google.code.gson:gson:2.10.1', 'com/google/code/gson/gson/2.10.1/gson-2.10.1.jar', 'https://repo1.maven.org/maven2/com/google/code/gson/gson/2.10.1/gson-2.10.1.jar'),
    @('com.mojang:authlib:1.5.25', 'com/mojang/authlib/1.5.25/authlib-1.5.25.jar', 'https://libraries.minecraft.net/com/mojang/authlib/1.5.25/authlib-1.5.25.jar'),
    @('org.apache.logging.log4j:log4j-api:2.15.0', 'org/apache/logging/log4j/log4j-api/2.15.0/log4j-api-2.15.0.jar', 'https://repo1.maven.org/maven2/org/apache/logging/log4j/log4j-api/2.15.0/log4j-api-2.15.0.jar'),
    @('org.apache.logging.log4j:log4j-core:2.15.0', 'org/apache/logging/log4j/log4j-core/2.15.0/log4j-core-2.15.0.jar', 'https://repo1.maven.org/maven2/org/apache/logging/log4j/log4j-core/2.15.0/log4j-core-2.15.0.jar'),
    @('it.unimi.dsi:fastutil:7.1.0', 'it/unimi/dsi/fastutil/7.1.0/fastutil-7.1.0.jar', 'https://libraries.minecraft.net/it/unimi/dsi/fastutil/7.1.0/fastutil-7.1.0.jar'),
    @('net.java.dev.jna:jna:4.4.0', 'net/java/dev/jna/jna/4.4.0/jna-4.4.0.jar', 'https://libraries.minecraft.net/net/java/dev/jna/jna/4.4.0/jna-4.4.0.jar'),
    @('net.java.dev.jna:platform:3.4.0', 'net/java/dev/jna/platform/3.4.0/platform-3.4.0.jar', 'https://libraries.minecraft.net/net/java/dev/jna/platform/3.4.0/platform-3.4.0.jar'),
    @('oshi-project:oshi-core:1.1', 'oshi-project/oshi-core/1.1/oshi-core-1.1.jar', 'https://libraries.minecraft.net/oshi-project/oshi-core/1.1/oshi-core-1.1.jar'),
    @('com.google.guava:guava:21.0', 'com/google/guava/guava/21.0/guava-21.0.jar', 'https://libraries.minecraft.net/com/google/guava/guava/21.0/guava-21.0.jar'),
    @('com.mojang:text2speech:1.10.3', 'com/mojang/text2speech/1.10.3/text2speech-1.10.3.jar', 'https://libraries.minecraft.net/com/mojang/text2speech/1.10.3/text2speech-1.10.3.jar')
)
foreach ($d in $mcLibDefs) {
    $runtimeLibs.Add((New-LibSpec -Group 'mc' -Name $d[0] `
        -SrcPath (Join-Path $Stage5LibDir ($d[1] -replace '/', '\')) `
        -MavenPath $d[1] -Url $d[2]))
}
# Legacy Windows natives extracted by launcher into ${natives_directory}
$runtimeLibs.Add((New-LibSpec -Group 'mc' -Name 'net.java.jinput:jinput-platform:2.0.5' `
    -SrcPath (Join-Path $BaseLibDir 'net\java\jinput\jinput-platform\2.0.5\jinput-platform-2.0.5-natives-windows.jar') `
    -MavenPath 'net/java/jinput/jinput-platform/2.0.5/jinput-platform-2.0.5-natives-windows.jar' `
    -Url 'https://libraries.minecraft.net/net/java/jinput/jinput-platform/2.0.5/jinput-platform-2.0.5-natives-windows.jar' `
    -WinOnly $true -IsNativeExtract $true))
$runtimeLibs.Add((New-LibSpec -Group 'mc' -Name 'com.mojang:text2speech:1.10.3' `
    -SrcPath (Join-Path $BaseLibDir 'com\mojang\text2speech\1.10.3\text2speech-1.10.3-natives-windows.jar') `
    -MavenPath 'com/mojang/text2speech/1.10.3/text2speech-1.10.3-natives-windows.jar' `
    -Url 'https://libraries.minecraft.net/com/mojang/text2speech/1.10.3/text2speech-1.10.3-natives-windows.jar' `
    -WinOnly $true -IsNativeExtract $true))

# --- Group 4: Forge 14.23.5.2860 universal + Scala + LaunchWrapper (NO asm-debug-all 5.2!) ---
$runtimeLibs.Add((New-LibSpec -Group 'forge' -Name 'net.minecraftforge:forge:1.12.2-14.23.5.2860:universal' `
    -SrcPath (Join-Path $Stage5LibDir 'forge-1.12.2-14.23.5.2860-universal.jar') `
    -MavenPath 'net/minecraftforge/forge/1.12.2-14.23.5.2860/forge-1.12.2-14.23.5.2860-universal.jar' `
    -Url 'https://maven.minecraftforge.net/net/minecraftforge/forge/1.12.2-14.23.5.2860/forge-1.12.2-14.23.5.2860-universal.jar'))
$forgeLibDefs = @(
    @('net.minecraft:launchwrapper:1.12', 'net/minecraft/launchwrapper/1.12/launchwrapper-1.12.jar', 'https://libraries.minecraft.net/net/minecraft/launchwrapper/1.12/launchwrapper-1.12.jar'),
    @('org.jline:jline:3.5.1', 'org/jline/jline/3.5.1/jline-3.5.1.jar', 'https://maven.minecraftforge.net/org/jline/jline/3.5.1/jline-3.5.1.jar'),
    @('org.apache.maven:maven-artifact:3.5.3', 'org/apache/maven/maven-artifact/3.5.3/maven-artifact-3.5.3.jar', 'https://maven.minecraftforge.net/org/apache/maven/maven-artifact/3.5.3/maven-artifact-3.5.3.jar'),
    @('com.typesafe.akka:akka-actor_2.11:2.3.3', 'com/typesafe/akka/akka-actor_2.11/2.3.3/akka-actor_2.11-2.3.3.jar', 'https://maven.minecraftforge.net/com/typesafe/akka/akka-actor_2.11/2.3.3/akka-actor_2.11-2.3.3.jar'),
    @('com.typesafe:config:1.2.1', 'com/typesafe/config/1.2.1/config-1.2.1.jar', 'https://maven.minecraftforge.net/com/typesafe/config/1.2.1/config-1.2.1.jar'),
    @('org.scala-lang:scala-actors-migration_2.11:1.1.0', 'org/scala-lang/scala-actors-migration_2.11/1.1.0/scala-actors-migration_2.11-1.1.0.jar', 'https://maven.minecraftforge.net/org/scala-lang/scala-actors-migration_2.11/1.1.0/scala-actors-migration_2.11-1.1.0.jar'),
    @('org.scala-lang:scala-compiler:2.11.1', 'org/scala-lang/scala-compiler/2.11.1/scala-compiler-2.11.1.jar', 'https://maven.minecraftforge.net/org/scala-lang/scala-compiler/2.11.1/scala-compiler-2.11.1.jar'),
    @('org.scala-lang.plugins:scala-continuations-library_2.11:1.0.2_mc', 'org/scala-lang/plugins/scala-continuations-library_2.11/1.0.2_mc/scala-continuations-library_2.11-1.0.2_mc.jar', 'https://maven.minecraftforge.net/org/scala-lang/plugins/scala-continuations-library_2.11/1.0.2_mc/scala-continuations-library_2.11-1.0.2_mc.jar'),
    @('org.scala-lang.plugins:scala-continuations-plugin_2.11.1:1.0.2_mc', 'org/scala-lang/plugins/scala-continuations-plugin_2.11.1/1.0.2_mc/scala-continuations-plugin_2.11.1-1.0.2_mc.jar', 'https://maven.minecraftforge.net/org/scala-lang/plugins/scala-continuations-plugin_2.11.1/1.0.2_mc/scala-continuations-plugin_2.11.1-1.0.2_mc.jar'),
    @('org.scala-lang:scala-library:2.11.1', 'org/scala-lang/scala-library/2.11.1/scala-library-2.11.1.jar', 'https://maven.minecraftforge.net/org/scala-lang/scala-library/2.11.1/scala-library-2.11.1.jar'),
    @('org.scala-lang:scala-parser-combinators_2.11:1.0.1', 'org/scala-lang/scala-parser-combinators_2.11/1.0.1/scala-parser-combinators_2.11-1.0.1.jar', 'https://maven.minecraftforge.net/org/scala-lang/scala-parser-combinators_2.11/1.0.1/scala-parser-combinators_2.11-1.0.1.jar'),
    @('org.scala-lang:scala-reflect:2.11.1', 'org/scala-lang/scala-reflect/2.11.1/scala-reflect-2.11.1.jar', 'https://maven.minecraftforge.net/org/scala-lang/scala-reflect/2.11.1/scala-reflect-2.11.1.jar'),
    @('org.scala-lang:scala-swing_2.11:1.0.1', 'org/scala-lang/scala-swing_2.11/1.0.1/scala-swing_2.11-1.0.1.jar', 'https://maven.minecraftforge.net/org/scala-lang/scala-swing_2.11/1.0.1/scala-swing_2.11-1.0.1.jar'),
    @('org.scala-lang:scala-xml_2.11:1.0.2', 'org/scala-lang/scala-xml_2.11/1.0.2/scala-xml_2.11-1.0.2.jar', 'https://maven.minecraftforge.net/org/scala-lang/scala-xml_2.11/1.0.2/scala-xml_2.11-1.0.2.jar'),
    @('lzma:lzma:0.0.1', 'lzma/lzma/0.0.1/lzma-0.0.1.jar', 'https://libraries.minecraft.net/lzma/lzma/0.0.1/lzma-0.0.1.jar')
)
foreach ($d in $forgeLibDefs) {
    $runtimeLibs.Add((New-LibSpec -Group 'forge' -Name $d[0] `
        -SrcPath (Join-Path $Stage5LibDir ($d[1] -replace '/', '\')) `
        -MavenPath $d[1] -Url $d[2]))
}

$mcClientJarPath = Join-Path $Stage5LibDir 'minecraft-1.12.2.jar'
if (-not (Test-Path -LiteralPath $mcClientJarPath -PathType Leaf)) {
    throw ('minecraft-1.12.2.jar not found at {0}' -f $mcClientJarPath)
}
$mcClientFi = Get-Item -LiteralPath $mcClientJarPath
$mcClientSha1 = (Get-FileHash -LiteralPath $mcClientJarPath -Algorithm SHA1).Hash.ToLowerInvariant()

function ConvertTo-MojangLibEntry {
    param([pscustomobject]$Lib, [bool]$ForMmc = $false)
    if ($ForMmc -and $Lib.MmcLocal) {
        return [ordered]@{
            name           = $Lib.Name
            'MMC-hint'     = 'local'
            'MMC-filename' = $Lib.FileName
        }
    }
    if ($Lib.IsNativeExtract) {
        return [ordered]@{
            name      = $Lib.Name
            downloads = [ordered]@{
                classifiers = [ordered]@{
                    'natives-windows' = [ordered]@{
                        path = $Lib.MavenPath
                        sha1 = $Lib.Sha1
                        size = $Lib.Size
                        url  = $Lib.Url
                    }
                }
            }
            natives   = [ordered]@{
                windows = 'natives-windows'
            }
            extract   = [ordered]@{
                exclude = @('META-INF/')
            }
            rules     = @(
                [ordered]@{
                    action = 'allow'
                    os     = [ordered]@{ name = 'windows' }
                }
            )
        }
    }
    $artifact = [ordered]@{
        path = $Lib.MavenPath
        sha1 = $Lib.Sha1
        size = $Lib.Size
    }
    if (-not [string]::IsNullOrWhiteSpace($Lib.Url)) {
        $artifact['url'] = $Lib.Url
    }
    $obj = [ordered]@{
        name      = $Lib.Name
        downloads = [ordered]@{
            artifact = $artifact
        }
    }
    if ($Lib.WinOnly) {
        $obj['rules'] = @(
            [ordered]@{
                action = 'allow'
                os     = [ordered]@{ name = 'windows' }
            }
        )
    }
    return $obj
}

# ---------------------------------------------------------------------------
# 3. Generate README-启动说明.txt
# ---------------------------------------------------------------------------
$readmeLines = @(
    '========================================================================',
    ('GTLite-AE2S {0} 整合包启动说明（内置 RFB/Java 21 底座）' -f $PackVersion),
    '========================================================================',
    '',
    '【重要分发声明】',
    '1. 本整合包已完整内含第三方 Mod Jar 及 RFB/LWJGL3/ASM9 运行库。',
    '2. 仅限本地自用与亲友内部分享，严禁公开上传至 CurseForge、Modrinth、MCBBS 或任何公开网盘！',
    '3. 我方维护/自研模组（Supergiant-Forge、AppliedCompatibility、Applied-Additions-Forge）遵循 LGPL-3.0 协议；',
    ('   完整 Mod 列表、来源、版本、许可证与 SHA256 见同目录 MOD-INVENTORY-{0}.md。' -f $PackVersion),
    ('   本次更新内容详见同目录 {0}；专用服部署请参阅同目录 SERVER-MOD-EXCLUSIONS.md。' -f $releaseNotesName),
    '',
    '【运行环境要求（已完整内置 GameFixerUpper / RetroFuturaBootstrap 底座）】',
    '- Minecraft 版本：1.12.2',
    '- Forge 版本：14.23.5.2860（已集成 GameFixerUpper 7abe7d9.dirty forgePatches + RFB 1.1.2 + ASM 9.9.1/9.8 + LWJGL 3.4.3）',
    '- 主启动类：com.gtnewhorizons.retrofuturabootstrap.MainStartOnFirstThread（已写入版本 JSON / 补丁，无需手动修改）',
    '- Java 版本要求：必须使用 **Java 21**（推荐 Eclipse Adoptium Temurin 21 / JDK 21，64 位）',
    '- 推荐内存分配：最小 4096 MB / 最大 8192 MB（建议 6G~12G）',
    '',
    '【导入方式（按启动器选择，均已内置全部 RFB 库，导入即可启动）】',
    '',
    '1. PCL2 用户（推荐）：',
    ('   - 直接将 GTLite-AE2S-{0}-HMCL-PCL2.zip 拖入 PCL2 主窗口；' -f $PackVersion),
    '   - 按 PCL2 提示选择一个空文件夹安装（PCL2 会自动解压 .minecraft 并添加游戏目录，完整保留 RFB 版本 JSON 与全部 libraries，已自动开启版本隔离并禁用冲突的 JavaWrapper）；',
    ('   - 进入版本 {0} 的「版本设置 -> 设置 -> 游戏 Java」手动选择本机 Java 21（注：PCL2 对 1.12+Forge 自动选择默认上限为 Java 8，故需在版本设置里指定一次 Java 21）；' -f $versionId),
    '   - 无需手动填 JVM 参数（已全部固化在版本 JSON 中），直接点击启动即可！',
    '',
    '2. HMCL 用户（两种方式任选其一）：',
    ('   - 方式 A（直接拖拽）：直接将 GTLite-AE2S-{0}-Prism-MultiMC.zip 拖入 HMCL（HMCL 原生完整解析 MultiMC patches/ 与本地 RFB libraries），导入后在实例设置选择 Java 21 并开启「不检查 JVM 兼容性」即可启动；' -f $PackVersion),
    ('   - 方式 B（解压直连）：将 GTLite-AE2S-{0}-HMCL-PCL2.zip 解压到本地空目录，在 HMCL 中「版本列表 -> 添加游戏目录」指向其中的 .minecraft 文件夹（已内置 hmclversion.cfg 开启版本隔离与跳过 JVM 检查），指定 Java 21 即可启动。' -f $PackVersion),
    '',
    '3. Prism Launcher / MultiMC 用户：',
    ('   - 点击「添加实例」->「从压缩包导入」-> 选择 GTLite-AE2S-{0}-Prism-MultiMC.zip；' -f $PackVersion),
    '   - 已完整内置 patches/（net.morphismmc.gamefixerupper、org.lwjgl3、net.minecraft、net.minecraftforge）与 libraries/（ASM 9.9.1/9.8 + forgePatches.jar），以及全部 JVM 参数；',
    '   - 在实例设置中指定 Java 21 路径后即可直接启动。',
    '',
    '【必需 JVM 参数参考（已自动内置，通常无需手动输入）】',
    $jvmArgsJoined,
    '',
    '【原版 AE2 配方开关（enableVanillaAeRecipes）】',
    '- 配置文件路径：config/ae2.cfg（[general] 节下 B:enableVanillaAeRecipes）',
    '- 整合包默认值为 false：关闭原版 AE2 科技树/机器/基础材料配方，统一走 GTCEu × GTLiteCore 递进科技树',
    '  （实用机制配方如拆盘/装卡/洗色/染色/方块与面板互转/量子奇点爆炸等保持常开，所有物品 ID 保留不坏档）。',
    '- 如需临时恢复原版 AE2 配方，将 B:enableVanillaAeRecipes=false 改为 true 并重启游戏即可。',
    ''
)
$readmeContent = ($readmeLines -join "`r`n")
$readmePath = Join-Path $OutDir 'README-启动说明.txt'
[System.IO.File]::WriteAllText($readmePath, $readmeContent, $utf8NoBom)

# ---------------------------------------------------------------------------
# 4. Collect strictly whitelisted game files (read-only from $SourceDir)
# ---------------------------------------------------------------------------
$whitelistDirs = @(
    'mods',
    'config',
    'groovy',
    'resources',
    'resourcepacks',
    'fancymenu_setups',
    'fontfiles'
)

$sourceTopMods = @(Get-ChildItem -LiteralPath (Join-Path $SourceDir 'mods') -File |
    Where-Object { $_.Extension -ieq '.jar' } |
    Sort-Object Name)

if ($sourceTopMods.Count -eq 0) {
    throw 'No top-level *.jar found in source mods directory!'
}

$packEntries = New-Object System.Collections.Generic.List[object]
$emptyDirsToInclude = New-Object System.Collections.Generic.List[string]
$includedWhitelistDirs = New-Object System.Collections.Generic.List[string]
$packagedModFiles = New-Object System.Collections.Generic.List[object]

# Runtime-generated dirty files must never be shipped in release zips.
$runtimeExcludedRelPaths = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
foreach ($excludedRel in @(
    'config/splash.properties',
    'config/customloadingscreen_timings.nbt',
    'config/gregtech/persistent_data.dat',
    'mods/bridge-placement.txt'
)) {
    [void]$runtimeExcludedRelPaths.Add($excludedRel)
}

foreach ($dirName in $whitelistDirs) {
    $dirFull = Join-Path $SourceDir $dirName
    if (-not (Test-Path -LiteralPath $dirFull -PathType Container)) {
        continue
    }
    $includedWhitelistDirs.Add($dirName)

    if ($dirName -eq 'mods') {
        foreach ($jar in $sourceTopMods) {
            $rel = 'mods/' + $jar.Name
            $packEntries.Add([pscustomobject]@{ FullPath = $jar.FullName; RelPath = $rel })
            $packagedModFiles.Add([pscustomobject]@{ FullPath = $jar.FullName; RelPath = $rel })
        }
        $sub1122 = Join-Path $dirFull '1.12.2'
        if (Test-Path -LiteralPath $sub1122 -PathType Container) {
            $subJars = @(Get-ChildItem -LiteralPath $sub1122 -File |
                Where-Object { $_.Extension -ieq '.jar' } |
                Sort-Object Name)
            foreach ($sj in $subJars) {
                $rel = 'mods/1.12.2/' + $sj.Name
                $packEntries.Add([pscustomobject]@{ FullPath = $sj.FullName; RelPath = $rel })
                $packagedModFiles.Add([pscustomobject]@{ FullPath = $sj.FullName; RelPath = $rel })
            }
        }
        continue
    }

    $allFiles = @(Get-ChildItem -LiteralPath $dirFull -Recurse -File | Sort-Object FullName)
    $addedCount = 0
    foreach ($f in $allFiles) {
        if ($f.Extension -ieq '.tmp') {
            continue
        }
        $relFromSource = $f.FullName.Substring($SourceDir.Length).TrimStart('\', '/') -replace '\\', '/'
        if ($dirName -eq 'groovy' -and ($relFromSource -like 'groovy/disabled-old-ae/*')) {
            continue
        }
        if ($runtimeExcludedRelPaths.Contains($relFromSource)) {
            continue
        }
        $effectivePath = if ($overrideMap.ContainsKey($relFromSource)) { $overrideMap[$relFromSource] } else { $f.FullName }
        $packEntries.Add([pscustomobject]@{ FullPath = $effectivePath; RelPath = $relFromSource })
        $addedCount++
    }
    if ($addedCount -eq 0) {
        $emptyDirsToInclude.Add($dirName + '/')
    }
}

# Include any extra override files not already present in source whitelist
$existingRelSet = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
foreach ($pe in $packEntries) { [void]$existingRelSet.Add($pe.RelPath) }
$appliedOverrides = New-Object System.Collections.Generic.List[string]
foreach ($k in ($overrideMap.Keys | Sort-Object)) {
    $appliedOverrides.Add($k)
    if ($existingRelSet.Add($k)) {
        $packEntries.Add([pscustomobject]@{ FullPath = $overrideMap[$k]; RelPath = $k })
    }
}

Write-Host ('Collected {0} game files from {1} whitelist dirs ({2} top-level mods + {3} sub-mods), {4} overrides applied, and {5} runtime libraries.' -f `
    $packEntries.Count, $includedWhitelistDirs.Count, $sourceTopMods.Count, ($packagedModFiles.Count - $sourceTopMods.Count), $appliedOverrides.Count, $runtimeLibs.Count)

# ---------------------------------------------------------------------------
# 5. Build Mojang-format custom version.json for HMCL/PCL2 (.minecraft/versions/<ver>/<ver>.json)
# ---------------------------------------------------------------------------
$jvmJsonArgs = New-Object System.Collections.Generic.List[object]
$jvmJsonArgs.Add([ordered]@{
    rules = @([ordered]@{ action = 'allow'; os = [ordered]@{ name = 'windows' } })
    value = '-XX:HeapDumpPath=MojangTricksIntelDriversForPerformance_javaw.exe_minecraft.exe.heapdump'
})
$jvmJsonArgs.Add([ordered]@{
    rules = @([ordered]@{ action = 'allow'; os = [ordered]@{ arch = 'x86' } })
    value = '-Xss1M'
})
$jvmJsonArgs.Add([ordered]@{
    rules = @([ordered]@{ action = 'allow'; os = [ordered]@{ name = 'osx' } })
    value = @('-XstartOnFirstThread')
})
$jvmJsonArgs.Add('-Djava.library.path=${natives_directory}')
$jvmJsonArgs.Add('-cp')
$jvmJsonArgs.Add('${classpath}')
foreach ($a in $jvmArgs) {
    $jvmJsonArgs.Add($a)
}

$gameJsonArgs = @(
    '--username', '${auth_player_name}',
    '--version', '${version_name}',
    '--gameDir', '${game_directory}',
    '--assetsDir', '${assets_root}',
    '--assetIndex', '${assets_index_name}',
    '--uuid', '${auth_uuid}',
    '--accessToken', '${auth_access_token}',
    '--userType', '${user_type}',
    '--versionType', '${version_type}',
    '--tweakClass', 'net.minecraftforge.fml.common.launcher.FMLTweaker',
    [ordered]@{
        rules = @([ordered]@{ action = 'allow'; features = [ordered]@{ is_demo_user = $true } })
        value = '--demo'
    },
    [ordered]@{
        rules = @([ordered]@{ action = 'allow'; features = [ordered]@{ has_custom_resolution = $true } })
        value = @('--width', '${resolution_width}', '--height', '${resolution_height}')
    }
)

$mojangLibsList = @($runtimeLibs | ForEach-Object { ConvertTo-MojangLibEntry -Lib $_ -ForMmc $false })

$versionJsonObj = [ordered]@{
    id                     = $versionId
    clientVersion          = '1.12.2'
    type                   = 'release'
    releaseTime            = '2017-09-18T16:39:46+08:00'
    time                   = '2017-09-18T16:39:46+08:00'
    minimumLauncherVersion = 21
    mainClass              = 'com.gtnewhorizons.retrofuturabootstrap.MainStartOnFirstThread'
    assets                 = '1.12'
    complianceLevel        = 0
    javaVersion            = [ordered]@{
        component    = 'java-runtime-delta'
        majorVersion = 21
    }
    assetIndex             = [ordered]@{
        id        = '1.12'
        sha1      = 'a21e1ded1a24ea1548dd8db0cf30b6acb02655a9'
        size      = 143136
        totalSize = 129843781
        url       = 'https://piston-meta.mojang.com/v1/packages/a21e1ded1a24ea1548dd8db0cf30b6acb02655a9/1.12.json'
    }
    downloads              = [ordered]@{
        client = [ordered]@{
            sha1 = $mcClientSha1
            size = $mcClientFi.Length
            url  = 'https://piston-data.mojang.com/v1/objects/0f275bc1547d01fa5f56ba34bdc87d981ee12daf/client.jar'
        }
    }
    arguments              = [ordered]@{
        game = $gameJsonArgs
        jvm  = $jvmJsonArgs.ToArray()
    }
    libraries              = $mojangLibsList
    logging                = [ordered]@{
        client = [ordered]@{
            argument = '-Dlog4j.configurationFile=${path}'
            file     = [ordered]@{
                id   = 'client-1.12.xml'
                sha1 = 'bd65e7d2e3c237be76cfbef4c2405033d7f91521'
                size = 888
                url  = 'https://piston-data.mojang.com/v1/objects/bd65e7d2e3c237be76cfbef4c2405033d7f91521/client-1.12.xml'
            }
            type     = 'log4j2-xml'
        }
    }
}
$versionJsonText = ($versionJsonObj | ConvertTo-Json -Depth 12)

# PCL2 per-version Setup.ini (colon-separated format verified in PCL2 ModModpack.vb / ModMinecraft.vb / ModLaunch.vb)
$pclSetupIni = @(
    'VersionArgumentIndie:1',
    'VersionArgumentIndieV2:True',
    'VersionAdvanceDisableJLW:True'
) -join "`r`n"

# HMCL per-version config (enables version isolation and skips legacy Java 8 warning)
$hmclVersionCfgObj = [ordered]@{
    usesGlobal       = $false
    javaArgs         = ''
    minecraftArgs    = ''
    maxMemory        = 8192
    permSize         = ''
    serverIp         = ''
    java             = 'Auto'
    wrapper          = ''
    precalledCommand = ''
    nativesDir       = ''
    renderer         = 'DEFAULT'
    gameDirType      = 1
    defaultJavaPath  = ''
    nativesDirType   = 0
    versionIcon      = 0
    notCheckGame     = $false
    notCheckJVM      = $true
    showLogs         = $false
}
$hmclVersionCfgText = ($hmclVersionCfgObj | ConvertTo-Json -Depth 5)

# ---------------------------------------------------------------------------
# 6. Build MultiMC / Prism / HMCL patches/*.json + mmc-pack.json + instance.cfg
#    Component order:
#      0: net.morphismmc.gamefixerupper (order -10, ASM 9.9.1/9.8 + forgePatches local, +jvmArgs, mainClass, javaMajors [21])
#      1: org.lwjgl3                    (order -5, LWJGL 3.4.3 + Windows natives)
#      2: net.minecraft                 (order 0, MC 1.12.2 mainJar + assetIndex + clean MC libs)
#      3: net.minecraftforge            (order 5, Forge 14.23.5.2860 universal + Scala + +tweakers + mainClass + javaMajors [21])
# ---------------------------------------------------------------------------
$mmcPackObj = [ordered]@{
    formatVersion = 1
    components    = @(
        [ordered]@{
            uid           = 'net.morphismmc.gamefixerupper'
            version       = '7abe7d9.dirty'
            cachedName    = 'GameFixerUpper (RFB + ASM 9.9.1)'
            cachedVersion = '7abe7d9.dirty'
        },
        [ordered]@{
            uid           = 'org.lwjgl3'
            version       = '3.4.3'
            cachedName    = 'LWJGL 3'
            cachedVersion = '3.4.3'
        },
        [ordered]@{
            uid           = 'net.minecraft'
            version       = '1.12.2'
            important     = $true
            cachedName    = 'Minecraft'
            cachedVersion = '1.12.2'
        },
        [ordered]@{
            uid            = 'net.minecraftforge'
            version        = '14.23.5.2860'
            cachedName     = 'Forge'
            cachedVersion  = '14.23.5.2860'
            cachedRequires = @(
                [ordered]@{
                    uid    = 'net.minecraft'
                    equals = '1.12.2'
                }
            )
        }
    )
}
$mmcPackJson = ($mmcPackObj | ConvertTo-Json -Depth 10)

$patchRfbObj = [ordered]@{
    formatVersion        = 1
    uid                  = 'net.morphismmc.gamefixerupper'
    name                 = 'GameFixerUpper (RFB + ASM 9.9.1)'
    version              = '7abe7d9.dirty'
    order                = -10
    compatibleJavaMajors = @(21)
    mainClass            = 'com.gtnewhorizons.retrofuturabootstrap.MainStartOnFirstThread'
    '+jvmArgs'           = $jvmArgs
    '+tweakers'          = @('net.minecraftforge.fml.common.launcher.FMLTweaker')
    '+traits'            = @('FirstThreadOnMacOS')
    libraries            = @($runtimeLibs | Where-Object { $_.Group -eq 'rfb' } | ForEach-Object { ConvertTo-MojangLibEntry -Lib $_ -ForMmc $true })
}
$patchRfbJson = ($patchRfbObj | ConvertTo-Json -Depth 12)

$patchLwjgl3Obj = [ordered]@{
    formatVersion = 1
    uid           = 'org.lwjgl3'
    name          = 'LWJGL 3'
    version       = '3.4.3'
    order         = -5
    libraries     = @($runtimeLibs | Where-Object { $_.Group -eq 'lwjgl3' } | ForEach-Object { ConvertTo-MojangLibEntry -Lib $_ -ForMmc $true })
}
$patchLwjgl3Json = ($patchLwjgl3Obj | ConvertTo-Json -Depth 12)

$patchMcObj = [ordered]@{
    formatVersion      = 1
    uid                = 'net.minecraft'
    name               = 'Minecraft'
    version            = '1.12.2'
    order              = 0
    releaseTime        = '2017-09-18T08:39:46+00:00'
    type               = 'release'
    requires           = @(
        [ordered]@{
            uid      = 'org.lwjgl3'
            suggests = '3.4.3'
        }
    )
    assetIndex         = [ordered]@{
        id        = '1.12'
        sha1      = 'a21e1ded1a24ea1548dd8db0cf30b6acb02655a9'
        size      = 143136
        totalSize = 129843781
        url       = 'https://piston-meta.mojang.com/v1/packages/a21e1ded1a24ea1548dd8db0cf30b6acb02655a9/1.12.json'
    }
    mainJar            = [ordered]@{
        name      = 'com.mojang:minecraft:1.12.2:client'
        downloads = [ordered]@{
            artifact = [ordered]@{
                sha1 = $mcClientSha1
                size = $mcClientFi.Length
                url  = 'https://piston-data.mojang.com/v1/objects/0f275bc1547d01fa5f56ba34bdc87d981ee12daf/client.jar'
            }
        }
    }
    minecraftArguments = '--username ${auth_player_name} --version ${version_name} --gameDir ${game_directory} --assetsDir ${assets_root} --assetIndex ${assets_index_name} --uuid ${auth_uuid} --accessToken ${auth_access_token} --userType ${user_type} --versionType ${version_type}'
    libraries          = @($runtimeLibs | Where-Object { $_.Group -eq 'mc' } | ForEach-Object { ConvertTo-MojangLibEntry -Lib $_ -ForMmc $true })
}
$patchMcJson = ($patchMcObj | ConvertTo-Json -Depth 12)

$patchForgeObj = [ordered]@{
    formatVersion        = 1
    uid                  = 'net.minecraftforge'
    name                 = 'Forge'
    version              = '14.23.5.2860'
    order                = 5
    compatibleJavaMajors = @(21)
    mainClass            = 'com.gtnewhorizons.retrofuturabootstrap.MainStartOnFirstThread'
    '+tweakers'          = @('net.minecraftforge.fml.common.launcher.FMLTweaker')
    requires             = @(
        [ordered]@{
            uid    = 'net.minecraft'
            equals = '1.12.2'
        }
    )
    libraries            = @($runtimeLibs | Where-Object { $_.Group -eq 'forge' } | ForEach-Object { ConvertTo-MojangLibEntry -Lib $_ -ForMmc $true })
}
$patchForgeJson = ($patchForgeObj | ConvertTo-Json -Depth 12)

$instanceCfgLines = @(
    'InstanceType=OneSix',
    ('name=GTLite-AE2S {0}' -f $PackVersion),
    'OverrideMemory=true',
    'MinMemAlloc=4096',
    'MaxMemAlloc=8192',
    'OverrideJavaArgs=true',
    'IgnoreJavaCompatibility=true',
    ('JvmArgs={0}' -f $jvmArgsJoined),
    ('notes=GTLite-AE2S {0} (Local/Friends Direct-Install). MC 1.12.2 + Forge 14.23.5.2860 + Java 21 (GameFixerUpper/RFB). Do not redistribute publicly.' -f $PackVersion)
)
$instanceCfgText = ($instanceCfgLines -join "`n") + "`n"

# ---------------------------------------------------------------------------
# 7. Zip builder helper (UTF-8 bit 11 set via [System.Text.Encoding]::UTF8)
# ---------------------------------------------------------------------------
function Add-TextEntry {
    param(
        [System.IO.Compression.ZipArchive]$Archive,
        [string]$EntryName,
        [string]$Content
    )
    $entry = $Archive.CreateEntry($EntryName, [System.IO.Compression.CompressionLevel]::Optimal)
    $stream = $entry.Open()
    try {
        $bytes = $utf8NoBom.GetBytes($Content)
        $stream.Write($bytes, 0, $bytes.Length)
    } finally {
        $stream.Dispose()
    }
}

function Add-FileEntry {
    param(
        [System.IO.Compression.ZipArchive]$Archive,
        [string]$SourceFile,
        [string]$EntryName
    )
    $level = if ($EntryName.EndsWith('.jar', [System.StringComparison]::OrdinalIgnoreCase) -or
                 $EntryName.EndsWith('.zip', [System.StringComparison]::OrdinalIgnoreCase)) {
        [System.IO.Compression.CompressionLevel]::Fastest
    } else {
        [System.IO.Compression.CompressionLevel]::Optimal
    }
    [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($Archive, $SourceFile, $EntryName, $level) | Out-Null
}

function Build-HmclPcl2Zip {
    param([string]$ZipPath)
    if (Test-Path -LiteralPath $ZipPath) {
        Remove-Item -LiteralPath $ZipPath -Force
    }
    $verPrefix = ('.minecraft/versions/{0}/' -f $versionId)
    $fs = [System.IO.File]::Open($ZipPath, [System.IO.FileMode]::CreateNew, [System.IO.FileAccess]::ReadWrite)
    try {
        $archive = New-Object System.IO.Compression.ZipArchive($fs, [System.IO.Compression.ZipArchiveMode]::Create, $false, [System.Text.Encoding]::UTF8)
        try {
            # Root README + version README + player guide
            Add-TextEntry -Archive $archive -EntryName 'README-启动说明.txt' -Content $readmeContent
            Add-TextEntry -Archive $archive -EntryName ($verPrefix + 'README-启动说明.txt') -Content $readmeContent
            $playerGuidePath = Join-Path $OutDir 'README-玩家测试指南.md'
            if (-not (Test-Path -LiteralPath $playerGuidePath -PathType Leaf)) {
                $playerGuidePath = Join-Path $PSScriptRoot 'README-玩家测试指南.md'
            }
            if (Test-Path -LiteralPath $playerGuidePath -PathType Leaf) {
                Add-FileEntry -Archive $archive -SourceFile $playerGuidePath -EntryName 'README-玩家测试指南.md'
            }
            foreach ($doc in $companionDocs) {
                Add-FileEntry -Archive $archive -SourceFile $doc.SourcePath -EntryName $doc.Name
                Add-FileEntry -Archive $archive -SourceFile $doc.SourcePath -EntryName ($verPrefix + $doc.Name)
            }

            # Custom RFB version.json + client jar + PCL/HMCL per-version isolation config
            Add-TextEntry -Archive $archive -EntryName ($verPrefix + $versionId + '.json') -Content $versionJsonText
            Add-FileEntry -Archive $archive -SourceFile $mcClientJarPath -EntryName ($verPrefix + $versionId + '.jar')
            Add-TextEntry -Archive $archive -EntryName ($verPrefix + 'PCL/Setup.ini') -Content $pclSetupIni
            Add-TextEntry -Archive $archive -EntryName ($verPrefix + 'hmclversion.cfg') -Content $hmclVersionCfgText

            # Bundle ALL runtime libraries into .minecraft/libraries/<MavenPath> (deduplicated by MavenPath)
            $addedLibPaths = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
            foreach ($lib in $runtimeLibs) {
                $libEntry = '.minecraft/libraries/' + $lib.MavenPath
                if ($addedLibPaths.Add($libEntry)) {
                    Add-FileEntry -Archive $archive -SourceFile $lib.SrcPath -EntryName $libEntry
                }
            }

            # Game whitelist files inside version isolated directory
            foreach ($d in $emptyDirsToInclude) {
                [void]$archive.CreateEntry($verPrefix + $d)
            }
            foreach ($item in $packEntries) {
                Add-FileEntry -Archive $archive -SourceFile $item.FullPath -EntryName ($verPrefix + $item.RelPath)
            }
        } finally {
            $archive.Dispose()
        }
    } finally {
        $fs.Dispose()
    }
}

function Build-PrismMultiMcZip {
    param([string]$ZipPath)
    if (Test-Path -LiteralPath $ZipPath) {
        Remove-Item -LiteralPath $ZipPath -Force
    }
    $gamePrefix = '.minecraft/'
    $fs = [System.IO.File]::Open($ZipPath, [System.IO.FileMode]::CreateNew, [System.IO.FileAccess]::ReadWrite)
    try {
        $archive = New-Object System.IO.Compression.ZipArchive($fs, [System.IO.Compression.ZipArchiveMode]::Create, $false, [System.Text.Encoding]::UTF8)
        try {
            # Instance metadata & patches
            Add-TextEntry -Archive $archive -EntryName 'instance.cfg' -Content $instanceCfgText
            Add-TextEntry -Archive $archive -EntryName 'mmc-pack.json' -Content $mmcPackJson
            Add-TextEntry -Archive $archive -EntryName 'patches/net.morphismmc.gamefixerupper.json' -Content $patchRfbJson
            Add-TextEntry -Archive $archive -EntryName 'patches/org.lwjgl3.json' -Content $patchLwjgl3Json
            Add-TextEntry -Archive $archive -EntryName 'patches/net.minecraft.json' -Content $patchMcJson
            Add-TextEntry -Archive $archive -EntryName 'patches/net.minecraftforge.json' -Content $patchForgeJson
            Add-TextEntry -Archive $archive -EntryName 'README-启动说明.txt' -Content $readmeContent
            Add-TextEntry -Archive $archive -EntryName ($gamePrefix + 'README-启动说明.txt') -Content $readmeContent
            $playerGuidePath = Join-Path $OutDir 'README-玩家测试指南.md'
            if (-not (Test-Path -LiteralPath $playerGuidePath -PathType Leaf)) {
                $playerGuidePath = Join-Path $PSScriptRoot 'README-玩家测试指南.md'
            }
            if (Test-Path -LiteralPath $playerGuidePath -PathType Leaf) {
                Add-FileEntry -Archive $archive -SourceFile $playerGuidePath -EntryName 'README-玩家测试指南.md'
            }
            foreach ($doc in $companionDocs) {
                Add-FileEntry -Archive $archive -SourceFile $doc.SourcePath -EntryName $doc.Name
                Add-FileEntry -Archive $archive -SourceFile $doc.SourcePath -EntryName ($gamePrefix + $doc.Name)
            }

            # Local MMC libraries (ASM 9.9.1/9.8 + forgePatches.jar) under libraries/<FileName>
            foreach ($lib in ($runtimeLibs | Where-Object { $_.MmcLocal })) {
                Add-FileEntry -Archive $archive -SourceFile $lib.SrcPath -EntryName ('libraries/' + $lib.FileName)
            }

            # Game whitelist files inside .minecraft/
            foreach ($d in $emptyDirsToInclude) {
                [void]$archive.CreateEntry($gamePrefix + $d)
            }
            foreach ($item in $packEntries) {
                Add-FileEntry -Archive $archive -SourceFile $item.FullPath -EntryName ($gamePrefix + $item.RelPath)
            }
        } finally {
            $archive.Dispose()
        }
    } finally {
        $fs.Dispose()
    }
}

$hmclZipName = ('GTLite-AE2S-{0}-HMCL-PCL2.zip' -f $PackVersion)
$prismZipName = ('GTLite-AE2S-{0}-Prism-MultiMC.zip' -f $PackVersion)
$hmclZipPath = Join-Path $OutDir $hmclZipName
$prismZipPath = Join-Path $OutDir $prismZipName

Write-Host ('Building {0} ...' -f $hmclZipPath)
Build-HmclPcl2Zip -ZipPath $hmclZipPath

Write-Host ('Building {0} ...' -f $prismZipPath)
Build-PrismMultiMcZip -ZipPath $prismZipPath

# ---------------------------------------------------------------------------
# 8. Generate SHA256SUMS.txt (both zips + all mods jars + RFB/ASM local libs)
# ---------------------------------------------------------------------------
$hmclHash = (Get-FileHash -LiteralPath $hmclZipPath -Algorithm SHA256).Hash
$prismHash = (Get-FileHash -LiteralPath $prismZipPath -Algorithm SHA256).Hash

$shaLines = New-Object System.Collections.Generic.List[string]
$shaLines.Add(('# GTLite-AE2S {0} (RFB/Java 21) SHA256SUMS' -f $PackVersion))
$shaLines.Add(('{0}  {1}' -f $hmclHash, $hmclZipName))
$shaLines.Add(('{0}  {1}' -f $prismHash, $prismZipName))
foreach ($mf in $packagedModFiles) {
    $h = (Get-FileHash -LiteralPath $mf.FullPath -Algorithm SHA256).Hash
    $shaLines.Add(('{0}  {1}' -f $h, $mf.RelPath))
}
foreach ($lib in ($runtimeLibs | Where-Object { $_.MmcLocal })) {
    $h = (Get-FileHash -LiteralPath $lib.SrcPath -Algorithm SHA256).Hash
    $shaLines.Add(('{0}  libraries/{1}' -f $h, $lib.MavenPath))
}
$shaPath = Join-Path $OutDir 'SHA256SUMS.txt'
[System.IO.File]::WriteAllText($shaPath, (($shaLines -join "`r`n") + "`r`n"), $utf8NoBom)

# ---------------------------------------------------------------------------
# 9. Post-Pack Verification (openability, blacklist == 0, mods count == source, RFB integrity)
# ---------------------------------------------------------------------------
$expectedTopModSet = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
foreach ($m in $sourceTopMods) { [void]$expectedTopModSet.Add($m.Name) }

function Verify-PackZip {
    param(
        [string]$ZipPath,
        [string]$GameRootPrefix,
        [string[]]$RequiredEntries,
        [string[]]$ForbiddenRootEntries
    )
    $blacklistHits = New-Object System.Collections.Generic.List[string]
    $duplicateHits = New-Object System.Collections.Generic.List[string]
    $foundTopMods = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::Ordinal)
    $foundEntries = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::Ordinal)
    $entryCount = 0

    $archive = [System.IO.Compression.ZipFile]::OpenRead($ZipPath)
    try {
        foreach ($e in $archive.Entries) {
            $entryCount++
            $p = $e.FullName -replace '\\', '/'
            if (-not $foundEntries.Add($p)) {
                $duplicateHits.Add($p)
            }

            $rel = if ($p.StartsWith($GameRootPrefix, [System.StringComparison]::Ordinal)) {
                $p.Substring($GameRootPrefix.Length)
            } else {
                $p
            }
            $relLower = $rel.ToLowerInvariant()

            $isBlacklisted = $false
            $blackPrefixes = @(
                'saves/', 'logs/', 'crash-reports/', 'journeymap/', 'cache/',
                'local/', 'ae2/', 'fancymenu_data/', 'groovy/disabled-old-ae/',
                'mods/memory_repo/'
            )
            foreach ($bp in $blackPrefixes) {
                if ($relLower.StartsWith($bp)) { $isBlacklisted = $true; break }
            }
            $blackExact = @(
                'options.txt', 'hei_bookmarks.ini', 'usercache.json',
                'usernamecache.json', 'mods/bridge-placement.txt',
                'config/splash.properties', 'config/customloadingscreen_timings.nbt',
                'config/gregtech/persistent_data.dat'
            )
            if (-not $isBlacklisted) {
                foreach ($be in $blackExact) {
                    if ($relLower -eq $be) { $isBlacklisted = $true; break }
                }
            }
            if (-not $isBlacklisted) {
                if ($relLower -like 'stage5-*.json' -or $relLower -like '*.tmp') {
                    $isBlacklisted = $true
                }
            }
            if ($isBlacklisted) {
                $blacklistHits.Add($p)
            }

        if ($rel.StartsWith('mods/', [System.StringComparison]::Ordinal) -and
                $rel.EndsWith('.jar', [System.StringComparison]::OrdinalIgnoreCase)) {
                $rest = $rel.Substring(5)
                if ($rest.IndexOf('/') -lt 0) {
                    [void]$foundTopMods.Add($rest)
                }
            }
        }

        # Validate main-menu scaling / FancyMenu / ScalingGUIs fix entries
        $fmLayoutEntry = $archive.GetEntry($GameRootPrefix + 'config/fancymenu/customization/default-gtlite.txt')
        if ($null -eq $fmLayoutEntry) {
            throw ('Verification FAILED for {0}: missing default-gtlite.txt' -f $ZipPath)
        }
        $sr = New-Object System.IO.StreamReader($fmLayoutEntry.Open(), [System.Text.Encoding]::UTF8)
        try { $fmLayoutTxt = $sr.ReadToEnd() } finally { $sr.Dispose() }
        if ($fmLayoutTxt -notmatch 'mc_titlescreen_realms_button' -or $fmLayoutTxt -notmatch 'action\s*=\s*hidebutton') {
            throw ('Verification FAILED for {0}: default-gtlite.txt missing Realms hidebutton rule' -f $ZipPath)
        }
        if ($fmLayoutTxt -notmatch 'orientation\s*=\s*bottom-right' -or $fmLayoutTxt -match 'x\s*=\s*580\b') {
            throw ('Verification FAILED for {0}: default-gtlite.txt still has unanchored x=580 or lacks bottom-right anchor' -f $ZipPath)
        }
        foreach ($m in [regex]::Matches($fmLayoutTxt, '(?:path|backgroundnormal|backgroundhovered)\s*=\s*(resources/[^\r\n]+)')) {
            $texRel = $m.Groups[1].Value.Trim()
            if (-not $foundEntries.Contains($GameRootPrefix + $texRel)) {
                throw ('Verification FAILED for {0}: referenced FancyMenu texture missing: {1}' -f $ZipPath, $texRel)
            }
        }

        $fmCfgEntry = $archive.GetEntry($GameRootPrefix + 'config/fancymenu/config.txt')
        if ($null -eq $fmCfgEntry) {
            throw ('Verification FAILED for {0}: missing config/fancymenu/config.txt' -f $ZipPath)
        }
        $sr = New-Object System.IO.StreamReader($fmCfgEntry.Open(), [System.Text.Encoding]::UTF8)
        try { $fmCfgTxt = $sr.ReadToEnd() } finally { $sr.Dispose() }
        if ($fmCfgTxt -notmatch "I:defaultguiscale\s*=\s*'2';") {
            throw ('Verification FAILED for {0}: fancymenu config.txt defaultguiscale is not 2' -f $ZipPath)
        }

        $sgEntry = $archive.GetEntry($GameRootPrefix + 'config/ScalingGUIs/ScalingGUIsCustomScales.json')
        if ($null -eq $sgEntry) {
            throw ('Verification FAILED for {0}: missing ScalingGUIsCustomScales.json' -f $ZipPath)
        }
        $sr = New-Object System.IO.StreamReader($sgEntry.Open(), [System.Text.Encoding]::UTF8)
        try { $sgObj = ($sr.ReadToEnd() | ConvertFrom-Json) } finally { $sr.Dispose() }
        if ([int]$sgObj.guiScale -ne 2 -or (@($sgObj.blacklistGuiClassNames) -notcontains 'net.minecraft.client.gui.GuiMainMenu')) {
            throw ('Verification FAILED for {0}: ScalingGUIsCustomScales.json invalid (guiScale={1})' -f $ZipPath, $sgObj.guiScale)
        }
    } finally {
        $archive.Dispose()
    }

    if ($duplicateHits.Count -ne 0) {
        throw ('Verification FAILED for {0}: duplicate zip entries = {1} ({2})' -f $ZipPath, $duplicateHits.Count, ($duplicateHits -join ', '))
    }

    foreach ($req in $RequiredEntries) {
        if (-not $foundEntries.Contains($req)) {
            throw ('Verification FAILED for {0}: missing required entry {1}' -f $ZipPath, $req)
        }
    }
    foreach ($forb in $ForbiddenRootEntries) {
        if ($foundEntries.Contains($forb)) {
            throw ('Verification FAILED for {0}: forbidden entry present {1}' -f $ZipPath, $forb)
        }
    }
    if ($blacklistHits.Count -ne 0) {
        throw ('Verification FAILED for {0}: blacklist hits = {1} ({2})' -f $ZipPath, $blacklistHits.Count, ($blacklistHits -join ', '))
    }
    if ($foundTopMods.Count -ne $expectedTopModSet.Count -or (-not $foundTopMods.SetEquals($expectedTopModSet))) {
        throw ('Verification FAILED for {0}: top-level mods count mismatch (zip={1}, source={2})' -f $ZipPath, $foundTopMods.Count, $expectedTopModSet.Count)
    }

    $fi = Get-Item -LiteralPath $ZipPath
    return [pscustomobject]@{
        Path          = $ZipPath
        SizeBytes     = $fi.Length
        SizeMB        = [math]::Round($fi.Length / 1048576.0, 2)
        EntryCount    = $entryCount
        TopModsCount  = $foundTopMods.Count
        BlacklistHits = $blacklistHits.Count
    }
}

$hmclVerPrefix = ('.minecraft/versions/{0}/' -f $versionId)
$vHmcl = Verify-PackZip -ZipPath $hmclZipPath -GameRootPrefix $hmclVerPrefix `
    -RequiredEntries @(
        'README-启动说明.txt',
        'README-玩家测试指南.md',
        $releaseNotesName,
        $modInventoryName,
        $serverExclusionsName,
        ($hmclVerPrefix + 'README-启动说明.txt'),
        ($hmclVerPrefix + $releaseNotesName),
        ($hmclVerPrefix + $modInventoryName),
        ($hmclVerPrefix + $serverExclusionsName),
        ($hmclVerPrefix + $versionId + '.json'),
        ($hmclVerPrefix + $versionId + '.jar'),
        ($hmclVerPrefix + 'PCL/Setup.ini'),
        ($hmclVerPrefix + 'hmclversion.cfg'),
        '.minecraft/libraries/net/morphismmc/gamefixerupper/7abe7d9.dirty/gamefixerupper-7abe7d9.dirty-forgePatches.jar',
        '.minecraft/libraries/org/ow2/asm/asm/9.9.1/asm-9.9.1.jar',
        '.minecraft/libraries/org/lwjgl/lwjgl/3.4.3/lwjgl-3.4.3.jar',
        '.minecraft/libraries/net/minecraftforge/forge/1.12.2-14.23.5.2860/forge-1.12.2-14.23.5.2860-universal.jar'
    ) `
    -ForbiddenRootEntries @('mcbbs.packmeta', 'manifest.json', 'mmc-pack.json')

$vPrism = Verify-PackZip -ZipPath $prismZipPath -GameRootPrefix '.minecraft/' `
    -RequiredEntries @(
        'instance.cfg',
        'mmc-pack.json',
        'patches/net.morphismmc.gamefixerupper.json',
        'patches/org.lwjgl3.json',
        'patches/net.minecraft.json',
        'patches/net.minecraftforge.json',
        'libraries/gamefixerupper-7abe7d9.dirty-forgePatches.jar',
        'libraries/asm-9.9.1.jar',
        'README-启动说明.txt',
        'README-玩家测试指南.md',
        $releaseNotesName,
        $modInventoryName,
        $serverExclusionsName,
        '.minecraft/README-启动说明.txt',
        ('.minecraft/' + $releaseNotesName),
        ('.minecraft/' + $modInventoryName),
        ('.minecraft/' + $serverExclusionsName)
    ) `
    -ForbiddenRootEntries @('mcbbs.packmeta')

Write-Host ''
Write-Host '=== VERIFICATION PASSED ==='
Write-Host ('HMCL/PCL2    : {0} | {1} MB ({2} B) | entries={3} | topMods={4} | blacklistHits={5} | SHA256={6}' -f `
    $vHmcl.Path, $vHmcl.SizeMB, $vHmcl.SizeBytes, $vHmcl.EntryCount, $vHmcl.TopModsCount, $vHmcl.BlacklistHits, $hmclHash)
Write-Host ('Prism/MultiMC: {0} | {1} MB ({2} B) | entries={3} | topMods={4} | blacklistHits={5} | SHA256={6}' -f `
    $vPrism.Path, $vPrism.SizeMB, $vPrism.SizeBytes, $vPrism.EntryCount, $vPrism.TopModsCount, $vPrism.BlacklistHits, $prismHash)
Write-Host ('Runtime libs : {0} jars in HMCL/PCL2 (.minecraft/libraries + client jar); 6 local RFB/ASM jars + 4 patches in Prism/MultiMC' -f $runtimeLibs.Count)
Write-Host ('Whitelist dirs: {0}' -f ($includedWhitelistDirs -join ', '))
Write-Host ('SHA256SUMS   : {0}' -f $shaPath)
