#requires -Version 7.0
<#
.SYNOPSIS
Classify a current client check separately from collector freshness.
.DESCRIPTION
Pass the result of a fresh known-answer query and seconds since the last
successful poll. Omit unavailable inputs. No network calls or state changes.
#>
[CmdletBinding()]
param(
    [ValidateSet('Correct','Failed','Unknown')]
    [string]$Client = 'Unknown',
    [Nullable[int]]$AgeSeconds,
    [ValidateRange(1,86400)]
    [int]$MaxAgeSeconds = 180
)
$signal = if ($null -eq $AgeSeconds) { 'Missing' }
          elseif ($AgeSeconds -lt 0) { 'ClockError' }
          elseif ($AgeSeconds -ge $MaxAgeSeconds) { 'Stale' }
          else { 'Fresh' }
$decision = if ($Client -eq 'Failed') { 'ClientImpact' }
            elseif ($Client -eq 'Unknown') { 'Unconfirmed' }
            elseif ($signal -eq 'ClockError') { 'CheckClock' }
            elseif ($signal -ne 'Fresh') { 'VisibilityGap' }
            else { 'Healthy' }
[pscustomobject]@{
    Client = $Client
    Telemetry = $signal
    Decision = $decision
    Review = $decision -ne 'Healthy'
}
