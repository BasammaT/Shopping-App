# Decisions & Assumptions

## Assumptions
1. **"Top rated" on Home** = products the owner *chooses*. Implemented as `FEATURED_PRODUCT_IDS` (env). If unset, falls back to the 5 highest-rated – so the demo works with zero config.
2. **"Top rated" in a category** = the top 2 by rating (`TOP_RATED_PER_CATEGORY`); the rest are "additional products". Fake Store categories only hold 4–6 items.
3. **Search** is a case-insensitive substring match on title, description and category, run on submit (keyboard Search key), not as-you-type. Fake Store has no search endpoint, so the backend filters (the provider interface lets a real DB take this over).
4. **Enquiry** fields: name, email (required), phone (optional), message (required). No account, no CAPTCHA. "Sales inbox" = `SALES_EMAIL`; Reply-To is the customer.
5. Currency USD (Fake Store prices are unlabelled); iOS 17+; portrait iPhone.
6. Product **images** are loaded by the app directly from the URLs the backend returns. Product *data* never bypasses the backend, but image bytes do (see next steps).

## Cut / simplified
- No pagination (20 products total) · no offline cache on iOS · no snapshot/UI tests · no rate-limiting on `/enquiries` · light theme only, no custom branding (designs pending).


## How the design grows
- New look → edit `Theme.swift` / `ProductCard`; no logic is entangled with styling.
- New client (Android/web) → reuses the REST contract; the backend owns all business rules (featured, top-rated, search).

