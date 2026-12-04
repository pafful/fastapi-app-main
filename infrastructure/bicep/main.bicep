
targetScope = 'resourceGroup'

// Environment configuration
@description('Deployment environment')
@allowed([
  'dev'
  'staging'
  'prod'
])
param environment string = 'dev'

@description('Azure deployment region')
param location string = resourceGroup().location

// Azure Container Registry
module acr './modules/acr.bicep' = {
  name: 'acr-fastapi-${environment}'
  params: {
    location: location
    registryName: 'crfastapidev2ce1b6cf'
    sku: 'Basic'
    
  }
}

// Managed identities for CI/CD
module identities './modules/identities.bicep' = {
  name: 'identities-fastapi-${environment}'
  params: {
    location: location
    environment: environment
  }
}


// Virtual Network
resource vnet 'Microsoft.Network/virtualNetworks@2024-05-01' = {
  name: 'vnet-fastapi-${environment}'
  location: location
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.0.0.0/16'
      ]
    }
    privateEndpointVNetPolicies: 'Disabled'
    subnets: [
      {
        name: 'snet-aks-${environment}'
        properties: {
          addressPrefix: '10.0.1.0/24'
        }
      }
      {
        name: 'snet-private-endpoints-${environment}'
        properties: {
          addressPrefix: '10.0.2.0/24'
        }
      }
    ]
  }
}

output vnetName string = vnet.name
output vnetId string = vnet.id
output aksSubnetId string = resourceId(
  'Microsoft.Network/virtualNetworks/subnets',
  vnet.name,
  'snet-aks-${environment}'
)

output acrName string = acr.outputs.registryName
output acrLoginServer string = acr.outputs.loginServer
output acrId string = acr.outputs.registryId

output githubClientId string = identities.outputs.githubClientId
output githubPrincipalId string = identities.outputs.githubPrincipalId

output azureDevOpsClientId string = identities.outputs.azureDevOpsClientId
output azureDevOpsPrincipalId string = identities.outputs.azureDevOpsPrincipalId
