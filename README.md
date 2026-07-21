# NTFS Permission Auditor

## Overview

The NTFS Permission Auditor is an enterprise-style PowerShell auditing tool that analyzes NTFS permissions across Windows file systems. It recursively scans directories, enumerates Access Control Lists (ACLs), identifies common security risks, and generates professional reports to assist administrators with permission reviews and security audits.

---

## Features

### NTFS Permission Auditing

- Recursive folder scanning
- Enumerate NTFS ACLs
- Read Allow/Deny permissions
- Detect inherited permissions
- Detect explicit permissions
- Enumerate folder security information

---

## Reporting

- CSV Report
- HTML Report
- Console Summary
- Audit Log
- Scan Statistics
- Top Identities by ACE Count

---

## Enterprise Security Analysis

- Detect Everyone write permissions
- Detect Everyone Full Control
- Detect Authenticated Users Full Control
- Detect Broken Inheritance
- Detect Unknown SIDs
- Security Risk Summary
- Security Score
- Enterprise Audit Summary

---

## Network Support

- Local NTFS volumes
- UNC Network Share support
- File Server auditing

---

## Logging

- Timestamped audit logs
- Console status messages
- Error tracking

---

## Console Summary

Example output:

```text
Target Path         : C:\CompanyShare

Folders Scanned     : 4

ACL Entries         : 24

Unique Identities   : 5

Explicit ACEs       : 9

Inherited ACEs      : 15

Security Score      : 96 / 100

Overall Status      : WARNING

CSV Report
Reports\NTFS_Permission_Audit_2026-07-21.csv

HTML Report
Reports\NTFS_Permission_Audit_2026-07-21.html
```

---

## Reports Generated

The auditor generates:

```
Reports
│
├── NTFS_Permission_Audit_YYYY-MM-DD.csv
├── NTFS_Permission_Audit_YYYY-MM-DD.html
└── Logs
    └── NTFS_Audit_YYYY-MM-DD.log
```

---

## Technologies

- PowerShell 5.1+
- Windows Server
- NTFS Access Control Lists (ACLs)
- Get-Acl
- PSCustomObject
- CSV Export
- HTML Reporting

---

## Project Roadmap

### Version 1.0

✔ Core NTFS Permission Auditing

- Recursive Scanning
- ACL Enumeration
- CSV Reporting
- HTML Reporting
- Risk Analysis
- Logging

---

### Version 1.2

✔ Enterprise Features

- UNC Network Share Support
- Enterprise Security Summary
- Broken Inheritance Detection
- Unknown SID Detection
- Security Score
- Professional Console Summary
- Improved Logging
- Enhanced Reporting

---

## Example Use Cases

- File Server Permission Reviews
- Department Share Audits
- Security Assessments
- NTFS Permission Documentation
- Compliance Reporting
- Windows Server Administration
- Home Lab Learning
- PowerShell Portfolio Demonstration

---

## Future Enhancements

Potential future improvements include:

- Permission Baseline Comparison
- Historical Audit Reports
- Scheduled Scans
- Email Notifications
- Interactive Dashboard
- GUI Interface

---

## Disclaimer

This project was created as a learning exercise and portfolio project for Windows Server and PowerShell administration. It is intended for home labs and demonstration environments and should be tested thoroughly before being used in production.