# Lab inventory — Phase 2 (read-only)

Run before any staging. All commands are read-only. Collect and store
the outputs with the campaign date.

## Identity and OS

```powershell
$PSVersionTable
[System.Environment]::OSVersion.VersionString
(Get-CimInstance Win32_OperatingSystem).Caption, (Get-CimInstance Win32_OperatingSystem).BuildNumber
hostname; whoami
```

Expected context: Windows Server 2022 or 2025, Windows PowerShell 5.1
(`$PSVersionTable.PSVersion`), plus `pwsh --version` when PowerShell 7
is installed (MSI, default location).

## Agent OpenVox / Puppet

```powershell
puppet --version
puppet config print server environment certname runinterval
Get-Service puppet | Select-Object Name, Status, StartType
(Get-WmiObject Win32_Service -Filter "Name='puppet'").StartName  # service account
puppet config print modulepath; puppet config print environmentpath
```

Script helper: `scripts/Invoke-LabInventory.ps1` runs the full set and
writes a timestamped file. Review its output, do not paste secrets.

## PowerShell editions and providers

```powershell
$PSVersionTable.PSVersion            # 5.1 host = provider host
pwsh -NoProfile -Command '$PSVersionTable.PSVersion'  # 7 if present
Get-Module -ListAvailable PowerShellGet, PackageManagement | Select-Object Name, Version, Path
(Get-PackageProvider -Name NuGet -ErrorAction SilentlyContinue) | Select-Object Name, Version
$env:PSModulePath -split ';'
Get-PSRepository | Select-Object Name, SourceLocation, Trusted
```

## Pre-existing state (snapshot before touching anything)

```powershell
Get-FileHash C:\Windows\System32\WindowsPowerShell\v1.0\profile.ps1 -ErrorAction SilentlyContinue
Get-FileHash C:\Windows\SysWOW64\WindowsPowerShell\v1.0\profile.ps1 -ErrorAction SilentlyContinue
Get-FileHash 'C:\Program Files\PowerShell\7\profile.ps1' -ErrorAction SilentlyContinue
(Get-Acl 'C:\Program Files\WindowsPowerShell\Modules').Access | Format-Table
Get-ChildItem 'C:\Program Files\WindowsPowerShell\Modules' | Select-Object Name
```

With a custom `module_root`, substitute that path in the `Get-Acl` and
listing commands. Record proxy env vars (`http_proxy`, `https_proxy`)
and repository registrations without changing them.

## Facts and pluginsync

```powershell
puppet facts show powershell7 long_paths_enabled --render-as json
facter -p powershell7 long_paths_enabled
```

Compare against reality on the box (PS7 path exists or not, LongPaths
registry key). Note mismatches as anomalies, not as local fixes.

## Go / no-go

- No concurrent agent run holding the run lock (`puppet status` /
  service state checked, window agreed if needed).
- Staging path `C:\wps-int\modules` writable; previous campaign
  leftovers cleaned.
- Profiles/ACL/repositories snapshot saved. Missing snapshot = no-go
  for any destructive-adjacent test.
