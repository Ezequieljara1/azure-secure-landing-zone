@description('Región de despliegue')
param location string

@description('Prefijo de nombres')
param prefix string

@description('Retención de logs en días')
@minValue(30)
@maxValue(730)
param retentionDays int = 90

resource law 'Microsoft.OperationalInsights/workspaces@2023-09-01' = {
  name: 'law-${prefix}'
  location: location
  properties: {
    sku: {
      name: 'PerGB2018'
    }
    retentionInDays: retentionDays
    features: {
      enableLogAccessUsingOnlyResourcePermissions: true
    }
  }
}

// Habilita Microsoft Sentinel sobre el workspace
resource sentinel 'Microsoft.SecurityInsights/onboardingStates@2024-03-01' = {
  name: 'default'
  scope: law
  properties: {}
}

output workspaceId string = law.id
output workspaceName string = law.name
