# Corrections & Completion Checklist — status (2026-12-04)

Source: "Pearland411 Website Corrections & Completion Checklist" (3 Dec 2026, for Abid / via Angel).
Status vocabulary from the report: **Working**, **Needs Correction**, **Requires Clarification**,
**Proposed Enhancement**. This is a **code-reading audit** — nothing here was exercised against a
live database, a browser session or Helcim, so "Working" means "the code does what the item asks",
and every row still needs the staged retest (Kunal / Anish / Jana) before sign-off.

Audit depth: items 01–05, 11, 12, 14 and 17 read closely; the rest are spot-checks by search and still need a
staged pass. Items 01–03 and 11 were also **run against a MariaDB test database** (stub tables, not the live
schema) — see "How it was verified" at the end.

| ID | Item | Status | Evidence / next step | Owner |
|---|---|---|---|---|
| 01 | Directory search | **Fixed, tested on a test DB** | `/all_listing` had no search of its own; the only search was the separate `/search` page. Added `?q=` to the directory: SQL over the whole published set (name, description, address, services, category), inside the chosen category if one is set; partial words match; unpublished/deleted listings never appear; SQL-injection and HTML-injection strings are inert. Search-result pages are `noindex`. | Dev |
| 02 | Pagination + filters | **Fixed, tested on a test DB** | `q` now travels with sort, category switch, numbered pager, prev/next and the go-to-page box; count line shows the query; empty-search state has Clear / Search all categories. Deep pages (`/all_listing/20?q=…`, `?page=3`) verified. 10 per page unchanged. Returning from a listing keeps context only via browser Back — Proposed Enhancement. | Dev |
| 03 | Listing create/edit | **Fixed (create guard tested; edit overlay syntax-checked)** | Create: duplicate-submit guard in `add_listing_scratch` (same member + name + address within 2 min → confirmation page of the existing listing); guard query tested for hit / other address / other member / expired. Edit: a failed validation now re-shows what the user typed instead of the saved record. The edit path still validates only name/category/phone. | Dev |
| 04 | Logo / photo uploads | **Working in code, needs retest** | Create path reports a per-file reason (`upload_last_error`) and is plan-gated. Size/format hint text, replace flow and caching of the replaced image need a browser test. | Kunal |
| 05 | Login / session | **Requires Clarification** | Sessions are file-based, 2 h, no IP matching, ownership guard (`requireOwnedListing`) present. The "log out and back in" symptom was not reproducible from code — need a repro (browser, steps, URL). Check `sess_save_path` is writable and not shared/cleaned on the live host. | Dev + Kunal |
| 06 | Registration & claims | Working (claim onboarding exists, migration 0037) | Verify end to end on staging. | Anish |
| 07 | Profile management | Working / verify | Plan field gating exists (`capabilitiesFromPlan`). | Anish |
| 08 | Free & paid plans | Working / verify | Packages in migration 0038; confirm live DB has run 0037/0038. | Angel to confirm prices |
| 09 | Cart / Helcim | Working / verify | Idempotency key present in `Helcim_lib`. Needs test-mode run: success, decline, double-click, cancel. | Kunal |
| 10 | Ad products & uploads | Working / verify | Test each product to live placement. | Anish |
| 11 | Enquiry management | **Fixed, tested on a test DB — run migration 0039** | Owner and admin Delete used to hard-delete the same row. Migration `0039_enquiry_hide_flags.sql` adds `owner_hidden_at` / `admin_hidden_at`; each list filters only its own column, so the two are independent and history is kept. Owner scope is unchanged (own listings only). Admin delete is now POST + CSRF (was a GET link). Until 0039 is run, Delete behaves as before. Plan changes never touch these rows. | Dev |
| 12 | Basic-plan enquiry preview | **Requires Clarification — conflicts with an earlier decision** | The code **deliberately** shows every owner their full leads regardless of plan (an earlier tracker item: "all the inquiries … should be on their dashboards"; the comment in `user_enquiry.php` says no plan has an enquiry limit). This checklist asks for the opposite for Basic. The packages table (0038) lists no enquiry feature. Not implemented until Angel confirms which is intended. | Angel |
| 13 | Registration restrictions | **Requires Clarification** | No city-limit logic exists. Decision for Angel: Pearland city limits only, or businesses *serving* Pearland? Needs a boundary data source. | Angel |
| 14 | Contact form / spam | Partly in place; hold-for-review is a **Proposed Enhancement** | Rate limit, honeypot, name filter and reCAPTCHA exist (`spam_helper`, `User::spamRefusal`). A tripped honeypot is silently dropped by design; there is no held-for-review queue or admin release screen. Needs a table + admin screen. | Angel to approve |
| 15 | Email notifications | Verify | Run `php index.php cli mail_test <address>`; walk each workflow. | Kunal |
| 16 | CMS editing | Verify | CKEditor present in content forms. | Anish |
| 17 | Import / export | Exists; not audited in depth | `admin/import_listings` documents that unknown categories skip the row; no preview/rollback step found. Treat preview, overwrite protection and rollback as Proposed Enhancements; audit on a staging copy. | Dev |
| 18 | SEO | Partly in place | `seo_head` (title, description, canonical, robots), `ld+json`, `Sitemap.php` (cached 1 h). Needs a before/after technical checklist and Search Console confirmation. | Dev |
| 19 | Mobile / performance | Verify | Needs device pass; image pipeline already exists. | Jana |
| 20 | Security / backups | **Requires Clarification** | Stack: CodeIgniter 3 / MySQL / Helcim; `.htaccess` forces HTTPS and CSRF is on globally. Backup and rollback are hosting-side — not visible from this repo. | Abid / host |
| 21 | Admin controls | Working / verify | Role-based admin exists. | Anish |
| 22 | Analytics / reporting | Verify | Needs GA/Search Console confirmation. | Angel |

## Decisions needed from Angel
1. Item 13 — city limits only, or businesses serving Pearland?
2. Item 08 — confirm the four listing packages and prices in migration 0038 are final.
3. Item 12 — should Basic-plan owners see only a preview of enquiries (the checklist), or keep full access to
   their own leads (current, deliberate behaviour)? Implemented behaviour for 11 assumes owners keep their own list.
4. Item 14 — is a held-for-review queue for suspicious contact messages wanted?

## How it was verified
- MariaDB 10.11 test database with **stub** `listings`, `listing_categories`, `user`, `plans`, `enquiries` tables;
  the real controller and view were rendered from the CLI (`php index.php user all_listing`) with `?q=`,
  `?sort=`, `?page=` and category variations, and the real models were called for the enquiry checks.
- Migration 0039 was run twice from the per-file version and twice from the phpMyAdmin bundle version.

## Not done / not claimed
- No browser, Helcim or live-schema test; no screenshots or recordings exist yet.
- Items 04–10, 13, 15, 16, 19, 21, 22 are not fixed here (no confirmed defect found, or they need a decision
  or staging/browser testing).
- The edit-form overlay (item 03) was only syntax-checked.
