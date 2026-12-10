# Stih

Poems slip away when we stop saying them. Stih keeps them.

<p>
  <img src="docs/today.png" width="250" alt="Today: the poem of the day and your shelf">
  <img src="docs/reading.png" width="250" alt="Reading a poem with its first words hidden">
  <img src="docs/review.png" width="250" alt="Reviewing a poem: knew it, almost, forgot">
</p>

Each day one of your poems comes back with the words that matter missing, like the first word of a
stanza. Say it aloud, then check: knew it, almost, or forgot. A spaced-repetition schedule decides
when each poem returns. A calm reading screen lights the poem line by line, and one gentle reminder a day
arrives at the time you choose. No account, no ads; your poems stay on your phone.

[Download on the App Store](https://apps.apple.com/us/app/stih-poems-by-heart/id6741058540)

## How it's built

- **SwiftUI + The Composable Architecture**, one feature per folder: Today, Revisit, Studio, Onboarding, Settings.
- **Scheduling is plain value types**: `Progress` grades each review, `DailyQueue` picks today's poems (fading ones first), and a `Day` type keeps calendar maths out of the views. All of it is unit-tested without a UI.
- **Swift Testing** across 14 suites, from the scheduling models to every feature reducer; day changes and notifications sit behind injected services.
- **fastlane** for metadata, builds and App Store delivery.

Designed, built and shipped solo.
