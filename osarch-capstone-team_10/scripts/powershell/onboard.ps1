[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [ValidatePattern('^[a-z][a-z0-9._-]{1,19}$')]
    [string]$Username,

    [Parameter(Mandatory = $true, Position = 1)]
    [ValidateSet('developers', 'designers', 'pm', 'sales', 'management')]
    [string]$Role,

    [Parameter(Mandatory = $false, Position = 2)]
    [string]$Password = '',

    [Parameter(Mandatory = $false)]
    [string]$PasswordBase64 = '',

    [Parameter(Mandatory = $false)]
    [switch]$LocalOnly,

    [Parameter(Mandatory = $false)]
    [string]$LinuxHost = $(if ($env:LINUX_HOST) { $env:LINUX_HOST } else { '192.168.1.119' }),

    [Parameter(Mandatory = $false)]
    [string]$LinuxUser = $(if ($env:LINUX_USER) { $env:LINUX_USER } else { 'ubuntu' }),

    [Parameter(Mandatory = $false)]
    [string]$LinuxScript = $(if ($env:LINUX_SCRIPT) { $env:LINUX_SCRIPT } else { '/opt/capstone/scripts/bash/onboard.sh' })
)

$ErrorActionPreference = 'Stop'

# Ensure Administrator privileges
$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw "onboard.ps1 must be run from an elevated (Administrator) PowerShell session."
}

# Resolve plain password and Base64 handoff value
if (-not [string]::IsNullOrEmpty($PasswordBase64)) {
    $PlainPassword = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($PasswordBase64))
} elseif (-not [string]::IsNullOrEmpty($Password)) {
    $PlainPassword = $Password
    $PasswordBase64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($PlainPassword))
} else {
    $PlainPassword = if ($env:ONBOARD_DEFAULT_PASS) { $env:ONBOARD_DEFAULT_PASS } else { 'PixelSteppe!2026' }
    $PasswordBase64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($PlainPassword))
}

function Add-UserToGroupIdempotent {
    param(
        [Parameter(Mandatory = $true)][string]$GroupName,
        [Parameter(Mandatory = $true)][string]$UserName
    )
    $userSid = (Get-LocalUser -Name $UserName).SID
    $members = @(Get-LocalGroupMember -Group $GroupName -ErrorAction SilentlyContinue)
    if ($members.SID -notcontains $userSid) {
        Add-LocalGroupMember -Group $GroupName -Member $UserName
        Write-Host "[WIN] Added '$UserName' to group '$GroupName'."
    } else {
        Write-Host "[WIN] User '$UserName' is already in group '$GroupName'."
    }
}

# 1. Ensure role group exists (idempotent)
$roleGroup = Get-LocalGroup -Name $Role -ErrorAction SilentlyContinue
if (-not $roleGroup) {
    $roleGroup = New-LocalGroup -Name $Role -Description "Pixel Steppe Studio role group: $Role"
    Write-Host "[WIN] Created local group '$Role'."
} else {
    Write-Host "[WIN] Local group '$Role' already exists."
}

# 2. Ensure local user exists; set password ONLY on initial creation (idempotent)
$localUser = Get-LocalUser -Name $Username -ErrorAction SilentlyContinue
if (-not $localUser) {
    $securePass = ConvertTo-SecureString -String $PlainPassword -AsPlainText -Force
    $localUser = New-LocalUser -Name $Username -Password $securePass -FullName $Username -Description "Pixel Steppe Studio ($Role)"
    Write-Host "[WIN] Created local user '$Username'."
} else {
    Write-Host "[WIN] Local user '$Username' already exists (password unchanged)."
}

# 3. Ensure user is in built-in Users (locale-independent SID S-1-5-32-545) and role group
$builtinUsersSid = New-Object System.Security.Principal.SecurityIdentifier('S-1-5-32-545')
$builtinUsersName = $builtinUsersSid.Translate([System.Security.Principal.NTAccount]).Value.Split('\')[-1]
Add-UserToGroupIdempotent -GroupName $builtinUsersName -UserName $Username
Add-UserToGroupIdempotent -GroupName $Role -UserName $Username

# 4. Create employee folder and apply deterministic SID-based NTFS ACLs
$staffRoot = 'C:\PixelSteppe\Staff'
$userFolder = Join-Path $staffRoot $Username
if (-not (Test-Path -Path $userFolder -PathType Container)) {
    New-Item -ItemType Directory -Path $userFolder -Force | Out-Null
    Write-Host "[WIN] Created folder '$userFolder'."
} else {
    Write-Host "[WIN] Folder '$userFolder' already exists."
}

$systemSid = New-Object System.Security.Principal.SecurityIdentifier('S-1-5-18')      # NT AUTHORITY\SYSTEM
$adminsSid = New-Object System.Security.Principal.SecurityIdentifier('S-1-5-32-544')  # BUILTIN\Administrators
$userSid   = $localUser.SID
$roleSid   = $roleGroup.SID

$inherit = [System.Security.AccessControl.InheritanceFlags]'ContainerInherit, ObjectInherit'
$prop    = [System.Security.AccessControl.PropagationFlags]::None
$allow   = [System.Security.AccessControl.AccessControlType]::Allow

$acl = New-Object System.Security.AccessControl.DirectorySecurity
$acl.SetAccessRuleProtection($true, $false) # Disable inheritance and remove inherited rules
$acl.AddAccessRule((New-Object System.Security.AccessControl.FileSystemAccessRule($systemSid, 'FullControl',    $inherit, $prop, $allow)))
$acl.AddAccessRule((New-Object System.Security.AccessControl.FileSystemAccessRule($adminsSid, 'FullControl',    $inherit, $prop, $allow)))
$acl.AddAccessRule((New-Object System.Security.AccessControl.FileSystemAccessRule($userSid,   'Modify',         $inherit, $prop, $allow)))
$acl.AddAccessRule((New-Object System.Security.AccessControl.FileSystemAccessRule($roleSid,   'ReadAndExecute', $inherit, $prop, $allow)))
Set-Acl -Path $userFolder -AclObject $acl
Write-Host "[WIN] Verified SID-based NTFS ACLs on '$userFolder'."

# 5. Trigger Linux node unless -LocalOnly guard is set
if (-not $LocalOnly) {
    Write-Host "[WIN] Syncing employee '$Username' to Linux node ($LinuxHost)..."
    $sshArgs = @(
        '-o', 'BatchMode=yes',
        '-o', 'ConnectTimeout=10',
        '-o', 'StrictHostKeyChecking=accept-new'
    )
    if ($env:LINUX_SSH_KEY) {
        $sshArgs += @('-i', $env:LINUX_SSH_KEY)
    }
    $remoteCmd = "sudo '$LinuxScript' '$Username' '$Role' --password-b64 '$PasswordBase64' --local-only"
    $sshArgs += @("${LinuxUser}@${LinuxHost}", $remoteCmd)

    & ssh.exe @sshArgs
    if ($LASTEXITCODE -ne 0) {
        throw "Remote Linux onboarding failed with exit code $LASTEXITCODE."
    }
    Write-Host "[OK] Dual-node onboarding complete for '$Username' ($Role)."
}