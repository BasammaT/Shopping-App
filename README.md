# Product Catalogue – iOS (SwiftUI) + Node/TypeScript backend

Browse featured/category products, search, view details and send an enquiry that lands in the sales inbox.

| Layer | Choice | Why |
|---|---|---|
| Client | iOS, Swift + SwiftUI (iOS 17) | Requested; `@Observable` keeps state code minimal |
| Backend | Node.js + TypeScript (Express 5, zod) | Typed end-to-end validation, tiny surface, AWS-friendly container |
| Data source | Fake Store API, **only reachable from the backend** | Behind a `ProductProvider` interface so it can be swapped |
| Email | SMTP via nodemailer → **Mailpit** locally | Free, no account; SES SMTP works in production by config only |

## Run it (≈5 min)

**Prereqs:** Docker, Xcode 15+, `brew install xcodegen`.

```bash
# 1. Backend + local sales inbox
cp .env.example .env
docker compose up --build        # API: http://localhost:3000   Sales inbox: http://localhost:8025

# 2. iOS app
cd ios && xcodegen && open ShopApp.xcodeproj   # pick an iPhone simulator, press Run
```

The simulator reaches the backend at `http://localhost:3000` (set via `API_BASE_URL` in `ios/project.yml`).
Submit an enquiry in the app, then open http://localhost:8025 to see the email.

## Tests
```bash
cd backend && npm install && npm test          # API + service tests (12)
# iOS: Cmd+U in Xcode, or
xcodebuild test -scheme ShopApp -destination 'platform=iOS Simulator,name=iPhone 15'
```

## Docs
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) – high-level and low-level design
- [DECISIONS.md](DECISIONS.md) – assumptions, cuts, growth path, next steps
- [AI_USAGE.md](AI_USAGE.md) – AI tooling notes and time spent
