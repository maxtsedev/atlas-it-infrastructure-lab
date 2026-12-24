<#
.SYNOPSIS
    Check valid input and reject duplicate IDs and unknown departments.
.EXAMPLE
    ./01-active-directory/tests/Test-RosterCases.ps1
.NOTES
    Run from the repository root. No live lab access is required.
#>
$ErrorActionPreference = 'Stop'
$validator = Join-Path $PSScriptRoot '..\scripts\Test-Roster.ps1'
$source = Join-Path $PSScriptRoot '..\scripts\employees.csv'
& $validator -Path $source
$temp = New-TemporaryFile
try {
    foreach ($case in @(
        @{Field='EmployeeID'; Value='E001'; Expected='Duplicate EmployeeID E001'},
        @{Field='Department'; Value='Unknown'; Expected='Invalid department for E002'}
    )) {
        $data = Import-Csv -LiteralPath $source
        $data[1].($case.Field) = $case.Value
        $options = @{}
        if ($PSVersionTable.PSVersion.Major -lt 6) { $options.NoTypeInformation = $true }
        $data | Export-Csv -LiteralPath $temp.FullName -Encoding UTF8 @options
        try {
            & $validator -Path $temp.FullName | Out-Null
            throw 'Invalid input accepted'
        } catch {
            if ($_.Exception.Message -ne $case.Expected) { throw }
            Write-Output "PASS rejected $($case.Expected)"
        }
    }
} finally {
    Remove-Item -LiteralPath $temp.FullName
}
