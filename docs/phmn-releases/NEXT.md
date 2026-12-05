## PHMN 3.2.3

A walk keeps its route when iOS closes the app, and the workout screen no longer draws while the app is in the background.

### Bug Fixing
- **Routes survive an app kill.** A distance session restored after iOS closed the app (a phone call over a backgrounded workout is enough) counted from zero. It now keeps its GPS route and climb, saved as fixes arrive, and the first fix after the gap joins the last saved point, so that stretch counts as a straight line.
- **Heart disc and zone ring.** They keep drawing only while the app is in front, and at 30 frames a second. A call over a backgrounded workout used to keep the screen drawing at full load until iOS ended the app.

### Install
`PHMN-v3.2.3-ios-unsigned.ipa` is **unsigned** and has no Apple Watch app. Sign it with a sideloader (AltStore or SideStore), or yourself: see [docs/SIGNING.md](https://github.com/aansun/PHMNoop/blob/phm/docs/SIGNING.md).
With a free Apple ID, HealthKit is not available to a sideloaded build.

Everything the app shows is an estimate, not medical advice. PHMN is a fork of NOOP and independent of every brand it works with.
