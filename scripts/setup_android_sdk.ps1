[CmdletBinding()]
param(
    [switch]$AcceptLicenses,
    [string]$SdkRoot = (Join-Path $env:LOCALAPPDATA "Android\Sdk")
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Invoke-Native {
    param(
        [Parameter(Mandatory)]
        [scriptblock]$Command
    )
    $prev = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        $output = & $Command 2>&1
        $code = $LASTEXITCODE
        $cleanLines = @(
            $output | ForEach-Object {
                if ($_ -is [System.Management.Automation.ErrorRecord]) {
                    $_.Exception.Message
                } else {
                    $_.ToString()
                }
            }
        )
        return [PSCustomObject]@{
            ExitCode = $code
            Output   = ($cleanLines -join "`n").Trim()
        }
    }
    finally {
        $ErrorActionPreference = $prev
    }
}

# 1. Ensure SDK directory exists
New-Item -ItemType Directory -Force -Path $SdkRoot | Out-Null

# 2. Locate Java (prefer Android Studio bundled JBR if JAVA_HOME is not set)
$studioJbr = "C:\Program Files\Android\Android Studio\jbr"
if ((-not $env:JAVA_HOME) -and (Test-Path (Join-Path $studioJbr "bin\java.exe"))) {
    $env:JAVA_HOME = $studioJbr
}
if ($env:JAVA_HOME -and (Test-Path (Join-Path $env:JAVA_HOME "bin\java.exe"))) {
    $javaBin = Join-Path $env:JAVA_HOME "bin"
    if ($env:PATH -notlike "*$javaBin*") {
        $env:PATH = "$javaBin;$env:PATH"
    }
}
if (-not (Get-Command java -ErrorAction SilentlyContinue)) {
    throw "Java runtime not found. Install Android Studio or set JAVA_HOME before running sdkmanager."
}

# 3. Set ANDROID_HOME / ANDROID_SDK_ROOT and User PATH
$env:ANDROID_HOME = $SdkRoot
$env:ANDROID_SDK_ROOT = $SdkRoot
[Environment]::SetEnvironmentVariable("ANDROID_HOME", $SdkRoot, "User")

$cmdlineBin = Join-Path $SdkRoot "cmdline-tools\latest\bin"
$platformToolsBin = Join-Path $SdkRoot "platform-tools"
$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
if (-not $userPath) { $userPath = "" }
foreach ($entry in @($cmdlineBin, $platformToolsBin)) {
    if ($env:PATH -notlike "*$entry*") {
        $env:PATH = "$entry;$env:PATH"
    }
    if ($userPath -notlike "*$entry*") {
        $userPath = if ($userPath) { "$userPath;$entry" } else { $entry }
    }
}
[Environment]::SetEnvironmentVariable("Path", $userPath, "User")

# 4. Install Android cmdline-tools\latest if sdkmanager.bat is missing
$sdkManagerBat = Join-Path $cmdlineBin "sdkmanager.bat"
if (-not (Test-Path $sdkManagerBat)) {
    Write-Host "Fetching official Android cmdline-tools metadata..."
    $repoUrl = "https://dl.google.com/android/repository/repository2-3.xml"
    [xml]$repoXml = (Invoke-WebRequest -Uri $repoUrl -UseBasicParsing).Content

    $latestPkg = $repoXml.SelectSingleNode("//remotePackage[@path='cmdline-tools;latest']")
    if (-not $latestPkg) {
        throw "Could not find cmdline-tools;latest in $repoUrl"
    }

    $winArchive = $latestPkg.archives.archive | Where-Object { $_.'host-os' -eq "windows" } | Select-Object -First 1
    if (-not $winArchive) {
        throw "Could not find Windows archive for cmdline-tools;latest"
    }

    $archiveFile = $winArchive.complete.url
    $expectedSha1 = $winArchive.complete.checksum.InnerText.ToLower()
    $downloadUrl = "https://dl.google.com/android/repository/$archiveFile"

    $tempZip = Join-Path $env:TEMP "android-cmdline-tools-latest.zip"
    $tempExtract = Join-Path $env:TEMP ("android-cmdline-extract-" + [guid]::NewGuid().ToString("N"))

    try {
        Write-Host "Downloading $downloadUrl ..."
        curl.exe -fL --retry 3 -o $tempZip $downloadUrl
        if ($LASTEXITCODE -ne 0) {
            throw "Failed to download $downloadUrl"
        }

        $actualSha1 = (Get-FileHash -Path $tempZip -Algorithm SHA1).Hash.ToLower()
        if ($expectedSha1 -and ($actualSha1 -ne $expectedSha1)) {
            throw "SHA-1 mismatch for $archiveFile. Expected $expectedSha1, got $actualSha1"
        }

        New-Item -ItemType Directory -Force -Path $tempExtract | Out-Null
        Expand-Archive -Path $tempZip -DestinationPath $tempExtract -Force

        $extractedRoot = Join-Path $tempExtract "cmdline-tools"
        if (-not (Test-Path (Join-Path $extractedRoot "bin\sdkmanager.bat"))) {
            throw "Extracted archive did not contain cmdline-tools\bin\sdkmanager.bat"
        }

        $cmdlineParent = Join-Path $SdkRoot "cmdline-tools"
        $latestTarget = Join-Path $cmdlineParent "latest"
        New-Item -ItemType Directory -Force -Path $cmdlineParent | Out-Null
        if (Test-Path $latestTarget) {
            Remove-Item -Recurse -Force $latestTarget
        }
        Move-Item -Path $extractedRoot -Destination $latestTarget
    }
    finally {
        if (Test-Path $tempZip) { Remove-Item -Force $tempZip -ErrorAction SilentlyContinue }
        if (Test-Path $tempExtract) { Remove-Item -Recurse -Force $tempExtract -ErrorAction SilentlyContinue }
    }
}

if (-not (Test-Path $sdkManagerBat)) {
    throw "sdkmanager.bat was not found at $sdkManagerBat"
}

$androidExe = Join-Path $cmdlineBin "android.exe"
$buildToolsPkg = "build-tools/36.1.0"
$listRes = Invoke-Native { & $sdkManagerBat --sdk_root="$SdkRoot" --list }
if ($listRes.ExitCode -eq 0) {
    $candidates = @(
        ($listRes.Output -split '\r?\n') |
            ForEach-Object { ($_ -split '\s+')[0].Trim() } |
            Where-Object { $_ -match '^build-tools/36\.\d+\.\d+$' } |
            Sort-Object -Unique
    )
    if ($candidates.Count -gt 0) {
        $buildToolsPkg = $candidates[-1]
    }
}

$packages = @("platform-tools", "platforms/android-36", $buildToolsPkg)
Write-Host "Installing Android SDK packages: $($packages -join ', ')"
$yesStream = ("y`n" * 30)
if (Test-Path $androidExe) {
    $installRes = Invoke-Native { $yesStream | & $androidExe --sdk="$SdkRoot" sdk install @packages }
} else {
    $installRes = Invoke-Native { $yesStream | & $sdkManagerBat --sdk_root="$SdkRoot" @packages }
}
if ($installRes.ExitCode -ne 0) {
    throw "Android SDK package installation failed: $($installRes.Output)"
}
if ($installRes.Output) {
    Write-Host $installRes.Output
}

# 6. Accept licenses if requested
if ($AcceptLicenses) {
    Write-Host "Accepting Android SDK licenses..."
    $licRes = Invoke-Native { $yesStream | & $sdkManagerBat --sdk_root="$SdkRoot" --licenses }
    if ($licRes.ExitCode -ne 0) {
        throw "sdkmanager --licenses failed: $($licRes.Output)"
    }
}

$flutterBat = "C:\Users\hidee\flutter\bin\flutter.bat"
if (-not (Test-Path $flutterBat)) {
    $flutterCmd = Get-Command flutter -ErrorAction SilentlyContinue
    if ($flutterCmd) { $flutterBat = $flutterCmd.Source }
}

if ($AcceptLicenses -and (Test-Path $flutterBat)) {
    Write-Host "Running flutter doctor --android-licenses..."
    $fLicRes = Invoke-Native { $yesStream | & $flutterBat doctor --android-licenses }
    Write-Host $fLicRes.Output
}

Write-Host ""
Write-Host "sdkmanager.bat exists: $(Test-Path $sdkManagerBat)"
if (Test-Path $flutterBat) {
    Write-Host ""
    Write-Host "=== flutter doctor -v ==="
    $docRes = Invoke-Native { & $flutterBat doctor -v }
    Write-Host $docRes.Output
}
