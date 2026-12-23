# Install the global rules, the critic agent and the skills for Codex on Windows.
# Safe to run again. It updates the agent and skills and never replaces an existing AGENTS.md.
$ErrorActionPreference = 'Stop'

$codexHome = if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $HOME '.codex' }
$skills = Join-Path (Join-Path $HOME '.agents') 'skills'
$agents = Join-Path $codexHome 'agents'
$source = Join-Path $PSScriptRoot 'home'

New-Item -ItemType Directory -Force -Path $agents, $skills | Out-Null

$rules = Join-Path $codexHome 'AGENTS.md'
$template = Join-Path $source 'AGENTS.md'
if ((Test-Path $rules) -and (Get-Item $rules).Length -gt 0) {
    Write-Host "kept      $rules (compare it with $template)"
} else {
    Copy-Item $template $rules -Force
    Write-Host "installed $rules"
}

Copy-Item (Join-Path (Join-Path $source 'agents') 'critic.toml') $agents -Force
Write-Host "installed $(Join-Path $agents 'critic.toml')"

Get-ChildItem (Join-Path $PSScriptRoot 'skills') -Directory | ForEach-Object {
    $target = Join-Path $skills $_.Name
    New-Item -ItemType Directory -Force -Path $target | Out-Null
    Copy-Item (Join-Path $_.FullName 'SKILL.md') $target -Force
    Write-Host "installed $target"
}
