#requires -Version 7.2
[CmdletBinding()]
param([switch]$Force)

$ErrorActionPreference = 'Stop'
$profileRoot = $env:USERPROFILE
if (!$IsWindows -or ![IO.Path]::IsPathFullyQualified($profileRoot) -or
    ![IO.Directory]::Exists($profileRoot) -or $null -eq [IO.Directory]::GetParent($profileRoot)) {
    throw 'Run on Windows with a valid USERPROFILE.'
}

function Test-PlainCopy($Entry, $Source) {
    if (!$Entry.PSIsContainer -or ($Entry.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        return $false
    }
    $files = @(Get-ChildItem -LiteralPath $Entry.FullName -Force)
    if ($files.Count -ne 1 -or $files[0].Name -cne 'SKILL.md' -or $files[0].PSIsContainer -or
        ($files[0].Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        return $false
    }
    return (Get-FileHash -LiteralPath $files[0].FullName).Hash -eq (Get-FileHash -LiteralPath $Source).Hash
}

$profiles = '.claude', '.codex', '.gemini/config'
if ([IO.Directory]::Exists((Join-Path $profileRoot '.claude-clean'))) {
    $profiles += '.claude-clean'
}
$skills = Get-ChildItem -LiteralPath $PSScriptRoot -Directory -Force -Attributes !ReparsePoint |
    Where-Object {
        $file = [IO.FileInfo]::new((Join-Path $_.FullName 'SKILL.md'))
        $file.Exists -and !($file.Attributes -band [IO.FileAttributes]::ReparsePoint)
    }

:profileLoop foreach ($profilePath in $profiles) {
    $parent = $profileRoot
    foreach ($part in "$profilePath/skills".Split('/')) {
        $parent = Join-Path $parent $part
        $directory = [IO.DirectoryInfo]::new($parent)
        if ($directory.Attributes -ne -1 -and
            (!$directory.Exists -or ($directory.Attributes -band [IO.FileAttributes]::ReparsePoint))) {
            Write-Warning "Skipping conflicting parent $parent"
            continue profileLoop
        }
        if (!$directory.Exists) { $directory.Create() }
    }

    foreach ($skill in $skills) {
        $dest = Join-Path $parent $skill.Name
        $backup = $null
        $entry = Get-ChildItem -LiteralPath $parent -Force | Where-Object Name -eq $skill.Name
        if ($entry) {
            if ($entry.LinkType -in 'Junction', 'SymbolicLink' -and
                $entry.ResolveLinkTarget($false).FullName -eq $skill.FullName) { continue }
            if ($skill.FullName.StartsWith("$dest\", [StringComparison]::OrdinalIgnoreCase) -or
                $skill.FullName -eq $dest) {
                Write-Warning "Skipping checkout at $dest"
                continue
            }
            if (!$Force -and !(Test-PlainCopy $entry (Join-Path $skill.FullName 'SKILL.md'))) {
                Write-Warning "Skipping local content at $dest"
                continue
            }
            $folder = Join-Path $profileRoot ".agent-skills-backup.$([guid]::NewGuid())"
            [void][IO.Directory]::CreateDirectory($folder)
            $backup = Join-Path $folder $skill.Name
            Write-Output "Saving $dest to $backup"
            $entry.MoveTo($backup)
        }
        try {
            New-Item -ItemType Junction -Path $dest -Target $skill.FullName | Out-Null
        } catch {
            if ($backup) { $entry.MoveTo($dest) }
            throw
        }
        Write-Output "Linked $dest"
    }
}
