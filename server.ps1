param(
    [int]$Port = 3000,
    [string]$Root = $PSScriptRoot
)

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://127.0.0.1:$Port/")
$listener.Start()
Write-Output "[OK] PowerShell HTTP Server listening on http://127.0.0.1:$Port/ (Root: $Root)"

try {
    while ($listener.IsListening) {
        $ctx = $listener.GetContext()
        $rel = $ctx.Request.Url.AbsolutePath.TrimStart("/")
        if ([string]::IsNullOrEmpty($rel)) { $rel = "index.htm" }
        $filePath = Join-Path $Root ([Uri]::UnescapeDataString($rel))

        if ((Test-Path $filePath -PathType Leaf) -and $filePath.StartsWith($Root)) {
            $ext = [IO.Path]::GetExtension($filePath).ToLower()
            $ct = switch ($ext) {
                ".htm"  { "text/html; charset=utf-8" }
                ".html" { "text/html; charset=utf-8" }
                ".js"   { "application/javascript; charset=utf-8" }
                ".css"  { "text/css; charset=utf-8" }
                ".json" { "application/json; charset=utf-8" }
                ".xlsx" { "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" }
                ".xls"  { "application/vnd.ms-excel" }
                ".csv"  { "text/csv; charset=utf-8" }
                ".png"  { "image/png" }
                default { "application/octet-stream" }
            }
            $ctx.Response.ContentType = $ct
            $bytes = [IO.File]::ReadAllBytes($filePath)
            $ctx.Response.ContentLength64 = $bytes.Length
            $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
        } else {
            $ctx.Response.StatusCode = 404
            $err = [Text.Encoding]::UTF8.GetBytes("404 Not Found")
            $ctx.Response.OutputStream.Write($err, 0, $err.Length)
        }
        $ctx.Response.Close()
    }
} finally {
    $listener.Stop()
}
