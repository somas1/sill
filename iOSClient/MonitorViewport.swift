import CoreGraphics

/// What this device's viewport says of its screen while an external display shows the picture (the fork's
/// ExternalDisplay). A Mac sizes an iPhone's Virtual Desktop pixel for pixel from the viewport's `screen` when it says
/// `phone` (VirtualDesktopSize), and from the panel's points otherwise; with the picture on a monitor the panel is the
/// monitor's size, so the facts are the monitor's and never a phone's. Pure; `Tests/checks/monitor-viewport`.
enum MonitorViewport {
    /// `ViewportScreen`'s fields, spelled here so that this file needs CoreGraphics only.
    struct Facts: Equatable {
        var pixelWidth: Int
        var pixelHeight: Int
        var scale: Double
        var phone: Bool
    }

    /// The monitor's facts from what iOS reports for it (its `nativeBounds` and `scale`); nil only without a monitor
    /// (no pixels), when the device's own stand. Held inside what a host takes (ViewportBounds.screen: 1 to 32768
    /// pixels, a scale 1 to 4), a side that is no number 1 and such a scale, or none, 1: a monitor always has facts,
    /// since a viewport without them gets the device's own (StreamClient.sendViewport), a phone's, and the Mac would
    /// size the monitor's desktop by an iPhone's rule (the statechart's counterexample, 2026-12-11).
    static func screen(pixels: CGSize?, scale: CGFloat?) -> Facts? {
        guard let pixels else { return nil }
        let side = { (v: CGFloat) in v.isFinite ? Int(min(max(v.rounded(), 1), 32768)) : 1 }
        let held = scale.map { $0.isFinite ? Double(min(max($0, 1), 4)) : 1 } ?? 1
        return Facts(pixelWidth: side(pixels.width), pixelHeight: side(pixels.height), scale: held, phone: false)
    }

    /// The viewport's room (the space with the controls hidden): a monitor shows no controls, so its whole size.
    static func room(monitor: CGSize?, device: CGSize?) -> CGSize? {
        monitor ?? device
    }
}
