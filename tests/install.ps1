# Run with pwsh -NoProfile -File ./tests/install.ps1 on Windows.
$ErrorActionPreference = 'Stop'
$sandbox = Join-Path ([IO.Path]::GetTempPath()) "skills-test-$([guid]::NewGuid())"
$repo = Join-Path $sandbox 'test repo'
$originalProfile = $env:USERPROFILE
$originalHome = $env:HOME

function Assert-Condition([bool]$Value, [string]$Message) {
    if (!$Value) { throw $Message }
}

function Assert-Junction($Path, $Target) {
    $item = Get-Item -Force -LiteralPath $Path
    Assert-Condition ($item.LinkType -eq 'Junction' -and $item.Target -eq $Target) "Wrong junction at $Path"
}

function Assert-NoTemplates {
    foreach ($profilePath in '.claude', '.codex', '.gemini\config', '.claude-clean') {
        foreach ($name in 'templates', 'nested') {
            Assert-Condition (!(Test-Path "$env:USERPROFILE\$profilePath\skills\$name")) "Linked template $name"
        }
    }
}

try {
    $env:HOME = $env:USERPROFILE = Join-Path $sandbox 'test home'
    foreach ($path in $env:USERPROFILE, "$repo\alpha", "$repo\beta", "$repo\ignored", "$repo\templates\nested") {
        [void][IO.Directory]::CreateDirectory($path)
    }
    Copy-Item -LiteralPath "$PSScriptRoot\..\install.ps1" -Destination $repo
    Set-Content -LiteralPath "$repo\alpha\SKILL.md" 'one'
    Set-Content -LiteralPath "$repo\beta\SKILL.md" 'two'
    Set-Content -LiteralPath "$repo\templates\nested\SKILL.md" 'template'
    & "$repo\install.ps1"
    Assert-Condition (!(Test-Path "$env:USERPROFILE\.claude-clean")) 'Created optional profile'
    foreach ($profilePath in '.claude', '.codex', '.gemini\config') {
        $skills = "$env:USERPROFILE\$profilePath\skills"
        foreach ($name in 'alpha', 'beta') {
            Assert-Junction "$skills\$name" "$repo\$name"
        }
        Assert-Condition (!(Test-Path "$skills\ignored")) 'Linked a non-skill'
    }
    Assert-Condition (!(& "$repo\install.ps1")) 'Unexpected changes on rerun'
    Assert-NoTemplates
    & "$repo\install.ps1" -Force
    Assert-NoTemplates

    $env:HOME = $env:USERPROFILE = Join-Path $sandbox 'migration'
    $clean = "$env:USERPROFILE\.claude-clean\skills"
    $codex = "$env:USERPROFILE\.codex\skills"
    $claude = "$env:USERPROFILE\.claude\skills"
    $outside = "$sandbox\outside"
    foreach ($path in "$clean\beta", $codex, $claude, $outside, "$env:USERPROFILE\.gemini", "$sandbox\absent") {
        [void][IO.Directory]::CreateDirectory($path)
    }
    Copy-Item -LiteralPath "$repo\alpha" -Destination $clean -Recurse
    New-Item -ItemType HardLink -Path "$clean\beta\SKILL.md" -Target "$repo\beta\SKILL.md" | Out-Null
    Copy-Item -LiteralPath "$repo\alpha", "$repo\beta" -Destination $codex -Recurse
    Set-Content -LiteralPath "$codex\alpha\SKILL.md" 'local'
    Set-Content -LiteralPath "$codex\beta\.notes" 'private'
    (Get-Item -LiteralPath "$codex\beta\.notes").Attributes = 'Hidden'
    Set-Content -LiteralPath "$outside\sentinel" 'keep'
    New-Item -ItemType Junction -Path "$claude\alpha" -Target $outside | Out-Null
    New-Item -ItemType Junction -Path "$claude\beta" -Target "$sandbox\absent" | Out-Null
    [IO.Directory]::Delete("$sandbox\absent")
    New-Item -ItemType Junction -Path "$env:USERPROFILE\.gemini\config" -Target $outside | Out-Null

    $messages = & "$repo\install.ps1" 3>&1
    Assert-Condition (!!($messages -match 'Skipping local content')) 'Expected a warning'
    Assert-Junction "$clean\alpha" "$repo\alpha"
    Assert-Junction "$clean\beta" "$repo\beta"
    Assert-Condition ((Get-Content "$codex\alpha\SKILL.md") -eq 'local') 'Changed local edits'
    Assert-Condition ((Get-Content "$codex\beta\.notes" -Force) -eq 'private') 'Lost hidden file'
    Assert-Junction "$claude\alpha" $outside
    Assert-Junction "$claude\beta" "$sandbox\absent"
    Assert-NoTemplates

    & "$repo\install.ps1" -Force
    Assert-NoTemplates
    foreach ($name in 'alpha', 'beta') {
        Assert-Junction "$codex\$name" "$repo\$name"
        Assert-Junction "$claude\$name" "$repo\$name"
    }
    Assert-Condition ((Get-Content "$outside\sentinel") -eq 'keep') 'Changed link target'
    Assert-Condition (!(Test-Path "$outside\skills")) 'Followed linked parent'
    Assert-Condition ((Get-Content "$repo\alpha\SKILL.md") -eq 'one') 'Changed source'
    $backups = Get-ChildItem -LiteralPath $env:USERPROFILE -Filter '.agent-skills-backup.*' -Force
    $saved = $backups | Get-ChildItem -Force | Where-Object { !$_.LinkType }
    Assert-Condition ('local' -in ($saved | Get-ChildItem -Filter SKILL.md | Get-Content)) 'Lost edits'
    Assert-Condition ('private' -in ($saved | Get-ChildItem -Filter .notes -Force | Get-Content -Force)) 'Lost notes'
    Write-Output 'Junction tests passed'
} finally {
    $env:USERPROFILE = $originalProfile
    $env:HOME = $originalHome
    if ([IO.Directory]::Exists($sandbox)) {
        Get-ChildItem -LiteralPath $sandbox -Recurse -Force -Attributes ReparsePoint |
            ForEach-Object { $_.Delete() }
        [IO.Directory]::Delete($sandbox, $true)
    }
}
