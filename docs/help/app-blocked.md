# The upload tool cannot connect, but my browser works

**Area:** Security

## What the user sees

Our upload tool (curl) fails every time. I can open the same site in my browser with no problem.

## Cause

A Windows Firewall outbound rule blocks that one program.

## How to find it

- One program fails and another reaches the same site. What treats programs differently?
- Open Windows Defender Firewall with Advanced Security and look at Outbound Rules. Blocked rules have a red icon.
- Sort Outbound Rules by Action.

## Fix

1. Run wf.msc and open Outbound Rules.
2. Sort by Action and find the Block rule for the program.
3. Check who created it and why.
4. If it is not needed, right-click it and choose Disable Rule.
5. Test the program again.

## Before you close the ticket

Security may have blocked the program on purpose. Get approval before you disable the rule, and write down who approved it. Disable rather than delete, so it can be put back.

## Reply to the user

> Windows Firewall was blocking just the upload tool. The rule is now turned off and uploads work again.

Script: [`faults/04-app-blocked.ps1`](../../faults/04-app-blocked.ps1)
