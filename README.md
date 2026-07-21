# NTFS Permission Auditor

## Overview

The NTFS Permission Auditor is a PowerShell-based auditing tool designed to analyze NTFS permissions across Windows Server file systems.

It recursively scans folders, enumerates Access Control Lists (ACLs), identifies common security risks, and generates professional CSV and HTML reports to assist administrators with permission reviews.

---

## Features

### Permission Auditing

- Recursive folder scanning
- Enumerate NTFS ACLs
- Read Allow/Deny permissions
- Detect inherited permissions
- Detect explicit permissions

---

### Reporting

- CSV Export
- HTML Report
- Console Summary
- Scan Statistics
- Top Identities by ACE Count

---

### Risk Analysis

- Detect Everyone write permissions
- Detect Authenticated Users Full Control
- Count Explicit ACLs
- Count Inherited ACLs

---

### Logging

- Timestamped audit logs
- Console status messages
- Error tracking

---

## Example Console Output

```text
Folders Scanned : 4

ACL Entries : 24

Unique Identities : 5

Explicit ACEs : 9

Inherited ACEs : 15

CSV Report :
Reports\NTFS_Permission_Audit_2026-07-21.csv

HTML Report :
Reports\NTFS_Permission_Audit_2026-07-21.html

Overall :
WARNING – Review explicit ACEs
```

---

## Reports

The script generates:

- CSV Report
- HTML Report
- Log File

Example:

```
Reports\
│
├── NTFS_Permission_Audit_2026-07-21.csv
├── NTFS_Permission_Audit_2026-07-21.html
└── Logs\
    └── NTFS_Audit_2026-07-21.log
```

---

## Technologies

- PowerShell 5.1+
- Windows Server
- NTFS ACLs
- Get-Acl
- PSCustomObject
- HTML Reporting
- CSV Export

---

## Current Project Status

### Phase 1 — Core Auditing

✔ Complete

- Folder Enumeration
- NTFS Permission Collection
- ACL Enumeration

---

### Phase 2 — Reporting

✔ Complete

- CSV Export
- HTML Report
- Console Summary
- Statistics
- Risk Summary
- Logging

---

### Planned Enhancements

### Phase 3 — Enterprise Features

- Scan UNC Network Shares
- Resolve Active Directory Users and Groups
- Highlight Broken Inheritance
- Detect Overly Permissive Permissions

### Phase 4 — Polish

- Improved Help Menu
- Enhanced Error Handling
- Report Styling Improvements
- Screenshots
- Documentation

---

## Disclaimer

This project was created as a learning exercise and portfolio project for Windows Server and PowerShell administration. It is intended for home labs and demonstration environments and should be tested thoroughly before being used in production.