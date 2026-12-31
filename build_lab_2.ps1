param(
    [string]$PythonExe = $env:TANUKI_PYTHON,
    [string]$OutputRoot = $env:TANUKI_BUILD_ROOT,
    [switch]$CheckOnly
)

$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$outerRoot = Split-Path -Parent $repoRoot
$outerSitePackages = Join-Path $outerRoot ".venv\Lib\site-packages"
$isNestedWorkspace =
    (Test-Path -LiteralPath (Join-Path $outerRoot "run_lab_2.bat")) -and
    (Test-Path -LiteralPath $outerSitePackages)
$workspaceRoot = if ($isNestedWorkspace) { $outerRoot } else { $repoRoot }

if ([string]::IsNullOrWhiteSpace($OutputRoot)) {
    $OutputRoot = $workspaceRoot
}
$OutputRoot = [IO.Path]::GetFullPath($OutputRoot)

if ([string]::IsNullOrWhiteSpace($PythonExe)) {
    $pythonCandidates = @(
        (Join-Path $repoRoot ".venv\Scripts\python.exe"),
        (Join-Path $workspaceRoot ".venv\Scripts\python.exe"),
        (Join-Path $env:LOCALAPPDATA "Programs\Python\Python313\python.exe")
    ) | Select-Object -Unique
    $PythonExe = $pythonCandidates |
        Where-Object { Test-Path -LiteralPath $_ } |
        Select-Object -First 1
}

$scriptPath = Join-Path $repoRoot "lab_2.py"
$updaterScriptPath = Join-Path $repoRoot "tanuki_updater.py"
$iconPath = Join-Path $repoRoot "luna.ico"
$assetsDir = Join-Path $repoRoot "assets_cropped"
$itemsDir = Join-Path $repoRoot "items"
$uiDir = Join-Path $repoRoot "UI"
$uiFamilyIconsDir = Join-Path $uiDir "family_icon"
$uiDietPath = Join-Path $uiDir "diet.png"
$uiDietCharacterPath = Join-Path $uiDir "diet_char.gif"
$uiRelationPath = Join-Path $uiDir "relation_summon.gif"
$uiRelationCharacterPath = Join-Path $uiDir "relation_summon_char.gif"
$uiEventPath = Join-Path $uiDir "event_note.jpg"
$uiEventCharacterPath = Join-Path $uiDir "event_note_char.gif"
$uiFamilyPath = Join-Path $uiDir "family_status_abstract.png"
$uiFamilyCharacterPath = Join-Path $uiDir "family_status_abstract_char.gif"
$uiSettingsPath = Join-Path $uiDir "status_setting_noticeboard.png"
$uiSettingsCharacterPath = Join-Path $uiDir "status_setting_char.gif"
$uiAchievementPath = Join-Path $uiDir "achievement.png"
$uiAchievementCharacterPath = Join-Path $uiDir "achievement_char.gif"
$uiMemoryAlbumPath = Join-Path $uiDir "memory_album.png"
$uiMemoryAlbumCharacterPath = Join-Path $uiDir "memory_album_char.gif"
$uiMemoryAlbumPartner1Path = Join-Path $uiDir "memory_album_parner1.gif"
$uiMemoryAlbumPartner2Path = Join-Path $uiDir "memory_album_parner2.gif"
$uiTrophiesDir = Join-Path $uiDir "trophies"
$uiLocalesDir = Join-Path $uiDir "locales"
$uiAchievementCatalogPath = Join-Path $uiTrophiesDir "achievement_catalog_draft.json"
$uiDashboardSideIconPath = Join-Path $uiDir "side.png"
$petOverlaysDir = Join-Path $uiDir "pet_overlays"
$distDir = Join-Path $OutputRoot "dist"
$workDir = Join-Path $OutputRoot "build\lab_2"
$updaterWorkDir = Join-Path $OutputRoot "build\tanuki_updater"
$buildName = "TanukiPet"
$updaterBuildName = "TanukiUpdater"

if ([string]::IsNullOrWhiteSpace($PythonExe) -or -not (Test-Path -LiteralPath $PythonExe)) {
    throw "Missing Python interpreter. Set -PythonExe or TANUKI_PYTHON."
}

$requiredPaths = @(
    @{ Label = "script"; Path = $scriptPath },
    @{ Label = "updater script"; Path = $updaterScriptPath },
    @{ Label = "icon"; Path = $iconPath },
    @{ Label = "assets directory"; Path = $assetsDir },
    @{ Label = "item icons directory"; Path = $itemsDir },
    @{ Label = "UI family icon directory"; Path = $uiFamilyIconsDir },
    @{ Label = "Air Groove family icon"; Path = (Join-Path $uiFamilyIconsDir "Air Groove.gif") },
    @{ Label = "Sirius Symboli family icon"; Path = (Join-Path $uiFamilyIconsDir "Sirius Symboli.gif") },
    @{ Label = "Symboli Rudolf family icon"; Path = (Join-Path $uiFamilyIconsDir "Symboli Rudolf.gif") },
    @{ Label = "Tokai Teio family icon"; Path = (Join-Path $uiFamilyIconsDir "Tokai Teio.gif") },
    @{ Label = "Tsurumaru Tsuyoshi family icon"; Path = (Join-Path $uiFamilyIconsDir "Tsurumaru Tsuyoshi.gif") },
    @{ Label = "diet UI background"; Path = $uiDietPath },
    @{ Label = "diet UI character"; Path = $uiDietCharacterPath },
    @{ Label = "relationship UI background"; Path = $uiRelationPath },
    @{ Label = "relationship UI character"; Path = $uiRelationCharacterPath },
    @{ Label = "event UI background"; Path = $uiEventPath },
    @{ Label = "event UI character"; Path = $uiEventCharacterPath },
    @{ Label = "family UI background"; Path = $uiFamilyPath },
    @{ Label = "family UI character"; Path = $uiFamilyCharacterPath },
    @{ Label = "settings UI background"; Path = $uiSettingsPath },
    @{ Label = "settings UI character"; Path = $uiSettingsCharacterPath },
    @{ Label = "achievement UI background"; Path = $uiAchievementPath },
    @{ Label = "achievement UI character"; Path = $uiAchievementCharacterPath },
    @{ Label = "memory album UI background"; Path = $uiMemoryAlbumPath },
    @{ Label = "memory album UI character"; Path = $uiMemoryAlbumCharacterPath },
    @{ Label = "memory album UI partner 1"; Path = $uiMemoryAlbumPartner1Path },
    @{ Label = "memory album UI partner 2"; Path = $uiMemoryAlbumPartner2Path },
    @{ Label = "achievement trophy directory"; Path = $uiTrophiesDir },
    @{ Label = "UI locale directory"; Path = $uiLocalesDir },
    @{ Label = "Traditional Chinese locale"; Path = (Join-Path $uiLocalesDir "zh_TW.json") },
    @{ Label = "Simplified Chinese locale"; Path = (Join-Path $uiLocalesDir "zh_CN.json") },
    @{ Label = "Japanese locale"; Path = (Join-Path $uiLocalesDir "ja_JP.json") },
    @{ Label = "English locale"; Path = (Join-Path $uiLocalesDir "en_US.json") },
    @{ Label = "achievement definition catalog"; Path = $uiAchievementCatalogPath },
    @{ Label = "dashboard launcher side icon"; Path = $uiDashboardSideIconPath },
    @{ Label = "heart image"; Path = (Join-Path $petOverlaysDir "heart.png") },
    @{ Label = "star image"; Path = (Join-Path $petOverlaysDir "star.png") },
    @{ Label = "thought icon"; Path = (Join-Path $petOverlaysDir "think.png") },
    @{ Label = "chorus music icon"; Path = (Join-Path $petOverlaysDir "music.png") },
    @{ Label = "chorus audience icon"; Path = (Join-Path $petOverlaysDir "audience.png") }
)
foreach ($required in $requiredPaths) {
    if (-not (Test-Path -LiteralPath $required.Path)) {
        throw "Missing $($required.Label): $($required.Path)"
    }
}

$selectedPythonPath = [IO.Path]::GetFullPath($PythonExe)
$selectedPythonRoot = Split-Path -Parent $selectedPythonPath
if (Test-Path -LiteralPath (Join-Path (Split-Path -Parent $selectedPythonRoot) "pyvenv.cfg")) {
    $selectedPythonRoot = Split-Path -Parent $selectedPythonRoot
}
# Never mix packages from the old Python 3.10 workspace into a release.
$env:PYTHONPATH = $repoRoot

# PyInstaller resolves transitive DLLs from PATH while analysing extensions.
# Codex and other development tools may prepend their own Poppler/libheif
# runtimes, whose ICU/UCRT DLLs are binary-incompatible with Qt.  Keep the
# build environment reproducible and limited to Python plus Windows itself.
$buildPathEntries = @(
    $selectedPythonRoot,
    (Join-Path $selectedPythonRoot "Scripts"),
    (Join-Path $env:SystemRoot "System32"),
    $env:SystemRoot
) |
    Where-Object { -not [string]::IsNullOrWhiteSpace($_) -and (Test-Path -LiteralPath $_) } |
    Select-Object -Unique
$env:PATH = $buildPathEntries -join [IO.Path]::PathSeparator

Write-Host "Using Python: $PythonExe"
Write-Host "Repository root: $repoRoot"
Write-Host "Output root: $OutputRoot"
Write-Host "Script file: $scriptPath"
Write-Host "Work dir: $workDir"
Write-Host "Dist dir: $distDir"
Write-Host "Sanitized build PATH: $env:PATH"
Write-Host ""

& $PythonExe -c "import sys, PyInstaller, PyQt6, pynput; sys.exit(sys.version_info[:2] != (3, 13))"
if ($LASTEXITCODE -ne 0) {
    throw "Use Python 3.13 with requirements-build.txt installed."
}
if ($CheckOnly) {
    Write-Host "Build dependencies and packaged resources are available."
    exit 0
}

# Keep editing workbooks and Office lock files out of the player package.
$assetArgs = @()
foreach ($manifest in Get-ChildItem -LiteralPath $assetsDir -Recurse -File -Filter "manifest_edit.json") {
    $folder = $manifest.DirectoryName
    $destination = $folder.Substring($repoRoot.Length + 1).Replace('\', '/')
    $assetArgs += @("--add-data", "$folder\*.gif;$destination")
    $assetArgs += @("--add-data", "$($manifest.FullName);$destination")
}
if (!$assetArgs) { throw "No character manifests found." }

& $PythonExe -m PyInstaller `
  --noconfirm `
  --noupx `
  --onedir `
  --windowed `
  --name $buildName `
  --icon $iconPath `
  @assetArgs `
  --add-data "${itemsDir};items" `
  --add-data "${uiDietPath};UI" `
  --add-data "${uiDietCharacterPath};UI" `
  --add-data "${uiRelationPath};UI" `
  --add-data "${uiRelationCharacterPath};UI" `
  --add-data "${uiEventPath};UI" `
  --add-data "${uiEventCharacterPath};UI" `
  --add-data "${uiFamilyPath};UI" `
  --add-data "${uiFamilyCharacterPath};UI" `
  --add-data "${uiSettingsPath};UI" `
  --add-data "${uiSettingsCharacterPath};UI" `
  --add-data "${uiAchievementPath};UI" `
  --add-data "${uiAchievementCharacterPath};UI" `
  --add-data "${uiMemoryAlbumPath};UI" `
  --add-data "${uiMemoryAlbumCharacterPath};UI" `
  --add-data "${uiMemoryAlbumPartner1Path};UI" `
  --add-data "${uiMemoryAlbumPartner2Path};UI" `
  --add-data "${uiTrophiesDir};UI/trophies" `
  --add-data "${uiLocalesDir};UI/locales" `
  --add-data "${uiDashboardSideIconPath};UI" `
  --add-data "${uiFamilyIconsDir};UI/family_icon" `
  --add-data "${petOverlaysDir};UI/pet_overlays" `
  --collect-all pynput `
  --exclude-module PIL `
  --exclude-module PyQt6.QtPdf `
  --exclude-module PyQt6.QtNetwork `
  --exclude-module PyQt6.QtSvg `
  --clean `
  --specpath $workDir `
  --workpath $workDir `
  --distpath $distDir `
  $scriptPath

if ($LASTEXITCODE -ne 0) {
    throw "Build failed with code $LASTEXITCODE."
}

$analysisTocPath = Join-Path (Join-Path $workDir $buildName) "Analysis-00.toc"
if (
    (Test-Path -LiteralPath $analysisTocPath) -and
    (Select-String -LiteralPath $analysisTocPath -SimpleMatch "\.cache\codex-runtimes\" -Quiet)
) {
    throw "Build captured DLLs from the Codex runtime. Refusing to publish a contaminated package."
}

$buildDir = Join-Path $distDir $buildName
$unusedQtRelativePaths = @(
    "_internal\Qt6Pdf.dll",
    "_internal\Qt6Network.dll",
    "_internal\Qt6Svg.dll",
    "_internal\PyQt6\Qt6\plugins\generic\qtuiotouchplugin.dll",
    "_internal\PyQt6\Qt6\plugins\iconengines\qsvgicon.dll",
    "_internal\PyQt6\Qt6\plugins\imageformats\qpdf.dll",
    "_internal\PyQt6\Qt6\plugins\imageformats\qsvg.dll"
)
foreach ($relativePath in $unusedQtRelativePaths) {
    $unusedPath = Join-Path $buildDir $relativePath
    if (Test-Path -LiteralPath $unusedPath) {
        Remove-Item -LiteralPath $unusedPath -Force
    }
}
$softwareOpenGlPath = Join-Path $buildDir "_internal\PyQt6\Qt6\bin\opengl32sw.dll"
if (-not (Test-Path -LiteralPath $softwareOpenGlPath)) {
    throw "Required software OpenGL fallback is missing: $softwareOpenGlPath"
}

& $PythonExe -m PyInstaller `
  --noconfirm `
  --noupx `
  --onefile `
  --windowed `
  --name $updaterBuildName `
  --exclude-module PIL `
  --icon $iconPath `
  --clean `
  --specpath $updaterWorkDir `
  --workpath $updaterWorkDir `
  --distpath $distDir `
  $updaterScriptPath

if ($LASTEXITCODE -ne 0) {
    throw "Updater build failed with code $LASTEXITCODE."
}

$updaterPath = Join-Path $distDir "$updaterBuildName.exe"
Write-Host ""
Write-Host "Build complete."
Write-Host "Output: $buildDir"
Write-Host "Packaged name: $buildName"
Write-Host "Updater: $updaterPath"
