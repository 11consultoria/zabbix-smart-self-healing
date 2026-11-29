#Requires -Version 5.1
# SPDX-License-Identifier: MIT
# Experimental: validate in an isolated lab.
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [ValidatePattern('^[a-zA-Z0-9_.-]{1,128}$')]
    [string]$ServiceName
)
$ErrorActionPreference = 'Stop'
$Base = 'C:\ProgramData\11Consultoria\SelfHealing'
$Mutex = $null
$Locked = $false
$Authorized = $false
$Temp = $null
function Write-HealingLog([string]$Level,[string]$Message) {
    $Entry = @{timestamp=[DateTimeOffset]::UtcNow.ToString('o');service=$ServiceName;level=$Level;message=$Message}
    Add-Content -LiteralPath $LogPath -Value ($Entry | ConvertTo-Json -Compress) -Encoding UTF8
}
try {
    $Config = Get-Content -LiteralPath (Join-Path $Base 'config.json') -Raw | ConvertFrom-Json
    # Canonicalize case before deriving filenames or lock names.
    $ServiceName = $ServiceName.ToLowerInvariant()
    if ($ServiceName -notin @($Config.AllowedServices)) { throw 'Service not authorized.' }
    $Mutex = New-Object System.Threading.Mutex($false,"Global\11Consultoria-SelfHealing-$ServiceName")
    try { $Locked = $Mutex.WaitOne(0) }
    catch [System.Threading.AbandonedMutexException] { $Locked = $true }
    if (-not $Locked) { throw 'Recovery already running.' }
    $LogPath = Join-Path $Base "events-$ServiceName.jsonl"
    $StatePath = Join-Path $Base "state-$ServiceName.json"
    $Authorized = $true
    $Service = Get-Service -Name $ServiceName
    if ($Service.Status -eq 'Running') { Write-HealingLog 'INFO' 'Already running.'; exit 0 }
    if ($Service.Status -ne 'Stopped') { throw 'Service not stopped.' }
    $Info = Get-CimInstance Win32_Service -Filter "Name='$ServiceName'"
    if (-not $Info -or $Info.StartMode -eq 'Disabled') { throw 'Service unavailable or disabled.' }
    $Now = [DateTimeOffset]::UtcNow
    $Attempts = @()
    if (Test-Path -LiteralPath $StatePath) {
        $State = Get-Content -LiteralPath $StatePath -Raw | ConvertFrom-Json
        if (-not $State.PSObject.Properties['Attempts'] -or $null -eq $State.Attempts) { throw 'Invalid state.' }
        $Attempts = @($State.Attempts | ForEach-Object {
            $Time = [DateTimeOffset]::Parse([string]$_)
            if ($Time -gt $Now) { throw 'Future timestamp in state.' }
            if (($Now-$Time).TotalMinutes -lt 60) { $Time }
        } | Sort-Object)
    }
    if ($Attempts.Count -ge 3) { throw 'Attempt limit reached.' }
    if ($Attempts.Count -gt 0 -and ($Now-$Attempts[-1]).TotalSeconds -lt 300) { throw 'Cooldown active.' }
    $Attempts += $Now
    $Temp = Join-Path $Base ([Guid]::NewGuid().ToString() + '.tmp')
    @{Attempts=@($Attempts | ForEach-Object {$_.ToString('o')})} | ConvertTo-Json | Set-Content -LiteralPath $Temp -Encoding UTF8
    if ([IO.File]::Exists($StatePath)) { [IO.File]::Replace($Temp,$StatePath,$null) }
    else { [IO.File]::Move($Temp,$StatePath) }
    $Temp = $null
    Write-HealingLog 'INFO' 'Starting recovery.'
    Start-Service -Name $ServiceName
    $Service = Get-Service -Name $ServiceName
    $Service.WaitForStatus([System.ServiceProcess.ServiceControllerStatus]::Running,[TimeSpan]::FromSeconds(60))
    Write-HealingLog 'SUCCESS' 'Service reached Running.'
    exit 0
}
catch {
    $Message = $_.Exception.Message
    if ($Authorized) { try { Write-HealingLog 'ERROR' $Message } catch { Write-Warning 'Log write failed.' } }
    Write-Error $Message -ErrorAction Continue
    exit 1
}
finally {
    if ($Temp -and [IO.File]::Exists($Temp)) { Remove-Item -LiteralPath $Temp -Force -ErrorAction SilentlyContinue }
    if ($Mutex) { if ($Locked) { $Mutex.ReleaseMutex() }; $Mutex.Dispose() }
}
