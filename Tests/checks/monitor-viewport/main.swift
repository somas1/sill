// MonitorViewport (iOSClient/MonitorViewport.swift) on its own: what a device's viewport says of its screen while
// an external display shows the picture (the fork's ExternalDisplay). A Mac sizes an iPhone's Virtual Desktop pixel
// for pixel from the viewport's `screen` when it says `phone` (VirtualDesktopSize), so with the picture on a monitor
// the viewport must give the monitor's facts and never a phone's: then the desktop is the monitor's size in points.
import CoreGraphics
import Foundation

var failed = 0, passed = 0
func check(_ name: String, _ ok: Bool) {
    if ok { passed += 1 } else { failed += 1; print("FAIL \(name)") }
}
typealias M = MonitorViewport

check("no monitor: nothing, the device's own facts stand", M.screen(pixels: nil, scale: nil) == nil && M.screen(pixels: nil, scale: 2) == nil)
let hd = M.screen(pixels: CGSize(width: 1920, height: 1080), scale: 1)
check("a 1080p monitor at 1x: its pixels and scale", hd == M.Facts(pixelWidth: 1920, pixelHeight: 1080, scale: 1, phone: false))
let uhd = M.screen(pixels: CGSize(width: 3840, height: 2160), scale: 2)
check("a 4K monitor at 2x: its pixels and scale", uhd == M.Facts(pixelWidth: 3840, pixelHeight: 2160, scale: 2, phone: false))
check("never a phone's, whatever the device is", hd?.phone == false && uhd?.phone == false)
check("pixels rounded to whole ones", M.screen(pixels: CGSize(width: 1919.6, height: 1080.4), scale: 1) == M.Facts(pixelWidth: 1920, pixelHeight: 1080, scale: 1, phone: false))
// Whatever iOS reports, the facts stay inside what a host takes (ViewportBounds.screen: 1...32768 pixels, a scale
// 1...4): facts a host refused would leave the viewport without them, and the device's own, a phone's, would go.
let odd = M.screen(pixels: CGSize(width: 0, height: 100_000), scale: 0.5)
check("held inside what a host takes: pixels 1 to 32768, a scale 1 to 4", odd == M.Facts(pixelWidth: 1, pixelHeight: 32768, scale: 1, phone: false)
      && M.screen(pixels: CGSize(width: 800, height: 600), scale: 9)?.scale == 4)
// A monitor always has facts (the statechart's counterexample, 2026-12-11: without them the device's own went, and
// an iPhone's desktop on a monitor was sized by the iPhone's rule).
check("not a number: still a monitor's facts, never none and never a phone's",
      M.screen(pixels: CGSize(width: CGFloat.nan, height: 1080), scale: 1) == M.Facts(pixelWidth: 1, pixelHeight: 1080, scale: 1, phone: false)
      && M.screen(pixels: CGSize(width: 1920, height: 1080), scale: .infinity) == M.Facts(pixelWidth: 1920, pixelHeight: 1080, scale: 1, phone: false)
      && M.screen(pixels: CGSize(width: CGFloat.infinity, height: -CGFloat.infinity), scale: .nan) == M.Facts(pixelWidth: 1, pixelHeight: 1, scale: 1, phone: false))
check("a monitor without a scale reported: 1x", M.screen(pixels: CGSize(width: 1920, height: 1080), scale: nil) == M.Facts(pixelWidth: 1920, pixelHeight: 1080, scale: 1, phone: false))
// The room (the space with the controls hidden): a monitor shows no controls, so its room is its whole size.
let phoneRoom = CGSize(width: 393, height: 793)
check("room: the monitor's size while it shows the picture", M.room(monitor: CGSize(width: 1920, height: 1080), device: phoneRoom) == CGSize(width: 1920, height: 1080))
check("room: the device's own without a monitor", M.room(monitor: nil, device: phoneRoom) == phoneRoom && M.room(monitor: nil, device: nil) == nil)

print("monitor-viewport: \(passed) passed, \(failed) failed")
exit(failed == 0 ? 0 : 1)
