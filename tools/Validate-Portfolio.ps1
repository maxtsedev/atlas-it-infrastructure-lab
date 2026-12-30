#requires -Version 7.0
<#
.SYNOPSIS
    Check the Git publication set and run only offline lab tests.
.EXAMPLE
    ./tools/Validate-Portfolio.ps1
#>
$ErrorActionPreference = 'Stop'
Push-Location (Split-Path $PSScriptRoot)
try {
    $root = (Get-Location).Path
    $files = @(git -c core.quotePath=false ls-files --cached --others --exclude-standard)
    if ($LASTEXITCODE -ne 0 -or 'README.md' -cnotin $files) { throw 'Run inside the portfolio Git repository.' }

    # Review the pixels and metadata before approving a new image or changing a digest.
    $images = @{
        '06-network-operations/evidence/dashboard.jpg' = '8FE026B383E82C80BD54C687062426E0A87002A27FDA780571D1B3D3BA7982E8'
        '04-network-design/topologies/logical-review.png' = 'F769394A0D9AAF9399B6D51C009CD3F900A8F8D835205DC7E565D51FFACF56FC'
        '04-network-design/topologies/physical-review.png' = '42A24C4072A795E26D23C7B765E03FE46A81E27294243EB080C2B67575D5DBFC'
        '01-active-directory/evidence/P01-51-gpo-e017-baseline.jpg' = '94141A83DA3FE7836532AE4559300F7AC8A3B1006A758F7F35C7F51D0D01E1D5'
        '01-active-directory/evidence/P01-53-gpo-fault.jpg' = '2F07BF160194D49C8F5D298C5BFBFFE9B4794029EADBF93EB5B312C40B77CC69'
        '01-active-directory/evidence/P01-54-gpo-retest.jpg' = 'A8FCDB51C817A830A02E8943830463F5C358E38669CE9DFE2F78D6B4E24B1B78'
        '03-service-desk/evidence/Q11-06-index-restored.jpg' = '160B4F77086DA402EF9E8E7CE7311B3B55ED7A2326F6254E3F5CA236C0EA2004'
    }
    $allowed = @('.gitignore','02-microsoft-365/.gitignore','.github/workflows/validate.yml',
        '01-active-directory/scripts/employees.csv','03-service-desk/evidence/tickets-reviewed.csv')
    $links = $scripts = 0
    foreach ($file in $files) {
        if ($file -match '(^|/)(Private|Lab|ATLAS-planning|sessions|interview|raw-evidence|backups|exports|archive|personal-notes|recordings|screenshots-raw)/') {
            throw "Private path in publication set: $file"
        }
        if ($images.ContainsKey($file)) {
            if ((Get-FileHash -LiteralPath $file).Hash -ne $images[$file]) { throw "Review changed image: $file" }
            continue
        }
        if ($file -cnotin $allowed -and $file -cnotmatch '\.(md|ps1)$') { throw "Unreviewed file: $file" }
        $path = Join-Path $root $file
        $text = [IO.File]::ReadAllText($path,[Text.UTF8Encoding]::new($false,$true))
        if ($text -match '[\u3400-\u9fff\ufffd]') { throw "Check language or encoding in $file" }
        if ($text -match '-----BEGIN (?:RSA |OPENSSH |EC )?PRIVATE KEY-----|gh[pousr]_[a-z0-9]{30,}|github_pat_[a-z0-9_]{30,}|[\w.-]+\.(onmicrosoft|sharepoint)\.com|[a-z]:\\Users\\(?!Public\\|E\d{3}\\)[^\\\s]+\\') {
            throw "Review possible private content in $file"
        }
        if ($file.EndsWith('.ps1')) {
            $errors = $null
            $null = [Management.Automation.Language.Parser]::ParseFile($path,[ref]$null,[ref]$errors)
            if ($errors.Count) { throw "PowerShell parse failed in $file at $($errors[0].Extent.StartLineNumber)" }
            $scripts++
        }
        if (!$file.EndsWith('.md')) { continue }
        foreach ($match in [regex]::Matches($text,'\]\(([^)]+)\)')) {
            $target = $match.Groups[1].Value.Split('#')[0]
            if (!$target -or $target -match '^(https?://|mailto:)') { continue }
            $full = [IO.Path]::GetFullPath([uri]::UnescapeDataString($target),(Split-Path $path))
            $relative = [IO.Path]::GetRelativePath($root,$full).Replace('\','/')
            if ($relative -cnotin $files) { throw "Missing or mismatched link in $file -> $target" }
            $links++
        }
    }
    "Checked $($files.Count) files, $scripts PowerShell scripts and $links relative links."
    & ./01-active-directory/tests/Test-RosterCases.ps1
    & ./03-service-desk/scripts/Test-Triage.ps1
    & ./03-service-desk/scripts/Test-Queue.ps1
} finally {
    Pop-Location
}
