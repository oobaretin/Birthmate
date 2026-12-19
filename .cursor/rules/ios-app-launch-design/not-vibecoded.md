# Make it not look vibecoded

AI-generated UI looks generic because of default choices: many equal boxes, rainbow accent colors, filler text, decoration everywhere. Fix it with these six moves.

1. **One palette: every color gets a job.** Background, surface, text, one brand color (only where you want eyes), semantic colors (success, warning, error). If a color has no job, delete it.
2. **One big hero per screen.** The main number, image, or action is much larger than everything else. Make the main number the hero.
3. **Fewer boxes.** Replace cards-in-cards with spacing and grouping. Use a container only when it groups related items.
4. **Cut the filler.** Remove filler badges, redundant labels, generic headlines, and anything that is only decoration. Make headlines specific.
5. **Details carry data.** Small touches (dots, tick marks, ring segments, sparklines) should encode real information, not just look nice.
6. **Atmosphere and consistency.** A subtle background treatment (gradient, grain, or glow) used the same way on every screen, with the same spacing scale, radii, and icon weight.

## Branding moves

- Name and logo at the top of the main screen.
- Reuse the logo's shape in the UI (a progress ring, a card corner, a mask).
- Frosted glass with the logo behind it for hero cards.

## Typography and craft

- Use system text styles. Tight leading on headlines, relaxed on body.
- Tabular/monospaced digits for anything that changes (timers, counts, streaks).
- Inner corner radius = outer radius minus padding.
- Align by eye (optical centering), not only by pixels.
- Wrap headlines cleanly with no widows.
- One consistent icon set and weight (SF Symbols).

## Audit procedure

1. List each screen. For each, name the hero and the primary action. If you cannot, that screen needs work.
2. Count colors and boxes. Cut to one accent and the fewest containers.
3. Check contrast (WCAG AA), tap targets (44pt), and Dynamic Type.
4. Report fixes ordered by impact, one screen at a time.