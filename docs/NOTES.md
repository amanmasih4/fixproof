# FixProof notes

## Each problem in everyday words

| Ticket | What went wrong | Think of it like |
|---|---|---|
| [One website will not open](help/hosts-file.md) | The hosts file is a small address book inside Windows. One entry was old. | Your phone has a friend's old number saved, so you never reach them. |
| [Site stopped after VPN removal](help/vpn-leftover.md) | Windows still asked the old VPN's server for directions to that site. | Asking for directions at an office that moved out. |
| [No website opens](help/dead-proxy.md) | A proxy passes your web traffic along. This one was gone. | All your mail goes through a front desk that nobody works at. |
| [One program cannot connect](help/app-blocked.md) | The firewall had a rule against that one program. | A guard who lets everyone in except one person on a list. |
| [Nothing prints](help/print-queue.md) | The Print Spooler lines up print jobs. It was off, with damaged jobs stuck in it. | A jammed line at a counter that is also closed. |
| [Cannot save files](help/disk-full.md) | One huge log file used all the space. | One big box filling the whole closet. |
| [Meetings at the wrong time](help/wrong-time-zone.md) | The PC was still on the time zone from a trip. | A watch you forgot to change after a flight. |
| [Windows Update fails](help/old-update-server.md) | The PC asked a company update server that was shut down. | Ordering from a store that closed last year. |
| [Correct password refused](help/account-locked.md) | Too many wrong tries locked the account. | A bank card that locks after wrong PINs. |
| [App says file not found](help/app-hijacked.md) | A setting told Windows to open a different, missing program instead. | Calls to one number are forwarded to a dead line. |
| [Access denied](help/share-denied.md) | One "deny" beat all the "allow" entries. | You have a ticket, but your name is also on the do-not-admit list. |
| [Documents not available](help/documents-moved.md) | The folder pointed to a drive that was removed. | A sign that points to a room that no longer exists. |

## How one test runs

1. Save the current settings.
2. Try the task, such as opening the site. It must work.
3. Break one thing.
4. Try again. It must fail.
5. Run all 12 checks. Only the right one may report a problem.
6. Apply the fix.
7. Try the task again. It must work.
8. Put every setting back.

## Problems found while building it

- **The test machine was not clean.** GitHub's Windows machines already have a firewall rule that blocks Google Update, and the firewall check reported it. FixProof now looks at the machine before it breaks anything and ignores what was already there.
- **A locked account gives an error, not a "no".** Windows answers a wrong password with "no", but raises an error once the account is locked. The test stopped there until that error was handled.
- **Old connections remember old permissions.** Windows can keep using a shared folder's earlier permissions while a connection is open. The share test closes the connection first.
- **Fixing the setting is not enough.** An app that is already open may keep the old setting. The proxy, time zone and Documents tests start a new program each time, the way a user would reopen the app.

## Good questions to ask on any ticket

- What exactly were you trying to do, and what did the screen say?
- When did it last work? What changed since then?
- Is it one app, one site, or everything?
- Is it only you, or your coworkers too?

## Where things are

| File | What it is |
|---|---|
| [`faults`](../faults) | The 12 problems, one file each |
| [`FixProof.psm1`](../FixProof.psm1) | Runs the tests and the practice mode |
| [`docs/help`](help) | Help articles: symptoms, cause, fix, reply to the user |
| [`tests/practice.ps1`](../tests/practice.ps1) | Tests the practice mode |
| [`.github/workflows/prove.yml`](../.github/workflows/prove.yml) | Runs everything on Windows each week and updates the live report |
