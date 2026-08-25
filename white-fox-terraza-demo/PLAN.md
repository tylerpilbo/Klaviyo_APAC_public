# Terraza × White Fox — Demo Data Plan

Target account: **Terraza** (Klaviyo APAC demo)  
Brand reference: [White Fox Boutique](https://whitefoxboutique.com/)  
Source email: `AU_WELCOMENEWCUSTOMER_EDM1_SEP24` (Welcome New Customer EDM)

This pack plans two deliverables for the Terraza demo:

1. **One customer profile** for **Blanche Canine** (browsed + purchased on a Shopify-shaped storefront)
2. **One drag-and-drop (SYSTEM_DRAGGABLE) email template** rebuilt to White Fox branding from the welcome EDM

---

## 1. Goals & demo moments

| Demo moment | What this data unlocks |
| --- | --- |
| Profiles → Blanche Canine | Show a White Fox–flavoured demo persona with Shopify identity + AU locale |
| Metrics timeline | Viewed Product → Added to Cart → Placed Order / Ordered Product |
| Catalog / recommendations | Template product strip + browse/purchase affinity |
| Content → Templates | Branded welcome template editable in the DnD editor |
| Flows / campaigns | Wire welcome or post-purchase flows to this template |

Out of scope for this plan pack (can follow later): full catalog rebrand to White Fox SKUs, SMS consent, loyalty points sync, live Shopify store connection.

---

## 2. Brand system (from source EDM)

Captured from the live web version of the welcome email.

| Token | Value |
| --- | --- |
| Canvas / soft pink | `#FEF2F4` |
| Accent pink | `#F8B9CA` / `#F69CC2` |
| Ink | `#000000` |
| Surface | `#FFFFFF` |
| Muted footer | `#959595` |
| Content width | `600px` |
| Primary type | Montserrat, Arial, sans-serif |
| Display/mono accent | VCR OSD Mono → `Courier New` fallback |
| Voice | Gen-Z bestie: “You're officially our new bestie”, “Refer Your Bestie”, CLUB member |

### Source EDM section map (top → bottom)

1. Preheader — `20% OFF your first order is inside`
2. Logo header — black `WHITE FOX` bar
3. Text nav — NEW · WINTER · LOUNGE · DRESSES · TOPS · PANTS
4. Shipping strip — Free Express AU Shipping over $99 AUD
5. CLUB row — `{{ first_name }}, You're a CLUB member` + Shop Now
6. Hero — Welcome to the world of White Fox (+ “YOU'RE OFFICIALLY OUR NEW BESTIE”)
7. Offer — 15/20% off creative + unique code (`WELCBTRK32` in source)
8. Product recommendations — 6-up strip (Evergage in source → Klaviyo catalog/product blocks in Terraza)
9. Loyalty — Login to Earn Points
10. Utility row — Download App · Refer Your Bestie · Contact Us
11. Payments — PayPal · Afterpay · Zip
12. Social — Instagram · TikTok · Facebook · Pinterest
13. Legal footer — unsubscribe, privacy, Rosebery NSW address, offer T&Cs

Creative files live in `assets/` (mirrored from White Fox SFMC image CDN). Asset URLs and roles are listed in `template/assets-manifest.json`.

---

## 3. Customer profile — Blanche Canine

### Identity

| Field | Value |
| --- | --- |
| Email | `blanche.canine@klaviyo-demo.com` |
| First / last | Blanche / Canine |
| Phone | leave blank unless SMS demo needed |
| Location | Rosebery, NSW, Australia (White Fox HQ vibe) |
| Organization | White Fox Demo |
| External ID | `terraza-wf-blanche-001` |
| Source | Shopify |

Name is a playful White Fox stand-in (blanche ≈ white, canine ≈ fox family) so demos read on-brand without using a personal inbox.

### Profile properties to set

- `$consent` / email marketing: subscribed (demo)
- `Accepts Marketing`: true
- `Shopify Tags`: `demo`, `white-fox`, `club-member`
- Custom: `loyalty_tier` = `CLUB`
- Custom: `preferred_categories` = `Lounge, Dresses, Tops`
- Custom: `demo_brand` = `White Fox`
- Custom: `demo_account` = `Terraza`

Machine-readable profile + event payloads: `customer-profile/`.

### Behaviour timeline (minimum viable story)

Ordered chronologically for a believable Shopify customer journey (~7 days):

| When (relative) | Metric | Notes |
| --- | --- | --- |
| T-7d | `Active on Site` | Optional; strengthens “engaged” demos |
| T-6d | `Viewed Product` × 2–3 | Browse lounge / dress / top SKUs |
| T-5d | `Added to Cart` | One of the viewed items |
| T-5d | `Checkout Started` | Shopify metric name (not “Started Checkout”) |
| T-4d | `Placed Order` | **At least one product**; value AUD |
| T-4d | `Ordered Product` | One event per line item |
| T-3d | `Fulfilled Order` | Optional for post-purchase flows |
| T-1d | `Viewed Product` | Fresh browse for browse-abandonment demos |

### Product picks (from existing `APACDemoProductCatalogue`)

Use catalogue IDs already available to APAC demos so recommendations and “bought X” UIs resolve:

| Role | Catalog ID | Title | Price (AUD-ish) |
| --- | --- | --- | --- |
| Purchased | `HOODIE05` | Unisex Classic Pullover Hoodie | 89.00 |
| Browsed | `DRESS01` | Floral Print Linen Sundress | 140.00 |
| Browsed | `KNITTOP01` | Vinh Knit Fitted Vest Top | 55.00 |
| Browsed (optional) | `MIDAXI01` | Ling Belted Boat Neck Fit & Flare Midaxi Dress | 89.00 |

If Terraza later gets a White Fox–shaped catalog feed, swap these IDs but keep the same event shapes.

### Event shape (Shopify sync conventions)

Metric names and top-level properties follow [Klaviyo’s Shopify data reference](https://help.klaviyo.com/hc/en-us/articles/115005080447):

| Metric | Notes |
| --- | --- |
| `Active on Site` | `Browser`, `OS`, `Page` (onsite / gear icon in live Shopify setups) |
| `Viewed Product` | `Product Name`, `ProductID`, `ImageURL`, `URL`, `Brand`, `Categories`, `Price` |
| `Added to Cart` | `Product Name`, `ProductID`, `VariantID`, `Variant Name`, `Variant SKU`, `Quantity`, `$currency` |
| `Checkout Started` | Shopify name (not “Started Checkout”); `Items`, `Item Count`, `Collections`, `Source Name` |
| `Placed Order` | `Items`, `Item Count`, `Collections`, `Source Name: web`, `$extra.line_items` |
| `Ordered Product` | `Name`, `Variant Name`, `SKU`, `ProductID`, `Quantity`, `Collections` |
| `Fulfilled Order` | Same order-level shape as Placed Order |

**Source caveat:** Events created via the Events API / MCP are attributed to the **API** service. Native Shopify-icon metrics only come from the Shopify integration. Payloads still use Shopify property names so demo flows/segments work when pointed at these metrics.

Payloads: `customer-profile/events.json` · Profile: `customer-profile/profile.json`

### How to load into Terraza

1. Confirm Terraza private API key has `profiles:write` + `events:write`.
2. `POST` `profile.json` to `/api/profile-import/` (revision header current).
3. `POST` each object in `events.json` to `/api/events/` in chronological order.
4. Verify in Profiles → Blanche Canine → Metrics / Activity.
5. Optional: add Blanche to a “Demo — White Fox” list for campaign sends.

Manual alternative for true Shopify-icon metrics: create the customer + order in the Shopify store connected to Terraza so Klaviyo syncs native Shopify events.

---

## 4. Drag-and-drop template — Welcome EDM recreation

### Editor choice

| Option | Pros | Cons |
| --- | --- | --- |
| **`SYSTEM_DRAGGABLE`** (recommended) | Native DnD editing, API `definition` | Must build section/row/block JSON carefully |
| `USER_DRAGGABLE` | Paste HTML, still somewhat editable | Hybrid; less “pure” DnD |
| `CODE` | Pixel-faithful HTML | Not drag-and-drop |

Plan: ship a **SYSTEM_DRAGGABLE definition** (`template/klaviyo-system-draggable.json`) plus a **static HTML preview** (`template/preview.html`) for visual QA. Import via Templates API or rebuild block-by-block in the UI using the section map.

### Block recipe (DnD)

| Section | Blocks |
| --- | --- |
| Header | Image (logo) |
| Nav | Text links (or 6-column text) on pink/white |
| Shipping | Image |
| CLUB | Text (`{{ first_name|default:'Babe' }}, You're a CLUB member`) + Button `Shop Now` |
| Hero | Image (welcome hero) |
| Offer | Image (discount) + Text (code) + Image (code strip) — or single HTML block if code must match layout exactly |
| Products | Product block / catalog feed (3×2) — replace Evergage |
| Loyalty | Image + link |
| Utilities | 3-column images |
| Payments | 3-column images |
| Social | 4-column images |
| Footer | Text (legal) + unsubscribe |

### Personalization & offer

- Greeting: `{{ first_name|default:'Babe'|title }}`
- CLUB line mirrors source: `You're a CLUB member`
- Demo code: use a Terraza coupon or static `WELCOME20` (do not reuse live White Fox codes in customer-facing sends)
- Product strip: Klaviyo product recommendations or fixed catalog IDs from section 3

### Visual QA checklist

- [ ] 600px desktop, stacks cleanly on mobile
- [ ] Logo + hero render (images uploaded to Terraza media library)
- [ ] Pink/black brand colors match tokens above
- [ ] Prefill preview with Blanche Canine’s profile
- [ ] Links point to Terraza/Shopify demo URLs (not live SFMC click wrappers)
- [ ] Footer includes unsubscribe + company address

### Import steps

1. Upload `assets/*` into Terraza → Content → Images (or host on a durable CDN).
2. Update image `src` values in the definition/preview to Terraza-hosted URLs.
3. `POST /api/templates/` with `editor_type: SYSTEM_DRAGGABLE` and the definition body **or** recreate sections manually from this plan.
4. Name: `White Fox — Welcome New Customer (Terraza)`.
5. Attach to a draft Welcome Flow / Campaign for demos.

---

## 5. Suggested implementation order

1. **Profile first** — Blanche Canine + Viewed Product + Placed Order (unblocks most product demos).
2. **Upload assets** — logo, hero, loyalty, utilities, social.
3. **Build template skeleton** — logo → hero → offer → footer.
4. **Add CLUB personalization + product strip**.
5. **Wire to a Welcome Flow** (trigger: Added to List / Placed Order / Checkout Started — depending on Terraza setup).
6. **Send preview to Blanche** and screenshot for sales enablement.

---

## 6. Risks & notes

- **Copyright / assets**: creatives are captured from a White Fox marketing email for internal demo recreation. Prefer re-hosting in Terraza and avoid customer-facing sends that imply official White Fox affiliation unless approved.
- **Live codes**: replace `WELCBTRK32` with a Terraza demo coupon.
- **Catalog mismatch**: APAC catalogue is multi-brand; hoodie/dress/top picks are “good enough” fashion stand-ins until a White Fox feed exists.
- **Shopify vs API events**: API/MCP seeding cannot attach the Shopify integration icon; place a sandbox Shopify order as Blanche for true Shopify-branded metrics. API seeding still works for demos when flows target the API metrics by name.
- **Evergage strip**: source email personalizes via Salesforce Interaction Studio; Terraza should use native Klaviyo product blocks instead.

---

## 7. File map

```
white-fox-terraza-demo/
  PLAN.md                          ← this document
  assets/                          ← logo, hero, offer, loyalty, social creatives
  customer-profile/
    profile.json                   ← profile-import payload
    events.json                    ← ordered Create Event payloads
  template/
    assets-manifest.json           ← asset roles + source CDN URLs
    klaviyo-system-draggable.json  ← SYSTEM_DRAGGABLE create payload
    preview.html                   ← static visual recreation for QA
    source-welcome-edm.html        ← original captured web version (reference)
```

---

## 8. Open decisions (defaults applied)

| Decision | Default in this pack |
| --- | --- |
| Primary email | `blanche.canine@klaviyo-demo.com` |
| Name | Blanche Canine |
| Purchase SKU | `HOODIE05` |
| Currency | `AUD` |
| Order source | `Source Name: web` |
| Template editor | `SYSTEM_DRAGGABLE` |
| Demo coupon copy | `WELCOME20` |
| Product strip | Fixed catalog IDs (not Evergage) |

Confirm or override these before loading into Terraza.
