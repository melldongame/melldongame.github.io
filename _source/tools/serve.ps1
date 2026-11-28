param([string]$Root, [int]$Port = 8765)
$l = New-Object System.Net.HttpListener
$l.Prefixes.Add("http://localhost:$Port/")
$l.Start()
$types = @{ ".html" = "text/html; charset=utf-8"; ".jpg" = "image/jpeg"; ".svg" = "image/svg+xml"; ".png" = "image/png"; ".gif" = "image/gif"; ".mp4" = "video/mp4" }
while ($l.IsListening) {
  $c = $l.GetContext()
  $p = [Uri]::UnescapeDataString($c.Request.Url.AbsolutePath).TrimStart("/")
  if ($p -eq "") { $p = "index.html" }
  $f = Join-Path $Root $p
  if (Test-Path -LiteralPath $f -PathType Leaf) {
    $b = [IO.File]::ReadAllBytes($f)
    $c.Response.ContentType = $types[[IO.Path]::GetExtension($f)]
    $c.Response.OutputStream.Write($b, 0, $b.Length)
  } else { $c.Response.StatusCode = 404 }
  $c.Response.Close()
}
