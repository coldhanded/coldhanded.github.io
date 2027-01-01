[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [string] $Title,

    [Parameter(Position = 1)]
    [string] $Category
)

$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "common.ps1")

try {
    if ([string]::IsNullOrWhiteSpace($Title)) {
        $Title = Read-Host "Note title"
    }
    $Title = $Title.Trim()

    if ([string]::IsNullOrWhiteSpace($Title)) {
        throw "A note title is required."
    }

    $slug = ConvertTo-RoundtableSlug -Value $Title
    if ([string]::IsNullOrWhiteSpace($slug)) {
        throw "Could not create a valid filename from the note title."
    }

    $repositoryRoot = Get-RoundtableRepositoryRoot
    $notesRoot = Join-Path $repositoryRoot "src\content\philes\volume-1"

    if (-not (Test-Path -LiteralPath $notesRoot -PathType Container)) {
        throw "Notes directory does not exist: $notesRoot"
    }

    $categories = @(
        Get-ChildItem -LiteralPath $notesRoot -Directory |
            Sort-Object Name
    )

    if ($categories.Count -eq 0) {
        throw "No note category directories were found under: $notesRoot"
    }

    if ([string]::IsNullOrWhiteSpace($Category)) {
        Write-Host "Available note categories:"
        for ($index = 0; $index -lt $categories.Count; $index++) {
            Write-Host ("  {0}. {1}" -f ($index + 1), $categories[$index].Name)
        }
        $Category = Read-Host "Category (enter its name)"
    }

    $categoryDirectory = $categories |
        Where-Object { $_.Name -eq $Category } |
        Select-Object -First 1

    if (-not $categoryDirectory) {
        $available = ($categories.Name -join ", ")
        throw "Unknown note category '$Category'. Available categories: $available"
    }

    $postPath = Join-Path $categoryDirectory.FullName "$slug.phile"
    if (Test-Path -LiteralPath $postPath) {
        throw "A note already exists at: $postPath"
    }

    $date = Get-Date -Format "yyyy-MM-dd"
    $yamlTitle = ConvertTo-YamlString -Value $Title

    $content = @"
---
title: $yamlTitle
date: $date
---

INTRODUCTION //

Write the article here.
"@

    $content = $content.TrimEnd("`r", "`n") + "`n"
    Write-RoundtableNewFile -Path $postPath -Content $content

    Write-Host "Created note: $postPath"
    Open-RoundtableFile -Path $postPath
}
catch {
    Write-Error $_
    exit 1
}
