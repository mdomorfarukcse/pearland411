# Corrections & Completion Checklist — status (2026-12-04)

Source: "Pearland411 Website Corrections & Completion Checklist" (3 Dec 2026, for Abid / via Angel).
Status vocabulary from the report: **Working**, **Needs Correction**, **Requires Clarification**,
**Proposed Enhancement**. This is a **code-reading audit** — nothing here was exercised against a
live database, a browser session or Helcim, so "Working" means "the code does what the item asks",
and every row still needs the staged retest (Kunal / Anish / Jana) before sign-off.

Audit depth: items 01–05 read closely; 06–22 are a spot-check by search and need a proper pass.

| ID | Item | Status | Evidence / next step | Owner |
|---|---|---|---|---|
| 01 | Directory search | **Fixed in code (this change), needs retest** | `/all_listing` had no search of its own; the only search was the separate `/search` page. Added `?q=` to the directory: SQL over the whole published set (name, description, address, services, category), inside the chosen category if one is set. Partial words match (`searchTermVariants`). | Dev |
| 02 | Pagination + filters | **Fixed in code, needs retest** | `q` now travels with sort, category switch, numbered pager, prev/next and the go-to-page box; count line shows the query; empty-search state has Clear / Search all categories. 10 per page and `?page=` unchanged. Return-from-listing keeps context only via browser Back (no stored state) — Proposed Enhancement. | Dev |
| 03 | Listing create/edit | **Partly fixed** | Added a duplicate-submit guard to `add_listing_scratch` (same member + name + address inside 2 min → confirmation page of the existing listing, no twin). Create path already saves, validates and confirms. Edit path (`edit_listing`) validates only name/category/phone and **re-renders without the user's typed values on error** — Needs Correction (not changed). | Dev |
| 04 | Logo / photo uploads | **Working in code, needs retest** | Create path reports a per-file reason (`upload_last_error`) and is plan-gated. Size/format hint text, replace flow and caching of the replaced image need a browser test. | Kunal |
| 05 | Login / session | **Requires Clarification** | Sessions are file-based, 2 h, no IP matching, ownership guard (`requireOwnedListing`) present. The "log out and back in" symptom was not reproducible from code — need a repro (browser, steps, URL). Check `sess_save_path` is writable and not shared/cleaned on the live host. | Dev + Kunal |
| 06 | Registration & claims | Working (claim onboarding exists, migration 0037) | Verify end to end on staging. | Anish |
| 07 | Profile management | Working / verify | Plan field gating exists (`capabilitiesFromPlan`). | Anish |
| 08 | Free & paid plans | Working / verify | Packages in migration 0038; confirm live DB has run 0037/0038. | Angel to confirm prices |
| 09 | Cart / Helcim | Working / verify | Idempotency key present in `Helcim_lib`. Needs test-mode run: success, decline, double-click, cancel. | Kunal |
| 10 | Ad products & uploads | Working / verify | Test each product to live placement. | Anish |
| 11 | Enquiry management | **Needs Correction** | Admin `delete_enquiry` and the owner's `delete_enquiry` both **hard-delete the same `enquiries` row**, so deleting in one view removes it from the other. Needs per-side hide flags (migration) — also the admin delete is a GET-style redirect handler without confirmation. | Dev |
| 12 | Basic-plan enquiry preview | Requires verification | Must confirm restricted fields are withheld server-side, not just hidden in the view. | Dev |
| 13 | Registration restrictions | **Requires Clarification** | No city-limit logic exists. Decision for Angel: Pearland city limits only, or businesses *serving* Pearland? Needs a boundary data source. | Angel |
| 14 | Contact form / spam | Working (honeypot + reCAPTCHA in `spam_helper`) | Confirm hold-for-review (not silent discard) and admin release. | Dev |
| 15 | Email notifications | Verify | Run `php index.php cli mail_test <address>`; walk each workflow. | Kunal |
| 16 | CMS editing | Verify | CKEditor present in content forms. | Anish |
| 17 | Import / export | Exists (`admin/import_listings`) | Audit for overwrite/duplicate behaviour on staging copy. | Dev |
| 18 | SEO | Partly in place | `seo_head`, `ld+json`, `Sitemap.php`. Needs before/after technical checklist. | Dev |
| 19 | Mobile / performance | Verify | Needs device pass; image pipeline already exists. | Jana |
| 20 | Security / backups | **Requires Clarification** | Stack is CodeIgniter 3 / MySQL / Helcim (see `docs/PROJECT_OVERVIEW.md`). Backup and rollback are hosting-side: not visible from this repo. CI3 is end-of-life-ish — upgrade planning is a Proposed Enhancement. | Abid / host |
| 21 | Admin controls | Working / verify | Role-based admin exists. | Anish |
| 22 | Analytics / reporting | Verify | Needs GA/Search Console confirmation. | Angel |

## Decisions needed from Angel
1. Item 13 — city limits only, or businesses serving Pearland?
2. Item 08 — confirm the four listing packages and prices in migration 0038 are final.
3. Item 11 — owner-delete should hide from the owner only (admin keeps the record)?

## Not done / not claimed
- No browser, database or Helcim test was run; no screenshots or recordings exist yet.
- Items 06–22 are not fixed in this change.
