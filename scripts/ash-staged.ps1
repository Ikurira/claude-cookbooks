# Scan only the files staged for commit with AWS Automated Security Helper (ASH).
# Exit code is ASH's: 0 = no actionable findings, 2 = findings (don't commit), anything else = scan problem.
# Usage (repo root): powershell -NoProfile -File scripts\ash-staged.ps1
$files = @(git diff --cached --name-only --diff-filter=ACMR)
if ($files.Count -eq 0) { Write-Host "ash-staged: nothing staged."; exit 0 }
$work = Join-Path ([IO.Path]::GetTempPath()) ("ash-staged-" + [guid]::NewGuid().ToString("N").Substring(0, 8))
$src = Join-Path $work "src"
foreach ($f in $files) {
    $dst = Join-Path $src $f
    New-Item -ItemType Directory -Force (Split-Path $dst) | Out-Null
    git show ":$f" | Set-Content -Encoding utf8 $dst   # the staged version, not the working copy
}
Write-Host "ash-staged: scanning $($files.Count) staged file(s): $($files -join ', ')"
ashv3 scan --mode local --scanners detect-secrets,bandit --source-dir $src --output-dir (Join-Path $work "out") --fail-on-findings --no-progress
$code = $LASTEXITCODE
Write-Host "ash-staged: exit $code. Full report: $(Join-Path $work 'out\reports\ash.summary.md')"
exit $code
