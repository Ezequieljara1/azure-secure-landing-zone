# Azure Secure Landing Zone

![IaC scan](https://github.com/Ezequieljara1/azure-secure-landing-zone/actions/workflows/iac-security-scan.yml/badge.svg)

**ES** · Entorno base seguro en Azure desplegado como código (Bicep), con segmentación de red, identidad con mínimo privilegio, gestión de secretos y monitoreo con Microsoft Sentinel. Incluye pipeline que valida y escanea el código, y mapeo de controles a ISO/IEC 27001:2022.

**EN** · A secure Azure baseline deployed as code (Bicep): network segmentation, least-privilege identity, secrets management and Microsoft Sentinel monitoring. Includes a CI pipeline that validates and scans the code, plus a control mapping to ISO/IEC 27001:2022.

---

## Objetivo
Demostrar, con evidencia reproducible, cómo se construye un entorno cloud seguro desde el inicio y cómo cada configuración técnica respalda un control de seguridad auditable.

## Arquitectura
Ver [docs/architecture.md](docs/architecture.md).

| Capa | Qué se despliega |
|---|---|
| Red | VNet `10.10.0.0/16`, 4 subredes (web, app, data, mgmt), un NSG por subred con `Deny-All-Inbound` explícito |
| Identidad | Key Vault con RBAC; MFA y Conditional Access en Entra ID ([guía](docs/entra-id-mfa-conditional-access.md)) |
| Datos | Storage sin acceso público ni clave compartida, TLS 1.2, soft delete |
| Secretos | Key Vault con soft delete (90 días) y purge protection |
| Monitoreo | Log Analytics (90 días) + Microsoft Sentinel; diagnósticos de NSG, Key Vault y Storage |

## Estructura
```
infra/            Bicep (main + módulos)
scripts/          deploy.sh / destroy.sh
docs/             Arquitectura, Entra ID, mapeo ISO 27001, costos, evidencia
.github/workflows Validación Bicep + Checkov + Gitleaks
```

## Requisitos
- Suscripción de Azure (prueba gratuita sirve)
- [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli) con Bicep (`az bicep install`)
- Permisos para crear recursos y asignar roles en el resource group

## Despliegue
```bash
az login
./scripts/deploy.sh rg-landingzone-lab eastus2
```
El script muestra un *what-if* antes de aplicar. Para eliminar todo:
```bash
./scripts/destroy.sh rg-landingzone-lab

./Estado: plantilla validada con Bicep y Checkov; despliegue pendiente.
```

## Seguridad del propio repositorio
- Sin secretos: `.gitignore` estricto y escaneo con Gitleaks en cada push.
- Escaneo de IaC con Checkov; resultados en la pestaña *Security* de GitHub.
- Parámetros de ejemplo con valores ficticios (`main.parameters.json`).

## Mapeo ISO/IEC 27001
Ver [docs/iso27001-mapping.md](docs/iso27001-mapping.md).

## Evidencia
Capturas en [docs/evidence](docs/evidence) (con datos de tenant y suscripción ocultos).

## Costos
Ver [docs/cost.md](docs/cost.md). Destruir el laboratorio al terminar.

## Hoja de ruta
- [ ] Módulo opcional de WAF (Application Gateway) y Azure Firewall
- [ ] Private Endpoints para Key Vault y Storage
- [ ] VM Linux con hardening (CIS)
- [ ] Azure Policy y Defender for Cloud
- [ ] Reglas de detección en Sentinel → proyecto [`sentinel-soc-detections`](https://github.com/Ezequieljara1/sentinel-soc-detections)

## Lecciones aprendidas
_(Completa al terminar: qué falló, qué hallazgos reportó Checkov y cómo los resolviste. Esta sección demuestra criterio.)_

## Autor
**Exequiel Neptali Quispe Jara** · Cloud Security | Ingeniería de Sistemas e Informática, Arequipa, Perú

## Lecciones aprendidas
- **Checkov (ARM, 36 checks):** 32 pasaron y 4 fallaron en el primer escaneo. Documenté cada excepción en [`docs/checkov-exceptions.md`](docs/checkov-exceptions.md) y el pipeline ahora falla ante hallazgos nuevos (`soft_fail: false`).
- **Firewall en `Deny` no equivale a deshabilitar el acceso público:** Checkov exige lo segundo, que requiere Private Endpoint (fuera del alcance de v1 por costo).
- **Falsos positivos:** los nombres basados en parámetros no son evaluables por el escáner; hay que revisarlos a mano.
- **Costo vs resiliencia:** LRS en laboratorio; ZRS/GRS en producción.
- **Flujo de trabajo:** un pipeline que bloquea regresiones es más útil que un escaneo que solo informa.