# Run on a domain-joined host with the ActiveDirectory module. Replace the <placeholders>.
$ou = "<TARGET_OU_DN>"   # e.g. "OU=ServiceAccounts,DC=company,DC=com"

New-ADUser -Name "<SVC_ACCOUNT_NAME>" `
  -SamAccountName "<SVC_ACCOUNT_NAME>" `
  -UserPrincipalName "<SVC_ACCOUNT_NAME>@<AD_DOMAIN>" `
  -Path $ou `
  -AccountPassword (Read-Host -AsSecureString "Bind account password") `
  -PasswordNeverExpires $true `
  -Enabled $true

New-ADGroup -Name "<ADMIN_GROUP_NAME>" -GroupScope Global -Path "<GROUPS_OU_DN>"
New-ADGroup -Name "<READER_GROUP_NAME>" -GroupScope Global -Path "<GROUPS_OU_DN>"
