# Honestly Mānuka — notification emails, build files

Four responsive HTML emails, 600px desktop / fluid below 480px. Same shell as
`../order-confirmation/`: table-based, inline styles, no JavaScript, VML buttons for Outlook,
`color-scheme: light only`. Silka and Plantin MT Pro load where supported and fall back to
Helvetica/Arial and Georgia elsewhere.

Ported from the Claude Design project `Notification Emails.dc.html` (emails A–D).

## Files

| File | Where it goes |
|---|---|
| 02-shipping-confirmation.shopify.liquid.html | Shopify > Settings > Notifications > **Shipping confirmation** |
| 03-abandoned-checkout.shopify.liquid.html | **Parked** — no legacy template exists on this store, see below |
| 03-abandoned-checkout.messaging.liquid.html | **Superseded** by the section file below — kept as the variable-mapping reference |
| 03-abandoned-checkout.brevo.liquid.html | Brevo template id 3, see "Email 03 — the Brevo port" |
| 03-abandoned-checkout.section.liquid.html | **Live** — Shopify Messaging Custom Liquid section, see "The Custom Liquid section route" |
| 04-browse-recovery.html | **Not yet ported** — browse-abandonment flow, see below |
| 05-welcome.html | Source for the section file below; not deployable as-is |
| 05-welcome.section.liquid.html | Shopify Messaging Custom Liquid section — welcome automation |
| *.txt | Plain-text versions — paste into the text tab |
| assets/ | Reference copies. Production HTML points at the Shopify CDN (see below). |

Subject lines and preheaders:

| # | Subject | Preheader |
|---|---|---|
| 02 | Your jar is on the move | The bees did their bit. Now it's the courier's turn. |
| 03 | Your jar is still sitting there | It keeps for years. Your cart, we're less sure about. |
| 04 | Caught you looking | 20% off the jar you were eyeing. No hard feelings either way. |
| 05 | A fiver, from the bees | Welcome in. £5 towards your first jar — no strings, just honey. |

## Images

All images are absolute Shopify CDN URLs, matching `01-order-confirmation`. Nothing is relative —
email clients have no base URL to resolve against.

### Product shots come from the live products

Emails 02 and 03 are Shopify notifications, so their product images are fully dynamic:
`{{ line.line_item | img_url: '200x' }}` and `{{ line | img_url: '200x' }}` render whatever is
currently on the product. Nothing to maintain.

Emails 04 and 05 point at the live products' own featured images rather than the design comp's
`em-jar-*.png` cutouts:

| Product | Image |
|---|---|
| Defensive 350+ | `250-350_-_isolated.png` |
| Restorative 550+ | `250-550_-_isolated.png` |
| Intensive 850+ | `250-850_-_isolated_6e082f13-e7d9-4ed6-bd86-e203ac15809c.png` |

These are the 250g jars, which is what the quoted prices are for — the comp's cutouts were the
500g jars, so this also fixes that mismatch. All three share a 1:1 canvas, so they line up in the
range row without any per-image nudging. Because the canvas carries its own transparent margin,
they're displayed larger than the comp's (128px in the range row, 320px for the hero in 04) and
the surrounding padding is correspondingly tighter. If you swap in different cutouts, re-check
those two numbers.

**Caveat:** a Shopify CDN URL points at one specific file. Replacing a product's image in the
admin mints a *new* URL and these emails keep serving the old file. So this is "the same asset the
storefront uses", not "auto-updating". Email 05 has no dynamic product data available to it and
stays hardcoded. Email 04 does: Shopify Messaging's browse-abandonment automation exposes
`abandoned_visit.products_viewed` — first five, each with `title`, `description`, `image_url`,
`url` and `image_alt_text` — so email 04's hero can become `{{ product.image_url }}` and stop
being hardcoded to Defensive. There's a comment at that `<img>` marking the spot. Treat that
variable list as unverified until a test send proves it, for the reasons in the next section.

### Tasting notes come from a metafield

Emails 02 and 03 print three tasting words under each line item. They read a product metafield,
created 2026-08-18:

- **Namespace/key:** `custom.tasting_notes`
- **Type:** single line text, pinned on the product page in admin
- **Format:** three words, bullet separated. The template uppercases them, so store them in
  sentence case.

Current values, taken from each product's own "Tasting notes" copy in `custom.description_details`:

| Product | Value |
|---|---|
| 350+ MGO (Defensive) | Gentle • Mellow • Caramel |
| 550+ MGO (Restorative) | Warm • Smooth • Woody |
| 850+ MGO (Intensive) | Rich • Earthy • Deep |

Edit them in Shopify > Products > *product* > Metafields and both emails follow. New products
without the metafield simply omit the line rather than breaking.

**There is a fallback.** Whether notification templates can read product metafields is not
something to take on trust, so each loop falls back to a title-based map (matching on
"Defensive"/"Restorative"/"Intensive") when the metafield comes back blank. Send a test; if the
metafield renders, delete the fallback block and the map stops needing maintenance. If it doesn't
render, the fallback is doing the work and new products will need adding to it.

The line item image also comes from the product (`img_url`), and since the product cutouts sit on
a 1:1 canvas it's displayed at 112px in a 120px cell — wider than the comp's 80px, which was sized
for a portrait crop.

### Still to upload

| Asset | Display size | Used by | Where it is |
|---|---|---|---|
| logo-hex-blue.png | 46px | 02, 03, 04, 05 | already on Shopify Files |
| em-spoon.png | 150px | 02 | already on Shopify Files (440×700) |
| em-hands.png | 600px wide | 05 | design project `assets/` — **export, then upload** |

`em-hands.png` is the only outstanding one. The comp's `em-logo-hex-2.png` hex mark was dropped
from email 03's "On the fence?" panel, so it is no longer needed.

Upload to Shopify > Content > Files with those exact filenames and the URLs resolve as written —
no find-and-replace needed. If Shopify appends a suffix on collision (e.g. `em-spoon_1.png`),
update the `src` to match.

These three are photography and brand marks, not product shots, so there's no live equivalent to
point at. `HONESTLY_Honey_drip.png` is already on the CDN and is also a honey-on-a-spoon shot, but
it's landscape (1000×667) where email 02's slot wants a portrait crop — swap only if you're happy
to rework that panel.

## Why the Liquid templates carry no comments

Templates 02 and 03 are deliberately comment-free and use plain `{% %}` tags — no `{%- -%}`
whitespace control, no `{% comment %}` blocks, no explanatory HTML comments. The notification
template editor rejected a leading `{%- comment -%}` with "Syntax not valid on line 1", and rather
than bisect which of the two constructs it dislikes, both are gone. All the explanation lives in
this file instead.

Two related traps if you edit these:

- **Liquid renders inside HTML comments.** `<!-- ... {{ unsubscribe_link }} ... -->` does not
  document the variable, it *outputs* it — a second unsubscribe anchor and a second tracking pixel,
  hidden but real. Never put `{{ }}` or `{% %}` in a comment. The `<!--[if mso]>` blocks are the
  exception and must keep their Liquid: that is the Outlook button.
- **Nothing may be emitted before `<!DOCTYPE html>`.** The `assign` chain at the top of 02 is on
  one line ending in the doctype for exactly that reason. Adding newlines between those tags puts
  whitespace ahead of the doctype and can drop clients into quirks mode.

## Email 02 — Shipping confirmation, Liquid notes

Tracking is optional. `has_tracking` is set from `fulfillment.tracking_numbers.size`; when there
is none, the hero button falls back to `{{ order_status_url }}` (always resolves) and the tracking
block beside it is dropped rather than rendering an empty label.

Line items loop `fulfillment.fulfillment_line_items`, **not** `line_items` — a fulfillment can
cover part of an order. When `fulfillment.item_count < item_count` a sentence is appended saying
the rest follows.

No batch code — the line item shows title, tasting notes, then variant ("500g jar").

## Email 03 — two versions, legacy vs Shopify Messaging

Shopify is moving abandoned checkout off the legacy notification template onto a Shopify Messaging
automation. The two use **different, incompatible variable sets**, so there are two files.

Checked against the live admin, August 2026:

- There is **no legacy abandoned checkout template** on this store. The Settings > Checkout email
  that older guides describe is gone.
- "Code your own" — a whole email written as one custom-coded file — exists in Shopify Messaging
  for **campaigns** only, not for automations. Abandoned checkout is an automation.

**Correction, 2026-08-20.** An earlier version of this file concluded from the above that
automations take no custom code at all, and that abandoned cart therefore needed a third-party
ESP. That was wrong, and it cost a Brevo integration. Two different things were conflated:

| | Campaigns | Automations |
|---|---|---|
| "Code your own" whole-email | Yes | No |
| **Custom Liquid *section*** | Yes | **Yes** |

The section-based editor offers an **Add section > Custom Liquid** block, inside an automation,
that takes arbitrary HTML and Liquid up to 50 KB. That is enough for the full design. See "The
Custom Liquid section route" below.

So the real options for abandoned cart were:

1. **Shopify Messaging, stock sections only** — no custom HTML, design approximated with logo,
   colours and text blocks.
2. **Shopify Messaging, Custom Liquid section** — near-full HTML control, first-party checkout
   data, no send cap worth worrying about. **This is what now ships.**
3. **A third-party ESP** (Brevo, Omnisend) — full HTML control and its own cart tracking, at the
   cost of an integration and a monthly send limit.

Option 3 was taken first, on the mistaken reading above; option 2 replaced it. The Brevo build is
kept documented below because it still exists in the account and must be switched off deliberately
rather than left to fire alongside.

The `.shopify.` file remains **parked** — no legacy template exists to paste it into. The
`.messaging.` file is superseded by `.section.` but kept for its variable mapping.

| | Legacy (`.shopify.liquid.html`) | Messaging (`.messaging.liquid.html`) |
|---|---|---|
| Checkout link | `{{ url }}` | `{{ abandoned_checkout.url }}` |
| Loop | `line_items` | `abandoned_checkout.line_items` — **first five only** |
| Image | `{{ line \| img_url: '240x' }}` | `{{ line.image_url }}` |
| Title | `line.product.title` | `line.product_title` |
| Variant | `line.variant.title` | `line.variant_title` |
| Quantity | `line.quantity` | `line.quantity` |
| Line price | `line.line_price \| money` | `line.line_price \| money` — **works**, see below |
| Subtotal | `subtotal_price \| money` | **not available** — must be summed in the template |
| Product metafields | possibly | **no product object at all** |
| Overflow | n/a | `abandoned_checkout.remaining_products_count` |
| Open tracking | `{{ open_tracking_block }}` | `{{ open_tracking }}` |
| Unsubscribe | `{{ unsubscribe_link }}` | `{{ unsubscribe_link }}` or `{{ unsubscribe_url }}` |

Three consequences for the Messaging version:

1. **Prices: the docs are wrong in both directions.** Settled by test send, 2026-08-20, using a
   throwaway diagnostic block in the Custom Liquid section that printed every candidate field.

   | Field | Docs | Reality |
   |---|---|---|
   | `line.line_price`, `line.final_line_price`, `line.price` | absent from the sub-field list | **all populate**, as pence integers (`1299`) — need `\| money` |
   | `subtotal_price`, `total_price`, `line_items_subtotal_price` | documented | empty |
   | `currency`, `item_count`, `customer.first_name` | documented | empty |
   | `url`, `remaining_products_count` | documented | work |

   So per-row prices are available after all, and the subtotal is summed from the line prices
   instead — shown only when `remaining_products_count` is 0, since past five items the sum would
   be short and read as a wrong total rather than a partial one.

   **Still unverified:** the test cart was two qty-1 lines, where `line_price`, `price` and
   `final_line_price` are indistinguishable. `.section.` uses `line_price` on the standard Shopify
   meaning of *line total*. A qty-2 real send settles it; if the row reads half, switch to
   `line.price | times: line.quantity`.

   Note a test send cannot check this, and cannot check the copy against real data either: it
   fills `abandoned_checkout.*` with a **synthetic cart built from the catalogue at list price**,
   not a real abandoned checkout. Confirmed by comparing a test render against the store's actual
   abandoned checkouts — no overlap. Stock sections and Custom Liquid get *different* synthetic
   carts, so the two disagreeing in a test is expected, not a fault.
2. **Tasting notes come from the title map only.** There is no product object, so the
   `custom.tasting_notes` metafield is unreachable. The `contains 'Defensive'` map is doing all
   the work — a new honey product needs adding to it by hand, in all three templates.
3. **`{{ open_tracking }}` vs `{{ open_tracking_block }}`** — Shopify's own docs are inconsistent,
   naming `open_tracking` in the required-variables list and `open_tracking_block` in the code
   sample on the same page. Moot for `.section.`: see below, neither is needed there.

## The Custom Liquid section route

`03-abandoned-checkout.section.liquid.html` and `05-welcome.section.liquid.html` are the deployable
files. Both go in **Add section > Custom Liquid** inside the relevant Messaging automation.

**These are not standalone emails.** Shopify wraps the block in its own shell, so there is no
`<head>` and no `<style>` — the whole file is inline styles. Everything that lived in that block
is gone and had to be resolved by hand:

| Lost | Consequence |
|---|---|
| `@font-face`, Barlow `@import` | Silka/Plantin/Barlow never load. Kept first in each stack; Helvetica/Georgia render everywhere today. |
| `.px` | Side padding fixed at 32px, not 56px desktop / 28px mobile. |
| `.h1` | H1 fixed at 32px, not 38px desktop / 30px mobile. |
| `.stack` | Text beside a CTA moved below it — it would otherwise squash on mobile. |
| `.range` (05 only) | The three-strength row is **stacked**, not 3-across. See that file's header. |
| `.img-full` | Images made fluid inline: `width:100%;max-width:Npx`. |
| Preheader div | Use the editor's **Preview text** field instead. |

**Limits and gotchas:**

- 50 KB per Custom Liquid section (500 KB is the separate "Code your own" limit). Both files are
  ~11 KB. Desktop only — the editor won't let you create one on mobile.
- **HTML comments do not hide Liquid.** Writing a tag in a comment to explain it leaves an
  unclosed tag and the section refuses to save with "Invalid syntax". Cost one round trip; both
  files now carry a warning about it.
- **No `unsubscribe_link` or `open_tracking`.** Those are required for "Code your own" only. In
  the section editor Shopify's own footer supplies them. Keep that footer and style it navy to
  match — it also solves the blue-on-navy unsubscribe link the `.messaging.` file worked around
  with a separate cream strip.
- **Delete the stock sections.** Custom Liquid is added *alongside* the default template, so the
  cart renders twice until the stock blocks are removed.
- Set the email background to `#E9E4DA`. Shopify defaults to white, which reads cold against the
  `#FFFDF8` card.

## Email 03 — Abandoned checkout, Liquid notes

**Required variables.** Shopify classes abandoned checkout as marketing, not transactional, so the
admin refuses to save the template unless it contains both `{{ unsubscribe_link }}` and
`{{ open_tracking_block }}`. The stock template says so in a comment at the top. Both are in
place: `open_tracking_block` (the open-tracking pixel) sits just before `</body>`;
`unsubscribe_link` is in a strip below the card.

That strip exists because of a styling constraint. `unsubscribe_link` renders Shopify's own
`<a>Unsubscribe</a>`, and you can't put an inline style on a tag you don't write — inside the
navy footer it would inherit the `a{color:#0957C3}` rule and come out blue on dark blue. So the
line sits on the cream page background instead, where the default link colour is legible, and a
`.legal a` rule in `<head>` restyles it in clients that honour embedded CSS. Clients that strip
`<style>` still get something readable.

Emails 02 and 01 are transactional and need neither variable.


`{{ url }}` is the checkout recovery link and the only CTA that works here — `order_status_url`
does not exist for an abandoned checkout.

Checkouts are often abandoned by guests, so `customer.first_name` is frequently blank. The copy
deliberately never uses a name; don't add one without a fallback.

Row prices use `line.line_price` (line total) and the footer row uses `subtotal_price`. The design
comp showed per-day cost strings ("about £1 a day") — those aren't derivable from Liquid, so the
variant title carries that slot instead. They have since been removed from every template
anyway; see "Per-day costs, and why they're gone" below.

## Email 03 — the Brevo port

`03-abandoned-checkout.brevo.liquid.html` is the deployable version, and this file is the source of
truth — edit here, then push the change into Brevo by hand.

### Which Brevo template actually sends

As at 2026-08-19 there are three copies of this design in the account, and **only one of them is
the live email**:

| id | Name | Role |
|---|---|---|
| 3 | 03 · Abandoned checkout — Honestly Mānuka | The original API-created template. Superseded, safe to delete. |
| 4 | Abandoned cart_step_#3 | **The live one.** Owned by the abandoned-cart automation. |
| 5 | 03 · Abandoned checkout — Honestly Mānuka (v2 — current) | Standalone copy carrying the revised "On the fence?" copy. Orphaned — nothing points at it. |

**Building the automation in the UI forks the template.** Brevo copied id 3's HTML into its own
step-owned template, id 4, named `Abandoned cart_step_#3` and stamped with
`sender.name = "[DEFAULT_FROM_NAME]"` — that placeholder and the `_step_#N` suffix are how you tell
an automation-owned template from a standalone one. id 4 was byte-identical to id 3 (11,317 bytes).

The consequence to internalise: **editing or replacing a standalone template does nothing to the
live flow.** Once the automation exists, the only edit that reaches customers is the one made inside
the automation's email step, which writes to id 4. Copy changes have to be applied there.

The API cannot help with any of this. The connector exposes create, get, list and send-test for
templates only — **there is no update and no delete endpoint**. Editing and deleting are UI-only
operations.

### Brevo is not Liquid — it's Pongo2

This is the part that bites. **Brevo Template Language is [Pongo2](https://github.com/flosch/pongo2),
a Django re-implementation in Go**, not Shopify Liquid. The syntax looks similar enough to fool you
and then silently renders nothing. Every Liquid-only construct in the two parked files had to change:

| Shopify Liquid | Brevo (Pongo2) |
|---|---|
| `{% assign x = y %}` | `{% set x = y %}` |
| `{% elsif %}` | `{% elif %}` |
| `{% unless c %}…{% endunless %}` | `{% if not c %}…{% endif %}` |
| `{% if title contains 'X' %}` | `{% if 'X' in item.name %}` |
| `{{ x \| default: y }}` | `{{ x\|default:y }}` — colon binds the arg, no space |
| `{{ x \| money }}` | none — format by hand, see below |
| `{{ line \| img_url: '240x' }}` | `{{ item.image }}` |
| `{{ unsubscribe_link }}` | `{{ unsubscribe }}` — a bare URL, needs its own `<a href>` |
| `{{ open_tracking_block }}` | none — Brevo injects its own pixel, do not add one |

Two further traps:

- **Pongo2 autoescapes output.** `{% set notes = 'Gentle &bull; Mellow' %}` renders as
  `Gentle &amp;bull; Mellow`. The tasting notes therefore use literal `•` characters, not entities.
  Static HTML outside `{{ }}` is untouched, so `&#257;`, `&rsquo;` and `&pound;` elsewhere are fine.
- **`forloop` fields are capitalised** in Pongo2 (`forloop.First`, `forloop.Counter`), unlike
  Liquid's `forloop.first`. Rather than depend on that, the row separators were rebuilt: every item
  row now carries `border-bottom` and the subtotal row lost its `border-top`. The rendering is
  identical — container rule above row 1, a rule between rows, a rule above subtotal — and the
  template no longer references `forloop` at all.

### Variables, and where they came from

Installing the Brevo Shopify plugin auto-created its own stock template (**id 2**, "Automation
Template - Abandoned Cart"). That template is the authoritative source for the item variable
names — it is what Brevo itself populates — so the port uses those rather than anything from the
docs:

| Slot | Variable |
|---|---|
| Loop | `{% for item in params.items %}` |
| Image | `{{ item.image }}` |
| Title | `{{ item.name }}` |
| Variant | `{{ item.variant_id_name }}` |
| Quantity | `{{ item.quantity }}` |
| Price | `{{ item.price\|floatformat:2 }}` |
| Currency | `{{ params.currency }}` — **not used**, see below |

### Previewing it

`03-abandoned-checkout.brevo.preview.json` is sample data for Brevo's **Preview & test > Add
transactional JSON data** box. Paste its contents and click *Add JSON to preview* — until data is
supplied, Brevo renders the template tags as literal text, which is expected and not a fault.

**The JSON you paste is the `params` object itself**, so a top-level `items` key is what
`params.items` reads. The three rows are chosen to exercise every branch: Defensive 250g (notes
fire, variant shows), Restorative 500g at qty 2 (the unit-price mismatch below becomes visible),
and Get Well Spoon® (no notes, and `variant_id_name` is literally `Default Title`, so the variant
label should be suppressed). Product titles, prices and image URLs are the live ones as at
2026-08-19.

Note this previews the *template*, not the *integration* — it proves the markup and the Pongo2
logic render, but it cannot confirm that Brevo's abandoned-cart automation actually supplies keys
by these names. That is what item 1 below is about.

### Three things to confirm on the first test send

None of these can be verified from outside Brevo — the help centre 403s to scripted fetches and the
plugin's own template hides its URLs behind drag-and-drop pickers. All three fail *safely*, but
check them:

1. **The checkout link.** `{% set checkout_url = params.cart_url|default:'…/cart' %}` on line 1.
   `params.cart_url` is the best inference, not a confirmed name. If it's wrong the button falls
   back to the generic `/cart` URL rather than dead-linking — but the personalised recovery link is
   the whole point of the email, so **confirm the real name in the automation editor's
   personalisation dropdown** and correct that one line. It's deliberately set once at the top, and
   the two button hrefs (VML + HTML) both read it.
2. **The subtotal.** `params.total` is likewise inferred, so the whole subtotal row is wrapped in
   `{% if params.total %}`. Wrong name means the row silently disappears rather than rendering
   "Subtotal £" with a blank. If it's missing from the test, that's what happened.
3. **Prices are hardcoded `&pound;`.** `params.currency` exists but may render the code `GBP`
   rather than the `£` symbol, which would break the design. Single-currency GBP store, so the
   symbol is written literally. Revisit if Shopify Markets multi-currency is ever switched on.

Also note **`item.price` is the unit price**, where the Shopify original used `line.line_price`
(the line total). With quantity 1 they're the same; at quantity 2+ the row price will not visually
sum to the subtotal. Pongo2 can multiply (`{{ item.price * item.quantity }}`) but combining that
with `floatformat` in one expression is not something to trust untested — if the mismatch matters,
test that form before shipping it.

### Tasting notes: title map only

There is no product object and no metafield access in the cart event, so `custom.tasting_notes` is
unreachable — the same constraint the Messaging version has. The `'Defensive' in item.name` map is
doing all the work, and **a new honey product needs adding to it by hand** in this file. This is now
the third place that map lives.

### The automation itself

Built in the UI on 2026-08-19 — Brevo's API exposes no automation-workflow endpoint, so it could
not have been scripted. Its email step owns template id 4; see "Which Brevo template actually
sends" above before editing anything.

Brevo's own stock template (id 2, "Automation Template - Abandoned Cart") is still present and
active. Leave it until the first real send lands, then deactivate it so two abandoned-cart emails
can't both fire.

Watch the sending limit: the account is on 500 emails/month (Brevo-Plus, renews on the 1st). SMS
credits are 0, so don't add an SMS step.

## Emails 04 and 05 — notes

**No third-party ESP is in use.** Klaviyo is gone; everything runs on Shopify Messaging. Both files
were written against a generic ESP and carry `{{UNSUBSCRIBE}}` / `{{PREFERENCES}}` merge tags that
mean nothing to Shopify — Liquid parses them as undefined variables and emits `href=""`, giving two
dead links. **Strip them when porting.** Shopify's own footer section supplies unsubscribe; keep it
in place and style it navy to match, as on 03 and 05.

05 is ported: see `05-welcome.section.liquid.html`. 04 is not yet — it needs the `abandoned_visit.*`
variables put through the same diagnostic test send that 03 got, since Shopify's documented list
for those has not been checked against reality and its `abandoned_checkout.*` list was wrong in
both directions.

### Prices

The design comp's prices were stale. These templates use the live 250g prices as at 2026-08-18:

| Product | Comp said | Live 250g | Live 500g |
|---|---|---|---|
| Defensive 350+ | £31.49 | **£31.99** | £49.99 |
| Restorative 550+ | £44.99 | **£44.99** | £64.99 |
| Intensive 850+ | £64.00 | **£64.99** | — |

Email 04's discounted price (£25.59) is 20% off £31.99. The images are the live 250g product
shots, so prices and photography now agree — see the Images section.

### Per-day costs, and why they're gone

Removed from all five files on 2026-08-20: the three range captions in 05 (`.html`, `.txt`,
`.section.`) and email 04's "(about 85p a day)" in both formats. Don't reinstate them without
reading this.

They were never wrong so much as **unfalsifiable**, which is worse. Back-solving each line gives
the serving count it assumes: 32, 30 and 32.5 respectively, so all three were written against a
roughly **7.8g serving — a teaspoon**. At that size the maths is fine:

| | Price ÷ 32 | Copy said |
|---|---|---|
| Defensive £31.99 | £1.00 | about £1 |
| Restorative £44.99 | £1.41 | about £1.50 |
| Intensive £64.99 | £2.03 | about £2 |

At a **10g serving** (25 per 250g, 50 per 500g) every line understates by 17–23% — £1.28, £1.80
and £2.60 — and always in the flattering direction, which is the one way a brand called Honestly
cannot afford to be wrong.

**No serving size is published anywhere.** Checked all three products' descriptions and
metafields; only the Get Well Spoon states a count ("five servings"). So a customer had no way to
check the claim, and neither did we.

There was a second problem the arithmetic distracted from. Only one of the three is a daily
product, and the captions say so: Defensive is "the daily default", Restorative is "when you're
run down", Intensive is "the strong stuff". A per-day cost printed under the latter two measures
something that by their own description isn't happening.

**If you want them back**, publish a serving size on the product pages first, then reinstate the
line on Defensive only, where it is both true and doing work.

One coincidence worth knowing so it doesn't confuse the next person: Defensive 500g at £49.99 ÷
50 is exactly £1.00. Given the comp used 500g cutouts before prices were switched to 250g,
"about £1 a day" may have started as a 500g figure that survived the switch because the teaspoon
maths happened to land in the same place.

Prices are hardcoded, so re-check them whenever the storefront changes. Before sending, also
check the discount codes. Both exist and are ACTIVE (verified 2026-08-18):

| Code | Value | Per-customer limit | Expiry | Matches the copy? |
|---|---|---|---|---|
| `WELCOME5` (email 05) | £5 off | once per customer | none | yes — "valid on any strength, once" |
| `HONESTLY20` (email 04) | 20% off | **none** | **none** | **no** |

Email 04 says "For the next 7 days" and "20% off, once", but `HONESTLY20` has no end date and no
per-customer limit, so it can be reused indefinitely and shared. Either set an expiry and a
once-per-customer limit on the discount, or soften the copy before sending.

The buttons use `https://honestlymanuka.com/discount/<CODE>`, which applies the code and lands on
the storefront. Add `?redirect=/products/...` to the URL if you want a specific landing page.

Email 04 names the Defensive jar explicitly. If you want it to reflect the product actually
browsed, that needs `abandoned_visit.products_viewed` from the Messaging browse-abandonment
automation — it isn't wired up here, and 04 has not been ported to a section yet.

## Client notes

Same as `../order-confirmation/README.md`: buttons use VML so the pill holds in Windows Outlook;
the layout stacks below 480px via one media query; forced dark mode may still shift the creams in
Gmail. Email 05's three-strength row uses a `.range` class to drop the vertical rules once the
cells stack. Test in Litmus or Email on Acid before the first send.

**None of that applies to the `.section.` files** — they have no media queries at all, because
Shopify strips the `<style>` block. They are built to survive at any width on inline styles alone,
which is why their padding and type sizes are single fixed values rather than desktop/mobile
pairs. The VML buttons do survive, so the Outlook pill still holds.
