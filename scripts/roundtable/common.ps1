# Shared helpers for the Roundtable scripts.
# Repository layout: scripts/roundtable/*.ps1

Set-StrictMode -Version Latest

function Get-RoundtableRepositoryRoot {
    $root = [System.IO.Path]::GetFullPath(
        (Join-Path $PSScriptRoot "..\..")
    )

    if (-not (Test-Path (Join-Path $root ".git"))) {
        throw "Could not identify the Git repository root from: $PSScriptRoot"
    }

    return $root
}

function ConvertTo-RoundtableSlug {
    param(
        [Parameter(Mandatory = $true)]
        [string] $Value
    )

    $slug = $Value.Trim().ToLowerInvariant()
    $slug = [regex]::Replace($slug, "[^a-z0-9]+", "-")
    return $slug.Trim("-")
}

function ConvertTo-YamlString {
    param(
        [Parameter(Mandatory = $true)]
        [string] $Value
    )

    if ($Value -match "[`r`n]") {
        throw "Titles cannot contain line breaks."
    }

    return '"' + $Value.Replace("\", "\\").Replace('"', '\"') + '"'
}

function Write-RoundtableNewFile {
    param(
        [Parameter(Mandatory = $true)]
        [string] $Path,

        [Parameter(Mandatory = $true)]
        [string] $Content
    )

    $encoding = [System.Text.UTF8Encoding]::new($false)
    $bytes = $encoding.GetBytes($Content)

    try {
        $stream = [System.IO.File]::Open(
            $Path,
            [System.IO.FileMode]::CreateNew,
            [System.IO.FileAccess]::Write,
            [System.IO.FileShare]::None
        )
        try {
            $stream.Write($bytes, 0, $bytes.Length)
        }
        finally {
            $stream.Dispose()
        }
    }
    catch [System.IO.IOException] {
        if (Test-Path -LiteralPath $Path) {
            throw "The file already exists: $Path"
        }
        throw
    }
}

function Open-RoundtableFile {
    param(
        [Parameter(Mandatory = $true)]
        [string] $Path
    )

    $code = Get-Command "code" -ErrorAction SilentlyContinue
    if (-not $code) {
        Write-Warning "Created the file, but VS Code's 'code' command was not found: $Path"
        return
    }

    & code --reuse-window $Path
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "Created the file, but VS Code could not open it: $Path"
    }
}
