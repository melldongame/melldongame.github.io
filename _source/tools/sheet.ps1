param([string]$Dir, [string]$Out, [int]$Cols = 3, [int]$CellW = 400)
Add-Type -AssemblyName System.Drawing
$files = Get-ChildItem -LiteralPath $Dir -File | Sort-Object Name
$imgs = $files | ForEach-Object { [System.Drawing.Image]::FromFile($_.FullName) }
$cellH = [int]($CellW * ($imgs | ForEach-Object { $_.Height / $_.Width } | Measure-Object -Maximum).Maximum) + 22
$rows = [math]::Ceiling($files.Count / $Cols)
$bmp = New-Object System.Drawing.Bitmap(($Cols * ($CellW + 8)), ($rows * ($cellH + 8)))
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.InterpolationMode = "HighQualityBicubic"; $g.Clear([System.Drawing.Color]::White)
$font = New-Object System.Drawing.Font("Malgun Gothic", 10)
for ($i = 0; $i -lt $files.Count; $i++) {
  $x = ($i % $Cols) * ($CellW + 8); $y = [math]::Floor($i / $Cols) * ($cellH + 8)
  $h = [int]($CellW * $imgs[$i].Height / $imgs[$i].Width)
  $g.DrawImage($imgs[$i], $x, $y + 20, $CellW, $h)
  $g.DrawString(("{0}. {1}" -f ($i + 1), $files[$i].BaseName), $font, [System.Drawing.Brushes]::Black, $x, $y)
}
$bmp.Save($Out, [System.Drawing.Imaging.ImageFormat]::Jpeg)
$imgs | ForEach-Object { $_.Dispose() }
