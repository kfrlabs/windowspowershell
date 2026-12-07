# Execution runbook — Phases 3-4 (staging + SYSTEM scheduled task)

## Why a scheduled task

The Puppet `powershell` provider feeds script text over stdin. The SSH
channel cannot host that contract, so `puppet apply` over SSH is not
representative. Pattern (same as `TESTING.md`) :

1. Prepare files on the server over SSH.
2. Create a temporary scheduled task running as SYSTEM.
3. Run the test from that task, capture exit code + logs.
4. Delete the task.

Never leave the task behind. Never stop the OpenVox service durably;
stop it only for the run window if the run lock contends, then restore.

## Staging (mirror of CI `integration_*` jobs)

```powershell
$staging = 'C:\wps-int\modules'
New-Item -ItemType Directory -Path 'C:\wps-int' -Force | Out-Null
New-Item -ItemType Directory -Path $staging -Force | Out-Null
# Copy current checkout as windowspowershell + pinned Forge deps
# (same versions as .fixtures.yml) + wps_integration fixture:
Copy-Item -Recurse -Force C:\src\windowspowershell "$staging\windowspowershell"
Copy-Item -Recurse -Force C:\src\windowspowershell\spec\integration\modules\wps_integration "$staging\wps_integration"
puppet module install puppetlabs-stdlib --version 9.7.0 --target-dir $staging
puppet module install puppetlabs-concat --version 9.1.0 --target-dir $staging
puppet module install puppetlabs-powershell --version 6.2.0 --target-dir $staging
```

On a node enrolled to a non-local agent environment (e.g.
`environment=saim`), pass `-Environment production` to the test
scripts.

## Scheduled apply wrapper

`scripts/New-LabScheduledApply.ps1` creates, runs, and removes a
one-shot SYSTEM task for one `Test-*.ps1` invocation and returns the
exit code. Minimal inline equivalent:

```powershell
$action = New-ScheduledTaskAction -Execute 'powershell.exe' `
  -Argument "-NoProfile -ExecutionPolicy Bypass -File C:\wps-int\modules\windowspowershell\tools\Test-PuppetApply.ps1 -Site spec\integration\site.pp -Modulepath C:\wps-int\modules"
Register-ScheduledTask -TaskName WpsLabApply -User 'SYSTEM' -RunLevel Highest -Action $action -Force | Out-Null
Start-ScheduledTask -TaskName WpsLabApply
# poll task state, read task result / log file, then:
Unregister-ScheduledTask -TaskName WpsLabApply -Confirm:$false
```

Adapt paths/params per script (`Test-RepositoryBackend`,
`Test-GalleryBackend`, `Test-Upgrade`, `Test-ProxyBackend`,
`Test-ProfilesUpgrade`) without changing their functional behavior.

## Double-apply contract

Every integration scenario:

```powershell
puppet apply --detailed-exitcodes --modulepath C:\wps-int\modules site.pp   # expect 2 first run
puppet apply --detailed-exitcodes --modulepath C:\wps-int\modules site.pp   # expect 0 second run
```

`2` = changes applied, `0` = converged, anything else = fail and keep
logs. Functional checks after converge: manifest version + nested
modules, `Import-Module` round-trip, profile import line, BOM bytes
for the `CafeTools` canary (`hasBOM=True`, body decodes on 5.1).
