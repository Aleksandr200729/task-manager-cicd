param([string]$BaseUrl = 'http://localhost:8080')
$ErrorActionPreference = 'Stop'
$task = Invoke-RestMethod -Uri "$BaseUrl/api/tasks" -Method Post -ContentType 'application/json; charset=utf-8' -Body (@{title='CI smoke test';description='REST API check';priority='HIGH'} | ConvertTo-Json)
if ($task.priority -ne 'HIGH') { throw 'Priority mismatch' }
try {
    $read = Invoke-RestMethod "$BaseUrl/api/tasks/$($task.id)"
    if ($read.id -ne $task.id) { throw 'ID mismatch' }
    $updated = Invoke-RestMethod -Uri "$BaseUrl/api/tasks/$($task.id)/status" -Method Patch -ContentType 'application/json' -Body '{"status":"DONE"}'
    if ($updated.status -ne 'DONE') { throw 'Status mismatch' }
    $updated | ConvertTo-Json
    Write-Host 'REST smoke test passed.'
} finally {
    Invoke-RestMethod -Uri "$BaseUrl/api/tasks/$($task.id)" -Method Delete | Out-Null
}
