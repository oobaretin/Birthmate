# App Store screenshots that look designed

Check App Store Connect for the currently required device sizes (the largest iPhone size is the main one). Make screenshots in one design tool file so every frame shares the same system.

**Birthmate:** Capture raw frames on **BNW Dev** (1179×2556); see `AppStoreScreenshots/README.md`. Add designed headlines/backgrounds in Figma or similar if you follow the steps below.

## The 9 steps

1. **One background** in brand colors that flows across every screenshot, so swiping feels like one continuous canvas.
2. **Slot 1: the app in one sentence.** What it is and who it is for.
3. **Slot 2: the main function.** The thing people open it for.
4. **Slot 3: the viral or signature feature.** The thing they will tell someone about.
5. **The rest: what competitors don't have.** Use real differences (check competitor listings first).
6. **Phones at different angles.** Slight rotation and overlap, not all identical and centered.
7. **One sentence per screenshot.** Large, short, benefit-first headline. No paragraphs.
8. **Widgets and UI pieces that pop off the screen.** Pull one key element out of the phone and enlarge it.
9. **Decorations for personality.** A few shapes, stickers, or illustrations that match the app's style, but only a few (see not-vibecoded.md).

## Layout rules

- Headline at the top, readable at thumbnail size (the first three screenshots are what most people see).
- One brand color for emphasis words, the rest neutral.
- Use real app screens with realistic data, never lorem ipsum or empty states.
- Keep safe margins and make sure text never overlaps the key UI.
- Same font, same headline position, same corner radius on all frames.
- Localize headlines if the app is localized.

## Process

1. List features: main function, signature feature, and what competitors lack (verify against their listings).
2. Pick 5-8 screenshots and write one sentence for each.
3. Choose the background, palette, and font from the app's style tokens.
4. Generate frames, then check them shrunk to thumbnail size.
5. Reuse the same frames in the app preview video and website.

## Prompt template for an image or design tool

"App Store screenshot, [device size]. Background: [brand gradient]. Headline at top: '[one sentence]'. Show the [screen name] screen of the app with [realistic data]. Phone tilted [angle] degrees, a [widget/element] floating out of the screen. Style: [chosen style]. Brand color [hex] only on [accent words]. No lorem ipsum, no extra text."