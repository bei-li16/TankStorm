param([switch]$KeepIntermediate)
$ErrorActionPreference = 'Stop'
$documentWorkspace = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../..'))
$documentTempRoot = Join-Path $documentWorkspace 'tmp/design-docs'
$buildWorkspace = Join-Path $documentTempRoot ('build-' + [Guid]::NewGuid().ToString('N'))
$baselinePath = Join-Path $documentWorkspace 'docs/70-architecture-design/generated/baseline.json'
$baseline = Get-Content -LiteralPath $baselinePath -Raw -Encoding utf8 | ConvertFrom-Json
$version = $baseline.application
if ($version -notmatch '^\d+\.\d+\.\d+$' -or $baseline.commit -cnotmatch '^[0-9a-f]{40}$' -or
    $baseline.inventory.Count -lt 1 -or $baseline.inventory.Count -ne $baseline.sourceFiles) {
    throw "Invalid document baseline: $baselinePath"
}
$editionPath = Join-Path (Split-Path -Parent $baselinePath) 'edition.tex'
$edition = Get-Content -LiteralPath $editionPath -Encoding utf8
$fields = @{
    TSVersion = $version; TSCommit = $baseline.commit; TSShort = $baseline.commit.Substring(0, 7)
    TSCommitDate = $baseline.commitDate; TSDocDate = $baseline.documentDate
    TSTestFiles = $baseline.testFiles; TSTests = $baseline.tests
}
foreach ($field in $fields.Keys) {
    $expected = '\newcommand{\' + $field + '}{' + $fields[$field] + '}'
    if (-not $fields[$field] -or $edition -cnotcontains $expected) {
        throw "$editionPath does not match baseline.json ($field). Regenerate both with collect-evidence.mjs."
    }
}
$utf8 = [Text.UTF8Encoding]::new($false)
foreach ($sourceFile in $baseline.inventory) {
    $sourcePath = Join-Path $documentWorkspace $sourceFile.path
    # Match Node's readFileSync(..., 'utf8'), including a leading BOM if present.
    $normalizedSource = $utf8.GetString([IO.File]::ReadAllBytes($sourcePath)).Replace("`r`n", "`n")
    $sourceDigest = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($utf8.GetBytes($normalizedSource))).ToLowerInvariant()
    if ($sourceDigest -ne $sourceFile.sha256) { throw "Source baseline changed: $($sourceFile.path). Update the evidence and review the prose first." }
}
$documentTargets = @(
    @{ Name = 'architecture'; Folder = '70-architecture-design'; Output = "TankStorm-Architecture-v$version.pdf" },
    @{ Name = 'detailed'; Folder = '71-detailed-design'; Output = "TankStorm-Detailed-Design-v$version.pdf" }
)
$rerun = 'Rerun to get|Rerun (?:LaTeX|XeLaTeX)|Label\(s\) may have changed|Table widths have changed|Please rerun'
$fatal = 'Overfull \\[hv]box|Missing character:|undefined references|undefined on input line|multiply defined|multiply-defined|^! |LaTeX Error:|Package \S+ Error:|Fatal error|Emergency stop'
if ($KeepIntermediate) { Write-Verbose "Build files: $buildWorkspace" -Verbose }
try {
    foreach ($documentTarget in $documentTargets) {
        $sourceRoot = Join-Path $documentWorkspace ('docs/' + $documentTarget.Folder)
        $outputRoot = Join-Path $buildWorkspace $documentTarget.Name
        New-Item -ItemType Directory -Path $outputRoot -Force | Out-Null
        Push-Location -LiteralPath $sourceRoot
        try {
            $previous = $null
            for ($pass = 1; $pass -le 5; $pass++) {
                $console = Join-Path $outputRoot ('console-' + $pass + '.txt')
                & xelatex -interaction=nonstopmode -halt-on-error -file-line-error "-output-directory=$outputRoot" main.tex *> $console
                if ($LASTEXITCODE -ne 0) {
                    $tail = (Get-Content -LiteralPath $console -Tail 20) -join [Environment]::NewLine
                    throw "XeLaTeX failed ($sourceRoot, pass $pass). Retry with -KeepIntermediate. $tail"
                }
                $texLog = Get-Content -LiteralPath (Join-Path $outputRoot 'main.log') -Encoding utf8
                $hashes = foreach ($extension in 'aux', 'toc', 'out') {
                    $aux = Join-Path $outputRoot "main.$extension"
                    if (Test-Path -LiteralPath $aux) { (Get-FileHash -LiteralPath $aux).Hash }
                    elseif ($extension -ne 'out') { throw "Missing $aux" }
                }
                $current = $hashes -join ':'
                if ($pass -ge 3 -and $current -eq $previous -and -not ($texLog -match $rerun)) { break }
                $previous = $current
            }
            if ($pass -gt 5) { throw "Unstable references in $sourceRoot after five passes. Retry with -KeepIntermediate." }
        } finally { Pop-Location }
        $errors = $texLog -match $fatal
        if ($errors) {
            $sample = ($errors | Select-Object -First 12) -join [Environment]::NewLine
            throw "PDF validation failed in $sourceRoot. Retry with -KeepIntermediate. $sample"
        }
        $warnings = $texLog -match '^(?:LaTeX|Package|Class).+Warning:|Underfull \\[hv]box' | Sort-Object -Unique
        foreach ($line in $warnings) { Write-Warning "$($documentTarget.Name) $line" }
        $finalPath = Join-Path $sourceRoot $documentTarget.Output
        $documentTarget.Pdf = Join-Path $outputRoot 'main.pdf'
        if ((Get-Item -LiteralPath $documentTarget.Pdf).Length -le 0) { throw "Empty PDF in $sourceRoot" }
        $documentTarget.Path = $finalPath
        $documentTarget.Passes = $pass
    }
    # Do not publish either document until both have passed the final log checks.
    foreach ($documentTarget in $documentTargets) {
        Copy-Item -LiteralPath $documentTarget.Pdf -Destination $documentTarget.Path
        [PSCustomObject]@{Document = $documentTarget.Name; Path = $documentTarget.Path; Bytes = (Get-Item -LiteralPath $documentTarget.Path).Length; Passes = $documentTarget.Passes}
    }
} finally {
    if ((Test-Path -LiteralPath $buildWorkspace) -and -not $KeepIntermediate) {
        $resolvedBuildWorkspace = (Resolve-Path -LiteralPath $buildWorkspace).Path
        $resolvedTempRoot = [IO.Path]::GetFullPath($documentTempRoot).TrimEnd('\')
        if (-not $resolvedBuildWorkspace.StartsWith($resolvedTempRoot + '\', [StringComparison]::OrdinalIgnoreCase)) {
            throw 'Refusing to remove a build directory outside the designated document temp root.'
        }
        $reparsePoints = @(Get-ChildItem -LiteralPath $resolvedBuildWorkspace -Recurse -Force | Where-Object { ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0 })
        if ($reparsePoints.Count -gt 0) { throw 'Refusing to remove a document build containing reparse points.' }
        Remove-Item -LiteralPath $resolvedBuildWorkspace -Recurse -Force
    }
}
