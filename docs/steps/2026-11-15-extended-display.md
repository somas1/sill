**The Mac on an iPhone's or iPad's external display: #301 merged in, and the plan for an extra Mac screen sized to the monitor (2026-11-15, branch `extended-display` in the fork somas1/sill, from main at aea3547).**

- **What John asked for**: with an iPhone or iPad plugged into a monitor, TV or display glasses, the monitor shows the
  Mac instead of mirroring the phone; sometimes the Mac as it is, sometimes an extra Mac screen the monitor's size.
- **Merged in**: Saffsanity/sill#301 (addhumal, with kolyan94's iOS 27 commits 359facf4, ace802b3, 28e0c540) at
  218c8434, then main at aea3547 (d7433f2): no conflicts; the five files of #301 only.
- **The plan**: `docs/extended-display-plan.md`. Part 1 is #301, waiting for a test on real hardware. Part 2 is a
  small version of upstream's Virtual Desktop (#352) with its keys, sized to the monitor from #301's viewport and an
  optional `Viewport.externalScale`; option B there, the default unless John chooses otherwise. Part 3 (standalone
  glasses) is parked.
- **Verified** (2026-11-16, John in his car): the iOS app built from this branch (Debug, for the Duo "Duopus",
  signed on John's team by command-line overrides only: `DEVELOPMENT_TEAM=227FKZG73J
  PRODUCT_BUNDLE_IDENTIFIER=com.somas1.sill -allowProvisioningUpdates`, the project untouched; Xcode 27.2 through
  `DEVELOPER_DIR`, since xcode-select names the Command Line Tools). The Duo on a car monitor, over Tailscale to the M2
  and the M6 (Sill.app 0.6.0 unchanged: #301 is iOS only): the picture on the monitor, the phone the trackpad, "fairly
  usable as is". The M2's Desktop filled the monitor; the M6's had bars at the sides, as expected: its Desktop is
  GLKVM's 2560 × 1600 (16:10) fitted to a wider monitor, and #301's viewport sizes only a window. Sessions away from
  home ran at Low · Retina, 4 Mbps.
- **John's main use**: the car, the Duo on the car's monitor, over Tailscale to the Macs at home. The Duo is then out of
  devicectl's reach, so the M6's Sill.log is the evidence (a picked window's virtual display line gives the monitor's
  size from the viewport).
- **Found and fixed (2026-11-16)**: the car monitor reports 1920 × 1080 points (Sill's virtual display was asked
  3840 × 3870, the square of 1920 ÷ 0.5 and a 30-point menu bar). macOS ran that display with no modes ("backing
  0×0 px") five times, so every picked window fell back to its own shape, bars on the monitor. `VirtualDisplaySize.
  maxSide` goes from 4096 to 2720 points (2720 × 2750 is the largest Sill.log shows at 2x); a 1080p monitor now gets
  2720 × 2720, with room for its 1920 × 1080 window at Aa's 1x. Checks: `capture-scale` 179 of 179, its 51 mutants
  caught (V9 now raises the ceiling back to 4096), `stage-release`, `repo-rules`, `swift build -c release`.
  Not installed or tried live yet: `make-app.sh --install` quits Sill.app, so it waits until no device is connected;
  then `--virtual-display-selftest` at sizes between 2720 and 3840 finds macOS's real limit and the cap is raised to it.
  Upstream (Saffsanity/sill main) has the same 4096 and no issue for it: one to offer back.
- **Untested**: a window filling the monitor once the fix is installed, an iPad, AirPlay, glasses.
- **The fork's iOS app is "Sill Extended" (2026-12-06)**: John wanted to tell the fork's build from the App Store's
  Sill on his phone. `Scripts/fork-ios.sh [--install DEVICE]` builds it with command-line overrides only (the project
  untouched): the name under the icon, the amber icon set `AppIconExtended` (design/AppIcon-Extended.svg, the icon's
  SVG with an amber background and title bar, rendered by Quick Look), John's team and `com.somas1.sill`; it checks
  the built app's name, identifier and icon. Built here; not installed, the Duo being out of devicectl's reach.
  Fork only, nothing to offer upstream. The Mac's Sill.app keeps its name and identifier (its keychain items and
  grants go by them).
- **`fork-ios.sh` stops on a failed build (2026-12-06)**: it judged the build by the app's folder, so after a build
  that failed, the app of an earlier build passed its checks and was installed. xcodebuild's own status decides now.
  `Tests/checks/fork-ios` (9 of 9; stand-ins for `xcodebuild` and `xcrun`, nothing built or installed) failed on that
  case first, then passed. `SILL_FORK_DERIVED` names the build folder, for the check.
- **Connect at Launch (2026-12-06; the fork's)**: John wants to plug the phone into a screen and land on the Mac with no
  taps; iOS cannot open an app when a display connects, so a Shortcuts automation (charger, Bluetooth keyboard, an NFC
  tag) opens Sill, and Sill must then connect by itself. It dialed no saved Mac at launch (only DEBUG's
  `-SillDialSaved`). Now the Settings panel's This iPhone group has Connect at Launch (`Sill.connectAtLaunch`, off unless
  turned on): `startRemote` hands the saved Mac used last (`SavedMacs.launchMac`: by `lastConnectedAt`, else its pairing;
  never one that removed this device or answers with another key) to the automatic reconnect, as though its session had
  just been lost (`connectAtLaunch`, `lostReconnect`): its network row, its Direct row, then its saved addresses, that
  reconnect's retries, and its 120 s end for remote dials. A tap on any row ends it. A verified kind 18 now marks the Mac
  used at home too, once a session (`SavedMacs.used`; before, only a remote session set `lastConnectedAt`). An external
  display already takes a live session's picture when it connects (#301's ExternalDisplay), so nothing changed there.
  After an independent review (no defect; four gaps): it goes again each time Sill comes forward from the background
  (`cameForward`; `SavedMacs.launchGoes`: never over a session, a dial under way or a pairing), since an automation
  mostly opens a Sill iOS had only suspended; once a client at launch (its screen appearing again is no launch); one
  client's alone, so an iPad's second window dials nothing; never in the DEBUG harness or beside `-SillConnect`.
  Checks: `remote-rules` 257 of 257 (eight new, written first and failing to compile before each rule), its eight new
  mutants caught; the iOS app builds for the simulator (Xcode 27.2). **Not run live**: John was streaming from the M6
  while this was written (the operational rule), and the agents' simulators are not made on this Mac; to try on a
  device: turn the switch on in a session's Settings, quit Sill, open it.
- 2026-12-06, later: **a launch's reconnect keeps dialing; the monitor's sizes are kept.** John found Connect at Launch
  working on the Duo ("works, well enough"), and made the Shortcuts automation; the monitor is still to try. Two follow-ups
  for the car. (1) A reconnect that Connect at Launch started (`Reconnect.fromLaunch`) never stops its remote dials by
  itself (`DiscoveryPolicy.remoteDialsStopped`): away from home the VPN or the cellular link can take longer than the
  120 s to come up, and "Stopped trying… Tap it" defeats an automation. From 120 s on it dials every 30 s
  (`launchRetry`, `remoteRetryDelay(afterFailures:lostAt:now:fromLaunch:)`) instead of every 10. A session lost later
  keeps the 120 s rule (its reconnect is not from a launch) until Sill comes forward again; a tap, a session, or the
  Mac's own answer (removed, another key, Remote Access off) ends it as before. The switch's footnote says "and keeps
  trying until it does". (2) `ExternalDisplay.connected` keeps what iOS reports for the monitor (points, scale, pixels,
  native scale; `ExternalDisplay.reading`, `Sill.lastMonitor`) and the Settings panel shows it under the version line,
  selectable, so the plan's part 1 step 3 (a 1080p and a 4K monitor) needs no device console. Checks: `remote-rules`
  265 of 265 (eight new, failing to compile first), the seven new or changed mutants caught; the fork's app builds for
  a device. **Not run live** (neither the long wait nor a monitor).
- 2026-12-11: **upstream's main merged (0.7.1, 7327a7a7); the Virtual Desktop is upstream's.** The fork was 707 commits
  behind (base aea3547, 2026-11-15): 0.6.2, 0.7.0 and 35 pull requests, among them the Virtual Desktop (a desktop of
  Sill's own sized to the device's viewport), home pacing, capture restart, privacy mode, Trackpad mode and Settings as
  a whole-screen pane. John's decision: use upstream's Virtual Desktop; the plan's part 2 ("Monitor Desktop") is not
  built. Baseline first (75 checks passed at 26da79fc). Conflicts in three device files: HostSettingsPanel (both
  sides' rows kept), StreamScreen and PortraitStreamScreen (the monitor's black pane, its plain trackpad, the pointer's
  layout and the label beside upstream's Trackpad mode). New: `MonitorViewport` (pure, `Tests/checks/monitor-viewport`,
  written first): while a monitor shows the picture the viewport's panel and room are the monitor's size and its
  screen facts are the monitor's with `phone` false, so the Mac sizes its Virtual Desktop to the monitor's points
  (`VirtualDesktopSize.device(space:)`) and not pixel for pixel to the iPhone. The statechart's first run found the
  case with no facts (the device's own, a phone's, would go): a monitor now always has facts. An independent review
  of the uncommitted merge (another vendor's agent, read-only) found nothing lost or duplicated by the resolutions and
  Connect at Launch intact; two defects of the resolution, fixed: Trackpad mode's pad hands a Pencil's and a pointer's
  touches to the input view, which lands them by a picture the device does not show, so the monitor's pane is the
  plain `Trackpad` as before the merge; and `external.shows(client)` changing now resets the zoom and sends the
  viewport (a zoom made on the device went with the picture; a screen that lost the monitor kept its size). Left for
  later, each older than the merge or upstream's limit: no pointer sprite when a session starts with the monitor
  already showing it (`StreamView.makeUIView` wires it); Settings and the tour speak of the stored touch mode while
  the monitor forces the pad; a monitor's mode changed in place keeps the first reading; the icon picker draws
  upstream's original for the fork's amber primary; a running Virtual Desktop follows a monitor in place only inside
  its backing (4096 × 4096 pixels: up to 2048 points a side at 2x), a larger one at its next make; a launch's "keeps
  trying" does not cover a row that stays listed past its retry limit. The fork's files are in docs/LAYOUT.md's last
  section. Checks: all 76 pass (650 s), `monitor-viewport` 10 of 10 with its 12 mutants caught; `swift build -c
  release` and the fork's device build (0.7.1) succeed. **Not run live**: no device session and no monitor since the merge.
- 2026-12-11: **the fork's amber primary in Settings.** When the built Info.plist names `AppIconExtended`, the
  first tile shows the amber preview and says “Sill Extended” in the picker, VoiceOver and the way back in the
  footnote. Tapping it from an alternate clears that name and restores the primary. The 288 × 288 amber preview
  uses the original preview's alpha channel for its rounded, transparent corners. Checks: `app-icon` 477 of 477 (the new calls
  failed to compile first), 95 of 95 mutants caught, `repo-rules` 13 of 13 and `fork-ios` 9 of 9. The offline
  device build stopped at Swift package resolution under the worktree-only write restriction. **Not verified**
  in the signed bundle or live.
