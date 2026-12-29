# Invoice app says "cannot find the file", but the file is there

**Area:** Apps

## What the user sees

I click InvoiceApp and Windows says it cannot find it. I can see it right there. Reinstalling did not help.

## Cause

A removed cleaner tool left a Debugger entry in the registry. Windows starts that missing tool instead of the app.

## How to find it

- Copy the program, rename the copy, and run it. If the copy works, the program is fine and its name is the problem.
- Windows can swap one program for another by file name. Debuggers, cleaner tools and malware use this.
- Look for a Debugger value under HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\InvoiceApp.exe

## Fix

1. Rename a copy of the program to confirm the cause.
2. Open regedit and go to HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options.
3. Open the key with the program name and note the Debugger value.
4. Delete only the Debugger value.
5. Start the program.

## Before you close the ticket

Malware uses this trick too. If you do not recognize the program in the Debugger value, tell security and scan the PC before you clean it up.

## Reply to the user

> A cleaner tool that was removed earlier was still blocking InvoiceApp. I cleared the leftover setting and the app opens again.

Script: [`faults/10-app-hijacked.ps1`](../../faults/10-app-hijacked.ps1)
