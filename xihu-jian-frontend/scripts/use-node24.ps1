$ErrorActionPreference = 'Stop'

$frontendDir = Split-Path -Parent $PSScriptRoot
$candidates = [System.Collections.Generic.List[string]]::new()

if (-not [string]::IsNullOrWhiteSpace($env:XHLJ_NODE_HOME)) {
    $candidates.Add($env:XHLJ_NODE_HOME)
}
$candidates.Add('D:\NVM\nvm\v24.18.0')

if ($env:NVM_HOME -and (Test-Path -LiteralPath $env:NVM_HOME)) {
    Get-ChildItem -LiteralPath $env:NVM_HOME -Directory -Filter 'v24*' |
        Sort-Object Name -Descending |
        ForEach-Object { $candidates.Add($_.FullName) }
}

$selectedNodeDir = $candidates |
    Where-Object { Test-Path -LiteralPath (Join-Path $_ 'node.exe') } |
    Select-Object -First 1

if ($selectedNodeDir) {
    $env:Path = "$selectedNodeDir;$env:Path"
} else {
    $nodeCmd = Get-Command node -ErrorAction SilentlyContinue
    if (-not $nodeCmd) {
        throw '未找到可用的 Node.js，请设置环境变量 XHLJ_NODE_HOME 指向 Node 22.12+ 目录。'
    }
}

Push-Location -LiteralPath $frontendDir
try {
    $nodeExe = if ($selectedNodeDir) { Join-Path $selectedNodeDir 'node.exe' } else { 'node' }
    $nodeVer = & $nodeExe -v
    Write-Host "[xihu-jian-frontend] 当前进程使用 Node $nodeVer ($selectedNodeDir)" -ForegroundColor Cyan

    if ($args.Count -gt 0) {
        $cmd = $args[0]
        $cmdArgs = if ($args.Count -gt 1) { @($args[1..($args.Count - 1)]) } else { @() }
        if ($selectedNodeDir -and ($cmd -eq 'pnpm') -and (Test-Path -LiteralPath (Join-Path $selectedNodeDir 'pnpm.cmd'))) {
            & (Join-Path $selectedNodeDir 'pnpm.cmd') @cmdArgs
        } else {
            & $cmd @cmdArgs
        }
        exit $LASTEXITCODE
    }
} finally {
    Pop-Location
}
