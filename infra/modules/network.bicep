@description('Región de despliegue')
param location string

@description('Prefijo de nombres')
param prefix string

@description('ID del Log Analytics workspace para diagnósticos')
param workspaceId string

@description('IP/CIDR autorizado para administración SSH (ej. 203.0.113.10/32). Nunca uses * ni 0.0.0.0/0')
param adminSourcePrefix string

var vnetAddressSpace = '10.10.0.0/16'

// Segmentación: web -> app -> data. Administración aislada en mgmt.
var subnets = [
  {
    name: 'snet-web'
    prefix: '10.10.1.0/24'
    rules: [
      { name: 'Allow-HTTPS-Inbound', priority: 100, access: 'Allow', protocol: 'Tcp', port: '443', source: 'Internet' }
    ]
  }
  {
    name: 'snet-app'
    prefix: '10.10.2.0/24'
    rules: [
      { name: 'Allow-App-From-Web', priority: 100, access: 'Allow', protocol: 'Tcp', port: '8080', source: '10.10.1.0/24' }
    ]
  }
  {
    name: 'snet-data'
    prefix: '10.10.3.0/24'
    rules: [
      { name: 'Allow-SQL-From-App', priority: 100, access: 'Allow', protocol: 'Tcp', port: '1433', source: '10.10.2.0/24' }
    ]
  }
  {
    name: 'snet-mgmt'
    prefix: '10.10.4.0/24'
    rules: [
      { name: 'Allow-SSH-From-Admin', priority: 100, access: 'Allow', protocol: 'Tcp', port: '22', source: adminSourcePrefix }
    ]
  }
]

resource nsgs 'Microsoft.Network/networkSecurityGroups@2023-11-01' = [for s in subnets: {
  name: 'nsg-${prefix}-${s.name}'
  location: location
  properties: {
    securityRules: concat(
      map(s.rules, r => {
        name: r.name
        properties: {
          priority: r.priority
          direction: 'Inbound'
          access: r.access
          protocol: r.protocol
          sourcePortRange: '*'
          destinationPortRange: r.port
          sourceAddressPrefix: r.source
          destinationAddressPrefix: '*'
        }
      }),
      [
        // Denegación explícita por defecto (principio de mínimo privilegio en red)
        {
          name: 'Deny-All-Inbound'
          properties: {
            priority: 4096
            direction: 'Inbound'
            access: 'Deny'
            protocol: '*'
            sourcePortRange: '*'
            destinationPortRange: '*'
            sourceAddressPrefix: '*'
            destinationAddressPrefix: '*'
          }
        }
      ]
    )
  }
}]

resource vnet 'Microsoft.Network/virtualNetworks@2023-11-01' = {
  name: 'vnet-${prefix}'
  location: location
  properties: {
    addressSpace: {
      addressPrefixes: [vnetAddressSpace]
    }
    subnets: [for (s, i) in subnets: {
      name: s.name
      properties: {
        addressPrefix: s.prefix
        networkSecurityGroup: {
          id: nsgs[i].id
        }
      }
    }]
  }
}

// Logs de NSG hacia Log Analytics (visibilidad para Sentinel)
resource nsgDiag 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = [for (s, i) in subnets: {
  name: 'diag-${s.name}'
  scope: nsgs[i]
  properties: {
    workspaceId: workspaceId
    logs: [
      {
        category: 'NetworkSecurityGroupEvent'
        enabled: true
      }
      {
        category: 'NetworkSecurityGroupRuleCounter'
        enabled: true
      }
    ]
  }
}]

output vnetId string = vnet.id
output vnetName string = vnet.name
