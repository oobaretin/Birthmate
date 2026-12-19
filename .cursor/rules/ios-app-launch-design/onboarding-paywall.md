# Onboarding and paywall

Treat every tactic here as a hypothesis to A/B test. The "doubles conversions" claims in popular videos are unverified. Apply the guardrails in `ios-app-launch-design.mdc` first.

## Recommended flow (6 steps)

1. **Calibration:** ask their goal, then why they want it. Open with a tappable (binary or multiple-choice) question, not a typed one.
2. **Plan creation:** build a personalized plan from their answers (show it being built briefly, only if the work is real).
3. **Commitment:** have them confirm the goal and turn on notifications. Explain why notifications help before the system prompt.
4. **Social proof:** real testimonials or real numbers only. If there are none yet, skip this step.
5. **What changes if they start:** show the outcome they get. Use gain framing by default (see guardrails on loss framing).
6. **Paywall:** now the value is clear.

Per-screen rules: one question per slide, show the outcome not the features, let them pick a theme early if it is cheap to build, make sign-in optional or ask after value is shown.

## Length

Popular advice says long onboarding (15-20+ slides) converts better for subscription apps. This is not universal. Short flows win for utility and urgent-use apps. Rule: every screen must either collect something that personalizes the app or increase commitment. Test short vs long before committing.

## Psychology principles, mapped to a screen

| Principle | Use it for | Honest version |
|---|---|---|
| Goal gradient | Progress bar that speeds near the end | Real progress, not a fake fill |
| Zeigarnik | Show an unfinished plan or setup | "Your plan is 80% ready" only if true |
| IKEA effect | Let them customize (name, goals, theme) | Real choices that change the app |
| Hick's law | Few options per screen | Max 3-4 choices |
| Progressive overload | Start easy, raise the bar later | Small first win |
| Mirror neurons | Show people like them succeeding | Real users, with permission |
| Default effect | Preselect the best option | Never preselect something that hides cost |
| Curiosity gap | Tease the result before revealing | Reveal it, don't bait and switch |
| Labor illusion | "Building your plan..." animation | Only if real computation happens; keep it short |
| Sunk cost | Remind them of what they entered | "Your plan is saved" yes, guilt no |

## Paywall designs to A/B test (instead of a feature list)

1. **Goal-focused:** show the user's goal in their own words from onboarding.
2. **Discount:** use for exit offers or sales, not as the default.
3. **Testimonial:** one clean, real quote.
4. **Trial timeline:** three steps, such as "Today: full access", "Day N: reminder before you are charged", "Day N+1: first charge". Takes the fear out of trials and is the most honest option.
5. **Note from the team:** a short, honest message from a small team explaining why the app is paid.

## Paywall checklist

- Price, billing period, trial length, and first charge date visible without scrolling.
- Restore Purchases, Terms, Privacy links.
- Easy to close.
- Reminder notification before the trial ends (if offered).
- Matches the app's visual style and uses the brand color for the single primary button.