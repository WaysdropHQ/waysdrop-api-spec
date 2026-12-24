# Changelog

## Partner API: a maximum for payments in another currency (2026-12-25)

- **Who:** partners who use `createPaymentCheckout` and take payments in another currency than their wallet's. Comes with the next server release. No field changed.

1. **422 `TOP_UP_OVER_MAXIMUM`:** the payer would be charged in another currency than your wallet's, and the amount is above the current maximum for one payment. `details.maximum` gives it as `usd`, `credit` and `charge`, each `{ minor, currency }`. Read it from there, because it can change. Nothing is saved, and the reference stays free. Payments in your wallet's own currency have no maximum.
2. **`credit`, now precise about time:** when the currencies differ, it is exact for a payment in full within one hour of opening the page. Afterwards your wallet gets the value on arrival, never more. A part payment gets the same share.
3. **400 `VALIDATION_FAILED` for an `amount` with too many decimals:** more than its currency has, or more than two. Before, it was rounded.

## Partner API: when the payment page does not open (2026-12-24)

- **Who:** partners who create deliveries with `CHECKOUT` on `POST /api/request` or `POST /api/deliveries`. Comes with the next server release. No field changed.

1. **Too small for a payment page:** 400 `Amount below minimum for <PROCESSOR> in <CUR>` now comes before anything is created. Before, a delivery nobody could pay was left behind.
2. **We cannot take the payment:** 422 `PAYMENT_UNAVAILABLE`, also before anything is created.
3. **The payment provider does not answer (5xx):** nothing is charged and the delivery is `CANCELLED`. Send the same request again: the same `Idempotency-Key`, `externalReference`, quote and packages can be used.
4. **A delivery that ends unpaid** gives its packages back, so you can send the same `packageId` again.

## Partner API: a used `Idempotency-Key` with a different body is a 409 (2026-12-24)

- **Who:** partners who create deliveries with `POST /api/request` or `POST /api/deliveries`. Comes with the next server release. Nothing to change if you use one key per delivery.

1. **What changes:** a key you already used, sent with a different body, answers 409 `IDEMPOTENCY_KEY_REUSED`. Nothing is priced, created or charged. Before, `POST /api/request` always answered 201 with the first delivery, and `POST /api/deliveries` did after its first 24 hours.
2. **What to do on this 409:** to retry the first delivery, send its body again unchanged. For a new delivery, use a new key.
3. **What stays:** the same key with the same body still returns the first delivery and never charges twice. The order of the fields does not matter, and on `POST /api/request` a top-level `currency` may differ. The key stays optional there. A known `externalReference` still returns its delivery, unless the key was used with a different body.
4. **Older deliveries** (created before the release) are not checked: their key still answers with that delivery.
5. **`createMultiStopDelivery`, list corrected:** `x-error-codes` now has the five `IDEMPOTENCY_*` codes it already answered.

## Partner API: payments from abroad (2026-12-24)

- **Who:** partners who use `createPaymentCheckout` or the Storefront API. Comes with the next server release. One new field; no operation changed.

1. **`credit` on `createPaymentCheckout`:** what your wallet gets, `{ minor, currency }` or `null`. `charge_amount` and `charge_currency` are still what the payer pays. The two can differ.
2. **422 `PAYMENT_UNAVAILABLE` on `createPaymentCheckout`:** we cannot take a card or bank transfer into a wallet in that currency yet. Nothing is saved, and the reference stays free. The 400 `Country <CC> is not active on Waysdrop.` is gone.
3. **A shopper abroad can quote and make a price offer.** 422 `ADDRESS_OUT_OF_SERVICE_AREA` is now only about the delivery address. A quote without an address, `makeStorefrontPriceOffer` and `getStorefrontPriceOfferBounds` no longer answer it.
4. **Currency of a quote without an address, text only:** it is an estimate. The address decides the currency, so quote again when you have one.

## Courier API 1.0.0: live (2026-12-24)

- **Who:** courier companies. The API answers on `https://api.waysdrop.com/api/courier/*`. No field, code or operation changed from the last draft.

1. **Practice** needs no approval: the company's owner creates a test key on the courier website.
2. **A live key** needs a verified company, and Waysdrop approves the company once.

## Courier API: an invitation can still be read after it is accepted (2026-12-24)

- **Who:** nobody yet, the Courier API is still a draft. No field changes.

1. **`getRider` with an `invitationId`** answers the rider once they accept. It was 404 `RIDER_NOT_FOUND`. Withdrawing with it works only while the invitation is open, as before.
2. **Practice jobs:** the job's `pay` now leaves out a failed drop-off that waits for a check, as real jobs do.
3. **`pay` on a `CANCELLED` job, text only:** it is the pay that was agreed, not money you got. Leave cancelled jobs out when you add up pay.

## Courier API: staff also check a failed drop-off that only your server reported (2026-12-24)

- **Who:** nobody yet, the Courier API is still a draft. **No field or value is new:** `tripPay` and `tripPayReview` can now be set on a drop-off too.

1. **When:** a drop-off failed, and the rider's own Waysdrop app did not show the rider there on arriving and when it failed. Shown by the app both times: nothing changes.
2. **What you see:** `tripPayReview` is `UNDER_REVIEW` with the amount, in the answer of `failStop` and on the stop in `getJob`. The `RETURN` stop is there at once; take the goods back as usual.
3. **Pay:** the job's `pay` leaves out the trip to that drop-off and back until staff approve. `job.changed` tells you when they decide. Approved while the job runs: it is in the job's `pay`. Approved after: it is paid on its own. Rejected: that drop-off and its way back earn nothing.
4. **Practice jobs** answer the same, and no money moves.

## Courier API: practice jobs ask your own riders too (2026-12-24)

- **Who:** nobody yet, the Courier API is still a draft. No field changes.

1. **`createPracticeJob`** asks the company's own practice riders who are ready, not only the two invented ones: free, with an `AVAILABLE` Motorcycle and a position from the last 24 hours. At most five riders are asked for a job. The order in `offers` is not fixed.

## Partner API: an unknown currency is your 4xx, not our 500 (2026-12-24)

- **Who:** partners who send `currency`, `inputCurrency`, `from` or `to` on `/api/*`. Comes with the next server release. Nothing to change if you send currencies we support.

1. **Reads:** an unknown `currency` is 400 `VALIDATION_FAILED`, with `details.errors` naming the field, on `POST /api/pricing` with `packagesId`, `GET /api/packages`, `/api/wallet`, `/api/deliveries` and `/api/deliveries/{deliveryId}`. `GET /api/exchange-rate` and `/api/convert` do the same for `from` and `to`. All were a 500. A 500 here now means we have no rate right now for a currency we do know.
2. **`POST /api/package`:** a `value` in an unknown `inputCurrency` is 422 `CURRENCY_UNAVAILABLE` with `details.field` `inputCurrency`, and nothing is saved. It was a 500.
3. **A malformed code** (`naira`) is the same 400 as before. `details.errors` now names `currency`, `inputCurrency` or `currencyCode`; it was empty.
4. **What counts as unknown:** a code that is not in ISO 4217 and not on our own lists, or an ISO one we have no rate for. `XBT` and `CNH`, for example, are refused.
5. **`POST /api/request`, text corrected:** it said an unknown `currency` could be a 500 after the delivery was made. It is 422 `CURRENCY_UNAVAILABLE` before anything is created or charged, as the same page already said.
6. **Cancelling twice at once:** the 429 of `cancelDeliveryRequest` has `Retry-After`, `details.retryAfterSeconds` and `details.nextStep`.
7. **Read-only maintenance:** a GET that has to write something is 503 `MAINTENANCE` too. It was a 400.

## Storefront and delivery errors: every code written down (2026-12-24)

- **Who:** shops that use the Storefront API, and partners who create deliveries with `POST /api/request`. Every code here comes with the next server release; most were already sent, only not written down. **A few change on the Storefront routes** (point 8).

1. **Storefront orders and quotes** list every code they can answer, with what to do. New in the list: `PRODUCT_UNAVAILABLE`, `STORE_UNAVAILABLE`, `INVALID_OPTIONS`, `PICKUP_UNAVAILABLE`, `INVALID_DELIVERY_SLOT`, `STORE_OUT_OF_RANGE`, `DELIVERY_UNAVAILABLE`, `FLASH_LIMIT_REACHED`, `FLASH_SOLD_OUT`, `FLASH_ENDED`, `PROMO_INVALID`, `PROMO_CONFLICT`, `OWN_STORE_PURCHASE`, `CHECKOUT_STORE_LIMIT`, `CHECKOUT_SESSION_EXPIRED`. Quote and order also list `MAPS_UPSTREAM_UNAVAILABLE`, `ADDRESS_NOT_FOUND` and `ADDRESS_OUT_OF_SERVICE_AREA`. `quoteStorefrontReturn` lists what stops a way back from being priced. **`PRICING_UNAVAILABLE`** is 503 here (try again) and 422 on deliveries (it won't help).
2. **Shopper sign-in:** `ACCOUNT_CLOSED`, `IDENTITY_BLOCKED`, `ACCOUNT_BANNED` and `ACCOUNT_UNAVAILABLE`, all 403 and only after the right code. **Price offers:** `OWN_STORE_PURCHASE` and `PRICING_UNAVAILABLE` on `bounds` and `make`, `PRICE_OFFER_UNAVAILABLE` on `accept`.
3. **`POST /api/request`:** `PAYMENT_METHOD_NOT_SUPPORTED` and `DELIVERY_TYPE_NOT_SUPPORTED` are in the code list, and the answer's `engine`, `payment` and `quote` have schemas.
4. **Maintenance is 503 `MAINTENANCE` with `Retry-After: 300` and `details.nextStep`**, also for writes while the server is read-only: that was a 400 before. The Courier API answers both with 503 `SERVICE_BUSY`.
5. **Limits:** every 429 has `details.nextStep`, and `Retry-After` with `details.retryAfterSeconds`. Only `PRICE_OFFER_LIMIT` with `limit` `TOO_MANY_LIVE` has no wait: an answer or a withdrawal clears it. The `X-RateLimit-*` headers belong to `RATE_LIMITED` and `QUOTA_EXCEEDED` only. A sign-in code that could not be sent is 503 `SERVICE_BUSY`; a number in a country we do not text is 422 `PHONE_COUNTRY_UNAVAILABLE`.
6. **A quote line's `issue.reason`** is always there, null unless the problem is a price offer.
7. **Refused keys:** `API_KEY_ROUTE_NOT_ALLOWED` is in the text, and when `API_KEY_PUBLIC_NOT_ALLOWED` is 401 instead of 403.
8. **Changed on the Storefront routes only:**
   - A country we do not serve is 422 `ADDRESS_OUT_OF_SERVICE_AREA`. It was 503 `PRICING_UNAVAILABLE`, which now always means "try again".
   - An address we cannot find is 422 `ADDRESS_NOT_FOUND`. It was a plain 400 (`VALIDATION_FAILED`).
   - `ACCOUNT_CLOSED` and `IDENTITY_BLOCKED` are 403. They were 400.
   - An order names a problem with an item as the quote does: `PRODUCT_UNAVAILABLE` for `VARIANT_UNAVAILABLE` and `PRICE_UNAVAILABLE`, `INVALID_OPTIONS` for `INVALID_VARIANT`. `INSUFFICIENT_STOCK` always has `details.stores`.
   - `CHECKOUT_STORE_LIMIT` is answered by the quote too, not only by the order.
9. **`POST /api/request` again with the same key:** `payment.method` is what the delivery was paid with, not what the retry's body says. It is left out when you owed nothing.
10. **Deprecated:** `fx.source` in a wallet debit of `createMultiStopDelivery`. It is still sent. Do not use it.
11. **`COLLECTION_LINK_LIMIT`** (`resendCollectionLink`) now names its wait as every other 429 does: `Retry-After`, `details.retryAfterSeconds` and `details.nextStep`. The old `details.retryAfterSec` is still sent. Do not use it.

## Courier API: a job can be without a rider; an invitation says if we tell them (2026-12-24)

- **Who:** nobody yet, the Courier API is still a draft.

1. **`Job.riderId` can be null**, while the job rests at a sorting centre, between two riders. The same in `job.cancelled`; `JobProgress` and `job.changed` could already be null and now say so for this case. `job.assigned` and `job.completed` always name a rider.
2. **`inviteRider` answers `InvitedRider`**: every field of `Rider`, and `notice` (`EMAIL`, `NO_EMAIL`, `PHONE_ONLY`): whether we tell the rider, or you should.
3. **`RIDER_NOT_ELIGIBLE`** (a suspended or banned rider) is listed on `getPickupCode` and `uploadProof` too. `getPickupCode` says what a job on a sorting route answers: `QR_NOT_COLLECTABLE`, reason `NOT_READY`.
4. **After a missed payment** the rider who accepted can't accept the job again, also not at a higher price. Another rider in `offers` can.
5. **Webhooks, wording:** `job.requested` can come again after the request closed; a request that ran out is announced at the next round; one collection can send two `job.changed`; `job.unassigned` reason `OTHER` is reserved. The `job.changed` example now shows one event as we send it.
6. **Practice:** after `customer_misses_payment` the same rule holds: the rider who accepted can't accept that practice job again.
7. **Errors, written down:** `JOB_RIDER_CHANGED` can come without `details.riderId`; a JSON body over 5 MB is `UPLOAD_TOO_LARGE`; an encoding or charset we don't take is `VALIDATION_FAILED` with status 415.

## Storefront API: sell from a branch, list your orders, stay signed in, clearer events and errors (2026-12-24)

- **Who:** shops that use the Storefront API; points 5 and 6 also reach everyone who gets `order.*`, `payment.*` or `checkout.*` events, or a 400 from `/api/*`. **Additive:** nothing is removed or renamed, and every old field keeps its value.

1. **Sell from a branch:** `StorefrontBranchStock` gains `branchProductId` and `branchVariantId`, that branch's own ids. Quote and order with them.
2. **`listStorefrontOrders`** (`GET /api/stores/{storeId}/orders`, new): the store's orders placed with any of the account's API keys, newest first, with `updatedSince`. Nothing about the shopper.
3. **A shopper stays signed in while shopping:** a token ends 30 minutes after its last use instead of 30 minutes after sign-in, and at the latest 2 hours after sign-in. `StorefrontShopperSession` and `StorefrontShopper` gain `sessionEndsAt`, the shopper also `expiresAt`. **`signOutStorefrontShopper`** (`POST .../shoppers/sign-out`, new) ends it at once; so do a ban, closing the account, signing out everywhere, and switching the key off. Tokens made before this change stop working once: sign those shoppers in again.
4. **`checkoutId` and `paymentReference`** on a placed order, an order and the order lists: match them with `?ref=` on your return page and with the webhooks.
5. **Events:**
   - `order.*`: `charge` and `dueOnDelivery` (in the shopper's currency; `total` and the other old amounts are US dollars), `source` (`STOREFRONT_API`, `WIDGET`, `WAYSDROP`), and the order routes' names beside the old ones: `orderId`, `method`, `branchId`, `checkoutId`, `paymentReference`; on items `orderItemId`, `variantId`, `sku`, `charge`.
   - `payment.*`: `charge`, what really moved. `checkout.*`: `checkoutId`.
   - The new fields are not `required` in the schemas: an event from before, sent again, does not have them.
6. **Every 400 on `/api/*` has a code.** `VALIDATION_FAILED` with `details.errors: [{ field, message }]`; one that had its own code keeps it. `message` and `details.error` are as before.
7. **One name for one thing:** `kind` beside `mechanic` in a quote's `offers` and `progress`; `lon` beside `lng` in a branch's `location`.
8. **Example events corrected:** `checkout.cancelled` said PAID, `payment.refunded` was a payment, `payment.failed` said SUCCESS, and every `order.*` said CONFIRMED. Each now shows the state it is sent in, and a charge in naira.
9. **`503 SERVICE_BUSY`** on sign-in and on every route with a shopper token: we could not check or change the sign-in. Keep the token and try again after `Retry-After`; a sign-out that answers it is not done yet.

## Refused keys and limits say exactly why (2026-12-24)

- **Who:** every partner. **Additive:** every status and message stays.

1. **`details.code` and `details.nextStep`** on every refused key, limit and unpaid balance on `/api/*`: 15 new `ErrorCode`s, listed under "When a key is refused" and "Rate limits". On `/v2` `code` stays and the exact one is `details.reason`.
2. **Limits:** `RATE_LIMITED` and `QUOTA_EXCEEDED` have `Retry-After`, `details.retryAfterSeconds` and the `X-RateLimit-*` headers.
3. **`503 SERVICE_BUSY`** when we could not check the key. It was a 401, which read as a wrong key.
4. **`CURRENCY_UNAVAILABLE`** (422) on `createDeliveryRequest`, `createMultiStopDelivery` and `createOrUpdatePackage` for a currency we do not know, before anything is created or charged.
5. **`*Display` amounts are no longer `required`** on a created or read delivery and package: with no rate, a create still works and leaves them out.

## Courier API: one code for a secret key in a web page (2026-12-24)

- **Who:** nobody yet, the Courier API is still a draft.

1. **`API_KEY_IN_BROWSER` is now `SECRET_KEY_IN_BROWSER`**, the code the merchant API uses for the same problem. Status, message and next step stay.

## `POST /api/request`: old notes corrected (2026-12-24)

- **Who:** partners who create deliveries with `POST /api/request`. Wording only: no path, field, type or server change. Every create has run on the V2 engine since B115; the notes still described the old one.

1. **No longer true, removed:** `SPLIT` with `WALLET` failing after the debit; `RECIPIENT` always failing; `note`, `externalReference` and the `require*ProofCode` flags being dropped on `CHECKOUT`; a `CHECKOUT` answer without a delivery id.
2. **Errors** are now the ones the V2 engine sends, for example 402 `INSUFFICIENT_FUNDS` (was written as 422 `Insufficient balance`), and `OVER_DROP_LIMIT` with `limitMinor` and `currency` (was written as `limitUsd`).
3. **Written down:** `CARD`, `BANK_ACCOUNT` and `type` `DROP_OFF` are refused; `WALLET` needs `wallet:spend`; which errors can come after the delivery exists.

## Courier API, first draft (2026-12-24)

- **Who:** courier companies that want to run their Waysdrop jobs from their own system. **Nothing here is live yet: the server has none of it.** Version 1 covers package deliveries only. Nothing existing changes.

1. **New `openapi/courier-api.yaml`**, 29 operations under `/api/courier`: account, jobs (requests, list, one, accept, decline, assign), stops (on the way, arrive, pickup code, complete, fail), proofs, riders, positions, vehicles, practice jobs. Its own file, because the reader, the key and the permissions differ from the Partner API, and the merchant contract and SDK surface stay as they are.
2. **Courier keys:** `wsc_test_` for practice jobs, `wsc_live_` for real ones, on the same address. Six permissions (`CourierScope`), one per operation in `x-scope`. None for money. A courier key works on no merchant route.
3. **Customer details** only in `getJob`, only while the company has the job. A request shows the area only. Answers to writes carry ids, states and next actions.
4. **Errors** always have `details.code` and `details.nextStep`, with a separate code for each problem with a key.
5. **Nine webhook types:** `job.requested`, `job.request_closed`, `job.assigned`, `job.unassigned`, `job.changed`, `job.cancelled`, `job.completed`, `rider.updated`, `vehicle.updated`. `status: "reserved"` (not sent yet) and `audience: "courier"`, a new catalogue field: merchant endpoints never get them.
6. **Lint for this file:** every field explained, every operation with a permission, a limit and examples, every error with a next step, every example checked against its schema.

## Storefront API: every field explained, an example for every operation (2026-12-24)

- **Who:** shops that use the Storefront API. Wording and examples only: no path, field, type or code changes.

1. **All 26 `/api/stores` operations** carry a full made-up example answer, and a request body where they take one.
2. **Every field of the Storefront schemas** says what it means, and when it is null. States and reasons (`StorefrontOrderStatus`, `StorefrontPaymentState`, `StorefrontLineIssueCode`, `StorefrontPodBlock`, `StorefrontReturnIneligibleReason`, a return's refund `status`) say what each value means.
3. **Written down for the first time:** the reasons and limits behind `PRICE_OFFER_UNAVAILABLE`, `PRICE_OFFER_REFUSED` and `PRICE_OFFER_LIMIT`; the refund states `DECLINED` and `NEEDS_SUPPORT`; the staging sign-in code (always `000000`); a return quote lasts 15 minutes.
4. **Corrected:** a `limit` outside 1-50 on `/api/stores` is a 400 without a code, not `VALIDATION_FAILED`.

## Price offers in the Storefront API (2026-12-23)

- **Who:** shops that sell their own Waysdrop store on their own website. Additive: nothing existing changes. "Offers" in this API still means promotions; these are **price offers**.

1. **8 new operations under `/api/stores/{storeId}/price-offers`**, with the shopper token: `bounds`, make, list, one, `accept`, `counter`, `decline`, `withdraw`. Writes need a phone sign-in and an `Idempotency-Key`. Same rules, limits and windows as in the app; offers made there are listed too. The store's own answer stays in Waysdrop.
2. **`StorefrontProduct.takesPriceOffers`**: show "Offer a price" when true.
3. **Buying at the agreed price:** `priceOfferId` on the items of `quoteStorefrontBag` and `createStorefrontOrder`. It is sold at the agreed price or refused, never silently at the full price. Quote lines and order items gain `priceSource` (`LIST`, `OFFER`, `PRICE_OFFER`) and `priceOfferId`; line issues gain `PRICE_OFFER_UNAVAILABLE` with a `reason`.
4. **Webhook `price_offer.updated`** (object `price_offer`): one event per change, never the shopper's identity.
5. **New `ErrorCode` values:** `PRICE_OFFER_NOT_FOUND`, `_CHANGED`, `_REFUSED`, `_LIMIT`, `_UNAVAILABLE`, `_IN_USE`.

## Price offers, phase 2 (2026-12-23)

- **Who:** first-party clients (app, store and customer sites). Additive; no partner route changes. A client treats a missing new field as "not known" and hides that part; it never guesses a figure.

1. **The store counters with what the customer pays:** `POST /v2/store/price-offers/{offerId}/counter` takes exactly one of `customerPaysMinor` (what the customer pays per unit) or `youGetMinor` (deprecated: what the store gets, kept until no client sends it). Both or neither is 400. `StorePriceOffer` gains `fee` (`PriceOfferFee`, with the rounding rule), and `counterRange` its `minCustomerPays` and `maxCustomerPays`. A price that can't be split exactly makes the customer pay 1 minor unit less, never more.
2. **The store's tabs:** `GET /v2/store/price-offers?view=TO_ANSWER|WITH_CUSTOMER|CLOSED` (the first two soonest deadline first, closed ones newest first; `status` still works, not together with `view`). `GET /v2/store/price-offers/summary` (`StorePriceOffersSummary`), with the list's permission. `StorePriceOffer.answeredBy` names the teammate who answered.
3. **Take offers:** `GET /v2/store/price-offer-settings/categories` (`StorePriceOfferCategories`) and `PUT /v2/store/price-offer-settings/products` (`{ acceptsOffers, category?, subCategory?, subSubCategory?, storeTakesOffers? }`, `StoreProductsOffersResult`), both `Products.Manage`.
4. **The buyer:** `PriceOfferBounds.triesLeft` and `CustomerPriceOffer.tryAgain` (with `left`). `GET /v2/price-offers/{offerId}/similar` answers `{ items }`: up to 10 discovery product cards priced near what they offered, in the offer's currency; their own offers only (404 otherwise).
5. **Notices:** titles and bodies follow the new design. Reminders go 1 hour before an answer is due and 2 hours before a held price ends. An offer on a product that can no longer be bought ends as CANCELLED. `metadata` keeps its field names.
6. **How long each side has** (server #1590): `windows` (`PriceOfferWindows`: `storeReplyHours`, `customerReplyHours`, `holdHours`) on `CustomerPriceOffer`, `StorePriceOffer`, `PriceOfferBounds` and `StorePriceOffersSummary`. On an offer they are its own terms, frozen when it was made; on the other two, today's settings. `CustomerPriceOffer.checkoutSessionId` sits beside `checkoutOrderId`.
7. **An answer names the round it is for** (server #1601): optional `expectedRound` (1 to 3) on the store's `accept`, `counter` and `decline` (`StorePriceOfferAnswerFields`). If the offer has moved: 409 `PRICE_OFFER_CHANGED` with `details` `{ round, unitPriceMinor, currency }` (`PriceOfferChangedDetails`), and nothing is written. A server without it answers 400 to the field on counter and decline: ship the server first. The buyer's routes don't take it: they are only asked at round 2, at one price.
8. **`CustomerPriceOffer.acceptedBy` is never `RULE`** (server #1605): the store's automatic answer reads as `STORE`, as `history` already did.

## Store holidays and "ask this courier first" (2026-12-21)

- **Who:** partners using the Storefront API (additive fields) and the first-party store app (new routes). Nothing removed.

1. **Storefront `StorefrontStore` and `StorefrontBranch` gain `closedUntil`** (date-time or null): while a holiday the store planned runs, when it opens again. `takingOrders` is false during it. The quote's per-seller `opening` gains `closedUntil` and `closedUntilLabel`. The `store.updated` webhook does not fire when a holiday starts or ends (time-driven, like `openNow`).
2. **Store holidays** (first-party): `GET|POST /v2/store/{profileId}/holidays`, `PATCH|DELETE /v2/store/{profileId}/holidays/{holidayId}`. `StoreHoliday`, `StoreHolidayList` (responses.json), `StoreHolidayErrorCode` (enums.json).
3. **Ask one courier first** (first-party): `GET /v2/store/{profileId}/orders/{orderId}/courier-pick`, `GET .../courier-pick/couriers`, `POST .../courier-pick`. `StoreCourierPick`, `StoreCourierPickState`, `StoreCourierPickCouriers` (responses.json), `StoreCourierPickErrorCode` (enums.json).

## Price offers on products (2026-12-21, server #1504, #1505, #1506, #1510, #1511, #1513, #1517)

- **Who:** first-party clients (app, web store and customer sites, admin). Additive; no partner, widget or storefront route changes. Schemas in `schemas/responses.json`, codes in `schemas/enums.json`, examples in `fixtures/price-offers.json`. Money is `PriceOfferMoney` (`amountMinor` string, `currency`, `scale`): integer minor units, never floats. Every write needs an `Idempotency-Key`; a retry with the same key replays the first answer.

1. **The buyer** (personal profile; signed in): `GET /v2/price-offers/bounds?productId&variantId?&quantity` (`PriceOfferBounds`: list, min and max unit price, step, when the store would have to answer). `POST /v2/price-offers` (`MakePriceOfferRequest`: the item as Add to cart takes it, plus `unitPriceMinor`, the unit price commission included). `GET /v2/me/price-offers?status?&limit?&cursor?` (`PriceOfferPage` of `CustomerPriceOffer`), `GET /v2/price-offers/{offerId}`, `POST .../accept`, `POST .../counter` (`{ unitPriceMinor }`), `POST .../decline` (`{ reason?: PRICE_TOO_HIGH | OTHER, note? }`), `POST .../withdraw`. Each answers `CustomerPriceOffer`. Buyer prices only: never what the store gets, its lowest price or its decline note. Another person's offer is 404.
2. **The store** (store profile; an owner acts as the store, a member as their branch): `GET /v2/store/price-offers?status?&limit?&cursor?` and `GET .../{offerId}` (an order read key), `POST .../accept`, `POST .../counter` (`{ youGetMinor }`: what the store gets per unit), `POST .../decline` (`{ reason?: PRICE_TOO_LOW | OUT_OF_STOCK | NOT_AVAILABLE | OTHER, note? }`, the note at most 200 characters, staff only) (`Orders.Respond`). Each answers `StorePriceOffer`, with `youGet` beside every price and `lowestPrice` only for `Products.Manage`. Switches (`Products.Manage`): `GET`/`PUT /v2/store/price-offer-settings` (`{ enabled }`) and `GET`/`PUT /v2/store/products/{productId}/price-offer-settings` (`ProductPriceOfferSettings`: `acceptsOffers`, `autoAnswer`, `lowestPriceMinor` and per-variant `lowestPriceMinor`, null clears). With "answer for me", an offer at or above the lowest price is accepted and one below declined. A branch can't change the switches (403). Another store's offer is 404.
3. **The negotiation:** at most 3 rounds (offer, the store's counter, the buyer's last price); then accept or decline. `actions[]` says what the caller can do now; `counterRange` the prices they may counter with; `replyBy` the deadline (store 12 h, buyer 12 h by default). An accepted price is held for 24 h (`holdUntil`). `history[]` lists each round, then how it ended (`PriceOfferHistoryAction`). Commission is charged on the agreed price by default (`PriceOfferCommissionMode`), frozen on the offer when it is made.
4. **Product page:** `product.acceptsOffers` on `GET /v2/discovery/products/{id}` (`ProductPageAcceptsOffers`) shows "Make an offer" (store and product take offers, no deal or flash round open, not the store's own team). A display hint: making an offer checks it all again.
5. **Cart and checkout:** `priceOfferId` (`AppCartItemPriceOfferFields`) on `POST /v2/cart/lines` and the BUY_NOW `items[]` of `POST /v2/checkout-sessions` (app bodies only) links an ACCEPTED offer. Each cart and checkout line carries `priceOffer` (`LinePriceOffer`: APPLIED with `saving`, NOT_NEEDED when today's price is lower, or MISSED with `reason` and `message`) and `agreedQuantity`. Changing a linked line's quantity unlinks the offer. Each checkout line now carries **`cartLineId`** (`CheckoutLinePriceOfferFields`; null for buy-now and gift lines): on QUANTITY_CHANGED, offer "Set back to `agreedQuantity`" with `PATCH /v2/cart/lines/{cartLineId}`, then start checkout again. One checkout holds an offer at a time (409 `PRICE_OFFER_IN_USE`); a paid order marks it USED. Promotions never stack on an APPLIED line.
6. **Staff** (global admins): `GET /v2/admin/price-offers?storeProfileId?&buyerUserId?&status?` (`AdminPriceOffer`), `GET .../summary` (`AdminPriceOfferSummary`), `GET .../{offerId}` (`AdminPriceOfferDetail`: rounds, events, checkout claims) with `Users.Stores.View`. `GET .../settings` and `GET .../settings/history` (`AdminPriceOfferSettings`, `PriceOfferSettingChange`) with `System.Commissions.View`. `PATCH .../settings` (`UpdatePriceOfferSettingsRequest`, `reason` required) with `System.Commissions.Configure`: new offers only.
7. **Codes:** `PriceOfferErrorCode` (`PRICE_OFFER_NOT_FOUND`, `_CHANGED`, `_REFUSED`, `_LIMIT`, `_UNAVAILABLE`, `_IN_USE`), with `details.reason` from `PriceOfferRefusalReason`, `PriceOfferUnavailableReason` or `PriceOfferMissReason`, and `details.limit` from `PriceOfferLimitCode`. Treat an unknown value as a plain refusal and show `message`.
8. **Realtime and pushes** (`PriceOfferEventType`; not partner webhooks): after each move, a Socket.IO event to the buyer's `user:` room and the store's and branch's `profile:` rooms with `{ offerId, status, round }`. Pushes carry `metadata: { kind: "price_offer", event, offerId }`: to the buyer on the store's counter, acceptance or decline and on an expiry, lapse or cancel; to the store owner on a new offer and on the buyer's counter or acceptance. Read the offer again on each.

## Border allowance (2026-12-21, server #1189, #1215 and `v2-srv-r114-border-finish`)

- **Who:** first-party clients (app, admin). Additive; no partner route changes. Listed here so every client reads one shape.

1. **The sender** (`GET`, `POST /v2/deliveries/{id}/border-allowance`; `GET .../border-allowance/limit`): pays an allowance for border and customs charges from their wallet, in the delivery's own currency, before the courier collects the package, on a route that crosses a state or country line. One per delivery; `POST` needs an `Idempotency-Key`, and the same amount again returns the first. Answers `BorderAllowance` and `BorderAllowanceLimit` (`schemas/responses.json`).
2. **The courier** (`GET /v2/courier/jobs/{id}/border-allowance`; `POST .../border-allowance/claims`, multipart: `amountMinor`, `currency`, `note?`, 1 to 3 `photos`, `Idempotency-Key` required): claims a charge they paid, after collection and until 48 hours after the delivery ends. A receipt in another currency is converted at that moment's rate, rounded down; one for more than is left is claimed for what is left. A courier sees only their own claims.
3. **Staff** (`GET /v2/admin/border-claims`, `POST /v2/admin/border-claims/{claimId}/review` with `decision`, `amountMinor?`, `note`; permission `Tracking.ErrandReceipts.Approve`): approve all or less, or reject with a reason. The review `POST` needs an `Idempotency-Key` (a retry with the same key and body replays the first answer). Approving pays the payee's wallet at once. `AdminBorderClaim` carries `courier` and `payee` (`{ id, name }`).
4. **Refusals:** a low or held wallet balance on pay-in is `402 INSUFFICIENT_FUNDS` (held: `details.availableMinor`, what can be used now); a currency with more than 2 decimals is `NOT_ELIGIBLE`; a courier who handed the job over before collection is `NOT_COLLECTED`; rejected claims don't count toward the 10-claim cap.
5. **The end:** canceled before collection, refunded in full; otherwise what nobody claimed goes back to the sender's wallet once claims close and no claim waits.
6. **Codes and statuses** in `schemas/enums.json`: `BorderAllowanceStatus`, `BorderClaimStatus`, `BorderAllowanceErrorCode`, `BorderAllowanceUnavailableReason` (`details.reason`), and the two push types `BorderPushType` (`V2_BORDER_CLAIM_REVIEWED` to the courier who sent the claim, `V2_BORDER_ALLOWANCE_SETTLED` to the sender). Receipt photo links (`BorderPhotoLink`) last 5 minutes and need no session: never store or share them.

## Spec brought back in line with the server (2026-12-21, server `origin/main` abc3755)

- **Who:** partners and SDK authors. No server change: the spec now says what the server already does.

1. **`POST /api/request` takes an optional `Idempotency-Key`.** A retry with the same key (per API key and route, any non-empty text, trimmed and hashed) returns the first delivery and charges nothing again. Unlike the required key it never answers 409 `IDEMPOTENCY_KEY_REUSED` or `IDEMPOTENCY_KEY_INVALID`, sends no `Idempotent-Replayed` header, and has no 24-hour limit. Without it every call creates. The intro table no longer says `/api` writes are not idempotent: `POST /api/deliveries` and the Storefront writes (stock `PUT`, `products/sync`, place order, book return) require the key.
2. **Webhook v2 catalogue.** `delivery.partially_delivered`, `delivery.failed`, `delivery.stop.arrived|completed|failed` and `delivery.plan.changed` are sent today (status `emitted`). `payment.failed` is reserved: subscribable but not sent today. The v2 README no longer says all six SDKs expose `verifyWebhook`: SDK helpers verify the legacy `x-waysdrop-signature` only, and v2 verification comes in SDK 2.3.0 (the manual steps stay).
3. **Webhook routes:** the `x-feature-flag: PARTNER_WEBHOOKS_V2` markers and every `404 FEATURE_DISABLED` line are gone (the flag was removed); `FEATURE_DISABLED` leaves `ErrorCode`.
4. **`ApiErrorResponse`** is exactly what the server sends: `statusCode`, `correlationId`, `method`, `timestamp`, `path` (no query string), `message`, `details`. `url`, `environment`, `ip` and `health` are removed (they stopped in AS-9 and row 323 B13), and so are the top-level `quota` in `schemas/common.json` and `details.statusCode` / `details.message` (the quota sits in `details.quota`). The two error fixtures follow.
5. **Enums.** `DeliveryType` is `P2P`, `ORDER`, `ERRAND` (it listed `STORE` and `PERSONAL`). `RouteType` is `INTER_CITY`, `INTER_STATE`, `INTER_REGION` (deprecated), `INTER_COUNTRY`, `INTER_CONTINENT`; there is no `INTRA_CITY`. `ErrorCode` gains `API_KEY_ROUTE_NOT_ALLOWED` (403: a key calling a route outside the Partner API).
6. **`POST /api/request/{deliveryId}/cancel`:** the `LEGACY` branch is described as a delivery created before B115, not as a legacy engine.

## Team members: owner accounts only, branch scope codes (2026-12-21, server #1485, #1487, #1490, #1471, #1473)

- **Who:** first-party app (store owners, branch and team members). Additive; no partner route changes.

1. **`GET /payout/accounts/for-withdrawal`** (`WithdrawalAccounts` in `schemas/responses.json`): the saved accounts the caller may withdraw to from `profileId`'s wallet: `{ canAddAccount, accounts: [{ id, bankName, accountName, accountNumberLast4, default, currencyCode }] }`. A team member sees the owner's accounts, masked, with `canAddAccount: false`.
2. **`profileId`** (optional, `PayoutProfileQuery`) on `GET /payout/limits`: a team member gets the limits of the wallet owner's payout country.
3. New error codes. `TeamMemberMoneyErrorCode` (`schemas/enums.json`): 403 `MEMBER_WITHDRAW_OWNER_ACCOUNT_ONLY` on `/payout/withdraw` and `/payout/withdraw/prepare` (team members withdraw only to the owner's saved accounts), 403 `MEMBER_SEND_OWNER_ONLY` on the WaysPay transfer, transfer by code and both prepare routes (team members send only to the owner's own accounts). `BranchTeamErrorCode`: 403 `BRANCH_PRODUCT_SCOPE` (`POST products` and the spreadsheet bulk routes: a branch member writes products at their own branch only), 403 `BRANCH_PRICE_EDIT_NOT_ALLOWED`, 403 `TEAM_SCOPE_OWNER_ONLY` and 400 `TEAM_SCOPE_STORE_ONLY`.

## Several stores per owner: onboarding a new store (2026-12-21, server #1469, multi-store phase 3)

- **Who:** first-party app (store owners). Additive; no partner route changes.

1. **`PUT /auth/user/onboarding`** takes an optional **`profileId`** (`UserOnboardingStoreFields` in `schemas/responses.json`): with `type: "Store"`, which of the caller's MAIN stores still `ONBOARDING` to set up. The step never rewrites a store that finished onboarding.
2. New 409 codes (`StoreOnboardingErrorCode` in `schemas/enums.json`): `STORE_NOT_ONBOARDING`, `STORE_ONBOARDING_NONE` (both mean "already done" to the app) and `STORE_ONBOARDING_AMBIGUOUS` (send `profileId`).

## Owner transfers between own store wallets (2026-12-21, server `v2-srv-ms-owner-transfer`, multi-store phase 4)

- **Who:** first-party app (store owners) and staff tools (admin). Additive; no partner route changes.

1. **`GET /wallets/store-transfers/stores`** (`OwnedStoreWallets`): the stores the signed-in person owns (MAIN and branches, of every store they own) with their PRIMARY wallets, balances in minor units. Team access never counts.
2. **`POST /wallets/store-transfers/prepare`** and **`POST /wallets/store-transfers`** (`StoreWalletTransferRequest`, answer `StoreWalletTransfer`): move money between two of the owner's own store wallets, same currency only, integer minor units. Owner only: a team member is 404 whatever keys they hold (`Wallet.execute` included). `Idempotency-Key` required (pays at most once, for good) and the secure screen (`X-Money-Confirmation`, kind `STORE_WALLET_TRANSFER`) as every money-out; payout cool-down applies. Errors: `StoreTransferErrorCode` in `schemas/enums.json`, plus the source store's withdrawal holds (409 `WITHDRAWAL_HELD_RECEIVABLE`, 409 `WITHDRAWAL_HELD_RETURN`). Held card money moves with the money and stays held. The source store is notified as for a WaysPay send.
3. **`storeTransfer`** (`AdminTransactionStoreTransfer`) on every row of `GET /admin/transactions/records` and on `GET /admin/transactions/records/{id}`: `{ fromProfileId, fromName, toProfileId, toName, creditReference }` on both rows of such a move, null on every other row. A store outside the staff member's countries is named "Another store". Both rows are left out of the admin withdrawals list and export.

## Staff read of a store's branches and team (2026-12-21, server `v2-srv-admin-store-structure`)

- **Who:** staff tools (admin). Additive; no partner or app route changes.

1. **`GET /v2/admin/users/profile/{profileId}/store-structure`** (`AdminStoreStructure` in `schemas/responses.json`): the store's `mainProfileId`, its live `branches` (status, catalogue mode, linked product count, same hours as main, branch price edits, and the owner's payout setting `branchPaymentSetting.paysBranchWallet`, which is a setting and not an order's payee: each order's payee is fixed when it is placed) and its active `team` (name, role, scope, which profile), at most 200 of each, with `branchesTruncated` and `teamTruncated` saying when a list was cut. A branch id answers for its main store. Staff key `Users.Stores.View` and the staff member's countries, as the profile settings route: 404 outside them, 403 without the key or for a profile that is not a store. Team entries never carry an email or a phone.

## Discovery filters unavailable while the index is built (2026-12-21, server #1455)

- **Who:** first-party clients (app, web). Additive; no partner route changes.

1. **`DISCOVERY_FILTERS_UNAVAILABLE`** (`DiscoveryFiltersErrorCode` in `schemas/enums.json`, error shape `DiscoveryFiltersUnavailableError` in `schemas/common.json`): 503 on `GET /v2/discovery/feed` and `GET /v2/discovery/search` when the list asks for a filter the server cannot apply exactly before its filter index is built (until now such a filter was quietly dropped and the list came back wider than asked), and on `GET /v2/discovery/facets` and `/facets/{group}` for any query until then (they used to answer an empty panel with `total: 0`). Unfiltered and sort-only lists never get it, and nothing answers it once the index is built.
2. **When to ask again:** `details.retryAfterSec` (integer seconds, 60 today) and the same `Retry-After` header. Keep the chosen filters, show a calm retry state, retry on your own after that delay and offer a retry button.

## `wallet:spend` is switched in the API dashboard (2026-12-21, server `v2-srv-374-wallet-spend`)

- **Who:** partners who pay with `WALLET`. Wording only; no request or answer of the Partner API changes.

1. **Where it is turned on.** The account owner switches `wallet:spend` per secret key in the API dashboard (API keys, the key, Security, *Wallet payments*). On asks for the password or a 6-digit code first; off does not, and the next request that pays with `WALLET` is refused with 403 `API_KEY_SCOPE_REQUIRED`. Public keys never have it. Each change is emailed to the owner and listed on the key. Waysdrop support can also change it on request, with the same email.
2. **Nothing changes for existing keys.** A key that has the scope keeps it; new keys start without it, as before.

## Storefront API (2026-12-21, server releases 67-70, API 3.1.0)

- **Who:** shops that sell their own Waysdrop store on their own website. Additive: nothing existing changes.

1. **18 new operations under `/api/stores`** (tag `Storefront`, secret key only): stores, branches, products, offers, branch stock (read and push with `expected` compare-and-set), product sync by SKU, bag quote, shopper sign-in by code (`X-Shopper-Token`, new scheme `ShopperToken`), orders with a hosted payment page, order reads, and returns the store pays for. An unknown body or query field is 400 on these routes (other `/api/*` routes still strip it).
2. **New error codes** in `ErrorCode` (`STORE_NOT_FOUND`, `STORE_NOT_TRADING`, `SHOPPER_TOKEN_INVALID`, `TOTAL_CHANGED`, `RETURN_FEE_DUE` and others), plus the idempotency codes that were described but missing from the enum. Row results of stock pushes and product syncs have their own codes (`StorefrontStockRowErrorCode`: `STOCK_CHANGED`, `DUPLICATE_ROW`, ...; `StorefrontSyncRowErrorCode`). Refused bag codes say why (`StorefrontCodeRefusal`, e.g. `STORE_FUNDED_ONLY`).
3. **Five new webhook v2 types:** `product.updated`, `product.deleted`, `inventory.updated`, `offer.updated`, `store.updated` (objects `product`, `inventory`, `offer`, `store`). An event says what changed; read the rest from the API. `store.updated` with `reload` names lists to read again, and is also sent to endpoints that subscribe to the product or inventory events. Schemas, fixtures and catalogue entries added.
4. **`order.ready` is now sent** (it was listed as reserved).
5. **Billing:** placing an order (`createStorefrontOrder`) and booking a return (`bookStorefrontReturn`) are billable (each 2xx is metered); every other Storefront call is not. A sold-out item at placement is 409 `INSUFFICIENT_STOCK`.

## Offer fee lines and sign-up country error (2026-12-21, server #1390 and `origin/v2`)

- **Who:** first-party clients (app, web). Additive; no partner route changes. Listed here so every client reads one shape.

1. **`hubCommissionMinor`** (`CustomerOfferFeeLines`, `OfferFeePreview` in `schemas/responses.json`): on each offer the sender sees (`GET /v2/deliveries/{id}/negotiation`, `GET /v2/requests/{id}/offers`) and in `GET /v2/deliveries/{id}/negotiation/fee`. An integer-minor-units string, in the offer's currency, **absent when the sender has no hub**. `serviceFeeMinor` no longer includes it, so `serviceFeeMinor + hubCommissionMinor` is the whole fee. Show them as two lines; treat a missing `hubCommissionMinor` as zero.
2. **`SIGNUP_COUNTRY_UNAVAILABLE`** (`SignupCountryErrorCode` in `schemas/enums.json`, error shape `SignupCountryUnavailableError` in `schemas/common.json`): 400 on `POST /auth/user/signup`, `POST /auth/user/verify-otp`, and a first Google or Apple sign-in (`/auth/user/google/mobile`, `/auth/user/apple/mobile`) for a country that is not active. `details.countryCode` is the refused country; `message` is shown as is. It is the only `SIGNUP_COUNTRY_*` code: the onboarding step uses a separate 400 `COUNTRY_UNAVAILABLE`.

## Private delivery photos (2026-12-14, server `v2-srv-private-photos`)

- **Who:** anyone who reads or stores `image` of a package or of `proofs[]`, or `proofImage` of the `delivery.reassignment.collected` webhook. **Breaking if you store those addresses.**

1. **The addresses now expire.** Photos of packages and handovers are private. `image` and `proofImage` are signed addresses (`/v2/photos/...?t=...`) that work for 15 to 30 minutes, then answer 403 `PHOTO_LINK_EXPIRED`. Read the delivery again for a new one; to keep a photo, download it. The part before `?` stays the same for one photo, so use that as your cache key.
2. **`POST /file/bulk-upload?use=delivery`** stores package photos privately. Send the URL it returns as `image` within 24 hours. Without `use` nothing changes: the file you uploaded is public, and the package gets a private copy.
3. **Images on your own domain** are kept and returned as you sent them.
4. **New error 422 `PHOTO_NOT_USABLE`** on `image`: an address of ours that you may not use or that is too old.

## Widget: tracking link for the booker (2026-12-14, server `v2-srv-p2p-one`)

- **Who:** courier widgets. Additive.

1. **`POST /widget/deliveries/track-link`** gives the person who just booked the tracking page of one drop-off (`dropoff`, counted from 1). Send the `x-widget-token` the booking returned. Make the link on tap; do not store it. The website does not find these deliveries by tracking ID.
2. **`payment.statusReference` of `POST /widget/request/verify-otp`** is now `null` when the recipient pays the whole fee. It could be the reference of an earlier payment.

## Widget: pending request removed (2026-12-14, server `v2-srv-unused-delivery-lists`)

- **Who:** nobody known. `GET /widget/request/pending` had no caller in the widget page or package.

## Image upload needs a key (2026-12-14, server `v2-srv-upload-close`)

- **Who:** anyone calling `POST /file/bulk-upload`. The operation is now in this document (`uploadImages`).

1. **A call without credentials is refused** with 401 `UPLOAD_TICKET_REQUIRED`. Send your secret key in `api-key`, as the docs already showed. Requests and responses keep their shape.

## Webhook replay scope (2026-12-13, server `v2-srv-webhook-replay-119`)

- **Who:** anyone replaying webhook events. Additive: leave `scope` out and replay behaves as before.

1. **`POST /v2/webhooks/endpoints/{id}/replay` takes an optional `scope`:** `all` (default), `undelivered` (events the endpoint never accepted) or `failed` (only its failed and cancelled deliveries).
2. **Resending after a switch from `legacy` to `v2`** now sends the v2 envelope. It used to repeat the stored legacy body under v2 headers.
3. **Corrections to this document, no server change:** `attempts` restarts at 0 on resend or replay, and `errorCode` can also be `MAX_ATTEMPTS` or `DEADLINE_EXCEEDED`.

## Partner API review fixes (2026-12-11, server `v2-srv-api-findings`)

- **Who:** API-key integrations reading legacy webhooks, and OAuth clients. No request or response shape breaks.

1. **Legacy `delivery.collected` on V2 jobs now carries `deliveryCode: null`**, as 3.0.0 Breaking #1 promised (V2 jobs had dropped the key). Nothing to change if you already ignore it.
2. **V2 jobs do not send `delivery.awaiting.collection`** (legacy V1 deliveries only). Use the V2 `delivery.stop.arrived` event, or treat `delivery.request.accepted` → `delivery.collected` as the sequence. Documented on `DeliveryAwaitingCollection`.
3. **`p2p.delivery.cancelled` on a V2 job has no refund fields** (`refundAmount`, `refundAmountDisplay`, `refundInputAmount`, `refundCurrencyCode`, `fxRateUsdToLocal`). The refund arrives as its own `refund.processed` event. Legacy deliveries still send them on the cancel.
4. **`p2p.delivery.created`: `userId`, `profileId` and `paymentMethodType` are legacy-only**; V2 jobs omit them.
5. **OAuth discovery no longer lists `id_token_signing_alg_values_supported`.** The server never issued an `id_token` (`response_types_supported` is `["code"]`); read the user from `userinfo_endpoint`. The field is marked deprecated in `schemas/oauth/discovery.json` and removed from `fixtures/oauth-discovery.json`.
6. **`payment.received` `amountDisplay`** is now in the paid currency (`currencyCode`), with `amountUsd` as its USD value. It used to read `amount` as USD.
7. **`wallet:spend`** is needed only when `POST /api/request` debits the wallet: an explicit `WALLET`, or `paymentMethodType` omitted with a creator share above 0 or `payPackageValue`. An omitted method that debits nothing needs no scope.
8. **OAuth refresh tokens:** rotation is atomic (of two concurrent refreshes with one token, exactly one succeeds); presenting an already-rotated refresh token more than 5 seconds after its rotation revokes the whole chain it started (`401`; sign in again). Inside those 5 seconds it is refused (`401`) and the newer token keeps working.

## Widget API 1.1.0 — `openapi/widget.yaml` (2026-12-11)

- **Who:** the embeddable widget (`widget.js`, the `/widget/embed` iframe, `@waysdrop/widget-react`) and anyone embedding it. Partner API (`partner-api.yaml`) unchanged.
- **New document.** Every `/widget/*` route the widget calls is now in the spec: shared (`frame-policy`, `config`, `payment/status`), courier single stop (`package*`, `cost*`, `request*`), courier multi-stop (below) and store (`cart*`, `checkout*`). It covers the headers (`api-key` public key, `x-widget-profile`, `x-widget-session`, `x-widget-parent`, `x-widget-token`), the per-route rate limits and the error codes. The large legacy response views (single-stop packages and prices, the cart and the checkout session) are outlined, not fully typed.
- **widget.js events** are documented under `x-widget-events`: `ready`, `error` (`message`), `close` and `payment` with `{ reference, kind, status, final, trackingId, deliveryId, orderNumber, pollAfterMs }` (`WidgetPaymentEvent`). Unchanged; a multi-stop delivery is one payment and one event.

### Additive (server `v2-widget-multistop`)

1. **Courier widget multi-stop deliveries:** up to 10 pickups and 20 drop-offs, on the same V2 engine, limits, validation and pricing as `POST /api/deliveries/quote` and `POST /api/deliveries`. Every price is recomputed on the server. OTP first, as the store checkout:
   - `POST /widget/deliveries/otp` → `POST /widget/deliveries/verify-otp` returns `auth.widgetToken` (15 minutes, this key and widget session, no checkout). Phone only (`PHONE_REQUIRED`). A store checkout code or token is not accepted here, and the reverse.
   - `POST /widget/deliveries/quote` (`x-widget-token`): `WidgetDeliveryQuoteRequest` with this session's guest package ids; answers `ApiMultiStopQuote` (the per-drop-off split in `perStopShare`). The courier is always the widget's own and only them (`courier.matching` `SPECIFIC`: never opened to other couriers); the booker pays. `kind`, `courier`, `feePayer`, `promoCode`, `includeFleetOptions`, `includeOnTheWay` and a drop-off's `courier` or `payOnDelivery` are refused (400).
   - `POST /widget/deliveries` (`x-widget-token`, `Idempotency-Key` required): `{ quoteId }` → 201 `WidgetDeliveryCreated` (`delivery`, `payment.due`, `payment.hosted`, `statusReference`, a refreshed `auth`). Hosted checkout only. A retry or a concurrent twin with the same key gets the first answer and books nothing again; the same key with another quote is 409 `IDEMPOTENCY_KEY_REUSED`.
   - New codes (widget only): `WIDGET_SESSION_REQUIRED`, `WIDGET_OTP_NOT_REQUESTED` (already used by the store checkout), `WIDGET_TOKEN_INVALID`.
2. **Single-stop routes unchanged.**

### Tooling

- `scripts/validate-schemas.sh` requires every `/widget/*` path in `widget.yaml`; `lint-openapi.js` already lints every `openapi/*.yaml`.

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
11. **Package `size` is removed; send `weight { value, unit }`** (CTO 2026-12-10; server #1082).
   - *What changes:* `POST /api/package` requires `weight` on create: `value` above 0 with at most 5 decimal places (a decimal string is preferred), `unit` one of `kg`, `g`, `lb`, `t`, `l` (1 t = 1000 kg; 1 l counts as 0.98 kg). A body with a non-null `size` is refused with 400 `PACKAGE_SIZE_REMOVED` (`details.field` `size`), even when `weight` is also sent; an absent or null `size` passes. New errors: 400 `PACKAGE_WEIGHT_INVALID`, 422 `PACKAGE_TOO_HEAVY`. Package responses carry `weight` (kg string) and the new `weightDetail` `{ kg, display: { value, unit } }`, and no `size`. The `DeliveryPackageSize` schema is removed.
   - *Why:* a weight the sender chose prices the delivery; the three size buckets were a guess.
   - *Migrate:* send `weight` instead of `size` on create (and drop `size` from edits); stop reading `size`; read `weight` or `weightDetail`. Removing `size` early is safe: a null or absent `size` is accepted.

12. **Partner delivery reads cover the deliveries your account created through the Partner API, with any of its keys, and never app bookings** (release 26; CTO 2026-12-11). `GET /api/deliveries/{deliveryId}` used to return any delivery of the account, including the account's app bookings (with the courier's phone and position); an app booking is now 404 `Delivery not found`, the same answer as an unknown id. `GET /api/deliveries` used to list only the calling key's deliveries; it now lists every key's. The create response and the cancel follow the same rule: `POST /api/request/{deliveryId}/cancel` on an app booking is 404, on either engine (it used to cancel app bookings on the legacy engine).
   - *Why:* least privilege for the account's personal app bookings, while one account's keys see one set of API deliveries. A lost key is revoked, not fenced.
   - *Migrate:* to read an app booking, use the app. If you run several integrations on one account and filter by key, filter the list on your own `externalReference`. Idempotency is unchanged: `Idempotency-Key` stays scoped to the key that sent it.

13. **`GET /api/deliveries?search=` matches the start of the tracking code, not any substring** (case-insensitive, as before). `search=WSP12` finds `WSP1234567ABCD`; `search=4567` no longer does.
   - *Why:* a substring search scans every delivery of the account; a prefix uses an index.
   - *Migrate:* search from the start of the code, or look a delivery up by `externalReference`.
14. **Revoking an API key keeps its deliveries readable.** A revoked key stops authenticating at once, but the deliveries it created stay in `GET /api/deliveries`, `GET /api/deliveries/{deliveryId}` and cancel for your other keys (they used to vanish when the key was deleted). Its legacy webhook endpoint stops; v2 webhook endpoints are per account and keep sending.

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
   - **Cancel response by engine:** `POST /api/request/{deliveryId}/cancel` answers `{ delivery: { id } }` for a `LEGACY` delivery, and for a `V2` one the P2P record with `delivery` (addresses), `refundAmount`, `engine` and `view`. A `V2` delivery cancels while `REQUEST_CREATED`, `ASSIGNING` or `PACKAGE_ASSIGNED`, else 409 `DELIVERY_NOT_CANCELLABLE` (new `ErrorCode`). The spec used to list only the legacy body and a 409 `UPGRADE_REQUIRED` that this route no longer returns.
8. Every `/api/*` operation now has typed request and response schemas (see below).
9. **`POST /api/deliveries/{deliveryId}/collection-link`** (`resendCollectionLink`): sends the pickup contact a new link. No body; 1 a minute and 5 a day per pickup. 200 `{ sentTo, expiresAt }`; 404 `DELIVERY_NOT_FOUND`, 409 `COLLECTION_NOT_READY` or `COLLECTION_LINK_NOT_NEEDED`, 429 `COLLECTION_LINK_LIMIT` (`details.retryAfterSec`). New `ErrorCode`s: those three plus `DELIVERY_NOT_FOUND`.
10. **New field `collectionConfirmation`** on the legacy webhook `delivery.awaiting.collection`: `COURIER_SHOWS_CODE`, `COURIER_ENTERS_CODE` (Fulfilled by Waysdrop only), `BUYER_SHOWS_CODE` or `NONE`. Treat an unknown value as nothing to do.
11. **Package `value` is optional** on `POST /api/package`: absent on create = 0 (no declared value); on edit, absent = unchanged and 0 clears it. `description: null` clears the note on edit. The delivery price does not depend on `value`.
12. **Pay on delivery limit on `POST /api/request`.** A `payOnDelivery` request that would collect more than one delivery may is refused with 422 `POD_UNAVAILABLE` (`details.reason` `OVER_DROP_LIMIT`, `details.limitUsd`). API keys get the API limit (USD 10,000 per drop-off by default; Waysdrop can change it). Nothing is created or charged. New `ErrorCode`: `POD_UNAVAILABLE`.
   - *Migrate:* show the limit, or lower the declared value or turn off pay on delivery.
13. **`order.cancelled` for a refused pay on delivery order.** When the buyer refuses a store order at the door (or doesn't pay), the courier takes it back; once the store or the Waysdrop warehouse confirms it is back, the order is `CANCELLED` and `order.cancelled` is sent to the key the order was placed with and to the store's own live key. Legacy body: `canceledBy` `REFUSED_AT_DOOR` and `refusalReason` (`REFUSED` or `DID_NOT_PAY`); v2: `data.previous.status`. Nothing is sent at the refusal itself.
   - *Migrate:* treat it like any other cancel; accept unknown `canceledBy` values.
14. **`ReturnIneligibleReason` gains `NEEDS_SUPPORT`** (`schemas/enums.json`; app route `GET /v2/orders/{orderId}/return` and 409 `RETURN_NOT_ELIGIBLE` `details.reason`, not a partner route): an earlier return of the order was cancelled after its pickup, so only support can book another. Show "Contact support" instead of booking; treat an unknown reason as not bookable in the app.
15. **Multi-stop deliveries for API keys: `POST /api/deliveries/quote` (`quoteMultiStopDelivery`) and `POST /api/deliveries` (`createMultiStopDelivery`).** Up to 10 pickups and 20 drop-offs (21 stops) as one delivery, from packages you saved with `POST /api/package`.
   - **Quote:** free, 20 a minute; returns the plan, the price lines, the total and a per-drop-off share, and a `quoteId` bound to your API key for 15 minutes. Your own delivery pricing applies and there is no service fee line.
   - **Create:** `Idempotency-Key` required, 10 a minute, 201. Send a `quoteId` **or** the stops; pay from your merchant wallet (`payment.method` `WALLET`, needs the `wallet:spend` key scope, else 403 `API_KEY_SCOPE_REQUIRED`) or through a hosted checkout link (`CHECKOUT`). A repeated `externalReference` returns the delivery you already made.
   - **Packages:** a package's weight is `weight: { value, unit }` (`kg`, `g`, `lb`, `t`, `l`; 1 l = 0.98 kg); package `size` no longer exists (Breaking item 11).
   - **Errors:** 26 new `details.code` values (`ErrorCode`, three of them for packages), among them `QUOTE_EXPIRED` (410), `QUOTE_CONSUMED`, `QUOTE_STALE`, `INSUFFICIENT_FUNDS` (402), `PACKAGE_REFS_INVALID` and `RECIPIENT_PHONE_REQUIRED` (below).
   - **Delivery codes need a phone (server #1098):** a drop-off that is completed only with its code (`requireDeliveryProofCode`, default on, or any `payOnDelivery` on the delivery) must have a phone (`recipient.phone`, else `address.contactPhone`), or the request is 422 `RECIPIENT_PHONE_REQUIRED` (`details.field` `dropoffs[i].recipient.phone`, `details.reason` `DROP_CODE_UNREACHABLE`; the first such drop). `POST /api/deliveries` checks every drop-off, with a `quoteId` too; `POST /api/deliveries/quote` checks only pay-on-delivery drops, because the code setting comes with the create. `requireDeliveryProofCode: false` is ignored when any drop-off has `payOnDelivery`.
   - **One courier per delivery:** drop-offs with a different `fleetTypeId`, `urgency`/`slot` or `courier` are 400 `STOPS_INVALID_INPUT` (`details.field` `dropoffs`, `details.reason` `VEHICLES_DIFFER`, `TIMING` or `COURIERS_DIFFER`); send them as separate deliveries.
   - **Notes:** the quote answer has no offer range (`bounds`, `negotiation`) and no fleet options: partner deliveries run at the quoted price. `includeOnTheWay` is refused (400 `STOPS_INVALID_INPUT`, `details.field` `includeOnTheWay`). Webhooks work as for other deliveries, with `delivery.stop.arrived|completed|failed` per stop and `delivery.delivered`, `delivery.partially_delivered` or `delivery.failed` at the end.
   - **Reads:** `GET /api/deliveries/{deliveryId}` adds `engine` (every delivery) and, for `V2`, `stops` (visiting order), `planVersion` and `outcome`. `GET /api/deliveries` items add `engine` and `stopCount`.
16. **Correction: v2 webhook addresses carry `lon`, not `lng`.** The server has always sent `lon` in `$defs/Address` (every v2 event with an address, the `delivery_stop` objects included); the schemas and fixtures said `lng` and now match the server. If you validated v2 payloads against the old schemas, update them; read `lon`.
17. **Replayed creates keep the checkout link** (release 26). A retry of `POST /api/deliveries` after the 24-hour idempotency window, or any retry of `POST /api/request` with the same `Idempotency-Key`, of an unpaid `CHECKOUT` answers with the same `checkoutUrl`, `reference` and provider session as the first answer. A delivery created before release 26 whose link was never kept answers 409 `CHECKOUT_LINK_UNAVAILABLE` (`details.deliveryId`, `details.reference`): cancel it and create it again with a new key. New `ErrorCode`.
18. **A request-level `slot` needs `urgency` `SCHEDULED`** on `POST /api/deliveries/quote` and `POST /api/deliveries` (release 26), as each drop-off's already did: a `slot` with any other urgency is 400 `STOPS_INVALID_INPUT` (`details.reason` `SLOT_NOT_SCHEDULED`, `details.field` `urgency`); `SCHEDULED` without a `slot` is `SLOT_REQUIRED` (`details.field` `slot`).

### Not exposed to partners in V2 (verified on the server)
- **The app's multi-stop routes** (`/v2/deliveries`, `/v2/requests`, "separate stops" batches, offers, adding or removing stops) are first-party only. Partners book multi-stop deliveries with `POST /api/deliveries/quote` and `POST /api/deliveries` (Additive item 15). `/api/request` stays one pickup → one drop-off, with no `stops[]`.
- **Negotiation** (offers and counter-offers) and its events are first-party only (planned for V2.1).
- **Shopping** (`/v2/cart`, `/v2/checkout-sessions`, `/v2/orders`, store products and catalogue) does not accept API keys: 403 `API_KEY_ROUTE_NOT_ALLOWED`. The Partner API creates and manages deliveries. Store-side webhooks (`order.*`, `checkout.paid`) are unchanged.

### `/api/*` operation changes
No `/api/*` route or `operationId` changed, and the server behaviour is unchanged. The spec now types every request and response exactly as the server handles them, which corrects several old entries. **Treat the corrections as breaking only if your code relied on the old, wrong spec.**

- **`DeliveryStatus` corrected (breaking for typed clients).**
  - `ACCEPTED` never existed and is removed.
  - Added `REASSIGNING`, `ORDER_ASSIGNED`, `ORDER_CONFIRMED`, `ORDER_COLLECTED`, `AWAITING_CONFIRMATION` and `PACKAGE_ASSIGNED`.
  - *Migrate:* accept every value; new values may be added.
- **`DeliveryPackageSize` is removed** (it never had `EXTRA_LARGE`; see Breaking item 11).
- **`POST /api/package`:** `weight { value, unit }` is the only measure (see Breaking item 11). `quantity` is an integer from 1 to 999.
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
