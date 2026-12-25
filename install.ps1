# SAVE YOUR TOKEN — Windows PowerShell Auto-Installer
# Source: https://osmiskill.vercel.app/SKILL.md
# Usage:  irm https://osmiskill.vercel.app/install.ps1 | iex
# Or:     $env:OSMI_AGENT="claude"; irm https://osmiskill.vercel.app/install.ps1 | iex
$ErrorActionPreference = "Stop"

$SkillUrl = if ($env:OSMI_SKILL_URL) { $env:OSMI_SKILL_URL } else { "https://osmiskill.vercel.app/SKILL.md" }
$ExpectedSha = "e856290e5cf6dcbb83fa9bfd4584327c9eb6e087f6d1a70a93e8e898442a5f00"
$Agent = $env:OSMI_AGENT

if (-not $Agent) {
  Write-Host "`nSAVE YOUR TOKEN — Choose coding agent:"
  Write-Host "  1) Antigravity / OsmiCLI  ($HOME\.agent\skills\save-your-token\SKILL.md)"
  Write-Host "  2) Claude Code            ($HOME\.claude\skills\save-your-token\SKILL.md)"
  Write-Host "  3) Codex CLI              ($HOME\.codex\skills\save-your-token\SKILL.md)"
  Write-Host "  4) OpenCode               ($HOME\.config\opencode\skills\save-your-token\SKILL.md)"
  Write-Host "  5) Cursor (project)       (.\.cursor\rules\save-your-token.mdc)"
  Write-Host "  6) All global agents"
  $c = Read-Host "Select [1-6]"
  switch ($c) {
    "1" { $Agent = "antigravity" }
    "2" { $Agent = "claude" }
    "3" { $Agent = "codex" }
    "4" { $Agent = "opencode" }
    "5" { $Agent = "cursor" }
    "6" { $Agent = "all" }
    default { throw "Aborted." }
  }
}

$TmpFile = Join-Path $env:TEMP ("save-your-token-" + [guid]::NewGuid().ToString() + ".md")
try {
  Invoke-WebRequest -Uri $SkillUrl -OutFile $TmpFile -UseBasicParsing
  $GotSha = (Get-FileHash -Path $TmpFile -Algorithm SHA256).Hash.ToLower()
  if ($GotSha -ne $ExpectedSha) {
    throw "SHA-256 mismatch: expected $ExpectedSha, got $GotSha"
  }

  function Install-Target($Name, $Dest) {
    $Dir = Split-Path -Parent $Dest
    New-Item -ItemType Directory -Force -Path $Dir | Out-Null
    Copy-Item -Path $TmpFile -Destination $Dest -Force
    Write-Host ("  [OK] {0,-14} -> {1}" -f $Name, $Dest)
  }

  switch ($Agent) {
    "antigravity" { Install-Target "Antigravity" (Join-Path $HOME ".agent\skills\save-your-token\SKILL.md") }
    "claude"      { Install-Target "Claude Code" (Join-Path $HOME ".claude\skills\save-your-token\SKILL.md") }
    "codex"       { Install-Target "Codex CLI"   (Join-Path $HOME ".codex\skills\save-your-token\SKILL.md") }
    "opencode"    { Install-Target "OpenCode"    (Join-Path $HOME ".config\opencode\skills\save-your-token\SKILL.md") }
    "cursor"      { Install-Target "Cursor"      ".\.cursor\rules\save-your-token.mdc" }
    "all" {
      Install-Target "Antigravity" (Join-Path $HOME ".agent\skills\save-your-token\SKILL.md")
      Install-Target "Claude Code" (Join-Path $HOME ".claude\skills\save-your-token\SKILL.md")
      Install-Target "Codex CLI"   (Join-Path $HOME ".codex\skills\save-your-token\SKILL.md")
      Install-Target "OpenCode"    (Join-Path $HOME ".config\opencode\skills\save-your-token\SKILL.md")
    }
    default { throw "Unknown agent: $Agent" }
  }
  Write-Host "`nDone. Trigger in chat with: eco | eco:strict | eco:audit"
} finally {
  Remove-Item -Force -ErrorAction SilentlyContinue $TmpFile
}
