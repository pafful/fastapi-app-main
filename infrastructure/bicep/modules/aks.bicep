
@description('AKS cluster name')
param clusterName string = 'aks-fastapi-dev'

@description('Azure deployment region')
param location string

@description('Kubernetes version')
param kubernetesVersion string = '1.37.2'

@description('AKS control plane managed identity resource ID')
param controlPlaneIdentityResourceId string

@description('Existing AKS subnet resource ID')
param aksSubnetId string

@description('Authorized public IP ranges for Kubernetes API access')
param authorizedIpRanges array

// AKS managed cluster
resource aksCluster 'Microsoft.ContainerService/managedClusters@2025-10-01' = {
  name: clusterName
  location: location

  identity: {
    type: 'UserAssigned'
    userAssignedIdentities: {
      '${controlPlaneIdentityResourceId}': {}
    }
  }

  properties: {
    kubernetesVersion: kubernetesVersion
    dnsPrefix: 'fastapi-dev-aks'
    enableRBAC: true

    // System and user node pools
    agentPoolProfiles: [
      {
        name: 'system'
        mode: 'System'
        count: 1
        vmSize: 'Standard_D4as_v4'
        osDiskSizeGB: 64
        osDiskType: 'Ephemeral'
        type: 'VirtualMachineScaleSets'
        vnetSubnetID: aksSubnetId
        maxPods: 30
        nodeTaints: [
          'CriticalAddonsOnly=true:NoSchedule'
        ]
      }
      {
        name: 'userpool'
        mode: 'User'
        count: 1
        vmSize: 'Standard_D2as_v4'
        osDiskSizeGB: 30
        osDiskType: 'Ephemeral'
        type: 'VirtualMachineScaleSets'
        vnetSubnetID: aksSubnetId
        maxPods: 30
        enableAutoScaling: true
        minCount: 0
        maxCount: 1
      }
    ]

    // Kubernetes API server access
    apiServerAccessProfile: {
      enablePrivateCluster: false
      authorizedIPRanges: authorizedIpRanges
    }

    // Networking
    networkProfile: {
      networkPlugin: 'azure'
      networkPluginMode: 'overlay'
      networkPolicy: 'none'
      outboundType: 'loadBalancer'
      loadBalancerSku: 'standard'
      podCidr: '10.244.0.0/16'
      serviceCidr: '10.2.0.0/16'
      dnsServiceIP: '10.2.0.10'
    }
  }
}

// Outputs
output clusterName string = aksCluster.name
output clusterId string = aksCluster.id
output clusterFqdn string = aksCluster.properties.fqdn
output controlPlaneIdentityResourceId string = controlPlaneIdentityResourceId
