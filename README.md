# NTFS Permission Auditor

A read-only PowerShell audit tool for NTFS permissions on a Windows folder tree.

The script enumerates folders up to a configurable depth, collects every Access Control Entry (ACE), highlights risky permission patterns with colour-coded statuses, and exports the full results to CSV and HTML reports.

> This tool does not change NTFS permissions, file ownership, or any system configuration.

## What it audits

- Folder-level NTFS permissions (DACL / `Get-Acl`)
- Explicit vs. inherited ACEs
- Identity, rights, access-control type, and inheritance flags per ACE
- Risky permission patterns:
  - `Everyone` with write or modify rights
  - `Authenticated Users` with `FullControl`
  - High counts of explicit (non-inherited) ACEs per identity
- Top 10 identities by ACE count across the tree

## Requirements

- Windows PowerShell 5.1 or later
- Local file-system access to the target folder
- Read permission on the target folders (access-denied folders are skipped and logged)
- No Active Directory or RSAT required

## Usage

Run PowerShell as a user with read access to the target tree:

```powershell
.\NTFS_Permission_Auditor.ps1 -Path "C:\Shares"
```

### Parameters

```powershell
.\NTFS_Permission_Auditor.ps1 -Path "D:\Data" -Depth 5 -IncludeHidden
```

| Parameter | Type | Default | Description |
|---|---|---|---|
| `-Path` | string | *(required)* | Root folder to scan |
| `-Depth` | int (1–20) | `3` | Recursion depth |
| `-IncludeHidden` | switch | off | Include hidden and system folders |
| `-OutputPath` | string | `Reports\` next to the script | Where reports are saved |

## Output

The script creates a `Reports` folder beside the script (or at `-OutputPath`) and saves:

```text
NTFS_Permission_Audit_YYYY-MM-DD_HH-mm-ss.csv
NTFS_Permission_Audit_YYYY-MM-DD_HH-mm-ss.html
```

The HTML report includes a summary, a searchable table with column highlighting, and a text filter.

A detailed log is written to:

```text
C:\Scripts\Logs\NTFS_Audit_YYYY-MM-DD_HH-mm-ss.log
```

## Status meanings

| Status | Meaning |
|---|---|
| GREEN | No issue found by this check |
| YELLOW | Review required; may be a valid exception |
| RED | Higher-risk finding that needs attention |

A yellow or red status is not automatically an error. Permission decisions should be based on context, documented exceptions, and organisational policy.

## Skills demonstrated

- NTFS and Access Control List (ACL) analysis
- PowerShell functions, parameters, and validation
- File-system enumeration with `Get-ChildItem` and `Get-Acl`
- Read-only auditing and change-control awareness
- CSV and HTML reporting with embedded filtering
- Structured logging and error handling

## Future improvements

- Compare audit results against a known-good baseline
- Detect and flag ACL changes vs. the last run
- Add owner and audit-ACE inspection
- Export per-folder permission snapshots for change tracking
- Schedule recurring runs and send the HTML report by email
- Add approved exceptions from a configuration file

## Disclaimer

This is a learning and portfolio project built in a home-lab environment. Test all scripts in a non-production environment before using them in an enterprise environment.
