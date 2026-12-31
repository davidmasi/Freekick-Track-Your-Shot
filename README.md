# Freekick: Track Your Shot

An iPhone app that measures your soccer shots with nothing but the phone's camera. Set the phone down facing a goal, take your shots, and Freekick tracks each ball from boot to net — reporting its speed, its angle, and what kind of strike it was.

**[davidmasi.com/freekick](https://davidmasi.com/freekick)** · [Privacy Policy](https://davidmasi.com/freekick/privacy) · [Download on the App Store](https://apps.apple.com/us/app/freekick-track-your-shot/id6740216651)

---

## What it does

- **Shot speed** — exit velocity in real time, in MPH or KPH.
- **Shot type** — each strike is classified as **Power** (laces), **Finesse** (instep), or **Trivela** (outside of the foot), with the criteria it met shown on screen.
- **Scoring** — up to 8 shots a session, scored 0–15 by technique; missed shots are capped.
- **Session summary** — every shot's trajectory drawn over the goal, plus averages and a total score. Double-tap to end a session early.
- **Recordings** — sessions are saved on-device and can be replayed and re-analyzed later.
- **Video upload** — analyze footage you've already filmed instead of shooting live.
- **Extra Stats** (optional) — shot angle, time to goal, and estimated distance to goal.

Everything runs on-device. No account, no server, no video leaves the phone.

## How it works

The core problem is getting real-world measurements out of a single, uncalibrated phone camera. Freekick uses the goal as a ruler: a regulation goal is **7.32 m** wide everywhere in the world.

1. **Find the goal.** A custom Core ML object detector locates the goal during setup, and its width in pixels sets a pixel-to-metre scale.
2. **Track the ball.** Vision's trajectory detection (`VNDetectTrajectoriesRequest`) follows the ball through the frame.
3. **Correct for depth.** The ball is struck closer to the camera than the goal, so the scale is adjusted using the player's apparent height relative to the goal (`VNDetectHumanBodyPoseRequest`). The tracked path in pixels becomes a speed.
4. **Classify the strike.** Body-pose data around the moment of contact feeds a Create ML action classifier, combined with rules on exit speed, ball dip, and body position, to decide Power, Finesse, or Trivela.
5. **Estimate distance.** The camera's real field of view (from `AVCaptureDevice`) gives a focal length; similar triangles give camera-to-goal and player-to-goal distance.

## Tech

Swift · UIKit · AVFoundation · Vision · Core ML / Create ML · GameplayKit (session state machine) · iOS 16+, iPhone only

| File | Role |
|---|---|
| `SetupViewController.swift` | Scene stability check, goal detection, pixel-to-metre scale |
| `GameViewController.swift` | Ball tracking, player pose, speed and distance math, live overlays |
| `Common.swift` | Shot classification and scoring rules, constants, settings |
| `CameraViewController.swift` | Capture session, video file playback, session recording |
| `GameManager.swift` | Shared session state and the game's state machine |
| `SummaryViewController.swift` | End-of-session results |
| `HomeViewController.swift` | Home screen, settings, recent recordings |

## Building

Open `Freekick.xcodeproj` in Xcode 26 or later and run the **ActionAndVision** scheme on a physical iPhone (the camera features need a real device).

## Credits

Freekick started from Apple's [Action & Vision](https://developer.apple.com/documentation/vision/building-a-feature-rich-app-for-sports-analysis) sample code (WWDC 2020). The sample's license is in [`LICENSE/`](LICENSE/LICENSE.txt).

## Contact

Feedback and goal-detection issues: **freekickapp@icloud.com**
