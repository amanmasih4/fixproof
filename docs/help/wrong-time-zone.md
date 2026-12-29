# All my meetings show at the wrong time

**Area:** Settings

## What the user sees

I just got back from a trip. Every meeting in my calendar is off by the same number of hours.

## Cause

The PC is still set to the time zone from the trip.

## How to find it

- The clock is off by whole hours, not by a few minutes. That is not a clock problem.
- Run: Get-TimeZone. Compare it with a coworker in the same office.
- Settings > Time & language > Date & time.

## Fix

1. Open Settings > Time & language > Date & time.
2. Set the time zone to the office location.
3. Click Sync now.
4. Restart the calendar app and check one meeting with the user.

## Before you close the ticket

Change the time zone, not the clock. A clock that is off by more than 5 minutes breaks sign-in on a company network.

## Reply to the user

> Your laptop was still on the time zone from your trip. I set it back and your meetings show at the right time again.

Script: [`faults/07-wrong-time-zone.ps1`](../../faults/07-wrong-time-zone.ps1)
