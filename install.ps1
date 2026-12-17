[CmdletBinding()]
param(
    [string]$LocalPath,
    [string]$Destination,
    [string]$Repo = "LuckysonKhaidem/JobApplier",
    [string]$Tag = "latest",
    [string]$Ref = "main",
    [switch]$NoClaude
)

$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

if (-not $Destination) {
    $Destination = Join-Path $HOME ".agents\skills\job-applier"
}

if (-not [System.IO.Path]::IsPathRooted($Destination)) {
    $Destination = Join-Path (Get-Location).Path $Destination
}

function Copy-Skill {
    param(
        [Parameter(Mandatory = $true)][string]$SourcePath,
        [Parameter(Mandatory = $true)][string]$Target
    )

    $sourceRoot = $SourcePath.TrimEnd([char[]]@('\', '/'))
    New-Item -ItemType Directory -Force -Path $Target | Out-Null
    $targetRoot = (Resolve-Path -LiteralPath $Target).Path.TrimEnd([char[]]@('\', '/'))

    if ($targetRoot -eq $sourceRoot) {
        throw "Source and destination are the same: $sourceRoot"
    }

    $excludedNames = @(
        "profile.md",
        "answers.md",
        "preferences.md",
        "applications.csv",
        ".DS_Store"
    )
    $excludedDirs = @(".git", "dist")

    Get-ChildItem -Path $sourceRoot -Recurse -File | ForEach-Object {
        $relative = $_.FullName.Substring($sourceRoot.Length).TrimStart([char[]]@('\', '/'))
        $parts = $relative -split '[\\/]'

        if ($parts | Where-Object { $excludedDirs -contains $_ }) { return }
        if ($excludedNames -contains $_.Name) { return }
        if ($_.Name -like "shortlist-*.md") { return }
        if ($_.Extension -eq ".zip") { return }

        $targetFile = Join-Path $Target $relative
        $targetDir = Split-Path -Parent $targetFile
        New-Item -ItemType Directory -Force -Path $targetDir | Out-Null
        Copy-Item -LiteralPath $_.FullName -Destination $targetFile -Force
    }
}

$temp = Join-Path ([System.IO.Path]::GetTempPath()) ("job-applier-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Force -Path $temp | Out-Null

try {
    if ($LocalPath) {
        $sourcePath = (Resolve-Path -LiteralPath $LocalPath).Path
    }
    else {
        $zip = Join-Path $temp "job-applier.zip"

        if ($Tag -eq "latest") {
            $url = "https://github.com/$Repo/releases/latest/download/job-applier.zip"
        }
        else {
            $url = "https://github.com/$Repo/releases/download/$Tag/job-applier.zip"
        }

        try {
            Write-Host "Downloading $url"
            Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing
        }
        catch {
            $url = "https://github.com/$Repo/archive/refs/heads/$Ref.zip"
            Write-Warning "Release asset unavailable; downloading $url"
            Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing
        }

        Expand-Archive -Path $zip -DestinationPath $temp -Force
        $sourcePath = Get-ChildItem -Path $temp -Directory |
            Where-Object { Test-Path (Join-Path $_.FullName "SKILL.md") } |
            Select-Object -First 1 -ExpandProperty FullName

        if (-not $sourcePath) {
            throw "Could not find a skill folder in the downloaded archive."
        }
    }

    $sourcePath = $sourcePath.TrimEnd([char[]]@('\', '/'))
    if (-not (Test-Path (Join-Path $sourcePath "SKILL.md"))) {
        throw "SKILL.md not found in $sourcePath"
    }

    Copy-Skill -SourcePath $sourcePath -Target $Destination

    if (-not $NoClaude) {
        $claudeTarget = Join-Path $HOME ".claude\skills\job-applier"
        Copy-Skill -SourcePath $sourcePath -Target $claudeTarget
    }

    Write-Host "Installed job-applier to $Destination"
    if (-not $NoClaude) {
        Write-Host "Claude Code: $(Join-Path $HOME '.claude\skills\job-applier')"
    }
}
finally {
    Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction SilentlyContinue
}
