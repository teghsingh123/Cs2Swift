# A PowerShell script for the Ps2Cs test: Ps2Cs turns it into 19-ps2cs.cs, with its PS helper class.
# It uses the parts of PowerShell that need .NET reflection, Windows programs or WPF.
param([switch]$Verbose)

$movie = [pscustomobject]@{ Title = "Night Train"; Year = 1999; Tags = @("drama", "rail") }
$movie.Year = 2001
$movie | Add-Member -NotePropertyName Rating -NotePropertyValue 7.5
Write-Host "$($movie.Title) ($($movie.Year)) $($movie.Rating)"
Write-Host "Tags: $($movie.Tags.Count) first=$($movie.Tags[0]) last=$($movie.Tags[-1])"
Write-Host "Upper: $($movie.Title.ToUpper()) $($movie.Title.Substring(0, 5).Trim()) $($movie.Title.StartsWith('Night'))"
Write-Host "Padded: [$("ab".PadRight(4))]" -ForegroundColor Yellow

$table = @{ b = 2; a = 1 }
$table["c"] = 3
$table.d = 4
Write-Host "Table: $($table.Count) $($table['a']) $($table.c) $($table.ContainsKey('d'))"

$data = '{"results":[{"id":7,"title":"One","release_date":"2020-05-01"},{"id":9,"title":"Two"}]}' | ConvertFrom-Json
foreach ($r in $data.results) { Write-Host "Result $($r.id): $($r.title) $($r.release_date)" }
$ids = $data.results | ForEach-Object { $_.id }
Write-Host "Ids: $($ids -join ',')"
Write-Host ($data.results[0] | ConvertTo-Json -Compress)

$n = [int]"42" + [double]"0.5"
$when = [datetime]"2024-03-05"
Write-Host "Number $n, year $($when.Year), $([Math]::Max(3, 9)) $([Math]::Min(3, 9))"
$span = [timespan]::FromSeconds(90)
Write-Host "Span $($span.TotalMinutes)"

$folder = Join-Path ([IO.Path]::GetTempPath()) "ps2cs-test"
New-Item -ItemType Directory -Path $folder -Force | Out-Null
Set-Content -Path (Join-Path $folder "a.txt") -Value "hello"
foreach ($f in Get-ChildItem $folder) { Write-Host "File $($f.Name) $($f.Length) $($f.BaseName)" }
if (Test-Path (Join-Path $folder "a.txt")) { Remove-Item $folder -Recurse -Force }
Write-Host "Gone: $(-not (Test-Path $folder))"

Set-ItemProperty -Path "HKCU:\Software\Ps2CsTest" -Name "Volume" -Value 5 -ErrorAction SilentlyContinue
$volume = (Get-ItemProperty -Path "HKCU:\Software\Ps2CsTest" -ErrorAction SilentlyContinue).Volume
Write-Host "Saved volume: $volume"

$os = Get-CimInstance Win32_OperatingSystem
Write-Host "System: $($os.Caption -ne $null)"

$curl = Get-Command curl.exe -ErrorAction SilentlyContinue
if ($curl -and $Verbose) { & curl.exe --version }
$p = Get-Process -Id $PID
Write-Host "Process name known: $($p.ProcessName -ne '')"

$block = { param($x) $x * 2 }
Write-Host "Block: $(& $block 21)"

$state = [hashtable]::Synchronized(@{ Count = 0 })
$space = [runspacefactory]::CreateRunspace()
$space.ApartmentState = "STA"
$space.Open()
$space.SessionStateProxy.SetVariable("state", $state)
$worker = [powershell]::Create()
$worker.Runspace = $space
[void]$worker.AddScript({ $state.Count = 5 })
$job = $worker.BeginInvoke()
while (-not $job.IsCompleted) { Start-Sleep -Milliseconds 20 }
Write-Host "Worker count: $($state.Count)"

Add-Type -AssemblyName PresentationFramework
[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml" Title="Player" Width="640" Height="360">
  <Grid x:Name="Root" Background="Black">
    <MediaElement x:Name="Media" LoadedBehavior="Manual" />
    <StackPanel Orientation="Horizontal" VerticalAlignment="Bottom">
      <Button x:Name="BtnPlay" Content="Play" Width="60" />
      <Slider x:Name="VolBar" Minimum="0" Maximum="1" Value="0.5" Width="100" />
      <TextBlock x:Name="Status" Foreground="White" Text="Ready" />
    </StackPanel>
  </Grid>
</Window>
"@
$win = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml))
$ui = @{}
foreach ($name in "Root", "Media", "BtnPlay", "VolBar", "Status") { $ui[$name] = $win.FindName($name) }
$ui.BtnPlay.Add_Click({ $ui.Status.Text = "Playing"; $ui.Media.Play() })
$ui.VolBar.Value = 0.8
$ui.Media.Volume = $ui.VolBar.Value
Write-Host "Window: $($win.Title) $($ui.Status.Text) $($ui.Media.Volume)"
$accent = (New-Object Windows.Media.BrushConverter).ConvertFrom("#3B9EFF")
if ($Verbose) { [void]$win.ShowDialog() }
Write-Host "Done"
