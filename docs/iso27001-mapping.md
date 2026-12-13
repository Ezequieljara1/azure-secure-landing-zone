# Mapeo a ISO/IEC 27001:2022 (Anexo A)

Cada control técnico del proyecto se relaciona con un control del Anexo A y con su evidencia.
Este formato es el que usa un equipo de control interno o auditoría TI.

| Control ISO 27001:2022 | Qué exige (resumen) | Implementación en este proyecto | Evidencia |
|---|---|---|---|
| A.5.15 Control de acceso | Reglas de acceso basadas en necesidad | RBAC en Key Vault, asignación por rol | `keyvault.bicep`, captura de roles |
| A.5.17 Información de autenticación | Gestión segura de credenciales | Secretos en Key Vault, sin claves en código; Gitleaks en CI | `keyvault.bicep`, workflow CI |
| A.8.2 Derechos de acceso privilegiado | Restringir y controlar privilegios | MFA para administradores (CA001), sin Owner permanente | `docs/entra-id-mfa-conditional-access.md` |
| A.8.5 Autenticación segura | Autenticación acorde al riesgo | MFA + bloqueo de autenticación heredada (CA002, CA003) | Captura de políticas CA |
| A.8.9 Gestión de configuración | Configuraciones documentadas y revisadas | Infraestructura como código versionada en Git | `infra/` |
| A.8.15 Registro (logging) | Registrar actividades y eventos | Diagnósticos de NSG, Key Vault y Storage hacia Log Analytics | `monitoring.bicep`, `network.bicep` |
| A.8.16 Actividades de monitoreo | Monitorear anomalías | Microsoft Sentinel habilitado sobre el workspace | `monitoring.bicep` |
| A.8.20 Seguridad de redes | Proteger redes y dispositivos | NSG por subred con denegación explícita | `network.bicep` |
| A.8.22 Segregación de redes | Separar grupos de servicios | Subredes web / app / data / mgmt | `network.bicep`, `architecture.md` |
| A.8.24 Uso de criptografía | Reglas de uso de cifrado | TLS 1.2 mínimo, cifrado en reposo, Key Vault | `storage.bicep`, `keyvault.bicep` |
| A.8.13 Respaldo de la información | Copias de seguridad probadas | Soft delete y retención de blobs (14 días) | `storage.bicep` |

> Nota: este mapeo es una guía de aprendizaje; no constituye una certificación ni una auditoría formal.
