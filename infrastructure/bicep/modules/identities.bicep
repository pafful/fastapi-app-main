
@description('Azure deployment region')
param location string

@description('Deployment environment')
param environment string

// GitHub Actions managed identity
resource githubIdentity 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' = {
  name: 'id-fastapi-github-${environment}'
  location: location
}

// Azure DevOps managed identity
resource azureDevOpsIdentity 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' = {
  name: 'id-fastapi-ado-${environment}'
  location: location
}

// AKS control plane managed identity
resource aksIdentity 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' = {
  name: 'id-fastapi-aks-${environment}'
  location: location
}

output githubClientId string = githubIdentity.properties.clientId
output githubPrincipalId string = githubIdentity.properties.principalId
output githubResourceId string = githubIdentity.id

output azureDevOpsClientId string = azureDevOpsIdentity.properties.clientId
output azureDevOpsPrincipalId string = azureDevOpsIdentity.properties.principalId
output azureDevOpsResourceId string = azureDevOpsIdentity.id

output aksClientId string = aksIdentity.properties.clientId
output aksPrincipalId string = aksIdentity.properties.principalId
output aksResourceId string = aksIdentity.id
