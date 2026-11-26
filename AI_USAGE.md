# AI Usage Notes

**Tools/models:** Claude (this codebase was first generated in a Claude chat session from the challenge PDF). Google Antigravity was used to For some Modificatio s
**Agent instructions file:** [`AGENTS.md`](AGENTS.md) (read by Antigravity and most agents) – committed.

## Prompt that shaped the solution
> Build the catalogue from the challenge doc as an iOS app (using UIKit) , minimal code, using fakestoreapi.com.

Key design moments: (1) putting Fake Store behind a `ProductProvider` interface, (2) routing all data through a Node backend, (3) one reusable `ProductListViewController` for Home/Category/Search instead of three screens, (4) Mailpit instead of a paid email service.

## Where the AI could be wrong (check these – I could not run them all)
- iOS code was **not compiled** by the AI. Review points: Auto Layout constraints in `ProductCell` / detail / enquiry screens (watch for ambiguous-layout warnings), `view.keyboardLayoutGuide` (iOS 15+), the estimated-height compositional layout, XcodeGen `info.properties` + ATS local-networking key.
- Fake Store specifics to confirm live: empty body for unknown ids (handled), `jewelery` spelling, category names containing spaces/apostrophes (URL-encoded).
- i have compiled by Xcode and run the app and it is working as expected. except for mail sending functionality. 

## Time spent 
Planning - 1hour · Building - 2hours · Testing - 1hour · Reviewing - 2hours · Total - 6hours
