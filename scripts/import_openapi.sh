#!/usr/bin/env bash
set -euo pipefail

# Uso:
#   AWS_REGION=us-east-1 ./scripts/import_openapi.sh [ruta/openapi.yaml] [API_ID(optional)] [STAGE_NAME(optional, default=$default)]
#   - Si API_ID se provee, reimporta sobre el API existente (actualización idempotente)
#   - Si no, crea un nuevo API y devuelve ApiId/ApiEndpoint

API_SPEC=${1:-templates/apigateway-openapi.yaml}
API_ID=${2:-}
STAGE_NAME=${3:-$default}
REGION=${AWS_REGION:-us-east-1}

if ! command -v aws >/dev/null; then
  echo "aws CLI no encontrado"; exit 1
fi

if [[ -n "$API_ID" ]]; then
  echo "===> Reimportando OpenAPI en API existente: $API_ID (region: $REGION)"
  aws apigatewayv2 reimport-api \
    --region "$REGION" \
    --api-id "$API_ID" \
    --body fileb://"$API_SPEC" \
    >/dev/null
  echo "Reimportación completada."
else
  echo "===> Importando OpenAPI y creando nuevo API (region: $REGION)"
  NEW_ID=$(aws apigatewayv2 import-api \
    --region "$REGION" \
    --body fileb://"$API_SPEC" \
    --query 'ApiId' --output text)
  API_ID="$NEW_ID"
  ENDPOINT=$(aws apigatewayv2 get-api --region "$REGION" --api-id "$API_ID" --query 'ApiEndpoint' --output text)
  echo "API creado: ApiId=$API_ID, Endpoint=$ENDPOINT"
fi

# Crear stage por defecto (ignorar si ya existe)
if [[ -n "$STAGE_NAME" ]]; then
  echo "===> Creando stage '$STAGE_NAME' con auto-deploy (si no existe)"
  aws apigatewayv2 create-stage \
    --region "$REGION" \
    --api-id "$API_ID" \
    --stage-name "$STAGE_NAME" \
    --auto-deploy \
    >/dev/null || true
  echo "Stage '$STAGE_NAME' listo."
fi

echo "Listo. ApiId=$API_ID"
