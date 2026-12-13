# Excepciones de Checkov (justificadas)

| Check | Estado | Justificación | Plan |
|---|---|---|---|
| CKV_AZURE_189 | Aceptado | Key Vault con firewall `Deny`; acceso público a nivel de red habilitado solo para administración. Private Endpoint tiene costo. | Módulo opcional con Private Endpoint |
| CKV_AZURE_59 | Aceptado | Acceso anónimo a blobs deshabilitado y red en `Deny`; falta deshabilitar el acceso de red público (requiere Private Endpoint). | Idem |
| CKV_AZURE_43 | Falso positivo | El nombre viene de un parámetro no resoluble por Checkov; cumple las reglas (a-z, 0-9, 3-24). | Ninguno |
| CKV_AZURE_206 | Aceptado | LRS por costo en laboratorio. | Parametrizar SKU (ZRS/GRS en producción) |
