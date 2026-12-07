# Lab inventory helper: read-only snapshot of the Windows lab node.
# Run on the lab server, keep the output with the campaign report.
[CmdletBinding()]
param(
  [string]$OutFile = "C:\wps-int\lab-inventory.txt"
)
$lines = @()
# OS and PowerShell editions
$lines += "=== OS ==="
$lines += (Get-CimInstance Win32_OperatingSystem | Select-Object Caption, BuildNumber | Out-String)
$lines += "=== Windows PowerShell 5.1 ==="
$lines += ($PSVersionTable | Out-String)
$lines += "=== PowerShell 7 ==="
try { $lines += (pwsh -NoProfile -Command '$PSVersionTable.PSVersion' 2>&1 | Out-String) } catch { $lines += "pwsh not available: $_" }
# Agent identity and config
$lines += "=== Puppet agent ==="
$lines += (puppet --version 2>&1 | Out-String)
$lines += (puppet config print server environment certname 2>&1 | Out-String)
$lines += (Get-Service puppet -ErrorAction SilentlyContinue | Select-Object Name, Status, StartType | Out-String)
# Module path and providers
$lines += "=== PSModulePath / repos / providers ==="
$lines += (($env:PSModulePath -split ';') -join "`n")
$lines += (Get-PSRepository -ErrorAction SilentlyContinue | Select-Object Name, SourceLocation | Out-String)
$lines += (Get-PackageProvider -Name NuGet -ErrorAction SilentlyContinue | Select-Object Name, Version | Out-String)
# Pre-existing profiles, ACL, modules (snapshot, never modified here)
$lines += "=== Profiles / ACL / modules ==="
foreach ($p in @('C:\Windows\System32\WindowsPowerShell\v1.0\profile.ps1','C:\Windows\SysWOW64\WindowsPowerShell\v1.0\profile.ps1','C:\Program Files\PowerShell\7\profile.ps1')) {
  $h = Get-FileHash $p -ErrorAction SilentlyContinue
  $lines += "$p : $($h.Hash)"
}
$lines += ((Get-Acl 'C:\Program Files\WindowsPowerShell\Modules' -ErrorAction SilentlyContinue).Access | Out-String)
$lines += (Get-ChildItem 'C:\Program Files\WindowsPowerShell\Modules' -ErrorAction SilentlyContinue | Select-Object Name | Out-String)
# Custom facts availability
$lines += "=== Facts ==="
$lines += (puppet facts show powershell7 long_paths_enabled --render-as json 2>&1 | Out-String)
$lines | Set-Content -Path $OutFile -Encoding utf8
Write-Output "Inventory written to $OutFile"
