# Run one tools/Test-*.ps1 script as SYSTEM via a temporary scheduled task.
# The SSH channel cannot host the powershell provider stdin contract.
[CmdletBinding()]
param(
  [Parameter(Mandatory=$true)][string]$ScriptPath,
  [string]$Arguments = '',
  [string]$TaskName = 'WpsLabApply',
  [int]$TimeoutSeconds = 1800
)
$ErrorActionPreference = 'Stop'
# Build the task action (SYSTEM, highest privileges, one-shot run)
$arg = "-NoProfile -ExecutionPolicy Bypass -File `"$ScriptPath`" $Arguments"
$action = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument $arg
Register-ScheduledTask -TaskName $TaskName -User 'SYSTEM' -RunLevel Highest -Action $action -Force | Out-Null
try {
  Start-ScheduledTask -TaskName $TaskName
  # Poll until the task returns to Ready or the timeout expires
  $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
  do {
    Start-Sleep -Seconds 5
    $state = (Get-ScheduledTask -TaskName $TaskName).State
  } while ($state -ne 'Ready' -and (Get-Date) -lt $deadline)
  if ($state -ne 'Ready') { throw "Timed out waiting for task $TaskName (state $state)" }
  $result = (Get-ScheduledTaskInfo -TaskName $TaskName).LastTaskResult
  Write-Output "Task $TaskName finished with code $result"
  exit $result
} finally {
  # Always remove the temporary task, even on failure
  Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false -ErrorAction SilentlyContinue
}
