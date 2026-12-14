$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

if (Get-Process devenv -ErrorAction SilentlyContinue) {
    throw 'Hay dong Visual Studio roi chay lai.'
}

$url = 'https://github.com/oneone404/webforms-builder-vs2017/releases/download/v1.3.0/WebFormsBuilder_VS2017.vsix'
$file = Join-Path $env:TEMP 'WebFormsBuilder_VS2017.vsix'

Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $file
Start-Process -FilePath $file
