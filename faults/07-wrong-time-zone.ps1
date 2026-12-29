@{
    Id = 'wrong-time-zone'; File = '07-wrong-time-zone.ps1'; Area = 'Settings'; From = 'Sam, Operations'
    Subject = 'All my meetings show at the wrong time'
    Body = 'I just got back from a trip. Every meeting in my calendar is off by the same number of hours.'
    Cause = 'The PC is still set to the time zone from the trip.'
    Hints = 'The clock is off by whole hours, not by a few minutes. That is not a clock problem.',
    'Run: Get-TimeZone. Compare it with a coworker in the same office.',
    'Settings > Time & language > Date & time.'
    FixText = 'Open Settings > Time & language > Date & time.', 'Set the time zone to the office location.', 'Click Sync now.', 'Restart the calendar app and check one meeting with the user.'
    Careful = 'Change the time zone, not the clock. A clock that is off by more than 5 minutes breaks sign-in on a company network.'
    Reply = 'Your laptop was still on the time zone from your trip. I set it back and your meetings show at the right time again.'

    Prepare = {
        $zone = (Get-TimeZone).Id
        [Environment]::SetEnvironmentVariable('FIXPROOF_OFFICE_ZONE', $zone, 'Machine')
        [pscustomobject]@{ Office = $zone }
    }
    Break = { param($State) Set-TimeZone -Id $(if ($State.Office -eq 'Tokyo Standard Time') { 'Eastern Standard Time' } else { 'Tokyo Standard Time' }) }
    Symptom = {
        param($State)
        # A 9:00 meeting at the office should show as 9:00 on this PC.
        $utc = [TimeZoneInfo]::ConvertTimeToUtc([datetime]'2027-01-11T09:00:00', [TimeZoneInfo]::FindSystemTimeZoneById($State.Office))
        $shown = Invoke-FreshShell "([datetime]::SpecifyKind([datetime]'$($utc.ToString('s'))','Utc')).ToLocalTime().ToString('HH:mm')"
        @{ Ok = ($shown -eq '09:00'); Detail = "the 09:00 office meeting shows as $shown" }
    }
    Diagnose = {
        $office = [Environment]::GetEnvironmentVariable('FIXPROOF_OFFICE_ZONE', 'Machine')
        $now = (Get-TimeZone).Id
        if ($office -and $now -ne $office) { "PC is set to $now, the office standard is $office" }
    }
    Fix = { Set-TimeZone -Id ([Environment]::GetEnvironmentVariable('FIXPROOF_OFFICE_ZONE', 'Machine')) }
    Restore = { param($State) Set-TimeZone -Id $State.Office; [Environment]::SetEnvironmentVariable('FIXPROOF_OFFICE_ZONE', $null, 'Machine') }
}
