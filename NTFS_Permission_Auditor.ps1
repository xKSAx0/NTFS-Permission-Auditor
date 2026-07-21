<#
================================================================================
    NTFS PERMISSION AUDITOR
    Purpose: Audits NTFS permissions on a folder tree
    Author: Learning Project
    Date: 2026
================================================================================
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$Path,

    [ValidateRange(1, 20)]
    [int]$Depth = 3,

    [switch]$IncludeHidden,

    [string]$OutputPath = (Join-Path $PSScriptRoot "Reports")
)

$ScanStart = Get-Date

# ============================================================================
# ERROR HANDLING AND LOGGING SETUP
# ============================================================================

$ErrorActionPreference = "Continue"

$logPath = "C:\Scripts\Logs"
if (-not (Test-Path $logPath)) {
    New-Item -ItemType Directory -Path $logPath -Force | Out-Null
}
$logFile = "$logPath\NTFS_Audit_$(Get-Date -Format 'yyyy-MM-dd_HH-mm-ss').log"

function Write-Log {
    param(
        [string]$Message,
        [ValidateSet("INFO", "WARNING", "ERROR", "SUCCESS", "GREEN", "YELLOW", "RED","CYAN","WHITE")]
        [string]$Level = "INFO"
    )

    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logMessage = "[$timestamp] [$Level] $Message"
    Add-Content -Path $logFile -Value $logMessage
}

# ============================================================================
# COLOR-CODING FUNCTION
# ============================================================================

function Write-StatusColor {
    param(
        [string]$Message,
        [ValidateSet("GREEN","YELLOW","RED","CYAN","WHITE")]
        [string]$Status
    )

    $colorMap = @{
        "GREEN"  = "Green"
        "YELLOW" = "Yellow"
        "RED"    = "Red"
        "CYAN"   = "Cyan"
        "WHITE"  = "White"
    }

    if (-not $colorMap.ContainsKey($Status)) {
        $Status = "WHITE"
    }

    Write-Host $Message -ForegroundColor $colorMap[$Status]
    Write-Log -Message $Message -Level $Status
}

# ============================================================================
# MAIN SCRIPT
# ============================================================================

Write-Host ""
Write-Host "+============================================================+" -ForegroundColor Cyan
Write-Host "|           NTFS PERMISSION AUDITOR REPORT                    |" -ForegroundColor Cyan
Write-Host "+============================================================+" -ForegroundColor Cyan
Write-Log -Message "========== NTFS PERMISSION AUDIT STARTED ==========" -Level "INFO"
Write-Log -Message "Target Path: $Path" -Level "INFO"

# Pre-flight validation
if (-not (Test-Path $Path)) {
    Write-StatusColor "  [CRITICAL] Path not found: $Path" "RED"
    Write-Log -Message "Target path missing: $Path" -Level "ERROR"
    return
}

# Setup output folder
$timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
if (-not (Test-Path $OutputPath)) {
    New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null
}
$csvPath  = Join-Path $OutputPath "NTFS_Permission_Audit_$timestamp.csv"
$htmlPath = Join-Path $OutputPath "NTFS_Permission_Audit_$timestamp.html"

Write-Host ""
Write-StatusColor "  Target:        $Path" "GREEN"
Write-StatusColor "  Depth:         $Depth" "GREEN"
Write-StatusColor "  Hidden/System: $IncludeHidden" "GREEN"
Write-StatusColor "  Output Folder: $OutputPath" "GREEN"
Write-Host ""

# Collect folders
Write-Host "`n  Scanning folder tree..." -ForegroundColor Cyan
$allFolders = Get-ChildItem -Path $Path -Directory -Recurse -Depth $Depth -Force:$IncludeHidden -ErrorAction SilentlyContinue |
    Select-Object -ExpandProperty FullName

$allFolders = @($Path) + @($allFolders) | Select-Object -Unique
Write-Host "  Folders discovered: $($allFolders.Count)`n" -ForegroundColor DarkGray

# Collect ACEs
$auditResults = New-Object System.Collections.Generic.List[object]

foreach ($folder in $allFolders) {
    try {
        $acl = Get-Acl -Path $folder -ErrorAction Stop

        foreach ($ace in $acl.Access) {
            $inherited = $ace.IsInherited
            $source    = if ($inherited) { "Inherited" } else { "Explicit" }

            $auditResults.Add([PSCustomObject]@{
                Folder            = $folder
                Identity          = $ace.IdentityReference
                FileSystemRights  = $ace.FileSystemRights
                "Access Type" = $ace.AccessControlType
                InheritanceFlags  = $ace.InheritanceFlags
                PropagationFlags  = $ace.PropagationFlags
                IsInherited       = $inherited
                Source            = $source
            })
        }
    }
    catch {
        Write-StatusColor "  [WARNING] Skipped (access denied): $folder" "YELLOW"
        Write-Log -Message "Access denied on folder: $folder" -Level "WARNING"
    }
}

# Risk analysis
Write-Host "`n" + "="*60 + "`n  RISK HIGHLIGHTS`n" + "="*60

# 1. Everyone with write
$everyoneWrite = $auditResults | Where-Object {
    $_.Identity -match 'Everyone' -and
    $_.AccessControlType -eq 'Allow' -and
    ($_.FileSystemRights -match 'Modify|FullControl|Write|Change|Delete')
} | Select-Object -ExpandProperty Folder -Unique

if ($everyoneWrite.Count -gt 0) {
    Write-StatusColor "  [CRITICAL] 'Everyone' has write access on $($everyoneWrite.Count) folder(s):" "RED"
    $everyoneWrite | Select-Object -First 5 | ForEach-Object {
        Write-StatusColor "        $_" "RED"
    }
}
else {
    Write-StatusColor "  [OK] No 'Everyone' write access found" "GREEN"
}

# 2. Authenticated Users with FullControl
$authFull = $auditResults | Where-Object {
    $_.Identity -match 'Authenticated Users' -and
    $_.AccessControlType -eq 'Allow' -and
    $_.FileSystemRights -match 'FullControl'
} | Select-Object -ExpandProperty Folder -Unique

if ($authFull.Count -gt 0) {
    Write-StatusColor "  [CRITICAL] 'Authenticated Users' has FullControl on $($authFull.Count) folder(s)" "RED"
}
else {
    Write-StatusColor "  [OK] No 'Authenticated Users' FullControl found" "GREEN"
}

# 3. Explicit (non-inherited) ACEs
$explicitCount   = ($auditResults | Where-Object Source -eq 'Explicit').Count
$inheritedCount  = ($auditResults | Where-Object Source -eq 'Inherited').Count
Write-StatusColor "  [INFO] Explicit (non-inherited) ACEs: $explicitCount" "GREEN"
Write-StatusColor "  [INFO] Inherited ACEs: $inheritedCount" "GREEN"

# Top identities by ACE count
Write-Host "`n" + "="*60 + "`n  TOP IDENTITIES (by ACE count)`n" + "="*60
$auditResults | Group-Object Identity | Sort-Object Count -Descending |
    Select-Object -First 10 |
    ForEach-Object {
        $color = if ($_.Count -gt 20) { 'YELLOW' } else { 'GREEN' }
        Write-StatusColor ("  {0,-50} {1} ACE(s)" -f $_.Name, $_.Count) $color
    }

# Export CSV
$auditResults | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8
Write-StatusColor "`n  CSV report:  $csvPath" "GREEN"

# Export HTML
$totalAces    = $auditResults.Count
$totalFolders = ($auditResults | Select-Object -ExpandProperty Folder -Unique).Count

$htmlHead = @"
<html>
<head>
<title>NTFS Permission Audit - $timestamp</title>
<style>
  body { font-family: Segoe UI, Arial; margin: 20px; background: #1e1e1e; color: #ddd; }
  h1   { color: #4ec9b0; }
  h2   { color: #4ec9b0; border-bottom: 1px solid #444; padding-bottom: 4px; }
  table{ border-collapse: collapse; width: 100%; font-size: 13px; }
  th   { background: #2d2d2d; text-align: left; padding: 8px; position: sticky; top: 0; }
  td   { padding: 6px; border-bottom: 1px solid #333; }
  tr:hover { background: #2a2a2a; }
  .Allow  { color: #4ec9b0; }
  .Deny   { color: #f48771; font-weight: bold; }
  .Explicit  { color: #dcdcaa; }
  .Inherited { color: #888; }
  .summary { background: #2d2d2d; padding: 12px; border-radius: 4px; margin: 12px 0; }
  .risk-red    { color: #f48771; font-weight: bold; }
  .risk-green  { color: #4ec9b0; font-weight: bold; }
  input { background: #2d2d2d; color: #ddd; border: 1px solid #444; padding: 6px; width: 300px; }
</style>
</head>
<body>
<h1>NTFS Permission Audit</h1>
<p><b>Target:</b> $Path &nbsp;|&nbsp; <b>Depth:</b> $Depth &nbsp;|&nbsp; <b>Time:</b> $timestamp</p>
<div class="summary">
  <b>Summary:</b><br>
  Folders scanned: $totalFolders &nbsp;|&nbsp;
  Total ACEs: $totalAces &nbsp;|&nbsp;
  Explicit: $explicitCount &nbsp;|&nbsp;
  Inherited: $inheritedCount<br>
  Everyone write: <span class="$(if($everyoneWrite.Count -gt 0){'risk-red'}else{'risk-green'})">$(if($everyoneWrite.Count -gt 0){$everyoneWrite.Count}else{'None'})</span> &nbsp;|&nbsp;
  Authenticated Users FullControl: <span class="$(if($authFull.Count -gt 0){'risk-red'}else{'risk-green'})">$(if($authFull.Count -gt 0){$authFull.Count}else{'None'})</span>
</div>
<input type="text" id="filter" onkeyup="filterTable()" placeholder="Filter by folder, identity, or right...">
<h2>Permissions</h2>
<table id="acl">
<tr><th>Folder</th><th>Identity</th><th>Rights</th><th>Type</th><th>Inheritance</th><th>Source</th></tr>
"@

$htmlRows = ""
foreach ($r in ($auditResults | Sort-Object Folder, Identity)) {
    $typeClass = if ($r.AccessControlType -eq 'Deny') { 'Deny' } else { 'Allow' }
    $srcClass  = if ($r.Source -eq 'Explicit') { 'Explicit' } else { 'Inherited' }
    $htmlRows += "<tr>" +
        "<td>$($r.Folder)</td>" +
        "<td>$($r.Identity)</td>" +
        "<td>$($r.FileSystemRights)</td>" +
        "<td class='$typeClass'>$($r.AccessControlType)</td>" +
        "<td>$($r.InheritanceFlags)</td>" +
        "<td class='$srcClass'>$($r.Source)</td>" +
        "</tr>"
}

$htmlFoot = @"
</table>
<script>
function filterTable() {
  var input = document.getElementById("filter");
  var filter = input.value.toLowerCase();
  var rows = document.getElementById("acl").getElementsByTagName("tr");
  for (var i = 1; i < rows.length; i++) {
    var text = rows[i].textContent.toLowerCase();
    rows[i].style.display = text.indexOf(filter) > -1 ? "" : "none";
  }
}
</script>
</body></html>
"@

($htmlHead + $htmlRows + $htmlFoot) | Set-Content -Path $htmlPath -Encoding UTF8
Write-StatusColor "  HTML report: $htmlPath" "GREEN"

# Summary
$Duration = (Get-Date) - $ScanStart
$UniqueIdentities = ($auditResults | Select-Object -ExpandProperty Identity -Unique).Count
Write-Progress -Activity "Scanning folders" -Completed

Write-Host ""
Write-Host ("="*60)
Write-Host "SCAN SUMMARY"
Write-Host ("="*60)

Write-StatusColor "Target Path       : $Path" "Cyan"
Write-StatusColor "Folders Scanned   : $totalFolders" "Green"
Write-StatusColor "ACL Entries       : $totalAces" "Green"
Write-StatusColor "Unique Identities : $UniqueIdentities" "Green"
Write-StatusColor "Explicit ACEs     : $explicitCount" "Green"
Write-StatusColor "Inherited ACEs    : $inheritedCount" "Green"
Write-StatusColor "Errors            : $errorCount" "Green"
Write-StatusColor ("Duration          : {0:hh\:mm\:ss}" -f $Duration) "Green"
Write-StatusColor "CSV Report        : $csvPath" "Green"
Write-StatusColor "HTML Report       : $htmlPath" "Green"

if ($everyoneWrite.Count -gt 0 -or $authFull.Count -gt 0) {
    Write-StatusColor "OVERALL           : CRITICAL - Risky permissions detected" "Red"
}
elseif ($explicitCount -gt 0) {
    Write-StatusColor "OVERALL           : WARNING - Review explicit ACEs" "Yellow"
}
else {
    Write-StatusColor "OVERALL           : HEALTHY" "Green"
}

Write-Host ""
Write-StatusColor "Scan Complete." "Green"
Write-Host "Log File          : $logFile" -ForegroundColor DarkGray

Write-Log -Message "========== NTFS PERMISSION AUDIT COMPLETED ==========" -Level "INFO"


# =========================
# PHASE 3 ADDITIONS
# =========================
$brokenInheritance = ($auditResults | Where-Object {$_.Source -eq 'Explicit'} | Select-Object -ExpandProperty Folder -Unique)
$orphanedSIDs = ($auditResults | Where-Object {$_.Identity -match '^S-1-5-'})
$criticalPerms = ($auditResults | Where-Object {
    $_.Identity -match 'Everyone' -and $_.FileSystemRights -match 'FullControl'
})

Write-Host ""
Write-Host ("="*60)
Write-Host "ENTERPRISE ANALYSIS"
Write-Host ("="*60)

if($Path.StartsWith("\\")){
    Write-StatusColor "UNC Share Scan    : ENABLED" "CYAN"
}else{
    Write-StatusColor "UNC Share Scan    : Local Path" "WHITE"
}

Write-StatusColor "Broken Inheritance: $($brokenInheritance.Count)" "YELLOW"
Write-StatusColor "Unknown SIDs      : $($orphanedSIDs.Count)" "YELLOW"
Write-StatusColor "Critical ACLs     : $($criticalPerms.Count)" "RED"

try{
 Import-Module ActiveDirectory -ErrorAction Stop
 Write-StatusColor "Active Directory  : Available" "GREEN"
}catch{
 Write-StatusColor "Active Directory  : Module not installed" "YELLOW"
}

$score=100
$score-=($criticalPerms.Count*20)
$score-=($brokenInheritance.Count*2)
if($score -lt 0){$score=0}
Write-StatusColor "Security Score    : $score/100" "CYAN"

# =========================
# PHASE 4 HELP
# =========================
Write-Host ""
Write-Host ("="*60)
Write-Host "HELP"
Write-Host ("="*60)
Write-Host "Example:"
Write-Host ".\NTFS_Permission_Auditor.ps1 -Path C:\CompanyShare"
Write-Host ".\NTFS_Permission_Auditor.ps1 -Path \\SERVER\Share"

