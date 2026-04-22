param(
    [string]$url
)

if (-not $url) { exit }

Add-Type -AssemblyName System.Web
Add-Type -AssemblyName PresentationFramework

# --- Load config file ---
$configPath = Join-Path $PSScriptRoot "mber_config.txt"

if (-not (Test-Path $configPath)) {
    [System.Windows.MessageBox]::Show(
        "Config file not found:`n$configPath`n`nPlease create mber_config.txt in the same folder as this script.",
        "MBER Opener", "OK", "Error"
    )
    exit
}

$config = @{}
Get-Content $configPath | ForEach-Object {
    $line = $_.Trim()
    if ($line -and -not $line.StartsWith("#")) {
        $parts = $line -split "=", 2
        if ($parts.Length -eq 2) {
            $config[$parts[0].Trim()] = $parts[1].Trim()
        }
    }
}

# --- Validate required config keys ---
$required = @("SERVER", "LOG_PATH")
foreach ($key in $required) {
    if (-not $config.ContainsKey($key)) {
        [System.Windows.MessageBox]::Show(
            "Missing required config value: $key`n`nPlease check mber_config.txt.",
            "MBER Opener", "OK", "Error"
        )
        exit
    }
}

$server  = $config["SERVER"]
$logPath = $config["LOG_PATH"]

# --- Parse URL ---
$url = $url.Trim('"')
$path = $null

if ($url.StartsWith("mber://open/?path=")) {
    $path = $url.Substring("mber://open/?path=".Length)
    $path = [System.Web.HttpUtility]::UrlDecode($path)
}
elseif ($url.StartsWith("mber://open?path=")) {
    $path = $url.Substring("mber://open?path=".Length)
    $path = [System.Web.HttpUtility]::UrlDecode($path)
}
elseif ($url.StartsWith("mber://")) {
    $path = $url.Substring(7)
}
else {
    $path = $url
}

$path = $path.Trim('"')
$path = $path -replace '/', '\'

if ($path.StartsWith("\") -and -not $path.StartsWith("\\")) {
    $path = "\" + $path
}

# --- Whitelist check ---
if (-not $path.StartsWith($server)) {
    [System.Windows.MessageBox]::Show(
        "Blocked: path is not on an authorized server.`n$path",
        "MBER Opener", "OK", "Warning"
    )
    exit
}

# --- Audit log ---
$logEntry = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') | $env:USERNAME | $path"
Add-Content $logPath $logEntry

# --- Open file or folder ---
if (Test-Path $path) {
    $item = Get-Item $path

    if ($item.PSIsContainer) {
        Start-Process explorer.exe $path
    } else {
        $ext = [System.IO.Path]::GetExtension($path).ToLower()
        switch ($ext) {
            ".docx" { Start-Process "WINWORD.EXE" "`"$path`"" }
            ".doc"  { Start-Process "WINWORD.EXE" "`"$path`"" }
            ".pdf"  { Start-Process $path }
            default { Start-Process $path }
        }
    }
} else {
    [System.Windows.MessageBox]::Show(
        "Path not found:`n$path`n`nAre you connected to the network/VPN?",
        "MBER Opener", "OK", "Warning"
    )
}
