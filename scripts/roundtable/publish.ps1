[CmdletBinding()]
param(
    [Parameter(Position = 0, ValueFromRemainingArguments = $true)]
    [string[]] $Message
)

$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "common.ps1")

function Invoke-GitChecked {
    param(
        [Parameter(Mandatory = $true)]
        [string[]] $GitArguments,

        [Parameter(Mandatory = $true)]
        [string] $Step
    )

    # Windows PowerShell 5.1 can treat native stderr as a terminating
    # PowerShell error when ErrorActionPreference is Stop.
    $previousErrorActionPreference = $ErrorActionPreference

    try {
        $ErrorActionPreference = "Continue"
        $output = & git @GitArguments 2>&1
        $exitCode = $LASTEXITCODE
    }
    finally {
        $ErrorActionPreference = $previousErrorActionPreference
    }

    if ($exitCode -ne 0) {
        $details = ($output | Out-String).Trim()
        if ($details) {
            throw "$Step failed (exit code $exitCode):`n$details"
        }
        throw "$Step failed with exit code $exitCode."
    }

    # Show Git's messages, but return only stdout so warnings are not parsed as data.
    $output | Where-Object { $_ -is [System.Management.Automation.ErrorRecord] } | ForEach-Object { Write-Host $_ }
    return $output | Where-Object { $_ -isnot [System.Management.Automation.ErrorRecord] }
}

try {
    $repositoryRoot = Get-RoundtableRepositoryRoot
    Set-Location -LiteralPath $repositoryRoot

    $gitRoot = (Invoke-GitChecked -GitArguments @("rev-parse", "--show-toplevel") -Step "Identifying the repository").Trim()
    if ([System.IO.Path]::GetFullPath($gitRoot) -ne [System.IO.Path]::GetFullPath($repositoryRoot)) {
        throw "The script resolved a different Git repository than expected: $gitRoot"
    }

    $branch = (Invoke-GitChecked -GitArguments @("branch", "--show-current") -Step "Reading the current branch").Trim()
    if ($branch -ne "main") {
        throw "Publishing is only allowed from main. Current branch: $branch"
    }

    $remoteUrl = (Invoke-GitChecked -GitArguments @("remote", "get-url", "origin") -Step "Checking the origin remote").Trim()
    $validRemoteUrls = @(
        "https://github.com/coldhanded/coldhanded.github.io",
        "https://github.com/coldhanded/coldhanded.github.io.git",
        "git@github.com:coldhanded/coldhanded.github.io",
        "git@github.com:coldhanded/coldhanded.github.io.git",
        "ssh://git@github.com/coldhanded/coldhanded.github.io",
        "ssh://git@github.com/coldhanded/coldhanded.github.io.git"
    )
    if ($remoteUrl -notin $validRemoteUrls) {
        throw "Unexpected origin remote: $remoteUrl"
    }

    Write-Host "Fetching origin/main..."
    Invoke-GitChecked -GitArguments @("fetch", "origin", "main", "--quiet") -Step "Fetching origin/main" | Out-Null

    $counts = (Invoke-GitChecked -GitArguments @("rev-list", "--left-right", "--count", "origin/main...HEAD") -Step "Comparing local and remote history").Trim() -split "\s+"
    if ($counts.Count -ne 2) {
        throw "Could not interpret the local/remote commit counts."
    }

    $behind = [int]$counts[0]
    $ahead = [int]$counts[1]

    if ($behind -gt 0 -and $ahead -gt 0) {
        throw "Local and remote main have diverged (local is $ahead ahead and $behind behind). Reconcile the histories before publishing."
    }
    if ($behind -gt 0) {
        throw "origin/main is $behind commit(s) ahead. Update local main before publishing."
    }
    if ($ahead -gt 0) {
        Write-Warning "Local main is already $ahead commit(s) ahead of origin/main. Those commits will also be pushed."
    }

    $changes = @(Invoke-GitChecked -GitArguments @("status", "--short", "--untracked-files=all") -Step "Reading Git status")
    if ($changes.Count -eq 0 -and $ahead -eq 0) {
        Write-Host "Nothing to publish."
        exit 0
    }

    Write-Host ""
    Write-Host "Changes to publish:"
    $changes | ForEach-Object { Write-Host "  $_" }
    Write-Host ""

    $confirmation = Read-Host "Build and publish these changes? [y/N]"
    if ($confirmation -notmatch "^(?i:y|yes)$") {
        Write-Host "Canceled."
        exit 0
    }

    if ($Message -and $Message.Count -gt 0) {
        $commitMessage = ($Message -join " ").Trim()
    }
    else {
        $commitMessage = (Read-Host "Commit message").Trim()
    }

    if ([string]::IsNullOrWhiteSpace($commitMessage)) {
        throw "A commit message is required."
    }

    $corepackShimDir = Join-Path $env:LOCALAPPDATA "corepack-shims"
    $pnpmShim = Join-Path $corepackShimDir "pnpm.cmd"

    if (-not (Test-Path -LiteralPath $pnpmShim -PathType Leaf)) {
        throw "The Corepack pnpm Windows shim was not found: $pnpmShim"
    }

    # Make pnpm available to nested package scripts.
    $env:PATH = "$corepackShimDir;$env:PATH"

    Write-Host ""
    Write-Host "Running the production build..."
    & $pnpmShim build
    if ($LASTEXITCODE -ne 0) {
        throw "Production build failed with exit code $LASTEXITCODE. Nothing was staged or committed."
    }

    Invoke-GitChecked -GitArguments @("add", "--all") -Step "Staging changes" | Out-Null

    & git diff --cached --quiet
    $diffExitCode = $LASTEXITCODE
    if ($diffExitCode -eq 1) {
        Invoke-GitChecked -GitArguments @("commit", "-m", $commitMessage) -Step "Creating the commit" | ForEach-Object { Write-Host $_ }
    }
    elseif ($diffExitCode -ne 0) {
        throw "Could not inspect staged changes (exit code $diffExitCode)."
    }
    elseif ($ahead -eq 0) {
        Write-Host "The build completed, but there are no staged changes to commit."
        exit 0
    }

    Invoke-GitChecked -GitArguments @("push", "origin", "main") -Step "Pushing to GitHub" | ForEach-Object { Write-Host $_ }

    Write-Host ""
    Write-Host "Published successfully."
}
catch {
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
