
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



// Reference the existing AKS subnet
resource aksSubnet 'Microsoft.Network/virtualNetworks/subnets@2024-05-01' existing = {
  name: 'snet-aks-${environment}'
  parent: vnet
}

// Network Contributor built-in role
var networkContributorRoleDefinitionId = subscriptionResourceId(
  'Microsoft.Authorization/roleDefinitions',
  '4d97b98b-1d4f-4787-a291-c67834d212e7'
)

// Grant AKS control plane identity permission on the AKS subnet
resource aksSubnetNetworkContributor 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(
  aksSubnet.id,
  'id-fastapi-aks-${environment}',
  networkContributorRoleDefinitionId
  )
  scope: aksSubnet
  properties: {
    roleDefinitionId: networkContributorRoleDefinitionId
    principalId: identities.outputs.aksPrincipalId
    principalType: 'ServicePrincipal'
  }
}


// AKS cluster deployment
module aks './modules/aks.bicep' = {
  name: 'aks-fastapi-${environment}'
  params: {
    clusterName: 'aks-fastapi-${environment}'
    location: location
    kubernetesVersion: '1.37.2'

    // Pass managed identity from identities module
    controlPlaneIdentityResourceId: identities.outputs.aksResourceId

    // Pass existing AKS subnet
    aksSubnetId: aksSubnet.id

    // Restrict Kubernetes API access
    authorizedIpRanges: [
      '110.151.60.219/32'
    ]
  }

  // Ensure subnet permissions are assigned before AKS creation
  dependsOn: [
    aksSubnetNetworkContributor
  ]
}


output vnetName string = vnet.name
output vnetId string = vnet.id

output aksSubnetId string = resourceId(
  'Microsoft.Network/virtualNetworks/subnets',
  vnet.name,
  'snet-aks-${environment}'
)

output githubClientId string = identities.outputs.githubClientId
output githubPrincipalId string = identities.outputs.githubPrincipalId

output azureDevOpsClientId string = identities.outputs.azureDevOpsClientId
output azureDevOpsPrincipalId string = identities.outputs.azureDevOpsPrincipalId
