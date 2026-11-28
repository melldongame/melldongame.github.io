# Builds the published site in the repo root from _source/game-ui-portfolio.html.
# Writes index.html, og-image.jpg, favicon.svg, .nojekyll and images/*/icon.jpg (from icon.png).
# Usage (from the repo root): powershell -ExecutionPolicy Bypass -File _source\build.ps1
param([string]$SiteUrl = "https://melldongame.github.io")

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing
$src = $PSScriptRoot
$root = Split-Path $src -Parent
$utf8 = New-Object System.Text.UTF8Encoding($false)

function New-RoundedPath([float]$x, [float]$y, [float]$s, [float]$r) {
  $p = New-Object System.Drawing.Drawing2D.GraphicsPath
  $d = $r * 2
  $p.AddArc($x, $y, $d, $d, 180, 90)
  $p.AddArc($x + $s - $d, $y, $d, $d, 270, 90)
  $p.AddArc($x + $s - $d, $y + $s - $d, $d, $d, 0, 90)
  $p.AddArc($x, $y + $s - $d, $d, $d, 90, 90)
  $p.CloseFigure()
  return $p
}

function Set-Quality($g) {
  $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
  $g.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
  $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
}

function Save-Jpeg($bmp, [string]$path, [int]$quality) {
  $codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq "image/jpeg" }
  $params = New-Object System.Drawing.Imaging.EncoderParameters(1)
  $params.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, [long]$quality)
  $bmp.Save($path, $codec, $params)
}

# 1. Icons: images/<game>/icon.png (original) -> icon.jpg, 320px
foreach ($f in Get-ChildItem (Join-Path $root "images") -Recurse -Filter "icon.png") {
  $img = [System.Drawing.Image]::FromFile($f.FullName)
  $bmp = New-Object System.Drawing.Bitmap(320, 320)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  Set-Quality $g
  $g.Clear([System.Drawing.Color]::White)
  $g.DrawImage($img, 0, 0, 320, 320)
  Save-Jpeg $bmp (Join-Path $f.DirectoryName "icon.jpg") 86
  $g.Dispose(); $bmp.Dispose(); $img.Dispose()
}

# 2. Read the page and the project order from it
$html = [System.IO.File]::ReadAllText((Join-Path $src "game-ui-portfolio.html"), $utf8)
$companyBlock = [regex]::Match($html, "const companies = \[([\s\S]*?)\];").Groups[1].Value
$iconOf = @{}
foreach ($m in [regex]::Matches($html, 'id: "([^"]+)"[^}]*?icon: "([^"]+)"')) {
  $iconOf[$m.Groups[1].Value] = Join-Path $root ($m.Groups[2].Value -replace "\.jpg$", ".png")
}
$order = [regex]::Matches($companyBlock, '"([a-z0-9-]+)"') | ForEach-Object { $_.Groups[1].Value } |
  Where-Object { $iconOf[$_] -and (Test-Path $iconOf[$_]) }
$studios = [regex]::Matches($companyBlock, 'name: "([^"]+)"') | ForEach-Object { $_.Groups[1].Value } | Where-Object { $_ -ne "개인작업물" }

# 3. Link preview image, 1200x630
$W = 1200; $H = 630
$og = New-Object System.Drawing.Bitmap($W, $H)
$g = [System.Drawing.Graphics]::FromImage($og)
Set-Quality $g
$g.Clear([System.Drawing.Color]::FromArgb(243, 244, 242))
$ink = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(21, 23, 21))
$muted = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(105, 112, 104))
$accent = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(46, 85, 230))
$g.DrawString("GAME UI DESIGNER", (New-Object System.Drawing.Font("Consolas", 20)), $accent, 72, 214)
$g.DrawString("Jeon Sang", (New-Object System.Drawing.Font("Segoe UI", 54, [System.Drawing.FontStyle]::Bold)), $ink, 64, 252)
$g.DrawString("Cheol", (New-Object System.Drawing.Font("Segoe UI", 54, [System.Drawing.FontStyle]::Bold)), $ink, 64, 330)
$g.DrawString("$($order.Count) projects  ·  $($studios.Count) studios", (New-Object System.Drawing.Font("Consolas", 18)), $muted, 72, 432)

$cols = 4; $size = 112; $gap = 20
$rows = [math]::Ceiling($order.Count / $cols)
if ($rows -gt 4) { $cols = 5; $size = 96; $rows = [math]::Ceiling($order.Count / $cols) }
$gridW = $cols * $size + ($cols - 1) * $gap
$gridH = $rows * $size + ($rows - 1) * $gap
$x0 = $W - 72 - $gridW; $y0 = [int](($H - $gridH) / 2)
for ($i = 0; $i -lt $order.Count; $i++) {
  $x = $x0 + ($i % $cols) * ($size + $gap)
  $y = $y0 + [math]::Floor($i / $cols) * ($size + $gap)
  $img = [System.Drawing.Image]::FromFile($iconOf[$order[$i]])
  $path = New-RoundedPath $x $y $size ($size * 0.22)
  $g.SetClip($path)
  $g.DrawImage($img, [float]$x, [float]$y, [float]$size, [float]$size)
  $g.ResetClip()
  $img.Dispose(); $path.Dispose()
}
$g.Dispose()
Save-Jpeg $og (Join-Path $root "og-image.jpg") 88
$og.Dispose()

# 4. Static files
[System.IO.File]::WriteAllText((Join-Path $root ".nojekyll"), "", $utf8)
$favicon = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"><rect width="64" height="64" rx="14" fill="#151715"/><rect x="12" y="12" width="17" height="17" rx="4" fill="#2E55E6"/><rect x="35" y="12" width="17" height="17" rx="4" fill="#F3F4F2"/><rect x="12" y="35" width="17" height="17" rx="4" fill="#F3F4F2"/><rect x="35" y="35" width="17" height="17" rx="4" fill="#F3F4F2"/></svg>'
[System.IO.File]::WriteAllText((Join-Path $root "favicon.svg"), $favicon, $utf8)

# 5. index.html = page wrapped in a full document with link-preview tags
$base = $SiteUrl.TrimEnd("/")
$ogImage = if ($base) { "$base/og-image.jpg" } else { "og-image.jpg" }
$title = [regex]::Match($html, "<title>(.*?)</title>").Groups[1].Value
$desc = "Game UI Designer Jeon Sang Cheol · $($studios -join ', ') 실무와 개인작업물을 담은 모바일 게임 $($order.Count)개의 UI 포트폴리오"

$split = $html.IndexOf('<div class="wrap">')
$headPart = $html.Substring(0, $split).Trim()
$bodyPart = $html.Substring($split).Trim()

$meta = @"
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<meta name="description" content="$desc">
<meta property="og:type" content="website">
<meta property="og:title" content="$title">
<meta property="og:description" content="$desc">
<meta property="og:image" content="$ogImage">
<meta property="og:image:width" content="1200">
<meta property="og:image:height" content="630">
$(if ($base) { "<meta property=""og:url"" content=""$base/"">" })
<meta name="twitter:card" content="summary_large_image">
<link rel="icon" href="favicon.svg" type="image/svg+xml">
<style>
:root { padding-top: env(safe-area-inset-top, 0px); padding-bottom: env(safe-area-inset-bottom, 0px); }
body { margin: 0; }
img { max-width: 100%; }
[hidden] { display: none !important; }
</style>
"@

$page = "<!doctype html>`n<html lang=""ko"">`n<head>`n$meta`n$headPart`n</head>`n<body>`n$bodyPart`n</body>`n</html>`n"
[System.IO.File]::WriteAllText((Join-Path $root "index.html"), $page, $utf8)
"built: index.html, og-image.jpg ($($order.Count) projects)"
