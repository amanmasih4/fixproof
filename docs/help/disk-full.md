# I cannot save anything to my data drive

**Area:** Storage

## What the user sees

Saving fails with "not enough space". I only keep a few small files there, so it cannot be full.

## Cause

A forgotten log file in a Temp folder filled the drive.

## How to find it

- Check how full the drive is, then find out what is using the space.
- List the biggest files, including hidden ones: Get-ChildItem R:\ -Recurse -Force | Sort-Object Length -Descending | Select-Object -First 10
- Look for a Temp folder on that drive.

## Fix

1. Open This PC and check the free space on the drive.
2. Find the largest files and what created them.
3. Delete only what is safe, such as old logs in Temp.
4. Check that the user files are still there, then save a test file.

## Before you close the ticket

Never delete a file you cannot identify. If the log fills up again, the program writing it is the real problem.

## Reply to the user

> An old log file had filled your drive. I removed it and left your own files alone. You can save again.

Script: [`faults/06-disk-full.ps1`](../../faults/06-disk-full.ps1)
