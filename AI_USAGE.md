# AI Usage Notes

> ⚠️ **Candidate: edit this file before submitting so it reflects what *you* actually did.** The reviewers will ask you about it.

**Tools/models:** Claude (this codebase was first generated in a Claude chat session from the challenge PDF, the reference repo `Imen-ks/eCommerce`, and the prompt below). Google Antigravity was *not* used to generate this draft – if you use it to review/extend, record that here.
**Agent instructions file:** [`AGENTS.md`](AGENTS.md) (read by Antigravity and most agents) – committed.

## Prompt that shaped the solution
> Build the catalogue from the challenge doc as an iOS SwiftUI app styled like Imen-ks/eCommerce, minimal code, with HLD/LLD, using fakestoreapi.com through our own backend.

Key design moments: (1) putting Fake Store behind a `ProductProvider` interface, (2) routing all data through a Node backend, (3) replacing per-screen view-models with a generic `Loader<T>`, (4) Mailpit instead of a paid email service.

## Where the AI could be wrong (check these – I could not run them all)
- Backend: first file-generation pass silently failed (missing directories); caught because `tsc` reported missing modules, then fixed and 12 tests passed.
- iOS code was **not compiled** by the AI. Review points: `@Bindable` local inside `@ViewBuilder` (Enquiry.swift), `AsyncContent` memberwise init with `@ViewBuilder`, XcodeGen `info.properties` + ATS local-networking key.
- Fake Store specifics to confirm live: empty body for unknown ids (handled), `jewelery` spelling, category names containing spaces/apostrophes (URL-encoded).

## Time spent (fill in honestly)
Planning __ · Building __ · Testing __ · Reviewing __ · Total __
