& {
    $ErrorActionPreference = 'Stop'
    if ($env:COMPUTERNAME -ne 'SYD-PC007') { throw 'Use SYD-PC007' }
    $channel = 'Microsoft-Windows-GroupPolicy/Operational'
    $events = @(Get-WinEvent -FilterHashtable @{LogName=$channel; Id=5312,5313,8005} -MaxEvents 300)
    "SYD-PC007 | $channel | user refresh cycles"
    $cycles = @($events | Where-Object { $_.Id -eq 8005 -and $_.ActivityId } | Select-Object -First 6)
    if (!$cycles) { throw 'No 8005 with ActivityID found. Review Event Viewer manually.' }
    foreach ($done in $cycles) {
        $cycle = $events | Where-Object { $_.ActivityId -eq $done.ActivityId }
        "$($done.TimeCreated.ToString('s')) | 8005 #$($done.RecordId) | $($done.ActivityId)"
        ($done.Message -split '[\r\n]+')[0]
        foreach ($item in ($cycle | Where-Object Id -in 5312,5313)) {
            "$($item.Id) #$($item.RecordId) | $($item.Message -replace '\s+',' ')"
        }
        if (5312 -notin $cycle.Id) { '5312 unavailable for this cycle' }
    }
}
