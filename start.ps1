#Requires -Version 7.0

<#
.SYNOPSIS
Start the Basalt server with a tier file.

.DESCRIPTION
Runs vendor\basalt\bin\basalt.exe serve with a tier file from presets\ on the
given port, in this window, until it is stopped with Ctrl+C.

Checks first that the engine is built, that the tier file's model exists and
that no other server (such as Strata) listens on the port. It never stops
another server: stop it yourself, it may have clients.

The DeepSeek tier needs much free VRAM only while it loads. Once the model is
loaded, the script lowers its reserve, so the card holds more experts.

The tier file is read-only while the server runs, so nobody on the network can
change it in the web console.

.PARAMETER tier
The tier file: its name in presets\ (with or without .json) or a path.
Defaults to the only tier file in presets\; with several, choose one with the
arrow keys and Enter.

.PARAMETER port
The port to listen on.

.PARAMETER help
Shows the manual on how to use this script.

.EXAMPLE
.\start.ps1

.EXAMPLE
.\start.ps1 -tier qwen3.8-flash-next.unsloth-ud-iq4_xs.24GB_VRAM_192GB_RAM
#>

Param (
    [String]
    $tier,

    [Int]
    $port = 8084,

    [switch]
    $help
)

if ($help) {
    Get-Help -Detailed $PSCommandPath
    exit
}

$ErrorActionPreference = "Stop"

function Select-Tier {
    Param ([Array] $tiers)

    if ([Console]::IsInputRedirected) {
        throw "Name the tier file with -tier."
    }

    Write-Host ""
    Write-Host "Choose a tier file (arrow keys and Enter, Esc cancels):" -ForegroundColor "Yellow"
    $tiers | ForEach-Object { Write-Host "  $($_.BaseName)" }
    $top = [Console]::CursorTop - $tiers.Count
    $pick = 0

    while ($true) {
        [Console]::SetCursorPosition(0, $top)

        for ($i = 0; $i -lt $tiers.Count; $i++) {
            $mark, $color = if ($i -eq $pick) { ">", "Cyan" } else { " ", "Gray" }
            Write-Host "$mark $($tiers[$i].BaseName)" -ForegroundColor $color
        }

        switch ([Console]::ReadKey($true).Key) {
            "UpArrow" { $pick = [Math]::Max($pick - 1, 0) }
            "DownArrow" { $pick = [Math]::Min($pick + 1, $tiers.Count - 1) }
            "Enter" { return $tiers[$pick] }
            "Escape" { exit 1 }
        }
    }
}

$presetsPath = Join-Path $PSScriptRoot "presets"
$basalt = Join-Path $PSScriptRoot "vendor\basalt\bin\basalt.exe"

# VRAM in MiB to keep free once the model is loaded; the tier file's vram-reserve-mib holds while it
# loads. A tier file cannot carry this: Basalt stops on an unknown key. README.md -> Tiers.
$loadedReserveMiB = @{
    "deepseek-v4.1-flash-1214.stq-2.250bpw.24GB_VRAM_192GB_RAM" = 1024
}

if (-not (Test-Path -Path $basalt)) {
    throw "vendor\basalt\bin\basalt.exe is missing. Run .\update_basalt.ps1 first."
}

if (!$tier) {
    $tiers = @(Get-ChildItem -Path $presetsPath -Filter "*.json" -File | Where-Object { $_.Name -notmatch '\.(totals(\..+)?|prev)\.json$' })

    $configPath = if ($tiers.Count -eq 1) { $tiers[0].FullName } else { (Select-Tier $tiers).FullName }
} elseif (Test-Path -Path $tier -PathType "Leaf") {
    $configPath = (Resolve-Path -Path $tier).Path
} else {
    $configPath = Join-Path $presetsPath ($tier -replace '\.json$', '') | ForEach-Object { "$_.json" }

    if (-not (Test-Path -Path $configPath)) {
        throw "No tier file '${tier}' in presets\."
    }
}

$entry = @((Get-Content -Raw -Path $configPath | ConvertFrom-Json).models)[0]
$model = $entry.model

if (-not $model -or -not (Test-Path -Path $model)) {
    throw "The tier file's model '${model}' does not exist. Build it as README.md -> Model pack says."
}

$listener = Get-NetTCPConnection -LocalPort $port -State "Listen" -ErrorAction "SilentlyContinue" | Select-Object -First 1

if ($listener) {
    $owner = Get-CimInstance -ClassName Win32_Process -Filter "ProcessId = $($listener.OwningProcess)"
    throw "Port ${port} is taken by PID $($owner.ProcessId) ($($owner.Name)): $($owner.CommandLine)`nStop that server and re-run. It may have clients, so this script does not stop it."
}

Write-Host "Starting Basalt..." -ForegroundColor "Yellow"
Write-Host "Version: $(git -C (Join-Path $PSScriptRoot 'vendor\basalt') rev-parse --short=12 HEAD)" -ForegroundColor "DarkYellow"
Write-Host "Tier: $(Split-Path -Path $configPath -LeafBase)" -ForegroundColor "DarkYellow"
Write-Host "Port: ${port}" -ForegroundColor "DarkYellow"

$reserve = $loadedReserveMiB[(Split-Path -Path $configPath -LeafBase)]

if ($reserve) {
    Write-Host "VRAM reserve once loaded: ${reserve} MiB" -ForegroundColor "DarkYellow"

    Start-ThreadJob -StreamingHost $Host -ArgumentList $port, $reserve, $entry.alias -ScriptBlock {
        Param ($port, $reserve, $model)

        $url = "http://127.0.0.1:${port}/v1"
        $deadline = (Get-Date).AddMinutes(15)

        do {
            Start-Sleep -Seconds 2
            try { $loaded = (Invoke-RestMethod -Uri "${url}/status" -TimeoutSec 5).loaded } catch { $loaded = $false }
        } until ($loaded -or (Get-Date) -gt $deadline)

        try {
            if (-not $loaded) { throw "the model did not load within 15 minutes" }

            # Before its first prompt the engine keeps VRAM back for prompt buffers and would place fewer experts.
            $warmup = @{ model = $model; max_tokens = 8; messages = @(@{ role = "user"; content = "Hi" }) } | ConvertTo-Json -Depth 4
            Invoke-RestMethod -Uri "${url}/chat/completions" -Method "Post" -ContentType "application/json" -Body $warmup -TimeoutSec 180 | Out-Null

            $body = @{ reserve_mib = $reserve } | ConvertTo-Json
            Invoke-RestMethod -Uri "${url}/vram" -Method "Post" -ContentType "application/json" -Body $body -TimeoutSec 180 | Out-Null
        } catch {
            Write-Host "VRAM reserve not lowered, the model keeps the tier file's: $_" -ForegroundColor "Red"
        }
    } | Out-Null
}

# Basalt's web console lets every device on the network edit the config of a server without an API
# key, but refuses a read-only file.
Set-ItemProperty -Path $configPath -Name "IsReadOnly" -Value $true

try {
    & $basalt serve --config $configPath --port $port
} finally {
    Set-ItemProperty -Path $configPath -Name "IsReadOnly" -Value $false
}

exit $LASTEXITCODE
