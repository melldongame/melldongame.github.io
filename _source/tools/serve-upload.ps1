param([string]$Root, [int]$Port = 8766)
$l = New-Object System.Net.HttpListener
$l.Prefixes.Add("http://localhost:$Port/")
$l.Start()
$types = @{ ".html" = "text/html; charset=utf-8"; ".mp4" = "video/mp4" }
while ($l.IsListening) {
  $c = $l.GetContext()
  $p = [Uri]::UnescapeDataString($c.Request.Url.AbsolutePath).TrimStart("/")
  if ($c.Request.HttpMethod -eq "POST") {
    $fs = [IO.File]::Create((Join-Path $Root "encoded.mp4"))
    $c.Request.InputStream.CopyTo($fs); $fs.Close()
    $c.Response.StatusCode = 200
  } else {
    $f = Join-Path $Root $p
    if (Test-Path -LiteralPath $f -PathType Leaf) {
      $c.Response.ContentType = $types[[IO.Path]::GetExtension($f)]
      $fs = [IO.File]::OpenRead($f); $c.Response.ContentLength64 = $fs.Length
      try { $fs.CopyTo($c.Response.OutputStream) } catch {} finally { $fs.Close() }
    } else { $c.Response.StatusCode = 404 }
  }
  try { $c.Response.Close() } catch {}
}
