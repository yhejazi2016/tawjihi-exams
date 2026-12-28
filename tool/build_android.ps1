# Menu that builds the Android app on Windows. Started by build-android.bat.
# Mirrors the build steps in .github/workflows/deploy.yml: keep the two in line.
# Must stay plain ASCII and work in Windows PowerShell 5.1.
# -Menu opens the menu again after running $Choice.
param([string]$Choice, [switch]$Menu)

$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

# Flutter prints UTF-8. Without this its check marks and frames come out as garbage.
try { [Console]::OutputEncoding = New-Object Text.UTF8Encoding $false } catch { Write-Verbose 'No console.' }

$Repo = Split-Path -Parent $PSScriptRoot
$Output = Join-Path $Repo 'output'
$TutorUrl = 'https://tawjihi-tutor.path-tv-proxy.workers.dev/'
$RunsApi = 'https://api.github.com/repos/yhejazi2016/tawjihi-exams/actions/workflows/deploy.yml/runs?per_page=1'
# SHA-256 of the app's signing certificate, also published as signing-cert.txt on the site.
$CertSha256 = 'd03f23a1c77ed3538e50e4e0660f632b0795bf20d68af58129467862fcd3d031'

# Kept outside the repo: where Flutter and the key file are, and the last version built for Google Play.
$SettingsFile = Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'MurshidBuild\settings.json'
$Settings = @{ flutter = ''; keyFile = ''; lastPlayCode = 0 }

function Read-Settings {
    if (-not (Test-Path -LiteralPath $SettingsFile)) { return }
    try {
        $saved = Get-Content -LiteralPath $SettingsFile -Raw -Encoding UTF8 | ConvertFrom-Json
        $Settings.flutter = [string]$saved.flutter
        $Settings.keyFile = [string]$saved.keyFile
        $Settings.lastPlayCode = [int]$saved.lastPlayCode
    } catch {
        Write-Host "Ignoring unreadable settings in $SettingsFile" -ForegroundColor Yellow
    }
}

function Save-Settings {
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $SettingsFile) | Out-Null
    $Settings | ConvertTo-Json | Set-Content -LiteralPath $SettingsFile -Encoding UTF8
}

function Read-Path([string]$prompt) {
    # Dragging a file into the window pastes its path in quotes.
    return ([string](Read-Host $prompt)).Trim().Trim('"').Trim()
}

# The Dart version in "environment: sdk: ^x.y.z" of pubspec.yaml.
function Get-NeededDart {
    $text = [IO.File]::ReadAllText((Join-Path $Repo 'pubspec.yaml'))
    if ($text -notmatch '(?m)^\s+sdk:\s*\D*(\d+\.\d+\.\d+)') { throw 'pubspec.yaml does not say which Dart version the project needs.' }
    return [version]$Matches[1]
}

# $null when the copy has not downloaded its Dart yet, or is not laid out as usual.
function Get-DartVersion([string]$flutterBat) {
    $file = Join-Path (Split-Path -Parent $flutterBat) 'cache/dart-sdk/version'
    if ((Test-Path -LiteralPath $file) -and [IO.File]::ReadAllText($file) -match '^\s*(\d+\.\d+\.\d+)') { return [version]$Matches[1] }
    return $null
}

function Find-FlutterBat([string]$folder) {
    foreach ($path in "$folder\bin\flutter.bat", "$folder\flutter\bin\flutter.bat", "$folder\flutter.bat") {
        if ([IO.File]::Exists($path)) { return $path }
    }
    return $null
}

# Every Flutter on this computer that is in a usual place, the preferred ones first.
function Get-FlutterCopies {
    if ($Settings.flutter) { Find-FlutterBat $Settings.flutter }
    Get-Command flutter -CommandType Application -ErrorAction SilentlyContinue | ForEach-Object { $_.Source }
    $parents = @([IO.DriveInfo]::GetDrives() | Where-Object { $_.DriveType -eq 'Fixed' -and $_.IsReady } | ForEach-Object {
        $root = $_.RootDirectory.FullName
        $root; "${root}src"; "${root}dev"; "${root}tools"
    })
    if ($env:USERPROFILE) { $parents += $env:USERPROFILE, "$env:USERPROFILE\develop", "$env:USERPROFILE\dev" }
    foreach ($parent in $parents) {
        Get-ChildItem -LiteralPath $parent -Directory -Filter 'flutter*' -ErrorAction SilentlyContinue |
            Sort-Object Name -Descending | ForEach-Object { Find-FlutterBat $_.FullName }
    }
}

# Puts the current stable Flutter in its own folder, so other projects keep their version.
function Install-Flutter([string]$drive) {
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) { throw 'Git is needed to download Flutter: https://git-scm.com/download/win' }
    $list = Invoke-RestMethod -Uri 'https://storage.googleapis.com/flutter_infra_release/releases/releases_windows.json' -UseBasicParsing
    $release = $list.releases | Where-Object { $_.hash -eq $list.current_release.stable } | Select-Object -First 1
    $folder = Join-Path $drive "flutter_$($release.version)"
    if (Test-Path -LiteralPath $folder) { throw "$folder already exists but has no usable Flutter. Rename or delete it, then try again." }
    Write-Host "Downloading Flutter $($release.version) to $folder ..."
    git -c advice.detachedHead=false clone --depth 1 --branch $release.version https://github.com/flutter/flutter.git $folder | Out-Host
    if ($LASTEXITCODE -ne 0) { throw 'Could not download Flutter.' }
    return $folder
}

# Finds a Flutter that is new enough for the project. The one other projects use is never changed.
function Get-Flutter {
    $needed = Get-NeededDart
    $old = $null
    foreach ($bat in @(Get-FlutterCopies)) {
        if (-not $bat) { continue }
        $dart = Get-DartVersion $bat
        if (-not $dart -or $dart -ge $needed) { return $bat }
        if (-not $old) {
            $old = $bat
            Write-Host "Too old for this project: $bat (Dart $dart, needs $needed or newer)" -ForegroundColor Yellow
        }
    }
    if ($old) {
        Write-Host 'Do not upgrade it if other projects use it. A second copy in its own folder is safe.'
    } else {
        Write-Host 'Flutter was not found.'
    }
    $drive = [IO.Path]::GetPathRoot($(if ($old) { $old } else { $Repo }))
    $folder = Read-Path "Path of a newer flutter folder (Enter to download one to $drive)"
    if (-not $folder) { $folder = Install-Flutter $drive }
    $bat = Find-FlutterBat $folder
    if (-not $bat) { throw "There is no bin\flutter.bat in $folder" }
    if (-not (Get-DartVersion $bat)) {
        Write-Host 'Preparing Flutter for its first use...'
        & $bat --version | Out-Host
    }
    $dart = Get-DartVersion $bat
    if (-not $dart) { throw "Flutter in $folder does not start. The reason is in the lines above." }
    if ($dart -lt $needed) { throw "This Flutter is also too old: Dart $dart, and the project needs $needed or newer." }
    $Settings.flutter = $folder
    Save-Settings
    return $bat
}

function Invoke-Flutter([string[]]$arguments) {
    Write-Host "> flutter $($arguments -join ' ')" -ForegroundColor DarkGray
    # Out-Host keeps the build log out of the calling function's return value.
    & $script:Flutter @arguments | Out-Host
    if ($LASTEXITCODE -ne 0) { throw "flutter $($arguments[0]) failed (exit code $LASTEXITCODE). The reason is in the lines above." }
}

function Update-Source([string]$option) {
    if (-not (Get-Command git -ErrorAction SilentlyContinue) -or -not (Test-Path -LiteralPath (Join-Path $Repo '.git'))) {
        Write-Host 'Not a git copy of the project: cannot check for a newer version.' -ForegroundColor Yellow
        return
    }
    Write-Host 'Checking GitHub for a newer version of the project...'
    git fetch --quiet origin main
    if ($LASTEXITCODE -ne 0) {
        Write-Host 'Could not reach GitHub: building the copy on this computer.' -ForegroundColor Yellow
        return
    }
    $behind = [int](git rev-list --count HEAD..FETCH_HEAD)
    if ($behind -gt 0) {
        $answer = Read-Host "This copy is missing $behind newer change(s). Get them now? [Y/n]"
        if ($answer -notmatch '^\s*n') {
            $before = [IO.File]::ReadAllText($PSCommandPath)
            git merge --ff-only FETCH_HEAD | Out-Host
            if ($LASTEXITCODE -ne 0) { throw 'Could not update: this copy has its own changes. Nothing was lost or overwritten.' }
            if ([IO.File]::ReadAllText($PSCommandPath) -ne $before) {
                Write-Host 'This menu was updated too: continuing with the new version.'
                $arguments = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $PSCommandPath, $option)
                if (-not $Choice -or $Menu) { $arguments += '-Menu' }
                & (Get-Process -Id $PID).Path @arguments
                exit $LASTEXITCODE
            }
        }
    }
    $edited = @(git status --porcelain --untracked-files=no)
    $own = [int](git rev-list --count FETCH_HEAD..HEAD)
    if ($edited.Count -gt 0 -or $own -gt 0) {
        Write-Host 'Note: this copy has changes that are not on GitHub, and the build will include them.' -ForegroundColor Yellow
    }
}

function Get-RunNumber {
    try {
        return [int](Invoke-RestMethod -Uri $RunsApi -UseBasicParsing -TimeoutSec 20).workflow_runs[0].run_number
    } catch {
        Write-Host 'Could not read the last build number from GitHub.' -ForegroundColor Yellow
        Write-Host 'It is the number after # at https://github.com/yhejazi2016/tawjihi-exams/actions/workflows/deploy.yml'
        $number = 0
        if (-not [int]::TryParse((Read-Host 'Last build number'), [ref]$number) -or $number -lt 1) { throw 'A build number is needed.' }
        return $number
    }
}

function Read-PlayCode([int]$run) {
    $next = [Math]::Max(10000 + $run, $Settings.lastPlayCode) + 1
    Write-Host 'Google Play accepts each version number once, and it must be higher than the last one uploaded.'
    $typed = ([string](Read-Host "Version number (Enter for $next)")).Trim()
    if (-not $typed) { return $next }
    $code = 0
    if (-not [int]::TryParse($typed, [ref]$code) -or $code -lt 10001 -or $code -gt 2100000000) {
        throw 'The version number must be a whole number above 10000.'
    }
    return $code
}

function Get-Sha256([byte[]]$bytes) {
    $hash = [Security.Cryptography.SHA256]::Create().ComputeHash($bytes)
    return ([BitConverter]::ToString($hash) -replace '-', '').ToLowerInvariant()
}

# Checks the key file made in the admin panel ("<password>:<base64 keystore>").
function Read-Key([string]$path) {
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { throw "File not found: $path" }
    $text = [IO.File]::ReadAllText($path) -replace '\s', ''
    $colon = $text.IndexOf(':')
    $bytes = $null
    if ($colon -gt 0) {
        try { $bytes = [Convert]::FromBase64String($text.Substring($colon + 1)) } catch { $bytes = $null }
    }
    if (-not $bytes) { throw 'This is not the key file. Choose murshid-signing-key.txt, saved from the admin panel.' }
    $password = $text.Substring(0, $colon)

    $sha = $null
    try {
        # 32 = EphemeralKeySet: read the key without storing it in Windows.
        $cert = New-Object Security.Cryptography.X509Certificates.X509Certificate2($bytes, $password, 32)
        $sha = Get-Sha256 $cert.RawData
        $cert.Dispose()
    } catch {
        # Older Windows versions cannot open AES keystores, although the build can.
        Write-Host "Windows could not check the key; the build will. ($($_.Exception.Message))" -ForegroundColor Yellow
    }
    if ($sha -and $sha -ne $CertSha256) { throw 'This is a different key, not the one the published app is signed with.' }
    return @{ bytes = $bytes; password = $password }
}

function Get-Key([bool]$required) {
    if ($Settings.keyFile) {
        try { return Read-Key $Settings.keyFile } catch { Write-Host $_.Exception.Message -ForegroundColor Yellow }
    }
    Write-Host ''
    Write-Host 'The signing key is the file murshid-signing-key.txt that you saved from the admin panel.'
    Write-Host 'Only its location is remembered, on this computer. Never send the file to anyone.'
    if (-not $required) { Write-Host 'Without it the APK works, but does not install over the published app.' }
    while ($true) {
        $path = Read-Path $(if ($required) { 'Drag the key file here (Enter to cancel)' } else { 'Drag the key file here (Enter to build without it)' })
        if (-not $path) {
            if ($required) { throw 'This build needs the signing key.' }
            return $null
        }
        try {
            $key = Read-Key $path
            $Settings.keyFile = $path
            Save-Settings
            return $key
        } catch { Write-Host $_.Exception.Message -ForegroundColor Yellow }
    }
}

# Runs one flutter build and copies the results to the output folder.
# $files maps the name Flutter gives a file to the name it gets there.
function Build-App([string[]]$arguments, $key, $files) {
    $keystore = $null
    try {
        if ($key) {
            $keystore = Join-Path ([IO.Path]::GetTempPath()) ([IO.Path]::GetRandomFileName() + '.p12')
            [IO.File]::WriteAllBytes($keystore, $key.bytes)
            $env:ANDROID_KEYSTORE = $keystore
            $env:ANDROID_KEYSTORE_PASSWORD = $key.password
        }
        Invoke-Flutter (@('build') + $arguments + @("--dart-define=TUTOR_URL=$TutorUrl", '--release', '--obfuscate'))
    } finally {
        Remove-Item Env:ANDROID_KEYSTORE, Env:ANDROID_KEYSTORE_PASSWORD -ErrorAction SilentlyContinue
        if ($keystore) { Remove-Item -LiteralPath $keystore -Force -ErrorAction SilentlyContinue }
    }
    New-Item -ItemType Directory -Force -Path $Output | Out-Null
    foreach ($name in $files.Keys) {
        $target = Join-Path $Output $files[$name]
        Copy-Item -LiteralPath (Join-Path $Repo "build/app/outputs/$name") -Destination $target -Force
        $script:Built += $target
    }
}

function Get-Suffix($key) { if ($key) { '' } else { '-testkey' } }

# Same numbers as the APKs on the site, so either installs over the other.
function Build-PhoneApk([int]$run, $key) {
    $suffix = Get-Suffix $key
    Build-App @('apk', '--split-per-abi', '--target-platform=android-arm,android-arm64', "--build-number=$run", '--split-debug-info=build/symbols') $key @{
        'flutter-apk/app-arm64-v8a-release.apk'   = "murshid-$run-new-phones$suffix.apk"
        'flutter-apk/app-armeabi-v7a-release.apk' = "murshid-$run-old-phones$suffix.apk"
    }
}

function Build-UniversalApk([int]$run, $key) {
    # Flutter adds 2000 to the number of the site's arm64 APK; a universal APK gets no such addition.
    Build-App @('apk', "--build-number=$(2000 + $run)", '--split-debug-info=build/symbols') $key @{
        'flutter-apk/app-release.apk' = "murshid-$run-all-phones$(Get-Suffix $key).apk"
    }
}

function Build-PlayTestApk([int]$run, $key) {
    $code = [Math]::Max(10000 + $run, $Settings.lastPlayCode)
    Build-App @('apk', '--target-platform=android-arm64', '--dart-define=PLAY_STORE=true', "--build-number=$code", '--split-debug-info=build/symbols-play') $key @{
        'flutter-apk/app-release.apk' = "murshid-$code-play-test-my-phone-only.apk"
    }
}

# Google Play refuses a bundle signed with any other key.
function Test-BundleSignature([string]$path) {
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    Add-Type -AssemblyName $(if ($PSVersionTable.PSVersion.Major -ge 6) { 'System.Security.Cryptography.Pkcs' } else { 'System.Security' })
    $zip = [IO.Compression.ZipFile]::OpenRead($path)
    try {
        $entry = $zip.Entries | Where-Object { $_.FullName -match '^META-INF/[^/]+\.RSA$' } | Select-Object -First 1
        if (-not $entry) { throw 'The AAB is not signed.' }
        $memory = New-Object IO.MemoryStream
        $stream = $entry.Open()
        try { $stream.CopyTo($memory) } finally { $stream.Dispose() }
    } finally { $zip.Dispose() }
    $cms = New-Object Security.Cryptography.Pkcs.SignedCms
    $cms.Decode($memory.ToArray())
    if ((Get-Sha256 $cms.Certificates[0].RawData) -ne $CertSha256) { throw 'The AAB is signed with a different key. Do not upload it.' }
}

function Build-PlayBundle([int]$code, $key) {
    Build-App @('appbundle', '--dart-define=PLAY_STORE=true', "--build-number=$code", '--split-debug-info=build/symbols-play') $key @{
        'bundle/release/app-release.aab' = "murshid-$code-google-play.aab"
    }
    Test-BundleSignature $script:Built[-1]
    $Settings.lastPlayCode = [Math]::Max($code, $Settings.lastPlayCode)
    Save-Settings
}

function Start-Build([string]$option) {
    if ($Repo -match '[^\x00-\x7F]') {
        throw "Android builds fail in a folder whose path is not in English letters: $Repo`nMove the project, for example to D:\murshid"
    }
    Update-Source $option
    $script:Flutter = Get-Flutter
    $key = Get-Key ($option -in '3', '4', '5')
    $run = Get-RunNumber
    if ($option -in '4', '5') { $code = Read-PlayCode $run }

    $script:Built = @()
    $started = Get-Date
    try { Invoke-Flutter @('pub', 'get') } catch {
        throw 'Could not get the packages. The reason is in the lines above.'
    }
    Write-Host 'Building. The first time can take long, because Android tools are downloaded.'
    switch ($option) {
        '1' { Build-PhoneApk $run $key }
        '2' { Build-UniversalApk $run $key }
        '3' { Build-PlayTestApk $run $key }
        '4' { Build-PlayBundle $code $key }
        '5' { Build-PhoneApk $run $key; Build-PlayBundle $code $key }
    }

    Write-Host ''
    Write-Host ('Done in {0:0} minute(s):' -f [Math]::Ceiling(((Get-Date) - $started).TotalMinutes)) -ForegroundColor Green
    foreach ($file in $script:Built) {
        Write-Host ('  {0}  ({1:0.0} MB)' -f $file, ((Get-Item -LiteralPath $file).Length / 1MB))
    }
    if ($option -in '4', '5') {
        Write-Host "If you upload version $code, the next one from GitHub must be build #$($code - 10000 + 1) or later." -ForegroundColor Yellow
    }
    if ($env:OS -eq 'Windows_NT') { Start-Process explorer.exe "`"$Output`"" }
}

function Test-Tools {
    Update-Source '6'
    $script:Flutter = Get-Flutter
    Write-Host "Flutter: $script:Flutter"
    $dart = Get-DartVersion $script:Flutter
    if ($dart) { Write-Host "Dart $dart is new enough for this project." -ForegroundColor Green }
    Invoke-Flutter @('doctor')
    Get-Key $false | ForEach-Object { if ($_) { Write-Host 'Signing key: correct' -ForegroundColor Green } }
}

# Sets $Succeeded. Never pipe or assign a call to this: an updated menu runs
# inside it, and its window output would be swallowed.
function Invoke-Option([string]$option) {
    try {
        switch ($option) {
            { $_ -in '1', '2', '3', '4', '5' } { Start-Build $option }
            '6' { Test-Tools }
            '7' { $script:Flutter = Get-Flutter; Invoke-Flutter @('clean') }
            default { Write-Host 'Type a number from the list.' -ForegroundColor Yellow }
        }
        $script:Succeeded = $true
    } catch {
        Write-Host ''
        Write-Host "Stopped: $($_.Exception.Message)" -ForegroundColor Red
        $script:Succeeded = $false
    }
}

Set-Location -LiteralPath $Repo
Read-Settings

if ($Choice) {
    Invoke-Option $Choice
    if (-not $Menu) { if ($Succeeded) { exit 0 } else { exit 1 } }
}
while ($true) {
    Write-Host ''
    Write-Host '=== Murshid - Android build ===' -ForegroundColor Cyan
    Write-Host '  1  APK, small files: one for new phones, one for old phones'
    Write-Host '  2  APK, one larger file for all phones'
    Write-Host '  3  APK to try on your own phone over the Google Play version'
    Write-Host '  4  AAB for Google Play'
    Write-Host '  5  APK (1) + AAB (4)'
    Write-Host '  6  Check that the tools and the signing key are ready'
    Write-Host '  7  Clean old build files, if a build fails for no clear reason'
    Write-Host '  0  Exit'
    $option = ([string](Read-Host 'Choose')).Trim()
    if ($option -eq '0') { break }
    Invoke-Option $option
}
