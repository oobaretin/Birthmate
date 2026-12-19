# App Store headline frames (Figma / Sketch)

Use **one design file** on top of raw BNW Dev captures (`1179×2556`). Same background gradient across all frames; coral accent (`BirthmateTheme.accent` / `#E8654A`) only on emphasized words.

| File | Headline (top, thumbnail-readable) | Accent words |
|------|-----------------------------------|--------------|
| `03-today.png` | Who shares your birthday? | birthday |
| `04-birthmates.png` | Hundreds born on your day | your day |
| `05-history.png` | Your day in history | Your day |
| `08-share.png` | Share your birthmate | birthmate |
| `02-onboarding.png` | No year required — just your day | your day |
| `06-settings.png` | Daily reminder, your rules | (optional coral on “Daily”) |

## Background

- Soft vertical gradient: cream → system grouped gray (`BirthmateTheme.cream` to ~`#F2F2F7`).
- Carry the gradient across frames so App Store swipes feel continuous.

## Phone placement

- Slight tilt (−4° to −8°) on slots 3–5; overlap frames 2–3 slightly in the carousel mockup only.
- Keep device safe margins; headline never overlaps status bar or home indicator.

## Checklist

1. Export @3x PNG at **1179×2556** per frame after compositing.
2. Shrink to thumbnail width and re-read headlines.
3. Upload to App Store Connect **6.1" Display** set.