[CmdletBinding()]
param(
    [switch]$LaunchAndroidStudio,
    [switch]$CommitAndPush,
    [string]$CommitMessage = "Complete local setup and pin backend requirements"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$BackendDir = Join-Path $RepoRoot "backend"
$FrontendDir = Join-Path $RepoRoot "frontend"
$EnvPath = Join-Path $BackendDir ".env"
$EnvExamplePath = Join-Path $BackendDir ".env.example"
$VenvPython = Join-Path $BackendDir ".venv\Scripts\python.exe"
$LockFile = Join-Path $BackendDir "requirements.lock.txt"

$Results = [System.Collections.Generic.List[PSCustomObject]]::new()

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
        return [PSCustomObject]@{
            ExitCode = $code
            Output   = ($output | Out-String).Trim()
            Lines    = @($output | ForEach-Object { $_.ToString() })
        }
    }
    finally {
        $ErrorActionPreference = $prev
    }
}

function Write-Utf8NoBom {
    param(
        [Parameter(Mandatory)]
        [string]$Path,
        [Parameter(Mandatory)]
        [string[]]$Lines
    )
    $utf8NoBom = [System.Text.UTF8Encoding]::new($false)
    $content = ($Lines -join "`n") + "`n"
    [System.IO.File]::WriteAllText($Path, $content, $utf8NoBom)
}

function Add-CheckResult {
    param(
        [string]$Check,
        [ValidateSet("PASS", "FAIL", "PENDING")]
        [string]$Status,
        [string]$Details
    )
    $Results.Add([PSCustomObject]@{
        Check   = $Check
        Status  = $Status
        Details = $Details
    })
}

function New-UrlSafePassword {
    param([int]$Length = 24)
    $chars = "ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789"
    $bytes = New-Object byte[] $Length
    [System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
    $sb = [System.Text.StringBuilder]::new($Length)
    foreach ($b in $bytes) {
        [void]$sb.Append($chars[$b % $chars.Length])
    }
    return $sb.ToString()
}

function Read-EnvMap {
    param([string]$Path)
    $map = @{}
    if (-not (Test-Path $Path)) { return $map }
    foreach ($line in (Get-Content -Path $Path -Encoding UTF8)) {
        if ($line -match '^\s*#' -or $line -notmatch '^\s*([A-Za-z0-9_]+)\s*=(.*)$') {
            continue
        }
        $key = $matches[1].Trim()
        $val = $matches[2].Trim()
        if (($val.StartsWith('"') -and $val.EndsWith('"')) -or ($val.StartsWith("'") -and $val.EndsWith("'"))) {
            $val = $val.Substring(1, $val.Length - 2)
        }
        $map[$key] = $val
    }
    return $map
}

# ---------------------------------------------------------------------------
# 1. backend\.env check (never print or overwrite real secrets)
# ---------------------------------------------------------------------------
try {
    if (-not (Test-Path $EnvPath)) {
        Copy-Item -Path $EnvExamplePath -Destination $EnvPath
    }

    $envLines = [System.Collections.Generic.List[string]](Get-Content -Path $EnvPath -Encoding UTF8)
    $envMap = Read-EnvMap -Path $EnvPath

    $needsDbPassword = (-not $envMap.ContainsKey("POSTGRES_PASSWORD")) -or ($envMap["POSTGRES_PASSWORD"] -match "CHANGE_ME")
    $needsDbUrl = (-not $envMap.ContainsKey("DATABASE_URL")) -or ($envMap["DATABASE_URL"] -match "CHANGE_ME")

    if ($needsDbPassword -or $needsDbUrl) {
        $dbPassword = if (-not $needsDbPassword) { $envMap["POSTGRES_PASSWORD"] } else { New-UrlSafePassword }
        $dbUser = if ($envMap.ContainsKey("POSTGRES_USER") -and $envMap["POSTGRES_USER"]) { $envMap["POSTGRES_USER"] } else { "postgres" }
        $dbName = if ($envMap.ContainsKey("POSTGRES_DB") -and $envMap["POSTGRES_DB"]) { $envMap["POSTGRES_DB"] } else { "students_own_ai" }
        $newDbUrl = "postgresql+asyncpg://${dbUser}:${dbPassword}@localhost:5432/${dbName}"

        for ($i = 0; $i -lt $envLines.Count; $i++) {
            if ($needsDbPassword -and $envLines[$i] -match '^\s*POSTGRES_PASSWORD=') {
                $envLines[$i] = "POSTGRES_PASSWORD=$dbPassword"
            }
            elseif ($needsDbUrl -and $envLines[$i] -match '^\s*DATABASE_URL=') {
                $envLines[$i] = "DATABASE_URL=$newDbUrl"
            }
        }
        Write-Utf8NoBom -Path $EnvPath -Lines $envLines.ToArray()
        $envMap = Read-EnvMap -Path $EnvPath
    }

    $placeholderKeys = @(
        $envMap.GetEnumerator() |
            Where-Object { $_.Value -match "CHANGE_ME" } |
            ForEach-Object { $_.Key } |
            Sort-Object
    )

    $placeholderSummary = if ($placeholderKeys.Count -gt 0) {
        "Keys still set to CHANGE_ME: " + ($placeholderKeys -join ", ")
    } else {
        "No CHANGE_ME placeholders remaining."
    }

    if (($envMap["POSTGRES_PASSWORD"] -notmatch "CHANGE_ME") -and ($envMap["DATABASE_URL"] -notmatch "CHANGE_ME")) {
        Add-CheckResult -Check "backend\.env DB password setup" -Status "PASS" -Details "DB credentials configured without overwriting existing secrets. $placeholderSummary"
    } else {
        Add-CheckResult -Check "backend\.env DB password setup" -Status "FAIL" -Details "DATABASE_URL or POSTGRES_PASSWORD still contains CHANGE_ME. $placeholderSummary"
    }
}
catch {
    Add-CheckResult -Check "backend\.env DB password setup" -Status "FAIL" -Details $_.Exception.Message
}

# ---------------------------------------------------------------------------
# 2. Docker Desktop & students_own_ai_db healthcheck
# ---------------------------------------------------------------------------
$dbHealthy = $false
$dockerCmd = Get-Command docker -ErrorAction SilentlyContinue
if (-not $dockerCmd) {
    Add-CheckResult -Check "Docker Desktop & students_own_ai_db" -Status "PENDING" -Details "Docker CLI is not installed or not on PATH."
}
else {
    $dockerRunning = $false
    $dockerCheck = Invoke-Native { docker info --format "{{.ServerVersion}}" }
    if ($dockerCheck.ExitCode -eq 0) { $dockerRunning = $true }

    if (-not $dockerRunning) {
        $dockerCandidates = @(
            (Join-Path $env:LOCALAPPDATA "Programs\DockerDesktop\Docker Desktop.exe"),
            "C:\Program Files\Docker\Docker\Docker Desktop.exe"
        )
        $dockerDesktopExe = $dockerCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
        if ($dockerDesktopExe) {
            Write-Host "Starting Docker Desktop from $dockerDesktopExe..."
            Start-Process -FilePath $dockerDesktopExe | Out-Null
            for ($attempt = 0; $attempt -lt 20; $attempt++) {
                Start-Sleep -Seconds 4
                $dockerCheck = Invoke-Native { docker info --format "{{.ServerVersion}}" }
                if ($dockerCheck.ExitCode -eq 0) {
                    $dockerRunning = $true
                    break
                }
            }
        }
    }

    if (-not $dockerRunning) {
        Add-CheckResult -Check "Docker Desktop & students_own_ai_db" -Status "PENDING" -Details "Docker Desktop engine is not running. Start Docker Desktop and re-run this script."
    }
    else {
        try {
            $envMap = Read-EnvMap -Path $EnvPath
            $env:POSTGRES_USER = if ($envMap.ContainsKey("POSTGRES_USER")) { $envMap["POSTGRES_USER"] } else { "postgres" }
            $env:POSTGRES_PASSWORD = $envMap["POSTGRES_PASSWORD"]
            $env:POSTGRES_DB = if ($envMap.ContainsKey("POSTGRES_DB")) { $envMap["POSTGRES_DB"] } else { "students_own_ai" }

            Push-Location $BackendDir
            try {
                $composeRes = Invoke-Native { docker compose up -d db }
                if ($composeRes.ExitCode -ne 0) {
                    throw "docker compose up -d db failed: $($composeRes.Output)"
                }

                $healthState = "starting"
                for ($attempt = 0; $attempt -lt 20; $attempt++) {
                    $inspectRes = Invoke-Native { docker inspect --format "{{.State.Health.Status}}" students_own_ai_db }
                    $healthState = $inspectRes.Output
                    if ($inspectRes.ExitCode -eq 0 -and $healthState -eq "healthy") {
                        $dbHealthy = $true
                        break
                    }
                    Start-Sleep -Seconds 3
                }

                if ($dbHealthy) {
                    Add-CheckResult -Check "Docker Desktop & students_own_ai_db" -Status "PASS" -Details "Container students_own_ai_db status: healthy"
                } else {
                    Add-CheckResult -Check "Docker Desktop & students_own_ai_db" -Status "FAIL" -Details "Container students_own_ai_db status: $healthState"
                }
            }
            finally {
                Pop-Location
            }
        }
        catch {
            Add-CheckResult -Check "Docker Desktop & students_own_ai_db" -Status "FAIL" -Details $_.Exception.Message
        }
    }
}

# ---------------------------------------------------------------------------
# 3. alembic upgrade head & 4. GET http://127.0.0.1:8000/health/ready
# ---------------------------------------------------------------------------
if (-not $dbHealthy) {
    Add-CheckResult -Check "alembic upgrade head" -Status "PENDING" -Details "Skipped because students_own_ai_db is not running/healthy."
    Add-CheckResult -Check "GET http://127.0.0.1:8000/health/ready" -Status "PENDING" -Details "Skipped because students_own_ai_db is not running/healthy."
}
elseif (-not (Test-Path $VenvPython)) {
    Add-CheckResult -Check "alembic upgrade head" -Status "FAIL" -Details "backend\.venv\Scripts\python.exe not found."
    Add-CheckResult -Check "GET http://127.0.0.1:8000/health/ready" -Status "FAIL" -Details "backend\.venv\Scripts\python.exe not found."
}
else {
    Push-Location $BackendDir
    try {
        $alembicRes = Invoke-Native { & $VenvPython -m alembic upgrade head }
        if ($alembicRes.ExitCode -eq 0) {
            Add-CheckResult -Check "alembic upgrade head" -Status "PASS" -Details ($alembicRes.Output -replace '\r?\n', ' | ')
        } else {
            Add-CheckResult -Check "alembic upgrade head" -Status "FAIL" -Details $alembicRes.Output
        }
    }
    finally {
        Pop-Location
    }

    $uvicornProc = $null
    try {
        $uvicornProc = Start-Process -FilePath $VenvPython -ArgumentList "-m", "uvicorn", "app.main:app", "--host", "127.0.0.1", "--port", "8000" -WorkingDirectory $BackendDir -PassThru -WindowStyle Hidden
        $readyResponse = $null
        for ($attempt = 0; $attempt -lt 15; $attempt++) {
            Start-Sleep -Seconds 1
            try {
                $resp = Invoke-WebRequest -Uri "http://127.0.0.1:8000/health/ready" -UseBasicParsing -TimeoutSec 5
                $readyResponse = $resp.Content
                break
            } catch {
                if ($_.Exception.Response) {
                    $stream = $_.Exception.Response.GetResponseStream()
                    $reader = New-Object System.IO.StreamReader($stream)
                    $readyResponse = $reader.ReadToEnd()
                }
            }
        }

        if ($readyResponse) {
            $parsed = $readyResponse | ConvertFrom-Json
            if ($parsed.database_connected -eq $true -and $parsed.pgvector_enabled -eq $true) {
                Add-CheckResult -Check "GET http://127.0.0.1:8000/health/ready" -Status "PASS" -Details $readyResponse.Trim()
            } else {
                Add-CheckResult -Check "GET http://127.0.0.1:8000/health/ready" -Status "FAIL" -Details $readyResponse.Trim()
            }
        } else {
            Add-CheckResult -Check "GET http://127.0.0.1:8000/health/ready" -Status "FAIL" -Details "No HTTP response from uvicorn on 127.0.0.1:8000."
        }
    }
    finally {
        if ($uvicornProc -and -not $uvicornProc.HasExited) {
            Stop-Process -Id $uvicornProc.Id -Force -ErrorAction SilentlyContinue
        }
    }
}

# ---------------------------------------------------------------------------
# 5. backend\requirements.lock.txt creation
# ---------------------------------------------------------------------------
if (-not (Test-Path $VenvPython)) {
    Add-CheckResult -Check "backend\requirements.lock.txt" -Status "FAIL" -Details "backend\.venv\Scripts\python.exe not found."
}
else {
    try {
        $freezeOut = & $VenvPython -m pip freeze
        if ($LASTEXITCODE -ne 0) {
            throw "pip freeze exited with code $LASTEXITCODE"
        }
        $freezeLines = @($freezeOut | ForEach-Object { $_.ToString() })
        Write-Utf8NoBom -Path $LockFile -Lines $freezeLines
        $pkgCount = $freezeLines.Count
        Add-CheckResult -Check "backend\requirements.lock.txt" -Status "PASS" -Details "Wrote $pkgCount pinned packages to backend\requirements.lock.txt"
    }
    catch {
        Add-CheckResult -Check "backend\requirements.lock.txt" -Status "FAIL" -Details $_.Exception.Message
    }
}

# ---------------------------------------------------------------------------
# 6. Android SDK cmdline-tools / platform-tools & flutter doctor -v
# ---------------------------------------------------------------------------
$androidSdk = Join-Path $env:LOCALAPPDATA "Android\Sdk"
$hasCmdline = Test-Path (Join-Path $androidSdk "cmdline-tools")
$hasPlatformTools = Test-Path (Join-Path $androidSdk "platform-tools\adb.exe")

$studioExe = "C:\Program Files\Android\Android Studio\bin\studio64.exe"
$studioAlreadyRunning = $null -ne (Get-Process -Name "studio64" -ErrorAction SilentlyContinue)
if ($LaunchAndroidStudio -and (-not $hasCmdline -or -not $hasPlatformTools) -and (Test-Path $studioExe) -and (-not $studioAlreadyRunning)) {
    Start-Process -FilePath $studioExe | Out-Null
}

$flutterBat = "C:\Users\hidee\flutter\bin\flutter.bat"
if (-not (Test-Path $flutterBat)) {
    $flutterCmd = Get-Command flutter -ErrorAction SilentlyContinue
    if ($flutterCmd) { $flutterBat = $flutterCmd.Source }
}

if (Test-Path $flutterBat) {
    $doctorRes = Invoke-Native { & $flutterBat doctor -v }
    $doctorOut = $doctorRes.Output
    $androidLines = @($doctorRes.Lines | Where-Object { $_ -match 'Android toolchain|cmdline-tools|platform-tools|Android licenses|Android SDK at' })
    $androidSection = ($androidLines -join " | ").Trim()
    if ($hasCmdline -and $hasPlatformTools -and ($doctorOut -match '\[√\] Android toolchain')) {
        Add-CheckResult -Check "Android SDK & flutter doctor -v" -Status "PASS" -Details "cmdline-tools=$hasCmdline, platform-tools=$hasPlatformTools. $androidSection"
    } else {
        $launchedNote = if ($LaunchAndroidStudio -and (Test-Path $studioExe)) { "Android Studio launched for Setup Wizard. " } else { "" }
        Add-CheckResult -Check "Android SDK & flutter doctor -v" -Status "PENDING" -Details "${launchedNote}cmdline-tools=$hasCmdline, platform-tools=$hasPlatformTools. $androidSection"
    }
}
else {
    Add-CheckResult -Check "Android SDK & flutter doctor -v" -Status "FAIL" -Details "flutter CLI not found."
}

# ---------------------------------------------------------------------------
# 7. git status --porcelain & secret scan
# ---------------------------------------------------------------------------
Push-Location $RepoRoot
try {
    $gitStatusLines = @(& git status --porcelain)
    $forbiddenPattern = '(^|[\\/])(\.env(\..*)?|\.venv|uploads|build|google-services\.json|GoogleService-Info\.plist)([\\/]|$)|(\.pem|\.key|\.jks|\.keystore)$|firebase-adminsdk.*\.json$'
    $secretHits = @(
        $gitStatusLines | Where-Object {
            $rawPath = $_.Substring(3).Trim('"')
            $pathsToCheck = if ($rawPath -match ' -> ') { $rawPath -split ' -> ' } else { @($rawPath) }
            $matched = $false
            foreach ($p in $pathsToCheck) {
                $cleanPath = $p.Trim('"')
                if (($cleanPath -notmatch '\.env\.example$') -and ($cleanPath -match $forbiddenPattern)) {
                    $matched = $true
                    break
                }
            }
            $matched
        }
    )

    if ($secretHits.Count -gt 0) {
        Add-CheckResult -Check "git status --porcelain & secret scan" -Status "FAIL" -Details ("Forbidden files detected: " + ($secretHits -join "; "))
    }
    elseif ($gitStatusLines.Count -eq 0) {
        Add-CheckResult -Check "git status --porcelain & secret scan" -Status "PASS" -Details "Working tree clean; no secret or build artifacts exposed."
    }
    else {
        Add-CheckResult -Check "git status --porcelain & secret scan" -Status "PASS" -Details ("Clean of secrets; pending paths: " + ($gitStatusLines -join "; "))
    }

    Write-Host ""
    Write-Host "=== Setup & Verification Summary ==="
    $Results | Format-Table -AutoSize -Wrap

    Write-Host "=== git status --porcelain ==="
    if ($gitStatusLines.Count -eq 0) {
        Write-Host "(clean working tree)"
    } else {
        $gitStatusLines | ForEach-Object { Write-Host $_ }
    }

    if ($CommitAndPush) {
        if ($secretHits.Count -gt 0) {
            throw "Refusing to commit/push because forbidden secret/build files matched git status."
        }
        if ($gitStatusLines.Count -gt 0) {
            & git add -A
            $stagedFiles = @(& git diff --cached --name-only)
            $stagedSecrets = @($stagedFiles | Where-Object { ($_ -notmatch '\.env\.example$') -and ($_ -match $forbiddenPattern) })
            if ($stagedSecrets.Count -gt 0) {
                & git reset HEAD -- $stagedSecrets | Out-Null
                throw ("Refusing to commit forbidden files: " + ($stagedSecrets -join ", "))
            }
            & git commit -m $CommitMessage
            if ($LASTEXITCODE -ne 0) { throw "git commit failed." }
        }
        & git push origin main
        if ($LASTEXITCODE -ne 0) { throw "git push origin main failed." }
    }
    else {
        Write-Host ""
        Write-Host "Stopped before committing or pushing. Re-run with -CommitAndPush after approving git status."
    }
}
finally {
    Pop-Location
}
