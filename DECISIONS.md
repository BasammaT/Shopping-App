# Decisions & Assumptions

## Assumptions
1. **"Top rated" on Home** = products the owner *chooses*. Implemented as `FEATURED_PRODUCT_IDS` (env). If unset, falls back to the 5 highest-rated – so the demo works with zero config.
2. **"Top rated" in a category** = the top 2 by rating (`TOP_RATED_PER_CATEGORY`); the rest are "additional products". Fake Store categories only hold 4–6 items.
3. **Search** is a case-insensitive substring match on title, description and category, run on submit (keyboard Search key), not as-you-type. Fake Store has no search endpoint, so the backend filters (the provider interface lets a real DB take this over).
4. **Enquiry** fields: name, email (required), phone (optional), message (required). No account, no CAPTCHA. "Sales inbox" = `SALES_EMAIL`; Reply-To is the customer.
5. Currency USD (Fake Store prices are unlabelled); iOS 15+; iPhone, portrait. UIKit is built programmatically (no storyboards) so diffs and merges stay readable.
6. Product **images** are loaded by the app directly from the URLs the backend returns. Product *data* never bypasses the backend, but image bytes do (see next steps).

## Cut / simplified
- **No auth, cart, favourites, payments, order history** from the reference app: not in the acceptance criteria, and Firebase/Stripe would need accounts (constraint 6). I reused its look (2-column card grid, tabs) and **Repository pattern** only.
- No pagination (20 products total) · no offline cache on iOS · no snapshot/UI tests · no rate-limiting on `/enquiries` · light theme only, no custom branding (designs pending).
- Image cache is in-memory only (`NSCache`). No coordinators – plain navigation-controller pushes are enough for 4 screens.
- Could not verify the Swift code compiles in the authoring environment (no Xcode); backend was typechecked and tested. **Build the iOS target first when reviewing.**

## How the design grows
- New data source → implement `ProductProvider`, change one line in `server.ts`.
- New email provider → implement `Mailer`.
- New look → edit `Theme.swift` / `ProductCard`; no logic is entangled with styling.
- New client (Android/web) → reuses the REST contract; the backend owns all business rules (featured, top-rated, search).
- Backend is stateless/containerised → ECS Fargate / App Runner, SES for mail.

## Next, with another day
1. Rate-limit + honeypot on enquiries; persist enquiries (DynamoDB/Postgres) so none are lost if SMTP is down (outbox).
2. Image proxy/CDN so the client talks to one host only; ATS-compliant HTTPS endpoint for non-local envs.
3. Pagination + server-side search index; contract tests (OpenAPI) shared by iOS and backend.
4. iOS: snapshot + UI tests, disk image cache, accessibility audit (VoiceOver labels; Dynamic Type already used for fonts), localisation, coordinators if flows grow.
5. CI (lint, test, build) and Terraform/CDK for AWS.
