[![FixProof](docs/banner.png)](https://amanmasih4.github.io/fixproof/)

[![Prove](https://github.com/amanmasih4/fixproof/actions/workflows/prove.yml/badge.svg)](https://github.com/amanmasih4/fixproof/actions/workflows/prove.yml) [![Fixes proven](https://img.shields.io/endpoint?url=https%3A%2F%2Famanmasih4.github.io%2Ffixproof%2Fbadge.json)](https://amanmasih4.github.io/fixproof/)

Most help desk notes say "fixed". FixProof shows it. It takes 12 common Windows problems, causes each one on a test machine, finds the cause, applies the fix, and checks that the thing works again.

**[Open the live report](https://amanmasih4.github.io/fixproof/)** to see what the machine said at every step.

## In plain words

Think of a mechanic's training garage. Someone loosens one part in a car on purpose. You hear only what the driver would say: "it makes a funny noise". You find the loose part, tighten it, and drive the car again to be sure.

FixProof does that with Windows. It breaks one setting on a spare computer and gives you only the user's complaint. After the fix, it tries the same thing the user was trying to do. If it works, the ticket gets a **PROVEN** stamp.

**Why it matters:** many computer problems look the same from the outside. "The internet is down" can have many different causes. Guessing wastes the user's time, and a fix nobody tested may not be a fix.

New to the terms? The [project notes](docs/NOTES.md) explain each problem with an everyday example.

## The 12 tickets

| What the user says | What it really was | Help article |
|---|---|---|
| One website will not open, everything else is fine | Old line in the hosts file | [Read](docs/help/hosts-file.md) |
| Company site stopped opening after I removed the old VPN | Leftover DNS rule (NRPT) | [Read](docs/help/vpn-leftover.md) |
| No website opens, but Wi-Fi says connected | Proxy that no longer exists | [Read](docs/help/dead-proxy.md) |
| The upload tool cannot connect, but my browser works | Firewall rule for one program | [Read](docs/help/app-blocked.md) |
| Nothing prints and all my printers disappeared | Print Spooler disabled, stuck jobs | [Read](docs/help/print-queue.md) |
| I cannot save anything to my data drive | Forgotten log file filled the disk | [Read](docs/help/disk-full.md) |
| All my meetings show at the wrong time | Time zone from a trip | [Read](docs/help/wrong-time-zone.md) |
| Windows Update always fails on my laptop | Policy points at a dead WSUS server | [Read](docs/help/old-update-server.md) |
| My password is right but I cannot sign in | Account lockout | [Read](docs/help/account-locked.md) |
| Invoice app says "cannot find the file", but the file is there | Debugger entry left by a cleaner tool | [Read](docs/help/app-hijacked.md) |
| Access denied on the team folder, but I have permission | Deny entry on the share | [Read](docs/help/share-denied.md) |
| My Documents folder says the location is not available | Folder points to a removed drive | [Read](docs/help/documents-moved.md) |

## What counts as proven

A fix only gets the stamp if all of this happens in one run:

1. It worked before.
2. The break really broke it, tested the way a user would notice: open the site, save the file, sign in.
3. The check found the right cause, and none of the other 11 checks raised a false alarm.
4. It works again after the fix.

Then the machine is put back the way it was. GitHub Actions repeats this every Monday on Windows 11, Windows Server 2022 and Windows Server 2025, so a fix that stops working shows up as a failed run.

[![Report](docs/report.png)](https://amanmasih4.github.io/fixproof/)

## Practice on it

FixProof can also break something without telling you what. You get only the user's message.

```powershell
git clone https://github.com/amanmasih4/fixproof
cd fixproof
Import-Module .\FixProof.psd1

Start-Ticket       # breaks one random thing
Get-TicketHint     # if you are stuck
Submit-Ticket      # checks your fix and starts a ticket note
Stop-Ticket        # shows the answer and undoes everything
```

Run it as administrator in a virtual machine with internet access. It refuses to start on a physical PC, because it breaks things on purpose. Take a VM snapshot first.

To run all 12 automatically: `Invoke-FixProof`, then open `report\index.html`.

## Add a ticket

Each problem is one file in [`faults`](faults) with the same parts:

| Part | Job |
|---|---|
| `Prepare` | Save the current settings and set the scene |
| `Break` | Cause the problem |
| `Symptom` | Test it the way the user would notice it |
| `Diagnose` | Look for the cause without being told what was broken |
| `Fix` | Fix it, also without being told |
| `Restore` | Put the machine back |

`Diagnose` and `Fix` never get the saved settings, so they can only use what is on the machine.

## Limits

- The update ticket checks that the update server can be reached. It does not install updates.
- The account ticket uses a local account, not Active Directory or Entra ID.

MIT License
