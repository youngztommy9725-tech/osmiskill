# OSMI SKILLS — Windows PowerShell Auto-Installer (TOKENS SKILLS + MEMORIES SKILLS)
# Usage: $env:OSMI_AGENT="claude"; $env:OSMI_PACK="both"; irm https://osmiskill.vercel.app/install.ps1 | iex
$ErrorActionPreference = "Stop"

$BaseUrl = if ($env:OSMI_BASE_URL) { $env:OSMI_BASE_URL } else { "https://osmiskill.vercel.app" }
$Agent = if ($env:OSMI_AGENT) { $env:OSMI_AGENT } else { "claude" }
$Pack = if ($env:OSMI_PACK) { $env:OSMI_PACK } else { "tokens" }

$TokensSha = "e856290e5cf6dcbb83fa9bfd4584327c9eb6e087f6d1a70a93e8e898442a5f00"
$MemoriesSha = "b5f9a7fce1606e255988b14c753edd8c4789c54529003df3411ea918db0de547"

function Install-Pack($Slug, $Remote, $ExpectedSha) {
  $TmpFile = Join-Path $env:TEMP ("osmi-skill-" + [guid]::NewGuid().ToString() + ".md")
  try {
    Invoke-WebRequest -Uri "$BaseUrl/$Remote" -OutFile $TmpFile -UseBasicParsing
    $GotSha = (Get-FileHash -Path $TmpFile -Algorithm SHA256).Hash.ToLower()
    if ($GotSha -ne $ExpectedSha) { throw "SHA-256 mismatch for $Remote" }

    function Copy-Dest($Label, $Dest) {
      New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Dest) | Out-Null
      Copy-Item -Path $TmpFile -Destination $Dest -Force
      Write-Host ("  [OK] {0,-22} -> {1}" -f $Label, $Dest)
    }

    switch ($Agent) {
      "antigravity" { Copy-Dest "Antigravity ($Slug)" (Join-Path $HOME ".agent\skills\$Slug\SKILL.md") }
      "claude"      { Copy-Dest "Claude Code ($Slug)" (Join-Path $HOME ".claude\skills\$Slug\SKILL.md") }
      "codex"       { Copy-Dest "Codex CLI ($Slug)"   (Join-Path $HOME ".codex\skills\$Slug\SKILL.md") }
      "opencode"    { Copy-Dest "OpenCode ($Slug)"    (Join-Path $HOME ".config\opencode\skills\$Slug\SKILL.md") }
      "cursor"      { Copy-Dest "Cursor ($Slug)"      ".\.cursor\rules\$Slug.mdc" }
      "all" {
        Copy-Dest "Antigravity ($Slug)" (Join-Path $HOME ".agent\skills\$Slug\SKILL.md")
        Copy-Dest "Claude Code ($Slug)" (Join-Path $HOME ".claude\skills\$Slug\SKILL.md")
        Copy-Dest "Codex CLI ($Slug)"   (Join-Path $HOME ".codex\skills\$Slug\SKILL.md")
        Copy-Dest "OpenCode ($Slug)"    (Join-Path $HOME ".config\opencode\skills\$Slug\SKILL.md")
      }
      default { throw "Unknown agent: $Agent" }
    }
  } finally {
    Remove-Item -Force -ErrorAction SilentlyContinue $TmpFile
  }
}

switch ($Pack) {
  "tokens"   { Install-Pack "save-your-token" "SKILL.md" $TokensSha }
  "memories" { Install-Pack "osmi-memory" "MEMORY_SKILL.md" $MemoriesSha }
  "both" {
    Install-Pack "save-your-token" "SKILL.md" $TokensSha
    Install-Pack "osmi-memory" "MEMORY_SKILL.md" $MemoriesSha
  }
  default { throw "Unknown pack: $Pack" }
}
Write-Host "`nDone. Triggers: eco | eco:strict | eco:audit | mem | mem:search | mem:prune"
