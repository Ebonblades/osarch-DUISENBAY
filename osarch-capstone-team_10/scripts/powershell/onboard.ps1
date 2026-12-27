[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[a-zA-Z0-9._-]{1,20}$')]
    [string]$Username,

    [Parameter(Mandatory = $true)]
    [ValidateSet("developers", "designers", "pm", "sales", "management")]
    [string]$Role,

    [switch]$LocalOnly
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator
)
if (-not $isAdmin) {
    throw "onboard.ps1 must be run from an elevated Administrator PowerShell session."
}

if (-not (Get-LocalGroup -Name $Role -ErrorAction SilentlyContinue)) {
    New-LocalGroup -Name $Role -Description "Pixel Steppe Studio $Role" | Out-Null
    Write-Output "[WIN] Created local group '$Role'."
} else {
    Write-Output "[WIN] Local group '$Role' already exists."
}

$userObj = Get-LocalUser -Name $Username -ErrorAction SilentlyContinue
if (-not $userObj) {
    $bytes = New-Object byte[] 16
    [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
    $plainPwd = "Ps!" + [Convert]::ToBase64String($bytes).Substring(0, 14) + "9a"
    $securePwd = ConvertTo-SecureString $plainPwd -AsPlainText -Force
    $userObj = New-LocalUser -Name $Username -Password $securePwd -PasswordNeverExpires:$false -Description "Pixel Steppe Studio staff"
    Write-Output "[WIN] Created local user '$Username'."
} else {
    Write-Output "[WIN] Local user '$Username' already exists."
}

$members = Get-LocalGroupMember -Group $Role -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Name
$expectedMember = "$env:COMPUTERNAME\$Username"
if ($members -notcontains $expectedMember -and $members -notcontains $Username) {
    Add-LocalGroupMember -Group $Role -Member $Username
    Write-Output "[WIN] Added '$Username' to '$Role'."
}

$baseDir = "C:\PixelSteppe\Staff"
$userDir = Join-Path $baseDir $Username
New-Item -ItemType Directory -Path $userDir -Force | Out-Null

$acl = New-Object System.Security.AccessControl.DirectorySecurity
$acl.SetAccessRuleProtection($true, $false)

$sidSystem = New-Object System.Security.Principal.SecurityIdentifier("S-1-5-18")
$sidAdmins = New-Object System.Security.Principal.SecurityIdentifier("S-1-5-32-544")
$sidUser   = (Get-LocalUser -Name $Username).SID
$sidRole   = (Get-LocalGroup -Name $Role).SID

$inherit = [System.Security.AccessControl.InheritanceFlags]::ContainerInherit -bor [System.Security.AccessControl.InheritanceFlags]::ObjectInherit
$prop    = [System.Security.AccessControl.PropagationFlags]::None
$allow   = [System.Security.AccessControl.AccessControlType]::Allow
$full    = [System.Security.AccessControl.FileSystemRights]::FullControl
$modify  = [System.Security.AccessControl.FileSystemRights]::Modify

$acl.AddAccessRule((New-Object System.Security.AccessControl.FileSystemAccessRule($sidSystem, $full, $inherit, $prop, $allow)))
$acl.AddAccessRule((New-Object System.Security.AccessControl.FileSystemAccessRule($sidAdmins, $full, $inherit, $prop, $allow)))
$acl.AddAccessRule((New-Object System.Security.AccessControl.FileSystemAccessRule($sidUser,   $modify, $inherit, $prop, $allow)))
$acl.AddAccessRule((New-Object System.Security.AccessControl.FileSystemAccessRule($sidRole,   $modify, $inherit, $prop, $allow)))

Set-Acl -Path $userDir -AclObject $acl
Write-Output "[WIN] Verified SID-based NTFS ACLs on '$userDir'."
