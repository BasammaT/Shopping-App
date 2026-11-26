# Agent instructions
- Architecture: iOS Views → Repository protocols → APIClient → Node backend → `ProductProvider` → data source. Never call fakestoreapi.com from the iOS app.
- Keep code minimal; prefer extending seams (`ProductProvider`, `Mailer`, `Theme`) over adding layers.
- Backend: TypeScript strict, validate all input with zod, errors as `{error:{message}}`, add a test for every route change (`cd backend && npm test`).
- iOS: SwiftUI + `@Observable`, iOS 17, no third-party deps; styling only in `UI/Theme.swift`.
- Never commit secrets; add new config to `.env.example`.
- Update `docs/ARCHITECTURE.md` and `DECISIONS.md` when behaviour or assumptions change.
