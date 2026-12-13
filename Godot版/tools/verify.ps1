[CmdletBinding()]
param(
    [string] $Engine = $env:GODOT_EXE,
    [string[]] $Only,
    [switch] $UpdateShots,
    [switch] $CompareHtml,
    [string] $HtmlPath,
    [string] $Python = 'D:\TOOLS\miniconda_envs\newyolo\python.exe',
    [switch] $SkipImport
)
# Run from any working directory. Default output stays in the ignored cache.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
if (-not $Engine) {
    $Engine = 'D:\TOOLS\Godat\Godot_v4.7.2-stable_win64_console.exe'
    if (-not (Test-Path -LiteralPath $Engine)) {
        $Engine = (Get-Command godot.exe -CommandType Application).Source
    }
}
$enginePath = (Resolve-Path -LiteralPath $Engine).Path
$console = $enginePath -replace '(?<!_console)\.exe$', '_console.exe'
if (Test-Path -LiteralPath $console) { $enginePath = $console }
$logDir = Join-Path $root '.godot\acceptance'
[IO.Directory]::CreateDirectory($logDir) | Out-Null
function Invoke-YunxiuCheck {
    param([string]$CaseName, [string[]]$Flags)
    $stdout = Join-Path $logDir "$CaseName.out"
    $stderr = Join-Path $logDir "$CaseName.err"
    $process = Start-Process -FilePath $enginePath -ArgumentList $Flags -WorkingDirectory $root -WindowStyle Hidden -PassThru -RedirectStandardOutput $stdout -RedirectStandardError $stderr
    if (-not $process.WaitForExit(150000)) {
        $process.Kill()
        $process.WaitForExit()
        throw "Timed out in $CaseName. See $logDir"
    }
    $process.WaitForExit()
    $output = [IO.File]::ReadAllText($stdout)
    $errors = [IO.File]::ReadAllText($stderr)
    if ($process.ExitCode -ne 0 -or $errors.Trim() -or $output -match '(?m)^(FAIL |ERROR:|SCRIPT ERROR:)') {
        throw "$CaseName failed. See $stdout and $stderr"
    }
    if ($CaseName -eq 'import') { return 0 }
    if ($output -notmatch 'RESULT true[^\r\n]*?([0-9]+) checks') {
        throw "Missing test result in $stdout"
    }
    return [int]$Matches[1]
}
$cases = Get-ChildItem -LiteralPath (Join-Path $root 'tests') -Filter '*.gd' -File |
    Where-Object { $_.BaseName -ne 'suite' } | Sort-Object Name
if ($Only) {
    foreach ($key in $Only) {
        if ($key -notin $cases.BaseName) { throw "Unknown case $key" }
    }
    $cases = @($cases | Where-Object { $_.BaseName -in $Only })
}
if (-not $cases) { throw 'No tests found' }
if (-not $SkipImport) {
    Invoke-YunxiuCheck 'import' @('--headless','--path','.','--import') | Out-Null
}
$start = [datetime]::UtcNow
$total = 0
$failed = @()
$caseCount = @($cases).Count
if ($CompareHtml) {
    $argsForHtml = @('-X', 'utf8', (Join-Path $root 'tools\compare_html.py'))
    if ($HtmlPath) { $argsForHtml += (Resolve-Path -LiteralPath $HtmlPath).Path }
    & $Python @argsForHtml
    if ($LASTEXITCODE -ne 0) { throw 'Failed to collect the HTML 28.0 comparison scenarios' }
    $n = Invoke-YunxiuCheck 'compare_html' @('--path','.','--script','tools/compare_html.gd','--disable-vsync')
    Write-Host ("PASS {0,-13} {1,4}" -f 'compare_html', $n)
    $total += $n
    $caseCount++
}
foreach ($case in $cases) {
    try {
        $n = Invoke-YunxiuCheck $case.BaseName @('--path','.','--script',('tests/'+$case.Name),'--disable-vsync')
        Write-Host ("PASS {0,-13} {1,4}" -f $case.BaseName, $n)
        $total += $n
    } catch {
        Write-Warning $_.Exception.Message
        $failed += $case.BaseName
    }
}
if ($failed) { throw ('Failed tests: ' + ($failed -join ', ')) }
$shots = @(Get-ChildItem -LiteralPath (Join-Path $logDir 'shots') -Filter '*.webp' -File -ErrorAction SilentlyContinue |
    Where-Object { $_.LastWriteTimeUtc -ge $start })
if ($UpdateShots) {
    $dest = Join-Path $root ('docs\shots\' + (Get-Date -Format 'yyyy-MM-dd'))
    [IO.Directory]::CreateDirectory($dest) | Out-Null
    foreach ($shot in $shots) {
        Copy-Item -LiteralPath $shot.FullName -Destination (Join-Path $dest $shot.Name)
    }
}
Write-Host ("PASS {0} tests, {1} checks, {2} screenshots" -f $caseCount,$total,$shots.Count)
