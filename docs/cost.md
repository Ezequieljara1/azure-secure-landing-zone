# Costos y limpieza

Este laboratorio está pensado para costar muy poco si se destruye al terminar.

## Antes de desplegar
1. Crea un **presupuesto** en Cost Management con alerta al 50 %, 80 % y 100 %.
2. Usa una suscripción de prueba o crédito gratuito de Azure.
3. Etiqueta los recursos (`project`, `env=lab`) — el script ya lo hace.

## Qué genera costo
| Recurso | Comportamiento |
|---|---|
| VNet, subredes, NSG | Sin costo directo |
| Key Vault (standard) | Cobro por operaciones, muy bajo |
| Storage LRS | Cobro por GB almacenado, mínimo |
| Log Analytics / Sentinel | **Cobro por GB ingerido**; el lab genera pocos datos, pero vigila la cuenta |

> Verifica los precios actuales en la calculadora oficial de Azure; cambian con el tiempo y la región.

## Limpieza
```bash
./scripts/destroy.sh rg-landingzone-lab
```
El Key Vault queda en *soft-delete* 90 días. Si vuelves a desplegar, cambia `nameSeed` (v1 → v2).

## Registro de costo real (completa tú)
| Fecha | Duración del lab | Costo observado | Notas |
|---|---|---|---|
| | | | |
