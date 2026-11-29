# App Store screenshots

Capture on **BNW Dev** (`E8412BD4-50D3-4D27-9E4E-D423021C0F49`) or another 6.7" simulator (`SIM_ID=…` to override).

## Full automated set

```bash
./scripts/capture-all-screenshots.sh
```

Uses July 29 by default (`SCREENSHOT_MONTH` / `SCREENSHOT_DAY`). Today waits longer for Wikipedia heroes (`SCREENSHOT_TODAY_LOAD_WAIT`, default 50s).

Produces:

| File | Screen |
|------|--------|
| `02-onboarding.png` | Date picker with live preview |
| `03-today.png` | Today tab |
| `04-birthmates.png` | Birthmates tab |
| `05-history.png` | On This Day tab |
| `06-settings.png` | Settings |

Optional env vars: `SCREENSHOT_MONTH`, `SCREENSHOT_DAY`, `SCREENSHOT_LOAD_WAIT` (default 35s), `SCREENSHOT_TODAY_LOAD_WAIT` (default 50s).

**Last full capture:** 2026-11-29 on BNW Dev after UX polish steps 0–7.

## Single capture

```bash
./scripts/capture-app-store-screenshots.sh   # current Simulator screen
./scripts/verify-fresh-install.sh            # build + fresh install smoke test
./scripts/test-deep-link.sh 7 29              # open birthmate://day?month=7&day=29
```

Apple requires 6.7" and other sizes for App Store Connect — export at required dimensions before submit.
