# Converts every test program and checks the result. Windows cannot compile Swift for iOS, so this checks:
#   - everything was converted ("unsupported" must stay empty)
#   - "//= text" in the C#: this Swift must be in the result
#   - "//! text": this must be in a note for that line
# It also runs the C# itself and saves what it prints in "expected". On a Mac (see ..\.github) the Swift
# is compiled and run, and must print the same.
# The programs in "refused" hold code without a Swift form: "//x name: text" must be reported for that line,
# with a TODO in the Swift.
param([string]$Only = '*')
$root = Split-Path $PSScriptRoot
$out = Join-Path $PSScriptRoot 'out'
$expected = Join-Path $PSScriptRoot 'expected'
foreach ($d in $out, $expected) { New-Item $d -ItemType Directory -Force | Out-Null }
[Console]::OutputEncoding = New-Object System.Text.UTF8Encoding $false
$script:failed = 0; $script:checks = 0
function Fail($text) { Write-Host "  $text"; $script:bad++ }

function Convert-Test($file, $name) {
    $swift = Join-Path $out "$name.swift"
    if (Test-Path $swift) { Remove-Item $swift }
    $script:log = @(& cmd /c "`"$root\cs2swift.exe`" `"$file`" -o `"$swift`" 2>&1")
    $script:code = $LASTEXITCODE
    if (-not (Test-Path $swift)) { Fail 'no Swift was made'; $script:log | Select-Object -First 8; return $null }
    Get-Content $swift -Encoding UTF8
}

# The report as "line number, name, message" entries.
function Read-Report($lines) {
    $found = @(); $notes = $false
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -eq 'NOTES') { $notes = $true }
        if ($lines[$i] -match '^  (\S.*?)  \((.*line .*)\)$') {
            $name = $Matches[1]; $text = $lines[$i + 1].Trim()
            foreach ($n in [regex]::Matches($Matches[2], '\d+')) { $found += [pscustomobject]@{ Line = [int]$n.Value; Name = $name; Text = $text; Note = $notes } }
        }
    }
    $found
}

function Get-Marks($file, $kind) {
    $n = 0
    foreach ($l in Get-Content $file -Encoding UTF8) { $n++; if ($l -match ('//' + [regex]::Escape($kind) + ' (.*)$') -and $l.TrimStart() -notlike '// *') { [pscustomobject]@{ Line = $n; Text = $Matches[1].Trim() } } }
}

foreach ($t in Get-ChildItem $PSScriptRoot | Where-Object { $_.Name -match '^\d' -and $_.BaseName -like $Only }) {
    $script:bad = 0
    $file = if ($t.PSIsContainer) { Join-Path $t.FullName 'Program.cs' } else { $t.FullName }
    $swift = Convert-Test $file $t.BaseName
    if ($swift) {
        if ($script:code -ne 0) { Fail 'not everything was converted:'; $script:log | Where-Object { $_ -ne '' } | Select-Object -Skip 1 -First 10 | Out-Host }
        # Comments do not count, as the marks are comments themselves.
        $text = ($swift | Where-Object { $_.TrimStart() -notlike '//*' }) -join "`n"
        $report = @(Read-Report $script:log)
        foreach ($m in @(Get-Marks $file '=')) { $script:checks++; if (-not $text.Contains($m.Text)) { Fail "line $($m.Line): the Swift does not have: $($m.Text)" } }
        foreach ($m in @(Get-Marks $file '!')) { $script:checks++; if (-not ($report | Where-Object { $_.Note -and $_.Line -eq $m.Line -and $_.Text.Contains($m.Text) })) { Fail "line $($m.Line): there is no note with: $($m.Text)" } }
        # "// expected by hand": the C# cannot run here, and tests\expected holds what it should print.
        if (-not (Select-String -Path $file -Pattern '^// (no output|expected by hand)' -Quiet)) {
            $typed = Join-Path $PSScriptRoot "input-$($t.BaseName.Split('-')[0]).txt"
            if (-not (Test-Path $typed)) { $typed = 'nul' }
            $lines = & cmd /c "`"$root\cs2swift.exe`" --run `"$file`" 2>&1 < `"$typed`""
            if ($LASTEXITCODE -ne 0) { Fail "the C# itself does not run: $($lines | Select-Object -First 3)" }
            else { [IO.File]::WriteAllText((Join-Path $expected "$($t.BaseName).txt"), (($lines -join "`n") + "`n")) }
        }
    }
    if ($script:bad) { Write-Host "FAIL $($t.Name)"; $script:failed++ } else { Write-Host "ok   $($t.Name)" }
}

if ($Only -eq '*') {
    foreach ($t in Get-ChildItem "$PSScriptRoot\refused" -Filter *.cs) {
        $script:bad = 0
        $swift = Convert-Test $t.FullName "refused-$($t.BaseName)"
        if ($swift) {
            if ($script:code -ne 1) { Fail "exit code $($script:code) instead of 1" }
            $report = @(Read-Report $script:log)
            foreach ($m in @(Get-Marks $t.FullName 'x')) {
                $script:checks++
                $name, $part = $m.Text -split ': ', 2
                if (-not ($report | Where-Object { -not $_.Note -and $_.Line -eq $m.Line -and $_.Name.Contains($name) -and $_.Text.Contains($part) })) { Fail "line $($m.Line): not reported: $($m.Text)" }
                if (-not ($swift | Where-Object { $_ -match "// TODO: C# line $($m.Line):" })) { Fail "line $($m.Line): no TODO in the Swift" }
            }
        }
        if ($script:bad) { Write-Host "FAIL refused\$($t.Name)"; $script:failed++ } else { Write-Host "ok   refused\$($t.Name)" }
    }
    # Two whole iPhone projects, one that prints and one with a window.
    $script:bad = 0
    foreach ($p in @('console', '15-realistic.cs'), @('forms', '14-forms.cs'), @('input', '17-input.cs')) {
        $dir = Join-Path $out "project-$($p[0])"
        if (Test-Path $dir) { Remove-Item $dir -Recurse -Force }
        & cmd /c "`"$root\cs2swift.exe`" `"$PSScriptRoot\$($p[1])`" -o `"$out\x.swift`" --project `"$dir`" --icon `"$root\src\app.ico`" 2>&1" | Out-Null
        Remove-Item "$out\x.swift"
        foreach ($f in 'project.yml', 'README.md', '.gitignore', '.github\workflows\build.yml', 'Sources\App.swift', 'Sources\Converted.swift', 'Sources\Assets.xcassets\AppIcon.appiconset\icon.png') { $script:checks++; if (-not [IO.File]::Exists("\\?\$dir\$f")) { Fail "$($p[0]): $f is missing" } }
        if (Get-ChildItem $dir -Recurse -File -Force -Exclude *.png | Select-String -Pattern '__[A-Z]+__|// IF |// END') { Fail "$($p[0]): the template was not filled in" }
        $app = Get-Content "$dir\Sources\App.swift" -Raw
        if ($app.Contains('CSScreenView') -ne ($p[0] -eq 'forms')) { Fail "$($p[0]): the wrong screen" }
    }
    if ($script:bad) { Write-Host 'FAIL iPhone projects'; $script:failed++ } else { Write-Host 'ok   iPhone projects' }
    & "$root\cs2swift.exe" --selftest "$out\selftest.swift"
    if ($LASTEXITCODE -ne 0) { $script:failed++ }
}
if ($script:failed) { Write-Host "$($script:failed) failed"; exit 1 } else { Write-Host "All tests passed, with $($script:checks) checks in the programs." }
