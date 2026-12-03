## PHMN 3.2.2

Recovery and Stress each explain themselves, Anya's Strain aim reads right, and Home and the widgets agree on steps and calories.

### New / Enhancement
- **Why this score.** Recovery's info button opens a window with how the score sits against your last 30 days and what moved it, each signal with the points it took or gave beside its baseline. It no longer repeats the day's readiness, which could contradict a red score.
- **Stress page.** Redrawn with a banded half-circle gauge and a fading marker, and its info button opens a page of its own that explains the reading.

### Bug Fixing
- **Anya's Strain aim.** The aim on her Home card was converted from the 0 to 21 axis twice, so 14 to 18 read as 2.9 to 3.8, on screen and in what she was told.
- **Steps and calories on widgets.** The widgets and Home now read steps (the higher of the strap and Apple Health) and calories (stored figure, then Apple Health, then the estimate) the same way, so a sync no longer moves one and leaves the other.
- **Home calories.** A day with no reading shows a dash, as Nutrition does, instead of the last day that had one.
- **Gym program page.** The top bar no longer draws over the content when you scroll.
- **Meal photos.** A remark such as "not shown in the photo" is no longer kept as the portion.
- **Body age.** My Dashboard says Body age, not Fitness Age.

### Install
`PHMN-v3.2.2-ios-unsigned.ipa` is **unsigned** and has no Apple Watch app. Sign it with a sideloader (AltStore or SideStore), or yourself: see [docs/SIGNING.md](https://github.com/aansun/PHMNoop/blob/phm/docs/SIGNING.md).
With a free Apple ID, HealthKit is not available to a sideloaded build.

Everything the app shows is an estimate, not medical advice. PHMN is a fork of NOOP and independent of every brand it works with.
