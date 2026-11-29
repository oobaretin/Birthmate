# Birthmate UX polish (steps 0–7)

Tracks the interaction polish pass. See [DESIGN_PATTERNS.md](DESIGN_PATTERNS.md) for product IA.

**Status:** Steps **0–7 complete** (2026-11-29). App Store assets refreshed — see [AppStoreScreenshots/README.md](AppStoreScreenshots/README.md).

## Transition strategy (iOS 17+ ship target)

| Flow | Approach |
|------|----------|
| Today hero → person detail | Standard push (photo/name morph disabled — layout overlap on iOS 17) |
| Today featured event → detail | **`matchedGeometryEffect`** on card + year (iOS 17) |
| Same, when iOS 18+ only build slice | Optional `navigationTransition(.zoom)` behind `if #available(iOS 18, *)` |
| Onboarding / symbols | `contentTransition(.symbolEffect)` (step 3) |
| Sheets (reminder, welcome) | Keep system sheet; no hero morph |

**Recommendation:** Ship on **iOS 17** with matched geometry; add zoom on 18+ later without raising deployment target.

## Step status

| Step | Focus | Status |
|------|--------|--------|
| 0 | Design tokens (`BirthmateSpacing`, `BirthmateMotion`, `BirthmateFeedback`) | ✅ Done |
| 1 | Doherty + a11y baseline | ✅ Done |
| 2 | Success feedback (favorite, shuffle, share) | ✅ Done |
| 3 | Symbol transitions | ✅ Done |
| 4 | Onboarding staged reveal | ✅ Done |
| 5 | Hero → detail transition | ✅ Done |
| 6 | Birthmates header disclosure | ✅ Done |
| 7 | Docs + **fresh App Store screenshots** (02–06, incl. 04) | ✅ Done |

## Token usage

```swift
BirthmateSpacing.screen
BirthmateMotion.quickSpring
view.birthmateAnimation(BirthmateMotion.standardSpring, value: id)
view.birthmateSuccessPulse(trigger: id)
BirthmateHaptics.success()
view.birthmateSymbolReplace()
view.birthmateSymbolBounce(value: id)
view.birthmateSymbolShuffleCue(value: shuffleCue)
view.birthmateStagedStep(stepIndex, activeStep: revealStep)
BirthmateStagedReveal.run(totalSteps:…, reduceMotion:…, step: $revealStep, task: $revealTask)
view.birthmateMatchedHero(id: TodayHeroMatchID.personPhoto(item.id), in: namespace, isSource: true, reduceMotion: reduceMotion)
BirthmatesHeaderDisclosure — filter always visible; stats / random / updated tuck behind disclosure
```

Respect **Reduce Motion** — use `BirthmateMotion.spring(_:reduceMotion:)` or view modifiers above.