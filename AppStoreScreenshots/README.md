# App Store screenshots

All automated captures use **BNW Dev** only:

- **Simulator:** BNW Dev (`E8412BD4-50D3-4D27-9E4E-D423021C0F49`)
- **Device type:** iPhone 16 (6.1" class), iOS 18
- **Output size:** **1179×2556** PNG (portrait)

Boot **BNW Dev** in Simulator before running scripts. Override with `SIM_ID=…` only if you intentionally use a different simulator.

## Full automated set

```bash
./scripts/capture-all-screenshots.sh
```

Uses July 29 by default (`SCREENSHOT_MONTH` / `SCREENSHOT_DAY`). Today waits longer for Wikipedia heroes (`SCREENSHOT_TODAY_LOAD_WAIT`, default 50s).

Produces:

| File | Screen |
|------|--------|
| `02-onboarding.png` | Date picker with live preview |
| `03-today.png` | Today tab (regenerate) |
| `04-birthmates.png` | Birthmates tab (regenerate) |
| `05-history.png` | On This Day tab (regenerate) |
| `06-settings.png` | Settings (regenerate) |
| `07-welcome.png` | Welcome tips sheet (optional regenerate) |
| `08-share.png` | Person detail with share affordance |

Optional env vars: `SCREENSHOT_MONTH`, `SCREENSHOT_DAY`, `SCREENSHOT_LOAD_WAIT` (default 35s), `SCREENSHOT_TODAY_LOAD_WAIT` (default 50s).

**Last full capture:** refresh with `./scripts/capture-all-screenshots.sh` after UI changes. Retake **02–06** for listing quality when ready; **07-welcome** optional.

## App Store Connect sizing

Upload BNW Dev PNGs to the **6.1" Display** screenshot set. If Connect also requires **6.7"** (1290×2796), capture once on a 6.7" simulator you add later, or accept Connect’s device mapping for your primary set.

Designed headlines: [HEADLINE_FRAMES.md](HEADLINE_FRAMES.md). App preview script: [APP_PREVIEW.md](APP_PREVIEW.md).

## Single capture

```bash
./scripts/capture-app-store-screenshots.sh   # current Simulator screen
./scripts/verify-fresh-install.sh            # build + fresh install smoke test
./scripts/test-deep-link.sh 7 29              # open birthmate://day?month=7&day=29
```