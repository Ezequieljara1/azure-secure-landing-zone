targetScope = 'resourceGroup'

@description('Región de despliegue')
param location string = resourceGroup().location

@description('Prefijo de nombres (2-5 caracteres, minúsculas)')
@minLength(2)
@maxLength(5)
param prefix string = 'lz'

@description('Semilla de nombres únicos. Cámbiala (v2, v3...) si redespliegas, porque Key Vault con purge protection reserva el nombre.')
param nameSeed string = 'v1'

@description('Object ID del administrador (az ad signed-in-user show --query id -o tsv)')
param adminObjectId string

@description('Tu IP pública en formato CIDR para SSH (ej. 203.0.113.10/32)')
param adminSourcePrefix string

var suffix = uniqueString(resourceGroup().id, nameSeed)

module monitoring 'modules/monitoring.bicep' = {
  name: 'monitoring'
  params: {
    location: location
    prefix: prefix
  }
}

module network 'modules/network.bicep' = {
  name: 'network'
  params: {
    location: location
    prefix: prefix
    workspaceId: monitoring.outputs.workspaceId
    adminSourcePrefix: adminSourcePrefix
  }
}

module keyvault 'modules/keyvault.bicep' = {
  name: 'keyvault'
  params: {
    location: location
    vaultName: 'kv-${prefix}-${suffix}'
    workspaceId: monitoring.outputs.workspaceId
    adminObjectId: adminObjectId
  }
}

module storage 'modules/storage.bicep' = {
  name: 'storage'
  params: {
    location: location
    storageName: 'st${prefix}${suffix}'
    workspaceId: monitoring.outputs.workspaceId
  }
}

output vnetName string = network.outputs.vnetName
output keyVaultUri string = keyvault.outputs.vaultUri
output logAnalyticsWorkspace string = monitoring.outputs.workspaceName
