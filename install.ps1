# aaronauld/dotfiles: Windows setup. Safe to re-run.
# Usage: powershell -ExecutionPolicy Bypass -File install.ps1

# Not "Stop": Windows PowerShell 5.1 turns any native-command stderr (even warnings) into a fatal error.
$ErrorActionPreference = "Continue"
$Dotfiles = $PSScriptRoot
function Step($msg) { Write-Host "`n> $msg" -ForegroundColor Cyan }
function Refresh-Path { $env:PATH = [Environment]::GetEnvironmentVariable("PATH", "Machine") + ";" + [Environment]::GetEnvironmentVariable("PATH", "User") }

if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Host "winget not found. Install 'App Installer' from the Microsoft Store, then re-run." -ForegroundColor Yellow
    exit 1
}

Step "Tools"
# command on PATH = already installed (however it got there), so skip it
Refresh-Path
$packages = [ordered]@{
    git = "Git.Git"; gh = "GitHub.cli"; node = "OpenJS.NodeJS.LTS"; pnpm = "pnpm.pnpm"; uv = "astral-sh.uv"
    rg = "BurntSushi.ripgrep.MSVC"; fd = "sharkdp.fd"; jq = "jqlang.jq"; fzf = "junegunn.fzf"
}
foreach ($cmd in $packages.Keys) {
    if (Get-Command $cmd -ErrorAction SilentlyContinue) { Write-Host "  ok $cmd"; continue }
    Write-Host "  installing $cmd"
    winget install --id $packages[$cmd] -e --source winget --silent --accept-package-agreements --accept-source-agreements | Out-Null
}
Refresh-Path

Step "Git"
git lfs install | Out-Null
$include = "$Dotfiles\git\.gitconfig" -replace '\\', '/'
if ((git config --global --get-all include.path) -notcontains $include) { git config --global --add include.path $include }
if (-not (git config --global user.name))  { git config --global user.name  (Read-Host "  Git name") }
if (-not (git config --global user.email)) { git config --global user.email (Read-Host "  Git email") }
Write-Host "  git defaults included from $include"

Step "GitHub login"
gh auth status *> $null
if ($LASTEXITCODE -ne 0) { gh auth login --web --git-protocol https }
gh auth setup-git

Step "VS Code"
if (Get-Command code -ErrorAction SilentlyContinue) {
    Get-Content "$Dotfiles\vscode\extensions.txt" | Where-Object { $_ -and $_ -notmatch '^#' } |
        ForEach-Object { code --install-extension $_ --force *> $null }
    $vs = "$env:APPDATA\Code\User\settings.json"
    if (Test-Path $vs) { Copy-Item $vs "$vs.bak" -Force }
    Copy-Item "$Dotfiles\vscode\settings.json" $vs -Force
    Write-Host "  extensions and settings installed"
} else { Write-Host "  'code' not on PATH, skipped. Install VS Code and re-run." -ForegroundColor Yellow }

Step "Font"
if (Get-Command scoop -ErrorAction SilentlyContinue) {
    scoop bucket add nerd-fonts *> $null
    scoop install nerd-fonts/FiraCode-NF *> $null
    Write-Host "  FiraCode Nerd Font installed"
} else { Write-Host "  Install FiraCode Nerd Font from https://www.nerdfonts.com/font-downloads" -ForegroundColor Yellow }

Step "Claude Code"
if (-not (Get-Command claude -ErrorAction SilentlyContinue)) {
    Invoke-RestMethod https://claude.ai/install.ps1 | Invoke-Expression
    $env:PATH += ";$HOME\.local\bin"
}
claude update | Out-Null
$config = "$HOME\projects\claude-config"
if (Test-Path "$config\.git") { git -C $config pull --quiet }
else { gh repo clone aaronauld/claude-config $config }
node "$config\install.mjs"

Write-Host "`nDone. Restart your terminal and Claude Code." -ForegroundColor Green
