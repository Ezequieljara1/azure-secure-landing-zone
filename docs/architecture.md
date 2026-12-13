# Arquitectura

```mermaid
flowchart TB
    Internet((Internet)) -->|443| WEB
    subgraph VNET["VNet 10.10.0.0/16"]
        WEB["snet-web<br/>10.10.1.0/24<br/>NSG"] -->|8080| APP["snet-app<br/>10.10.2.0/24<br/>NSG"]
        APP -->|1433| DATA["snet-data<br/>10.10.3.0/24<br/>NSG"]
        ADMIN((Admin IP /32)) -->|22| MGMT["snet-mgmt<br/>10.10.4.0/24<br/>NSG"]
    end
    KV["Key Vault<br/>RBAC + purge protection"]
    ST["Storage<br/>TLS1.2, sin acceso público"]
    LAW["Log Analytics + Microsoft Sentinel"]
    VNET -. NSG logs .-> LAW
    KV -. audit logs .-> LAW
    ST -. blob logs .-> LAW
    ENTRA["Microsoft Entra ID<br/>MFA + Conditional Access + RBAC"] --> KV
```

## Decisiones de diseño

| Decisión | Motivo |
|---|---|
| Segmentación web/app/data/mgmt con NSG por subred | Reducir superficie de ataque y movimiento lateral |
| Regla `Deny-All-Inbound` explícita (prioridad 4096) | No depender de reglas por defecto; deja evidencia auditable |
| SSH solo desde un `/32` | Mínimo privilegio en red |
| Key Vault con RBAC (no access policies) | Modelo recomendado; permisos auditables en Entra ID |
| Purge protection + soft delete 90 días | Protección contra borrado accidental o malicioso |
| Storage sin clave compartida ni acceso público | Obliga a autenticación con Entra ID |
| Todo envía logs a Log Analytics | Base para detección en Sentinel (proyecto 2) |

## Fuera de alcance en v1 (hoja de ruta)

- **WAF** (Application Gateway WAF_v2) y **Azure Firewall**: tienen costo fijo elevado. Se documentarán como módulos opcionales, desplegables por pocas horas.
- Private Endpoints para Key Vault y Storage.
- Azure Policy / Defender for Cloud a nivel de suscripción.
- VM Linux con hardening (se añadirá como módulo `vm.bicep`).
