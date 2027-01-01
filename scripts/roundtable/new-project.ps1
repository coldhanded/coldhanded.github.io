[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [string] $Title
)

$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "common.ps1")

try {
    if ([string]::IsNullOrWhiteSpace($Title)) {
        $Title = Read-Host "Project title"
    }
    $Title = $Title.Trim()

    if ([string]::IsNullOrWhiteSpace($Title)) {
        throw "A project title is required."
    }

    $slug = ConvertTo-RoundtableSlug -Value $Title
    if ([string]::IsNullOrWhiteSpace($slug)) {
        throw "Could not create a valid filename from the project title."
    }

    $repositoryRoot = Get-RoundtableRepositoryRoot
    $projectsDirectory = Join-Path $repositoryRoot "src\content\philes\volume-0"

    if (-not (Test-Path -LiteralPath $projectsDirectory -PathType Container)) {
        throw "Projects directory does not exist: $projectsDirectory"
    }

    $postPath = Join-Path $projectsDirectory "$slug.phile"
    if (Test-Path -LiteralPath $postPath) {
        throw "A project already exists at: $postPath"
    }

    $projectFiles = @(
        Get-ChildItem -LiteralPath $projectsDirectory -Filter "*.phile" -File
    )
    $orders = @()

    foreach ($file in $projectFiles) {
        $content = [System.IO.File]::ReadAllText($file.FullName)
        $match = [regex]::Match($content, "(?m)^order:\s*(\d+)\s*$")

        if (-not $match.Success) {
            throw "Could not find a valid non-negative order value in: $($file.FullName)"
        }

        $orders += [long]$match.Groups[1].Value
    }

    if ($orders.Count -eq 0) {
        $nextOrder = 0
    }
    else {
        $nextOrder = [long](($orders | Measure-Object -Maximum).Maximum) + 1
    }

    $date = Get-Date -Format "yyyy-MM-dd"
    $yamlTitle = ConvertTo-YamlString -Value $Title

    $content = @"
---
title: $yamlTitle
date: $date
order: $nextOrder
---

STATUS //

  Active

STACK //

  Add project stack here

Write the project overview here.
"@

    $content = $content.TrimEnd("`r", "`n") + "`n"
    Write-RoundtableNewFile -Path $postPath -Content $content

    Write-Host "Created project $nextOrder`: $postPath"
    Open-RoundtableFile -Path $postPath
}
catch {
    Write-Error $_
    exit 1
}
