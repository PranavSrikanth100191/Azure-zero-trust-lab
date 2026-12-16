# KQL Security Detection Queries

## 1. Detect RBAC Privilege Escalations (New Role Assignments)

    AzureActivity
    | where TimeGenerated > ago(24h)
    | where OperationNameValue has "Microsoft.Authorization/roleAssignments/write"
    | project TimeGenerated, Caller, CallerIpAddress, ActivityStatusValue, ResourceGroup
    | order by TimeGenerated desc

## 2. Detect Key Vault Access & Denied Requests

    AzureDiagnostics
    | where TimeGenerated > ago(24h)
    | where ResourceProvider == "MICROSOFT.KEYVAULT"
    | project TimeGenerated, OperationName, ResultType, CallerIPAddress, identity_claim_upn_s
    | order by TimeGenerated desc

## 3. Detect Azure Policy Events & Non-Compliance

    AzureActivity
    | where TimeGenerated > ago(24h)
    | where CategoryValue == "Policy"
    | project TimeGenerated, OperationNameValue, ActivityStatusValue, Caller, ResourceGroup
    | order by TimeGenerated desc
