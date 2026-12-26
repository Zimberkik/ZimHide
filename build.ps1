$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$prism = Join-Path $env:APPDATA "PrismLauncher"
$instance = Join-Path $prism "instances\Meteor 26.3"
$modsDir = Join-Path $instance "minecraft\mods"

# --- JDK 25 (Meteor 26.3 собран под Java 25, javac 21 его классы не читает) ---
$jdk = $null
$candidates = @(
    "C:\Program Files\Eclipse Adoptium\jdk-25.0.4.101-hotspot",
    "C:\Program Files\Eclipse Adoptium\jdk-25.0.3.9-hotspot",
    "C:\Program Files\Eclipse Adoptium\jdk-25.0.2.8-hotspot"
)
foreach ($c in $candidates) { if (Test-Path (Join-Path $c "bin\javac.exe")) { $jdk = $c; break } }
if (-not $jdk -and $env:JAVA_HOME -and (Test-Path (Join-Path $env:JAVA_HOME "bin\javac.exe"))) { $jdk = $env:JAVA_HOME }
if (-not $jdk) {
    $found = Get-ChildItem "C:\Program Files\Eclipse Adoptium" -Directory -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -like "jdk-25*" } | Select-Object -First 1
    if ($found) { $jdk = $found.FullName }
}
if (-not $jdk) { throw "JDK 25 not found (need it: Meteor 26.3 is compiled for Java 25)" }

$javac = Join-Path $jdk "bin\javac.exe"
$jarTool = Join-Path $jdk "bin\jar.exe"

$mcJar = Join-Path $prism "libraries\com\mojang\minecraft\26.3\minecraft-26.3-client.jar"
$meteor = Get-ChildItem $modsDir -Filter "meteor-client-*.jar" -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $meteor) { throw "meteor-client jar not found in $modsDir" }
$meteor = $meteor.FullName

$libsDir = Join-Path $root "libs"
$buildDir = Join-Path $root "build"
$classesDir = Join-Path $buildDir "classes"
New-Item -ItemType Directory -Force $libsDir | Out-Null
New-Item -ItemType Directory -Force $classesDir | Out-Null
if (Test-Path $classesDir) { Get-ChildItem $classesDir -Recurse | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue }

# orbit (event bus) лежит внутри meteor jar -> достаём на classpath
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [System.IO.Compression.ZipFile]::OpenRead($meteor)
$orbitEntry = $zip.Entries | Where-Object { $_.FullName -like "META-INF/jars/orbit-*.jar" } | Select-Object -First 1
$orbit = Join-Path $libsDir "orbit.jar"
if ($orbitEntry) {
    [System.IO.Compression.ZipFileExtensions]::ExtractToFile($orbitEntry, $orbit, $true)
}
$zip.Dispose()

$cp = @($mcJar, $meteor)
if (Test-Path $orbit) { $cp += $orbit }
$cp += Get-ChildItem (Join-Path $prism "libraries") -Recurse -Filter *.jar | ForEach-Object { $_.FullName }
$cpString = ($cp -join ";").Replace('\', '/')

$sources = Get-ChildItem (Join-Path $root "src\main\java") -Recurse -Filter *.java | ForEach-Object { $_.FullName.Replace('\', '/') }
$argsFile = Join-Path $buildDir "javac.args"
$lines = @("-encoding", "UTF-8", "-proc:none", "-nowarn", "-cp", "`"$cpString`"", "-d", "`"$($classesDir.Replace('\', '/'))`"")
$lines += $sources | ForEach-Object { "`"$_`"" }
$lines | Set-Content -Path $argsFile -Encoding ascii

Write-Host "javac: $javac"
& $javac "@$argsFile"
if ($LASTEXITCODE -ne 0) { throw "javac failed" }

Copy-Item (Join-Path $root "src\main\resources\*") $classesDir -Recurse -Force

$version = "1.0.0"
$outJar = Join-Path $buildDir "zim-hide-$version.jar"
if (Test-Path $outJar) { Remove-Item $outJar -Force }
& $jarTool --create --file $outJar -C $classesDir .
if ($LASTEXITCODE -ne 0) { throw "jar failed" }
Write-Host "Built: $outJar"

# --- в сборку ---
Get-ChildItem $modsDir -Filter "zim-hide-*.jar" -ErrorAction SilentlyContinue | Remove-Item -Force
Copy-Item $outJar (Join-Path $modsDir "zim-hide-$version.jar") -Force
Write-Host "Installed: $(Join-Path $modsDir "zim-hide-$version.jar")"
