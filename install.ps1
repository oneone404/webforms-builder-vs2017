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
