# AD userconfigScript
# This script is for SysAdmins to automate user configuration in Active Directory
# Author: Christoffer Klint (b25chrkl)
# The script is based on a CSV file called "users.csv"

#Sources for this Assignment :
# https://learn.microsoft.com/en-us/training/paths/maintain-system-administration-tasks-windows-powershell/
#https://learn.microsoft.com/en-us/training/modules/script-with-powershell/

# ------------------------------------------------------------------------------

# Import Active Directory module so AD cmdlets are available
Import-Module ActiveDirectory

# Import user data from CSV file
# The CSV file contains logical user data that will be translated into AD objects
$users = Import-Csv ".\users.csv"

# Define settings that apply to all users
# The password must be a SecureString for Active Directory to accept it
$password = ConvertTo-SecureString "Syp9393!" -AsPlainText -Force

# Test mode:
# If set to $true, the script will run using -WhatIf and not make any changes
$TestMode = $true

# ------------------------------------------------------------------------------

# Process each user individually to allow validation and conflict handling
foreach ($user in $users) {

    # Split the full name from CSV into first name and last name
    $NameParts = $user.Name -split " "
    $FirstName = $NameParts[0]
    $SurName   = $NameParts[1]

    # Base username comes from the Login column in the CSV
    $username = $user.Login
    $baseusername = $username
    $counter = 1

    # Ensure the username is unique in Active Directory
    while (Get-ADUser -Filter "SamAccountName -eq '$username'" -ErrorAction SilentlyContinue) {
        $username = "$baseusername$counter"
        $counter++
    }

    # Build User Principal Name (UPN) for authentication
    $userPrincipalName = "$username@company.com"

    # Determine the correct OU based on Department
    $ouPath = "OU=$($user.Department),DC=company,DC=local"

 
    # New-ADUser will be added here (with TestMode / -WhatIf)
  $userParams = @{
    
      Name                = "$FirstName $SurName"
      GivenName           =  $FirstName
      Surname             =$SurName
      SamAccountName      = $username
      UserPrincipalName   =$userPrincipalName
      EmailAddress        =$user.Email
      Description         =$user.Description
      AccountPassword     =$password
      Enabled             =$true
      Path                =$ouPath
      
  }
  
  if ($TestMode) {
    New-ADUser @userParams -WhatIf
  }
    else {
      New-ADUser @userParams 
  }
  
  
}



