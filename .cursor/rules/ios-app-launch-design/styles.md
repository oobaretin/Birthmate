# Visual styles (pick ONE main style per app)

Choosing: ask what the app does and who uses it, recommend 2 styles with a one-line reason each, then wait for the pick. Mixing styles is the fastest way to look messy. Avoid Neumorphism for anything interactive, since its low contrast usually fails accessibility.

| Style | Look | Good fit | Watch out |
|---|---|---|---|
| Duotone | Two-color imagery and UI | Editorial, music, wellness | Needs strong contrast pair |
| Glassmorphism | Frosted translucent panels over color | Weather, finance, media | Legibility over busy backgrounds |
| Neubrutalism | Thick borders, hard shadows, loud flat color | Creator tools, youth, indie | Can feel harsh for calm apps |
| Dimensional icons | Icons with depth and soft light | Utilities, productivity | Keep one lighting direction |
| Cinematic photo | Full-bleed photography, big type | Travel, food, fitness | Needs real, high-quality photos |
| Flat illustration | Simple vector scenes and characters | Onboarding, education, family | Needs a consistent illustrator style |
| Neumorphism | Soft extruded surfaces, same-color shadows | Rarely; small controls | Low contrast, accessibility risk |
| Cyberpunk | Neon, dark, glitchy | Gaming, crypto, tech | Tiring for long use |
| Pixel art | Retro pixel sprites and fonts | Games, nostalgia | Niche appeal |
| Neo-Swiss | Grid, big type, restrained color | Tools, news, finance | Can feel cold without a hero |
| 3D tactile | Chunky, pressable, physical buttons | Games, kids, habit apps | Heavy on assets |
| Material Expressive | Bold shapes, color, motion (Android-leaning) | Android-first apps | Feels off on iOS |
| Gradient glow | Dark base with soft glowing color | Meditation, sleep, AI, music | Glow overuse looks generic |
| Claymorphism | Soft puffy 3D shapes | Kids, wellness, habit apps | Needs consistent lighting |
| Kawaii | Cute round characters, pastel | Kids, pets, lifestyle | Not for serious tools |
| Ink illustration | Hand-drawn line art on paper tones | Journals, reading, mindfulness | Needs custom art |
| Bento grid | Modular rounded tiles | Dashboards, many content types | Too many boxes (see not-vibecoded.md) |
| Monochrome minimal | One color plus neutrals, lots of space | Finance, productivity, utilities | Needs a strong hero element |
| Liquid Glass | iOS 26 system glass materials | Any native iOS 26+ app | Use system APIs, don't fake it |
| Playful cartoon | Mascot, bright color, friendly copy | Streak and habit apps, education | Mascot must be well drawn |

## Applying a style

- Define the style as tokens: palette (with the job of each color), type scale, corner radii, shadow/material, icon set, motion curve.
- Reuse the app icon's shape or motif inside the UI.
- Write the chosen style and tokens into the project's rules so every later prompt follows it.