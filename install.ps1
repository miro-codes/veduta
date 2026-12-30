# Installs Veduta on Windows 10 and 11. Paste this line into PowerShell:
#
#   irm https://raw.githubusercontent.com/miro-codes/veduta/main/install.ps1 | iex
#
# It fetches the program from the releases on GitHub, compares its checksum, puts it into
# %LOCALAPPDATA%\Programs\Veduta and adds that folder to your PATH, so that the name is enough
# to start it. Nothing needs administrator rights.
#
# $env:VEDUTA_DIR      where to put the program instead
# $env:VEDUTA_VERSION  which version to take, such as v0.1.0 (otherwise the newest)

& {
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'  # The progress bar makes old PowerShells very slow.
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072

    $releases = 'https://github.com/miro-codes/veduta/releases'
    $from = if ($env:VEDUTA_VERSION) { "$releases/download/$env:VEDUTA_VERSION" } else { "$releases/latest/download" }
    $dir = if ($env:VEDUTA_DIR) { $env:VEDUTA_DIR } else { Join-Path $env:LOCALAPPDATA 'Programs\Veduta' }
    # 40 stands for AVX2, which processors from before about 2013 do not have. 41 stands for AVX-512. The first
    # processors with it cannot multiply bytes yet: Skylake-X, Cannon Lake and Xeon Phi, by their numbers.
    $system = Add-Type -PassThru -Name Kernel -Namespace Veduta -MemberDefinition '[DllImport("kernel32.dll")] public static extern bool IsProcessorFeaturePresent(uint feature);'
    $kind = if (-not $system::IsProcessorFeaturePresent(40)) { '-compatible' }
        elseif (-not $system::IsProcessorFeaturePresent(41)) { '' }
        elseif ($env:PROCESSOR_IDENTIFIER -match 'Family 6 Model (85 Stepping [0-4]|87|102|133)\b') { '' }
        else { '-avx512' }
    $file = "veduta-windows-x86_64$kind.zip"

    $temp = Join-Path ([IO.Path]::GetTempPath()) "veduta-$([guid]::NewGuid())"
    New-Item -ItemType Directory $temp | Out-Null
    try {
        Write-Host "Fetching $file ..."
        Invoke-WebRequest "$from/$file" -OutFile "$temp\$file" -UseBasicParsing
        Invoke-WebRequest "$from/SHA256SUMS" -OutFile "$temp\SHA256SUMS" -UseBasicParsing
        $sum = (Get-FileHash "$temp\$file" -Algorithm SHA256).Hash.ToLower()
        if ((Get-Content "$temp\SHA256SUMS") -notcontains "$sum  $file") { throw 'The file arrived damaged, please try again.' }
        Expand-Archive "$temp\$file" "$temp\files"
        New-Item -ItemType Directory -Force $dir | Out-Null
        Copy-Item "$temp\files\veduta.exe" $dir -Force
    } finally {
        Remove-Item -Recurse -Force $temp
    }
    Write-Host "Installed $dir\veduta.exe"

    # The raw value, so that entries such as %USERPROFILE%\bin stay as they are.
    $key = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey('Environment', $true)
    $path = @($key.GetValue('Path', '', 'DoNotExpandEnvironmentNames') -split ';' | Where-Object { $_ })
    if ($path -notcontains $dir) {
        $key.SetValue('Path', (($path + $dir) -join ';'), 'ExpandString')
        # Setting a variable the official way tells open programs that something has changed.
        [Environment]::SetEnvironmentVariable('VEDUTA_INSTALLED', $null, 'User')
    }
    $key.Close()
    if (($env:Path -split ';') -notcontains $dir) { $env:Path += ";$dir" }

    Write-Host "`nTry it:`n  veduta"
}
