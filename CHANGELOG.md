# Changelog

## 3.0.0 — Waysdrop V2 (D22): partner changelog

- **Published:** 2026-11-17 (spec branch `v2-spec`).
- **Cutover date on live: `<CUTOVER DATE — CTO to fill>`.** Staging has the new contract from `<STAGING DATE — CTO to fill>`.
- **Who:** every API-key integration (the single live partner), the six official SDKs, the Shopify channel app and the widget.
- **Why:** V2 is a force-update release. No v1 shim is kept after cutover. Everything below that is marked **Breaking** needs a change on your side before the cutover date. Everything **Additive** is safe to ignore until you want it.
- **Feature flags:** none. Every `/v2` operation is on for every partner account; the per-account flags were removed (2026-12). Ignore any leftover `x-feature-flag` or `404 FEATURE_DISABLED` on an operation; those routes never return it.

### Breaking

1. **Legacy webhook `delivery.collected` no longer carries the recipient's delivery code.** `data.deliveryCode` is now always `null`; the key is kept so your parser still sees it.
   - *Why:* a partner should never hold the code that completes a drop-off (security fix).
   - *Migrate:* stop reading `deliveryCode`. The recipient gets the code from Waysdrop directly.
2. **Legacy webhook `delivery.collected.status` can be `ORDER_COLLECTED`** (store-order deliveries), not only `PACKAGE_COLLECTED`.
   - *Migrate:* accept both values.
3. **OAuth discovery lives at `/oauth/.well-known/openid-configuration`.** The spec previously said `/.well-known/openid-configuration`. That path never existed on the server, so this corrects the documentation.
   - *Migrate:* point OIDC discovery at the `/oauth/` URL, and read the endpoint URLs from the document.
4. **The PKCE test vector changed** to RFC 7636 Appendix B. The old verifier was 42 characters, below the RFC minimum of 43.
   - *Migrate:* re-vendor `fixtures/oauth-pkce.json` and generate verifiers of 43–128 characters.
5. **`POST /profile` with an API key no longer returns `accessToken`** (V2 auth AS-3; not a documented partner route).
   - *Migrate:* do not depend on it.
6. **Legacy error bodies lose `ip` and `environment`, and `url` loses its query string,** when the V2 auth work (AS-9) ships. Both fields are now marked deprecated in `ApiErrorResponse`.
   - *Migrate:* use `correlationId`, `statusCode`, `message` and `details.code`.
7. **429 quota errors: the quota object is `details.quota`, not a top-level `quota`.** The server has always sent it this way; the old spec and `fixtures/error-quota.json` were wrong.
   - *Migrate:* read `details.quota` (`QuotaExceededDetails`: `limit`, `remaining`, `resetAt`, `resetIn`).
8. **Pickup confirmation: the courier holds the code, not your pickup staff.** `requireCollectionProofCode` and `requireDeliveryProofCode` keep their names, defaults (`true`) and independence. What `requireCollectionProofCode` does changed:
   - `true` or not sent: the courier shows a 4-digit code and a QR; the pickup contact types or scans it before handing the package over. The contact gets a link by SMS and email (no app or login). With no usable phone or email on the pickup we use your account's; if those are missing too, no link goes out and the courier confirms with a photo that our team checks. The delivery is never stuck.
   - `false`: no code, no link, no message. The courier completes the pickup as before.
   - **Legacy webhook `delivery.awaiting.collection`: `proofCode` is `null` for a courier pickup** (a string only when the buyer collects, `collectionConfirmation` `BUYER_SHOWS_CODE`). `GET /api/deliveries/{deliveryId}` `proofs[].code` is `null` for a courier pickup too. Proof of delivery is unchanged.
   - Deliveries in progress when this ships use the new rule; a code we sent before stops working. No extra webhook is sent for them, so `proofCode` in an earlier `delivery.awaiting.collection` is void.
   - *Migrate:* stop showing or forwarding `proofCode`; send a working phone or email for the pickup contact; accept `null` for `proofCode`.
9. **`GET /api/deliveries/{deliveryId}`: a store order's courier position is hidden until the courier is on the way to the buyer.** For `type` `ORDER`, `courier.currentLocation` and `courier.eta` are `null` before the order is collected, while the courier has another open job, during a handover to another courier, and once the order is delivered or cancelled. When shown, the position is rounded to 4 decimals (about 11 m). The keys and their shape are unchanged.
   - *Why:* the position also showed the courier at other customers' addresses. Buyers in the app already follow this rule.
   - *Migrate:* accept `null` for both fields at any time, and use `status` to show progress.
10. **`GET /api/deliveries/{deliveryId}`: errands, and `P2P` deliveries booked in the V2 app, show the courier as the app shows the sender.** `courier.currentLocation` and `courier.eta` are `null` once the delivery is delivered or cancelled, and while the courier's last report is from before they had this delivery. When shown, the position is rounded to 4 decimals. This covers every `ERRAND`, older ones too. Deliveries created with `POST /api/request` and `P2P` deliveries booked before V2 are not affected.
   - *Why:* the last position could be from the courier's own time or another customer's job.
   - *Migrate:* as item 9.

### Additive

1. **Webhooks v2** (`PARTNER_WEBHOOKS_V2`).
   - **Envelope:** a versioned envelope with `apiVersion` `2026-11-25`, `id` as the dedupe key, `sequence` per resource, `livemode`, and `data.object` / `data.previous`.
   - **Catalogue:** 24 event types (`schemas/webhooks/v2/catalogue.json`), each with a JSON Schema and a fixture.
   - **Signatures:** timestamped HMAC `Waysdrop-Signature: t=…,v1=…` with two-secret rotation (`schemas/webhooks/v2/README.md`, vectors in `fixtures/webhooks/v2/signature.json`).
   - **Delivery:** multiple endpoints per account with event subscriptions; at-least-once delivery with backoff for up to 3 days.
   - **Management:** delivery logs, resend, replay and ping through `/v2/webhooks/*` (12 operations).
   - Money in v2 events is `{ amountMinor: "<integer string>", currency }`.
   - *Migrate (per endpoint, when ready):*
     1. Create a v2 endpoint, or switch your migrated legacy endpoint with `PATCH /v2/webhooks/endpoints/{id}` `{ "format": "v2" }`, and store the `whsec_` secret it returns.
     2. Verify `Waysdrop-Signature` against the raw body, and dedupe on `id`.
     3. Map the event names (`p2p.delivery.created`/`errand.delivery.created` → `delivery.created`, `delivery.request.accepted` → `delivery.assigned`, `delivery.in.transit` → `delivery.in_transit`, `order.confirmed` → `order.accepted`, `payment.received` → `payment.succeeded`, `refund.processed` → `payment.refunded`).
     4. Until you switch, your existing URL keeps receiving the legacy `{event, data}` format and `x-waysdrop-signature`.
2. **Multi-store checkout: withdrawn (2026-12-09).** The draft listed `/v2/checkout-sessions` and `POST /v2/orders/{orderId}/cancel` here. Partner API keys never shop: those routes answer 403 `API_KEY_ROUTE_NOT_ALLOWED` to an API key and are no longer in this spec. They were never in a published partner spec (2.1.0) and never ran on live.
3. **New legacy webhook `checkout.paid`** `{checkoutSessionId, orderIds, amount, reference}`. `order.created` and `order.cancelled` may carry `checkoutSessionId`. `refund.processed` is now in the `WebhookEventName` enum (it was already sent).
4. **Error model.**
   - `/v2` errors are RFC 9457-style `Problem` bodies: switch on `code`.
   - `ErrorCode` lists every machine-readable code, and each operation lists its own in `x-error-codes`.
   - `/api/*` keeps its error body, with `details.code` where one exists (`ADDRESS_PIN_MISMATCH`).
5. **Idempotency** on `/v2` writes (`Idempotency-Key`). Keys are scoped per account and API key and replayed for 24 h.
6. **Keyset pagination** on `/v2` lists (`limit` + `cursor` → `page.nextCursor`).
7. **Documented behaviour** that was always true but never written down:
   - **Rate limits:** a global 180/min per IP with `X-RateLimit-*` and `Retry-After`; quotas; the public-key limit (60/min per key and IP).
   - **Unpaid usage:** 402 when API usage is unpaid.
   - **Maintenance:** 400 in maintenance and read-only mode.
   - **Correlation ids:** `X-Correlation-Id` / `X-Request-Id`.
   - **Request bodies:** unknown body fields are stripped.
   - **Test vs live:** staging keys work only on staging, live keys only on live; there is no test mode on live.
8. Every `/api/*` operation now has typed request and response schemas (see below).
9. **`POST /api/deliveries/{deliveryId}/collection-link`** (`resendCollectionLink`): sends the pickup contact a new link. No body; 1 a minute and 5 a day per pickup. 200 `{ sentTo, expiresAt }`; 404 `DELIVERY_NOT_FOUND`, 409 `COLLECTION_NOT_READY` or `COLLECTION_LINK_NOT_NEEDED`, 429 `COLLECTION_LINK_LIMIT` (`details.retryAfterSec`). New `ErrorCode`s: those three plus `DELIVERY_NOT_FOUND`.
10. **New field `collectionConfirmation`** on the legacy webhook `delivery.awaiting.collection`: `COURIER_SHOWS_CODE`, `COURIER_ENTERS_CODE` (Fulfilled by Waysdrop only), `BUYER_SHOWS_CODE` or `NONE`. Treat an unknown value as nothing to do.
11. **Package `value` is optional** on `POST /api/package`: absent on create = 0 (no declared value); on edit, absent = unchanged and 0 clears it. `description: null` clears the note on edit. The delivery price does not depend on `value`.
12. **Pay on delivery limit on `POST /api/request`.** A `payOnDelivery` request that would collect more than one delivery may is refused with 422 `POD_UNAVAILABLE` (`details.reason` `OVER_DROP_LIMIT`, `details.limitUsd`). API keys get the API limit (USD 10,000 per drop-off by default; Waysdrop can change it). Nothing is created or charged. New `ErrorCode`: `POD_UNAVAILABLE`.
   - *Migrate:* show the limit, or lower the declared value or turn off pay on delivery.
13. **`order.cancelled` for a refused pay on delivery order.** When the buyer refuses a store order at the door (or doesn't pay), the courier takes it back; once the store or the Waysdrop warehouse confirms it is back, the order is `CANCELLED` and `order.cancelled` is sent to the key the order was placed with and to the store's own live key. Legacy body: `canceledBy` `REFUSED_AT_DOOR` and `refusalReason` (`REFUSED` or `DID_NOT_PAY`); v2: `data.previous.status`. Nothing is sent at the refusal itself.
   - *Migrate:* treat it like any other cancel; accept unknown `canceledBy` values.
14. **`ReturnIneligibleReason` gains `NEEDS_SUPPORT`** (`schemas/enums.json`; app route `GET /v2/orders/{orderId}/return` and 409 `RETURN_NOT_ELIGIBLE` `details.reason`, not a partner route): an earlier return of the order was cancelled after its pickup, so only support can book another. Show "Contact support" instead of booking; treat an unknown reason as not bookable in the app.

### Not exposed to partners in V2 (verified on the server)
- **Multi-stop deliveries** (N pickups → N drop-offs, `/v2/deliveries`) are first-party only at launch. `/api/request` stays one pickup → one drop-off, with no `stops[]`.
- **Negotiation** (offers and counter-offers) and its events are first-party only (planned for V2.1).
- **Shopping** (`/v2/cart`, `/v2/checkout-sessions`, `/v2/orders`, store products and catalogue) does not accept API keys: 403 `API_KEY_ROUTE_NOT_ALLOWED`. The Partner API creates and manages deliveries. Store-side webhooks (`order.*`, `checkout.paid`) are unchanged.

### `/api/*` operation changes
No `/api/*` route or `operationId` changed, and the server behaviour is unchanged. The spec now types every request and response exactly as the server handles them, which corrects several old entries. **Treat the corrections as breaking only if your code relied on the old, wrong spec.**

- **`DeliveryStatus` corrected (breaking for typed clients).**
  - `ACCEPTED` never existed and is removed.
  - Added `REASSIGNING`, `ORDER_ASSIGNED`, `ORDER_CONFIRMED`, `ORDER_COLLECTED`, `AWAITING_CONFIRMATION` and `PACKAGE_ASSIGNED`.
  - *Migrate:* accept every value; new values may be added.
- **`DeliveryPackageSize`:** `EXTRA_LARGE` never existed and is removed (`SMALL | MEDIUM | LARGE`).
- **`POST /api/package`:** `weight` is not accepted; the server derives it from `size` (2/7/15 kg). `quantity` is an integer from 1 to 999.
- **`POST /api/request`:**
  - The body is `ApiGetRouteData` plus the request fields. The pricing-only fields (`totalWeight`, `totalValue`, `packageType`, `items`, `slot`, `courierProfileId`) are ignored there.
  - Adds `currency` and `externalReference` (duplicate references return the stored delivery).
  - `paymentMethodType`: use `WALLET` or `CHECKOUT`.
  - The response is one of three typed shapes: wallet, checkout or replay.
- **`POST /api/pricing`:** documents `packageType`, `items[]` and `courierIds`. The response is one of two typed shapes, packages mode or totals mode.
- **`POST /api/payments/checkout`:** documents `externalReference` and `inputCurrency`; `amount` uses the 3.1 `exclusiveMinimum: 0`.
- **`GET /api/countries|states|cities`:** `limit` is ignored by the server and has been removed from the spec. Results are capped at 100.
- **`GET /api/deliveries`:** documents the `externalReference` filter. `page`/`limit` are clamped (`limit` ≤ 100), not rejected. The response is `data: { data: [...], meta }` (nested `data`).
- **`DisplayMoney.local`** documents `isStale` and `fromSnapshot`.
- **`?currency=`** is trimmed and upper-cased, then must be 3 letters (400 otherwise).
- **Errors:**
  - Validation 400 `message` is a single string (messages joined with "; ").
  - 503 `MAPS_UPSTREAM_UNAVAILABLE` on route, pricing and request.
  - 400 `DELIVERY_PRICING_BLOCKED` (`details.fleetTypeId`, `details.reason`) on pricing and request.
  - 409 `UPGRADE_REQUIRED` on cancel for a V2 job.
  - 402 when API usage is unpaid.

### Address precision (Maps work, MG-6), carried into 3.0.0

Address precision (Maps work, plan item MG-6). All changes are additive and document behaviour the server already has.

- **Partner address shape, frozen per D26 #14.** New `PartnerAddress` schema (`openapi/partner-api.yaml`, `schemas/common.json`) lists the exact address object sent in webhooks and in `/api/*` responses: the 50 pre-2026-11 `Address` columns, with types and nullability. No other key is ever sent; new address columns (landmark, delivery instructions, Plus Code, pin metadata) reach partners only through a versioned payload. Webhook `origin` / `destination` (`schemas/webhooks/events.json`) now reference it instead of `{ "type": "object" }`, and `GeoLocation` in `schemas/responses.json` is a deprecated alias of it. CTO sign-off: frozen per D26 #14.
- **`RoutePoint` input** (`POST /api/route`, `/api/pricing`, `/api/request`): `origin` / `destination` accept a plain string (max 255) or a `RoutePoint`. Documented range checks: `lat` in [-90, 90], `lon` in [-180, 180], `googlePlaceId` matching `^[A-Za-z0-9_-]{10,512}$`. New optional fields: `pinSource` (`CONFIRMED_PIN | GPS | PLACE | GEOCODE`, also in `schemas/enums.json`), `gpsAccuracyM` (0 to 5000, rounded), `gpsFixAt`, `landmark` (max 120), `deliveryInstructions` (max 500).
- **422 `ADDRESS_PIN_MISMATCH`** on `POST /api/route`, `/api/pricing` and `/api/request`: `details` = `{ code, field: "origin" | "destination", distanceM, suggested: { lat, lng, formattedAddress } }`. New schemas `AddressPinMismatchError`, `AddressPinMismatchDetails`, `SuggestedLocation`.
- `ApiErrorResponse` lists the remaining envelope fields the server already sends (`correlationId`, `method`, `timestamp`, `url`, `environment`, `ip`, `health`).
- Fixtures: `fixtures/partner-address.json`, `fixtures/error-address-pin-mismatch.json`.

### Tooling (spec repo)
- Zero-dependency CI gates:
  - `scripts/selftest.js` tests the validators themselves.
  - `scripts/lint-openapi.js` checks refs, operationIds, path params, security, error-code coverage and response examples.
  - `scripts/validate-fixtures.js` validates every fixture against its schema through `fixtures/manifest.json`, and fails on any unlisted fixture.
  - `scripts/compute-signature-fixture.js` now **verifies** by default; pass `--write` to regenerate.
- New fixtures:
  - `fixtures/problem-*.json`
  - the corrected `fixtures/error-quota.json`
  - `fixtures/webhooks/v2/*`

## 2.1.0

- Public API key prefix (`wsp_pub_live_` / `wsp_pub_staging_`)
- `externalReference` on deliveries and payments
- `GET /api/payments/by-external-reference/{externalReference}`
- Webhook event `refund.processed`

## 2.0.0

- OAuth protocol OpenAPI (`openapi/oauth-protocol.yaml`)
- OAuth JSON Schemas (`schemas/oauth/`)
- OAuth fixtures including shared PKCE test vector

## 1.0.0

- Initial Partner API OpenAPI spec and webhook JSON Schemas
- Shared test fixtures for all SDKs
