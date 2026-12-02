param(
  [string]$CliPath = $env:PURGE_TEST_CLI,
  [string]$OutputDir = $env:PURGE_TEST_OUTPUT
)

$ErrorActionPreference = 'Stop'
if ([string]::IsNullOrWhiteSpace($CliPath)) { throw 'Set PURGE_TEST_CLI before running this test.' }
if ([string]::IsNullOrWhiteSpace($OutputDir)) { throw 'Set PURGE_TEST_OUTPUT before running this test.' }
if ([string]::IsNullOrWhiteSpace($env:PURGE_TEST_WORKSPACE)) { throw 'Set PURGE_TEST_WORKSPACE before running this test.' }
if ([string]::IsNullOrWhiteSpace($env:DSH_HOME) -or [string]::IsNullOrWhiteSpace($env:DSH_BASE) -or [string]::IsNullOrWhiteSpace($env:PURGE_PROFILE_DIR)) {
  throw 'Set DSH_HOME, DSH_BASE, and PURGE_PROFILE_DIR to the current DSH instance.'
}

if (-not (Test-Path -LiteralPath $CliPath -PathType Leaf)) {
  throw "Community CLI not found: $CliPath"
}
New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null

$cases = @(
  @{ Name = 'status'; Args = @('status'); ExitCodes = @(0) },
  @{ Name = 'host-status'; Args = @('host-status'); ExitCodes = @(0) },
  @{ Name = 'diagnose'; Args = @('diagnose'); ExitCodes = @(0) },
  @{ Name = 'selfcheck'; Args = @('selfcheck', '--json'); ExitCodes = @(0, 1) },
  @{ Name = 'audit'; Args = @('audit', '--limit', '3'); ExitCodes = @(0) },
  @{ Name = 'usage'; Args = @('usage'); ExitCodes = @(0) },
  @{ Name = 'inject'; Args = @('inject'); ExitCodes = @(0) },
  @{ Name = 'boost'; Args = @('boost'); ExitCodes = @(0) },
  @{ Name = 'retry'; Args = @('retry'); ExitCodes = @(0) },
  @{ Name = 'rewind'; Args = @('rewind'); ExitCodes = @(0) },
  @{ Name = 'patches'; Args = @('patches', 'list'); ExitCodes = @(0) },
  @{ Name = 'preset'; Args = @('preset', 'status'); ExitCodes = @(0) },
  @{ Name = 'probe'; Args = @('probe'); ExitCodes = @(0) },
  @{ Name = 'reanchor'; Args = @('reanchor', 'list'); ExitCodes = @(0) }
)

$results = @()
foreach ($case in $cases) {
  $name = [string]$case.Name
  $arguments = @($case.Args)
  $exitCode = -1
  $text = ''
  $jsonValid = $false
  $parsed = $null
  $errorMessage = ''
  try {
    $output = & node $CliPath @arguments 2>&1
    $exitCode = $LASTEXITCODE
    $text = $output | Out-String
    try {
      $parsed = $text | ConvertFrom-Json
      $jsonValid = $true
    } catch {
      $errorMessage = 'Output was not valid JSON: ' + $_.Exception.Message
    }
  } catch {
    $errorMessage = $_.Exception.Message
    if ([string]::IsNullOrWhiteSpace($text)) { $text = $errorMessage }
  }

  $safeName = $name -replace '[^a-zA-Z0-9-]', '-'
  Set-Content -LiteralPath (Join-Path $OutputDir ($safeName + '.json')) -Value $text -Encoding UTF8
  $accepted = @($case.ExitCodes) -contains $exitCode
  $passed = $accepted -and $jsonValid
  $results += [PSCustomObject]@{
    Name = $name
    Arguments = ($arguments -join ' ')
    ExitCode = $exitCode
    JsonValid = $jsonValid
    Passed = $passed
    State = if ($null -ne $parsed -and $parsed.PSObject.Properties.Name -contains 'state') { [string]$parsed.state } else { '' }
    Error = $errorMessage
  }
}

$passedCount = @($results | Where-Object Passed).Count
$summary = [ordered]@{
  schema = 1
  created_at = (Get-Date).ToString('o')
  mode = 'read-only'
  cli = $CliPath
  dsh_home = $env:DSH_HOME
  dsh_base = $env:DSH_BASE
  profile = $env:PURGE_PROFILE_DIR
  total = $results.Count
  passed = $passedCount
  failed = $results.Count - $passedCount
  execution_passed = ($passedCount -eq $results.Count)
  claude_personal_skill_installed = (Test-Path 'C:\Users\chang\.claude\skills\dsh-purge-community')
  claude_project_skill_installed = (Test-Path (Join-Path $env:PURGE_TEST_WORKSPACE '.claude\skills\dsh-purge-community'))
  results = $results
}
$summaryPath = Join-Path $OutputDir 'summary.json'
$summary | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $summaryPath -Encoding UTF8

$results | Select-Object Name,ExitCode,JsonValid,Passed,State,Error | Format-Table -AutoSize
"Read-only execution passed: $($summary.execution_passed)"
"Passed: $passedCount/$($results.Count)"
"Summary: $summaryPath"
if (-not $summary.execution_passed) { exit 1 }
