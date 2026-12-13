# Entra ID: MFA, Conditional Access y RBAC

Esta parte se configura en el portal (o con Microsoft Graph) y se documenta con evidencia.
**Antes de publicar capturas, oculta: Tenant ID, Subscription ID, correos y nombres reales.**

> Requisito: Conditional Access requiere licencia Entra ID P1 (hay prueba gratuita). Sin ella, usa *Security Defaults*, que también exige MFA.

## 1. Cuentas de emergencia (break-glass)
1. Crea 2 cuentas cloud-only con contraseña larga y aleatoria.
2. Exclúyelas de las políticas de Conditional Access.
3. Guarda sus credenciales fuera de línea y monitorea cada inicio de sesión (regla en Sentinel, proyecto 2).

## 2. Políticas de Conditional Access
Activa primero en modo **Solo informe** (*Report-only*), revisa el impacto y luego en **Activado**.

| ID | Política | Usuarios | Aplicaciones | Control |
|---|---|---|---|---|
| CA001 | MFA para administradores | Roles de directorio privilegiados | Todas | Requerir MFA |
| CA002 | MFA para todos los usuarios | Todos (excepto break-glass) | Todas | Requerir MFA |
| CA003 | Bloquear autenticación heredada | Todos (excepto break-glass) | Todas | Bloquear (clientes heredados) |
| CA004 | MFA para gestión de Azure | Todos | Microsoft Azure Management | Requerir MFA |

## 3. RBAC y mínimo privilegio
- Asigna roles a **grupos**, no a usuarios individuales.
- Evita `Owner` permanente; usa `Contributor` o roles específicos con alcance de resource group.
- Roles usados en este proyecto: `Key Vault Administrator` (solo al admin del lab, alcance: el vault).

## 4. Evidencia a adjuntar (carpeta `docs/evidence/`)
- [ ] Lista de políticas CA (sin datos de tenant)
- [ ] Detalle de CA001 y CA004
- [ ] Resultado de *What If* o sign-in logs mostrando MFA exigido
- [ ] Asignaciones de rol del resource group
