#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PARTNER_SPEC="$ROOT/openapi/partner-api.yaml"
OAUTH_SPEC="$ROOT/openapi/oauth-protocol.yaml"
WIDGET_SPEC="$ROOT/openapi/widget.yaml"
COURIER_SPEC="$ROOT/openapi/courier-api.yaml"
EVENTS="$ROOT/schemas/enums.json"

required_partner_paths=(
  "/api/countries"
  "/api/states"
  "/api/cities"
  "/api/route"
  "/api/fleet-types"
  "/api/pricing"
  "/api/request"
  "/api/package"
  "/api/packages"
  "/api/wallet"
  "/api/payments/checkout"
  "/api/account"
  "/api/exchange-rate"
  "/api/convert"
  "/api/deliveries"
  "/api/deliveries/{deliveryId}"
  "/api/request/{deliveryId}/cancel"
  "/api/package/{packageId}"
  "/api/payments/by-external-reference/{externalReference}"
  "/api/stores"
  "/api/stores/{storeId}"
  "/api/stores/{storeId}/branches"
  "/api/stores/{storeId}/products"
  "/api/stores/{storeId}/products/{idOrSlug}"
  "/api/stores/{storeId}/offers"
  "/api/stores/{storeId}/branches/{branchId}/stock"
  "/api/stores/{storeId}/products/sync"
  "/api/stores/{storeId}/quote"
  "/api/stores/{storeId}/shoppers/login-code"
  "/api/stores/{storeId}/shoppers/verify"
  "/api/stores/{storeId}/shoppers/me"
  "/api/stores/{storeId}/shoppers/sign-out"
  "/api/stores/{storeId}/orders"
  "/api/stores/{storeId}/orders/{orderId}"
  "/api/stores/{storeId}/orders/{orderId}/return"
  "/api/stores/{storeId}/orders/{orderId}/return/quote"
  "/api/stores/{storeId}/price-offers"
  "/api/stores/{storeId}/price-offers/bounds"
  "/api/stores/{storeId}/price-offers/{offerId}"
  "/api/stores/{storeId}/price-offers/{offerId}/accept"
  "/api/stores/{storeId}/price-offers/{offerId}/counter"
  "/api/stores/{storeId}/price-offers/{offerId}/decline"
  "/api/stores/{storeId}/price-offers/{offerId}/withdraw"
  "/v2/webhooks/endpoints"
  "/v2/webhooks/endpoints/{id}"
  "/v2/webhooks/deliveries/{id}/resend"
)

# M7 (2026-12-09): partner API keys never shop. These answer 403
# API_KEY_ROUTE_NOT_ALLOWED to a key and must not be documented here.
forbidden_partner_path_prefixes=(
  "/v2/checkout-sessions"
  "/v2/orders"
  "/v2/cart"
)

required_oauth_paths=(
  "/oauth/.well-known/openid-configuration"
  "/oauth/authorize"
  "/oauth/token"
  "/oauth/revoke"
  "/oauth/userinfo"
)

# Every route the embeddable widget calls (waysdrop-server src/widget/).
required_widget_paths=(
  "/widget/frame-policy"
  "/widget/config"
  "/widget/payment/status"
  "/widget/package"
  "/widget/packages"
  "/widget/package/{packageId}"
  "/widget/cost/fleets"
  "/widget/cost"
  "/widget/request"
  "/widget/request/verify-otp"
  "/widget/deliveries/otp"
  "/widget/deliveries/verify-otp"
  "/widget/deliveries/quote"
  "/widget/deliveries"
  "/widget/cart"
  "/widget/cart/lines"
  "/widget/cart/lines/{id}"
  "/widget/checkout/otp"
  "/widget/checkout/verify-otp"
  "/widget/checkout/{id}"
  "/widget/checkout/{id}/address"
  "/widget/checkout/{id}/confirm"
)

# Courier companies (draft: the server does not have these yet).
required_courier_paths=(
  "/api/courier/me"
  "/api/courier/jobs/requests"
  "/api/courier/jobs"
  "/api/courier/jobs/{jobId}"
  "/api/courier/jobs/{jobId}/accept"
  "/api/courier/jobs/{jobId}/decline"
  "/api/courier/jobs/{jobId}/assign"
  "/api/courier/stops/{stopId}/on-the-way"
  "/api/courier/stops/{stopId}/arrive"
  "/api/courier/stops/{stopId}/pickup-code"
  "/api/courier/proofs"
  "/api/courier/stops/{stopId}/complete"
  "/api/courier/stops/{stopId}/fail"
  "/api/courier/practice/jobs"
  "/api/courier/practice/jobs/{jobId}/events"
  "/api/courier/practice/events"
  "/api/courier/riders"
  "/api/courier/riders/{riderId}"
  "/api/courier/riders/locations"
  "/api/courier/vehicles"
  "/api/courier/vehicle-types"
  "/api/courier/vehicle-photos"
  "/api/courier/vehicles/{vehicleId}"
)

required_oauth_schemas=(
  "discovery.json"
  "token-response.json"
  "revoke-response.json"
  "userinfo-response.json"
  "error-response.json"
  "enums.json"
)

required_oauth_fixtures=(
  "oauth-discovery.json"
  "oauth-token-response.json"
  "oauth-userinfo-profile.json"
  "oauth-pkce.json"
)

echo "Validating partner-api.yaml paths..."
for path in "${required_partner_paths[@]}"; do
  if ! grep -qF "    $path:" "$PARTNER_SPEC"; then
    echo "MISSING path: $path"
    exit 1
  fi
done

echo "Checking no commerce route is documented for partners..."
for prefix in "${forbidden_partner_path_prefixes[@]}"; do
  if grep -qF "    $prefix" "$PARTNER_SPEC"; then
    echo "FORBIDDEN path documented: $prefix"
    exit 1
  fi
done

echo "Validating oauth-protocol.yaml paths..."
for path in "${required_oauth_paths[@]}"; do
  if ! grep -qF "    $path:" "$OAUTH_SPEC"; then
    echo "MISSING OAuth path: $path"
    exit 1
  fi
done

echo "Validating widget.yaml paths..."
for path in "${required_widget_paths[@]}"; do
  if ! grep -qF "    $path:" "$WIDGET_SPEC"; then
    echo "MISSING widget path: $path"
    exit 1
  fi
done

echo "Validating courier-api.yaml paths..."
for path in "${required_courier_paths[@]}"; do
  if ! grep -qF "    $path:" "$COURIER_SPEC"; then
    echo "MISSING courier path: $path"
    exit 1
  fi
done

echo "Validating OAuth JSON schemas..."
for schema in "${required_oauth_schemas[@]}"; do
  if [[ ! -f "$ROOT/schemas/oauth/$schema" ]]; then
    echo "MISSING OAuth schema: $schema"
    exit 1
  fi
  node -e "JSON.parse(require('fs').readFileSync('$ROOT/schemas/oauth/$schema','utf8'))"
done

echo "Validating OAuth fixtures..."
for fixture in "${required_oauth_fixtures[@]}"; do
  if [[ ! -f "$ROOT/fixtures/$fixture" ]]; then
    echo "MISSING OAuth fixture: $fixture"
    exit 1
  fi
  node -e "JSON.parse(require('fs').readFileSync('$ROOT/fixtures/$fixture','utf8'))"
done

echo "Validating PKCE fixture vector..."
node -e "
const crypto = require('crypto');
const fs = require('fs');
const pkce = JSON.parse(fs.readFileSync('$ROOT/fixtures/oauth-pkce.json','utf8'));
const digest = crypto.createHash('sha256').update(pkce.code_verifier).digest('base64url');
if (digest !== pkce.code_challenge) {
  console.error('PKCE vector mismatch');
  process.exit(1);
}
"

echo "Validating webhook event catalog..."
event_count=$(node -e "
  const e = require('$EVENTS');
  console.log(e.definitions.WebhookEventName.enum.length);
")
if [[ "$event_count" -lt 22 ]]; then
  echo "Expected at least 22 legacy webhook events, found $event_count"
  exit 1
fi

echo "Self-testing the zero-dependency validators..."
node "$ROOT/scripts/selftest.js"

echo "Linting OpenAPI documents..."
node "$ROOT/scripts/lint-openapi.js"

echo "Validating every fixture against its schema..."
node "$ROOT/scripts/validate-fixtures.js"

echo "Verifying webhook signature vectors (legacy + v2)..."
node "$ROOT/scripts/compute-signature-fixture.js"

echo "Contract validation passed."
