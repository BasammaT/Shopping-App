# Product Catalogue – iOS (Swift + UIKit)

Browse featured/category products, search, view details and send an enquiry that lands in the sales inbox.

| Layer | Choice | Why |
|---|---|---|
| Client | iOS, Swift + UIKit, programmatic (iOS 15+) | Requested; diffable data source + compositional layout keep it small |
| Data source | Fake Store API, **only reachable from the backend** |

## Run it (≈5 min)

**Prereqs:** Xcode 15+, `brew install xcodegen`.

# 1. iOS app
cd ios && xcodegen && open ShopApp.xcodeproj   # pick an iPhone simulator, press Run
```

The simulator reaches the backend at `https://fakestoreapi.com/` (set via `API_BASE_URL` in `ios/project.yml`).
Submit an enquiry in the app, then open https://fakestoreapi.com/ to see the email.


# iOS: Cmd+U in Xcode, or
xcodebuild test -scheme ShopApp -destination 'platform=iOS Simulator,name=iPhone 15'

## Docs
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) – high-level and low-level design
- [DECISIONS.md](DECISIONS.md) – assumptions, cuts, growth path, next steps
- [AI_USAGE.md](AI_USAGE.md) – AI tooling notes and time spent
