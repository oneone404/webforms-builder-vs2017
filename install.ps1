$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
function Find-VsixInstaller {
    [CmdletBinding()]
    param()
    $roots = @($env:ProgramW6432, ${env:ProgramFiles(x86)}, $env:ProgramFiles) |
        Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -Unique
    $candidates = New-Object 'System.Collections.Generic.List[string]'
    $vs2017 = @()
    foreach ($root in $roots) {
        $where = Join-Path $root 'Microsoft Visual Studio/Installer/vswhere.exe'
        if (!(Test-Path -LiteralPath $where)) { continue }
        $json = & $where -products '*' -version '[15.0,16.0)' -format json -utf8
        if ($LASTEXITCODE -ne 0) { continue }
        $vs2017 = @($json | ConvertFrom-Json)
        if ($vs2017.Count) { break }
    }
    if (!$vs2017.Count) {
        foreach ($root in $roots) {
            foreach ($edition in @('Community', 'Professional', 'Enterprise')) {
                $vsRoot = Join-Path $root ('Microsoft Visual Studio/2017/' + $edition)
                if (Test-Path -LiteralPath (Join-Path $vsRoot 'Common7/IDE/devenv.exe')) {
                    $vs2017 += [pscustomobject]@{ installationPath = $vsRoot }
                }
            }
        }
    }
    if (!$vs2017.Count) { throw 'Khong tim thay Visual Studio 2017. Hay cai VS2017 truoc.' }
    foreach ($root in $roots) {
        $base = Join-Path $root 'Microsoft Visual Studio/Installer'
        $candidates.Add((Join-Path $base 'resources/app/ServiceHub/Services/Microsoft.VisualStudio.Setup.Service/VsixInstaller/VSIXInstaller.exe'))
        $candidates.Add((Join-Path $base 'resources/app/ServiceHub/Services/Microsoft.VisualStudio.Setup.Service/VSIXInstaller.exe'))
        $candidates.Add((Join-Path $base 'VSIXInstaller.exe'))
    }
    foreach ($instance in $vs2017) {
        $candidates.Add((Join-Path $instance.installationPath 'Common7/IDE/VSIXInstaller.exe'))
    }
    foreach ($candidate in ($candidates | Select-Object -Unique)) {
        if (!(Test-Path -LiteralPath $candidate -PathType Leaf)) { continue }
        return $candidate
    }
    throw 'Khong tim thay VSIX Installer. Hay Repair/Update Visual Studio Installer.'
}
Write-Host '1. Cai / cap nhat ban moi nhat'
Write-Host '2. Go Web Forms Builder'

$choice = Read-Host 'Chon 1 hoac 2'

if ($choice -notin @('1', '2')) {
    throw 'Lua chon khong hop le.'
}

if (Get-Process devenv -ErrorAction SilentlyContinue) {
    throw 'Hay luu bai va dong Visual Studio roi chay lai.'
}

$installer = Find-VsixInstaller

if ($choice -eq '1') {
    $folder = Join-Path $env:TEMP (
        'WebFormsBuilder-' + [Guid]::NewGuid().ToString('N')
    )

    New-Item -ItemType Directory -Path $folder | Out-Null

    $file = Join-Path $folder 'WebFormsBuilder_VS2017.vsix'

    $url = 'https://github.com/oneone404/webforms-builder-vs2017/releases/latest/download/WebFormsBuilder_VS2017.vsix'

    Write-Host 'Dang tai ban release moi nhat...'

    Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $file

    $arguments = '"' + $file + '"'
}
else {
    $arguments = '/uninstall:WebFormsBuilder.VS2017.7f6fb276'
}

$info = New-Object System.Diagnostics.ProcessStartInfo
$info.FileName = $installer
$info.Arguments = $arguments
$info.UseShellExecute = $false
$info.CreateNoWindow = $true
$info.WindowStyle = [System.Diagnostics.ProcessWindowStyle]::Normal

$process = [System.Diagnostics.Process]::Start($info)
$process.WaitForExit()
$exitCode = $process.ExitCode
$process.Dispose()

if ($exitCode -eq 0) {
    Write-Host 'Da hoan thanh.'
}
else {
    Write-Host "Bo cai tra ma: $exitCode. Kiem tra thong bao VSIX Installer."
}
