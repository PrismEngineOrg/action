$ErrorActionPreference = 'Stop'

$group = switch ($env:PRISM_PLATFORM) {
    '3ds' { '3ds-dev' }
    'nds' { 'nds-dev' }
    'wii' { 'wii-dev' }
    'gamecube' { 'gamecube-dev' }
    'wiiu' { 'wiiu-dev' }
    'switch' { 'switch-dev' }
    default { throw "No DevkitPro package maps to '$($env:PRISM_PLATFORM)'." }
}

$release = Invoke-RestMethod -Uri 'https://api.github.com/repos/devkitPro/installer/releases/latest'
$asset = $release.assets | Where-Object { $_.name -match '\.exe$' } | Select-Object -First 1
if (-not $asset) { throw 'Could not find the official DevkitPro Windows updater.' }
$installer = Join-Path $env:RUNNER_TEMP $asset.name
Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $installer
$process = Start-Process -FilePath $installer -ArgumentList '/S' -Wait -PassThru
if ($process.ExitCode -ne 0) { throw "DevkitPro updater exited with code $($process.ExitCode)." }

$root = 'C:\devkitPro'
$bash = Join-Path $root 'msys2\usr\bin\bash.exe'
if (-not (Test-Path -LiteralPath $bash)) { throw "DevkitPro MSYS2 was not installed at '$bash'." }
$env:PATH = "$root\msys2\usr\bin;$root\devkitARM\bin;$root\devkitPPC\bin;$env:PATH"
$env:MSYS2_ARG_CONV_EXCL = '-D'
if ($env:GITHUB_ENV) {
    "DEVKITPRO=/opt/devkitpro" | Out-File $env:GITHUB_ENV -Encoding utf8 -Append
    "DEVKITARM=/opt/devkitpro/devkitARM" | Out-File $env:GITHUB_ENV -Encoding utf8 -Append
    "DEVKITPPC=/opt/devkitpro/devkitPPC" | Out-File $env:GITHUB_ENV -Encoding utf8 -Append
    "MSYS2_ARG_CONV_EXCL=-D" | Out-File $env:GITHUB_ENV -Encoding utf8 -Append
    "PATH=$root\msys2\usr\bin;$root\devkitARM\bin;$root\devkitPPC\bin;$env:PATH" | Out-File $env:GITHUB_ENV -Encoding utf8 -Append
}
& $bash -lc "pacman -S --noconfirm --needed cmake $group"
if ($LASTEXITCODE -ne 0) { throw "DevkitPro package install failed: $group" }
