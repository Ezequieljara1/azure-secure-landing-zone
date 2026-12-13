#!/usr/bin/env bash
# Uso: ./scripts/deploy.sh <resource-group> <region>
# Ejemplo: ./scripts/deploy.sh rg-landingzone-lab eastus2
set -euo pipefail

RG="${1:?Falta resource group}"
LOCATION="${2:-eastus2}"

ADMIN_OID="$(az ad signed-in-user show --query id -o tsv)"
MY_IP="$(curl -s https://api.ipify.org)/32"

echo ">> Creando resource group $RG en $LOCATION"
az group create --name "$RG" --location "$LOCATION" --tags project=azure-secure-landing-zone env=lab >/dev/null

echo ">> What-if (vista previa de cambios)"
az deployment group what-if \
  --resource-group "$RG" \
  --template-file infra/main.bicep \
  --parameters adminObjectId="$ADMIN_OID" adminSourcePrefix="$MY_IP"

read -r -p "¿Continuar con el despliegue? (s/N) " ans
[[ "$ans" =~ ^[sS]$ ]] || exit 0

az deployment group create \
  --resource-group "$RG" \
  --template-file infra/main.bicep \
  --parameters adminObjectId="$ADMIN_OID" adminSourcePrefix="$MY_IP"
