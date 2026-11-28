param([string]$Src, [string]$Out, [int]$FullW = 1080, [int]$ThumbW = 480)
Add-Type -AssemblyName System.Drawing
$codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq "image/jpeg" }
$ep = New-Object System.Drawing.Imaging.EncoderParameters(1)
$ep.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, [long]84)

function Save-Resized($img, [int]$w, [string]$path) {
  if ($w -gt $img.Width) { $w = $img.Width }
  $h = [int]($img.Height * $w / $img.Width)
  $bmp = New-Object System.Drawing.Bitmap($w, $h)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.InterpolationMode = "HighQualityBicubic"; $g.PixelOffsetMode = "HighQuality"; $g.CompositingQuality = "HighQuality"
  $g.DrawImage($img, 0, 0, $w, $h)
  $bmp.Save($path, $codec, $ep)
  $g.Dispose(); $bmp.Dispose()
}

New-Item -ItemType Directory -Force $Out | Out-Null
$n = 0
foreach ($f in Get-ChildItem -LiteralPath $Src -File | Where-Object { $_.Extension -in ".jpg", ".png" }) {
  $m = [regex]::Match($f.Name, "_([A-Z])[_-](\d+)\.(jpg|png)$")
  $m2 = [regex]::Match($f.Name, "_(\d+)\.(jpg|png)$")
  if ($m.Success) { $id = $m.Groups[1].Value.ToLower() + $m.Groups[2].Value }
  elseif ($m2.Success) { $id = "s" + $m2.Groups[1].Value }
  else { "skip $($f.Name)"; continue }
  $img = [System.Drawing.Image]::FromFile($f.FullName)
  Save-Resized $img $FullW (Join-Path $Out "$id.jpg")
  Save-Resized $img $ThumbW (Join-Path $Out "$id-t.jpg")
  $img.Dispose(); $n++
}
$sum = (Get-ChildItem $Out -Filter "*.jpg" | Where-Object { $_.Name -match "^[a-z]\d+(-t)?\.jpg$" } | Measure-Object Length -Sum).Sum
"{0} images, {1:N1} MB" -f $n, ($sum / 1MB)
