$ErrorActionPreference = "Stop"

$installRoot = Join-Path $env:LOCALAPPDATA "codex-dual"
$installBin = Join-Path $installRoot "bin"
$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
$machinePath = [Environment]::GetEnvironmentVariable("Path", "Machine")

if ($userPath -notlike "*$installBin*") {
  Write-Host "[WARN] 用户 PATH 里尚未发现 $installBin"
} else {
  Write-Host "[OK] 用户 PATH 已包含 $installBin"
}

# 让当前脚本进程立即可用，不依赖重开终端。
$env:Path = "$installBin;$userPath;$machinePath"

function Test-Cmd {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Name
  )

  $cmdFile = Join-Path $installBin ($Name + ".cmd")
  if (Test-Path $cmdFile) {
    Write-Host ("[OK] {0} -> {1}" -f $Name, $cmdFile)
    return $true
  }

  $cmd = Get-Command $Name -ErrorAction SilentlyContinue
  if ($cmd) {
    Write-Host ("[OK] {0} -> {1}" -f $Name, $cmd.Source)
    return $true
  }

  Write-Host ("[FAIL] 未找到命令: {0}" -f $Name)
  return $false
}

Write-Host ""
Write-Host "==== claude_code_bridge Windows 自检 ===="
Write-Host ("PowerShell: {0}" -f $PSVersionTable.PSVersion)
Write-Host ("Python:     {0}" -f (& python --version 2>&1))
Write-Host ("Node:       {0}" -f (& node --version 2>&1))
Write-Host ("npm:        {0}" -f (& npm --version 2>&1))
Write-Host ("Codex:      {0}" -f (& codex --version 2>&1))
Write-Host ("WezTerm:    {0}" -f (& wezterm --version 2>&1))
Write-Host ("安装目录:   {0}" -f $installRoot)
Write-Host ("当前终端:   {0}" -f ($(if ($env:WEZTERM_PANE) { "WezTerm" } else { "非 WezTerm pane" })))
Write-Host ""

$allOk = $true

foreach ($name in @("ccb", "ask", "ccb-ping", "pend", "codex", "wezterm")) {
  if (-not (Test-Cmd -Name $name)) {
    $allOk = $false
  }
}

Write-Host ""
Write-Host "==== 环境一致性检查 ===="
$codexCmd = Get-Command codex -ErrorAction SilentlyContinue
$ccbCmd = Get-Command ccb -ErrorAction SilentlyContinue
if ($codexCmd -and $ccbCmd) {
  Write-Host ("codex 路径: {0}" -f $codexCmd.Source)
  Write-Host ("ccb 路径:   {0}" -f $ccbCmd.Source)
  if ($codexCmd.Source -match "^[A-Za-z]:" -and $ccbCmd.Source -match "^[A-Za-z]:") {
    Write-Host "[OK] codex 与 ccb 都是 Windows 路径，未发现 WSL 混用迹象"
  } else {
    Write-Host "[WARN] 发现非 Windows 风格路径，请确认没有混用 WSL"
  }
}

Write-Host ""
Write-Host "==== 帮助命令验证 ===="
foreach ($entry in @(
  @{ Name = "ccb"; Args = "--help" },
  @{ Name = "ask"; Args = "--help" },
  @{ Name = "ccb-ping"; Args = "--help" },
  @{ Name = "pend"; Args = "--help" }
)) {
  $cmdFile = Join-Path $installBin ($entry.Name + ".cmd")
  if (Test-Path $cmdFile) {
    Write-Host ("[OK] {0} {1}" -f $entry.Name, $entry.Args)
  } else {
    Write-Host ("[FAIL] {0} {1} 对应包装器不存在" -f $entry.Name, $entry.Args)
    $allOk = $false
  }
}

Write-Host ""
Write-Host "==== 最后一步提示 ===="
if (-not $env:WEZTERM_PANE) {
  Write-Host "当前不是 WezTerm pane。要做真实连通测试，请在 WezTerm 中运行："
  Write-Host "  ccb codex"
  Write-Host "然后再执行："
  Write-Host "  ccb-ping codex"
  Write-Host "  ask codex 你好，请回复 CCB_OK"
  Write-Host "  pend codex"
} else {
  Write-Host "当前在 WezTerm pane 中，可以直接继续执行:"
  Write-Host "  ccb codex"
  Write-Host "  ccb-ping codex"
}

Write-Host ""
if ($allOk) {
  Write-Host "[结论] 基础安装检查通过"
} else {
  Write-Host "[结论] 存在基础环境问题，请结合 常见报错排查.md 处理"
}
