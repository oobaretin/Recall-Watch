# Agent instructions (Recall Watch)

## SwiftUI / iOS

Use **[SwiftUI Pro](.agents/skills/swiftui-pro/SKILL.md)** (Paul Hudson, MIT) when working on:

- `ios/**/*.swift`
- `RecallWatchCore/**/*.swift`

Read `SKILL.md` first, then pull in relevant files under `.agents/skills/swiftui-pro/references/` as needed.

**Project-specific:** minimum deployment **iOS 18.0**; user-facing copy via `Localization/L10n.swift` + `Localizable.xcstrings`. Prefer SwiftUI over UIKit. Ask before adding third-party dependencies.

## Other areas

- Backend Worker: `backend/`
- Legal / audit context: `docs/legal/`, `.cursor/prompts/full-audit.md` when auditing