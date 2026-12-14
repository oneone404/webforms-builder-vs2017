$ErrorActionPreference = 'Stop'

[Net.ServicePointManager]::SecurityProtocol =
    [Net.ServicePointManager]::SecurityProtocol -bor
    [Net.SecurityProtocolType]::Tls12

function Find-VsixInstaller {
    $roots = @(
        ${env:ProgramFiles(x86)}
        $env:ProgramW6432
        $env:ProgramFiles
    ) | Where-Object { $_ } | Select-Object -Unique

    $instances = @()

    foreach ($root in $roots) {
        $vswhere = Join-Path $root `
            'Microsoft Visual Studio\Installer\vswhere.exe'

        if (!(Test-Path -LiteralPath $vswhere)) {
            continue
        }

        try {
            $json = & $vswhere -products '*' `
                -version '[15.0,16.0)' -format json

            if ($LASTEXITCODE -eq 0) {
                $instances = @($json | ConvertFrom-Json)
            }
        }
        catch {
            $instances = @()
        }

        if ($instances.Count -gt 0) {
            break
        }
    }

    if ($instances.Count -eq 0) {
        foreach ($root in $roots) {
            foreach ($edition in @(
                'Community'
                'Professional'
                'Enterprise'
            )) {
                $vsRoot = Join-Path $root `
                    "Microsoft Visual Studio\2017\$edition"

                $devenv = Join-Path $vsRoot 'Common7\IDE\devenv.exe'

                if (Test-Path -LiteralPath $devenv) {
                    $instances += [pscustomobject]@{
                        installationPath = $vsRoot
                    }
                }
            }
        }
    }

    if ($instances.Count -eq 0) {
        throw 'Khong tim thay Visual Studio 2017 tren may.'
    }

    $candidates = @()

    foreach ($root in $roots) {
        $base = Join-Path $root 'Microsoft Visual Studio\Installer'

        $service = Join-Path $base `
            'resources\app\ServiceHub\Services\Microsoft.VisualStudio.Setup.Service'

        $candidates += Join-Path $service `
            'VsixInstaller\VSIXInstaller.exe'

        $candidates += Join-Path $service 'VSIXInstaller.exe'
        $candidates += Join-Path $base 'VSIXInstaller.exe'
    }

    foreach ($instance in $instances) {
        $candidates += Join-Path $instance.installationPath `
            'Common7\IDE\VSIXInstaller.exe'
    }

    foreach ($candidate in ($candidates | Select-Object -Unique)) {
        if (Test-Path -LiteralPath $candidate -PathType Leaf) {
            return $candidate
        }
    }

    throw 'Khong tim thay VSIX Installer. Hay Repair Visual Studio Installer.'
}

if (Get-Process devenv -ErrorAction SilentlyContinue) {
    throw 'Hay luu bai va dong Visual Studio, sau do chay lai.'
}

$installer = Find-VsixInstaller

$folder = Join-Path $env:TEMP (
    'WebFormsBuilder-' + [Guid]::NewGuid().ToString('N')
)

New-Item -ItemType Directory -Path $folder | Out-Null

$file = Join-Path $folder 'WebFormsBuilder_VS2017.vsix'

$url = 'https://github.com/oneone404/webforms-builder-vs2017/releases/download/v1.3.0/WebFormsBuilder_VS2017.vsix'

Write-Host 'Dang tai Web Forms Builder...'

Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $file

$info = New-Object System.Diagnostics.ProcessStartInfo
$info.FileName = $installer
$info.Arguments = '"' + $file + '"'
$info.UseShellExecute = $false
$info.CreateNoWindow = $true
$info.WindowStyle = [System.Diagnostics.ProcessWindowStyle]::Normal

$process = [System.Diagnostics.Process]::Start($info)
$process.Dispose()

Write-Host 'Da mo VSIX Installer. Chon Install de cai dat.'
