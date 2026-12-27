# Says whether this PC has what the project needs. It only reads, sends nothing, and needs no administrator.
# Run:  powershell -ExecutionPolicy Bypass -File check-pc.ps1
# The report has no user name, computer name or serial number.
$ErrorActionPreference = 'Stop'
$ReportPath = Join-Path (Get-Location) 'pc-report.txt'
$B390 = 'B080', 'B082', 'B084', 'B086'
$GoodDriver = [version]'32.0.101.9175'  # the driver that solved the lost GPU on the Arc B370 (Reims-Go issue 25)
$lines = [Collections.Generic.List[string]]::new()

function Say($state, $what, $value) { $lines.Add(('{0,-5} {1,-9} {2}' -f $state, $what, $value)) }
function Get-Id($device) { if ($device.PNPDeviceID -match 'VEN_8086&DEV_([0-9A-F]{4})') { $Matches[1].ToUpper() } }
function Test-Part($what, $body) { try { & $body } catch { Say 'ERROR' $what $_.Exception.Message } }

Test-Part 'Windows' {
    $os = Get-CimInstance Win32_OperatingSystem
    $ok = $os.OSArchitecture -match '64' -and [int]$os.BuildNumber -ge 22000
    Say $(if ($ok) { 'OK' } else { 'CHECK' }) 'Windows' "$($os.Caption), build $($os.BuildNumber), $($os.OSArchitecture)"
    Say 'INFO' 'Memory' "$([math]::Round($os.TotalVisibleMemorySize / 1MB)) GB"
}
Test-Part 'Processor' {
    foreach ($cpu in @(Get-CimInstance Win32_Processor)) {
        Say $(if ($cpu.Name -match 'Ultra X7') { 'OK' } else { 'CHECK' }) 'Processor' "$($cpu.Name.Trim()), $($cpu.NumberOfCores) cores, $($cpu.NumberOfLogicalProcessors) threads"
    }
}
Test-Part 'Graphics' {
    $found = $false
    foreach ($gpu in @(Get-CimInstance Win32_VideoController)) {
        $id = Get-Id $gpu
        $state = 'INFO'; $note = ''
        if ($id -in $B390) {
            $found = $true
            if ([version]$gpu.DriverVersion -ge $GoodDriver) { $state = 'OK' } else { $state = 'CHECK'; $note = "; update to $GoodDriver or newer" }
        }
        Say $state 'Graphics' "$($gpu.Name), id $(if ($id) { $id } else { 'not Intel' }), driver $($gpu.DriverVersion)$note"
    }
    if (-not $found) { Say 'CHECK' 'Graphics' 'no Arc B390 found' }
}
Test-Part 'Vulkan' {
    $loader = Join-Path $env:SystemRoot 'System32\vulkan-1.dll'
    if (Test-Path $loader) { Say 'OK' 'Vulkan' "loader $((Get-Item $loader).VersionInfo.FileVersion)" } else { Say 'CHECK' 'Vulkan' 'vulkan-1.dll is missing: install the graphics driver from Intel' }
}
Test-Part 'NPU' {
    $npus = @(Get-CimInstance Win32_PnPSignedDriver -Filter "DeviceID LIKE 'PCI\\VEN_8086&DEV_B03E%'")
    if (-not $npus) { Say 'CHECK' 'NPU' 'no NPU 8086:B03E with a driver found' }
    foreach ($npu in $npus) { Say 'OK' 'NPU' "$($npu.DeviceName), driver $($npu.DriverVersion)" }
}

$lines | Set-Content -Path $ReportPath -Encoding utf8
$lines
"Saved as $ReportPath"
