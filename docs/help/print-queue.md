# Nothing prints and all my printers disappeared

**Area:** Printing

## What the user sees

I sent a big PDF, it got stuck, and now nothing prints. The printer list is empty too.

## Cause

The Print Spooler service is stopped and disabled, and damaged jobs are still in its folder.

## How to find it

- Every printer is gone, so it is not one printer. What do all printers on a PC depend on?
- Open services.msc and look at Print Spooler. Check the startup type too.
- Starting it may not be enough. Look in C:\Windows\System32\spool\PRINTERS for stuck jobs.

## Fix

1. Open services.msc and stop Print Spooler if it is running.
2. Delete the files inside C:\Windows\System32\spool\PRINTERS. Keep the folder.
3. Set Print Spooler to Automatic and start it.
4. Print a test page.

## Before you close the ticket

Clearing the folder deletes every waiting job. Tell the user to print again. On a print server this affects everyone.

## Reply to the user

> A stuck document had shut down printing on your PC. I cleared it and your printers are back. Please send your documents again, because the waiting ones were removed.

Script: [`faults/05-print-queue.ps1`](../../faults/05-print-queue.ps1)
