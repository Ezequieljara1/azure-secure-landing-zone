#!/usr/bin/env bash
# Elimina TODO el resource group del laboratorio para evitar costos.
# Uso: ./scripts/destroy.sh <resource-group>
set -euo pipefail

RG="${1:?Falta resource group}"
read -r -p "Se eliminará el resource group '$RG' y todo su contenido. ¿Seguro? (s/N) " ans
[[ "$ans" =~ ^[sS]$ ]] || exit 0

az group delete --name "$RG" --yes --no-wait
echo ">> Eliminación iniciada. Recuerda: el Key Vault queda en soft-delete 90 días (purge protection)."
echo ">> Si redespliegas, cambia el parámetro nameSeed (v1 -> v2)."
