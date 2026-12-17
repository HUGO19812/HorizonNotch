import AppKit
import ObjectiveC
import SwiftUI

/// The lock screen clock exactly as macOS draws it: LoginUIKit's own date
/// and time views (your clock font, size and glass look), shown when the
/// large cover hides the system's clock. Private API: every step is
/// checked, and without it the hand-made clock is used.
enum SystemClock {
    private static let loaded: Bool = {
        dlopen("/System/Library/PrivateFrameworks/LoginUIKit.framework/Versions/A/LoginUIKit", RTLD_LAZY) != nil
            && NSClassFromString("LUI2BigTimeViewController") != nil
            && NSClassFromString("LUI2DateViewController") != nil
    }()

    static var isAvailable: Bool { loaded && settings != nil }

    /// The user's clock settings (font, weight, 24-hour time).
    static let settings: NSObject? = {
        guard loaded, let uid = Wallpaper.generatedUID,
              let type = NSClassFromString("LUIClockSettings") as? NSObject.Type else { return nil }
        let selector = NSSelectorFromString("initWithUserGUID:")
        guard let allocated = type.perform(NSSelectorFromString("alloc"))?.takeUnretainedValue() as? NSObject,
              allocated.responds(to: selector) else { return nil }
        return allocated.perform(selector, with: uid)?.takeUnretainedValue() as? NSObject
    }()

    /// The chosen clock font (e.g. ".ADTSlabSoftNumeric-Regular") and its
    /// weight on the font's own axis.
    /// The face chosen in Settings → Lock Screen wins over macOS's own.
    static var fontName: String? {
        if let chosen = ClockStyle.chosenFace { return chosen }
        return systemFontName
    }
    static var systemFontName: String? { settings?.value(forKey: "bigClockFontName") as? String }
    static var fontWeight: CGFloat {
        let system = (settings?.value(forKey: "bigClockFontWeight") as? NSNumber).map { CGFloat($0.doubleValue) } ?? 0
        guard let name = fontName, let face = ClockFont.systemFont(named: name) else { return system }
        return ClockStyle.axisWeight(for: face, fraction: AppSettings.shared.lockClockWeight, system: system)
    }

    /// The system's own size for the big clock.
    private static let defaultTimeSize: CGFloat = 156.38

    /// The clock font macOS uses, at its own size (for the tinted clock).
    static var timeFont: NSFont? {
        let key = "\(fontName ?? "")|\(fontWeight)"
        if let cached = timeFontCache, cached.key == key { return cached.font }
        let font: NSFont?
        if let name = fontName, let face = ClockFont.systemFont(named: name, size: defaultTimeSize) {
            font = weighted(face, weight: fontWeight) as NSFont
        } else if let controller = makeController("LUI2BigTimeViewController") {
            _ = controller.view
            font = controller.perform(NSSelectorFromString("_timeFont"))?.takeUnretainedValue() as? NSFont
        } else {
            font = nil
        }
        timeFontCache = (key, font)
        return font
    }
    private static var timeFontCache: (key: String, font: NSFont?)?

    static func weighted(_ font: CTFont, weight: CGFloat) -> CTFont {
        guard weight > 0 else { return font }
        let wght = 0x7767_6874 // 'wght'
        let descriptor = CTFontDescriptorCreateWithAttributes([kCTFontVariationAttribute: [wght: weight]] as CFDictionary)
        return CTFontCreateCopyWithAttributes(font, 0, nil, descriptor)
    }

    static func makeController(_ name: String) -> NSViewController? {
        guard loaded, let type = NSClassFromString(name) as? NSViewController.Type else { return nil }
        let controller = type.init()
        if let settings { controller.setValue(settings, forKey: "clockSettings") }
        return controller
    }

    /// LoginUIKit asks CoreText for the clock font by its system name, which
    /// only Apple's processes get (others fall back to SF Soft). Hand its
    /// glass view a copy registered under a plain name instead.
    static func applyFont(to controller: NSViewController) {
        guard let name = fontName, let usable = ClockFont.usableName(for: name),
              controller.responds(to: NSSelectorFromString("glassTextView")),
              let glass = controller.value(forKey: "glassTextView") as AnyObject? else { return }
        let setSelector = NSSelectorFromString("setDisplayFont:size:weight:")
        let sizeSelector = NSSelectorFromString("_fontSize")
        guard glass.responds(to: setSelector), let setIMP = class_getMethodImplementation(object_getClass(glass), setSelector)
        else { return }
        var size = defaultTimeSize
        if controller.responds(to: sizeSelector),
           let sizeIMP = class_getMethodImplementation(object_getClass(controller), sizeSelector) {
            typealias SizeFn = @convention(c) (AnyObject, Selector) -> CGFloat
            size = unsafeBitCast(sizeIMP, to: SizeFn.self)(controller, sizeSelector)
        }
        typealias SetFn = @convention(c) (AnyObject, Selector, NSString, CGFloat, CGFloat) -> Void
        unsafeBitCast(setIMP, to: SetFn.self)(glass, setSelector, usable as NSString, size, fontWeight)
    }
}

/// The clock face and weight chosen in Settings → Lock Screen, like the
/// clock settings of macOS: the system's own clock faces (from
/// ADTNumeric.ttc) or, where macOS has none, the SF designs.
enum ClockStyle {
    /// The PostScript name of the chosen system face, nil = macOS's own or
    /// an SF design.
    static var chosenFace: String? {
        let chosen = AppSettings.shared.lockClockFont
        return chosen.isEmpty || chosen.hasPrefix("sf.") ? nil : chosen
    }

    /// An SF design is chosen: LoginUIKit cannot draw it, the hand-made
    /// glass clock is used.
    static var usesSFDesign: Bool { AppSettings.shared.lockClockFont.hasPrefix("sf.") }

    static let sfDesigns: [(id: String, title: String)] = [
        ("sf.default", L("Standard", "Default")),
        ("sf.rounded", L("Abgerundet", "Rounded")),
        ("sf.serif", L("Serif", "Serif")),
        ("sf.mono", L("Monospace", "Monospaced")),
    ]

    /// One face per family of the system's clock fonts, with a readable name.
    static let systemFaces: [(name: String, title: String)] = {
        let url = URL(fileURLWithPath: "/System/Library/Fonts/ADTNumeric.ttc") as CFURL
        guard let descriptors = CTFontManagerCreateFontDescriptorsFromURL(url) as? [CTFontDescriptor] else { return [] }
        var byFamily: [String: String] = [:]
        var order: [String] = []
        for descriptor in descriptors {
            let font = CTFontCreateWithFontDescriptor(descriptor, 20, nil)
            let name = CTFontCopyPostScriptName(font) as String
            let family = CTFontCopyFamilyName(font) as String
            if let kept = byFamily[family] {
                if !kept.contains("Regular"), name.contains("Regular") { byFamily[family] = name }
            } else {
                byFamily[family] = name
                order.append(family)
            }
        }
        return order.prefix(10).compactMap { family in
            byFamily[family].map { (name: $0, title: ClockStyle.readable(family)) }
        }
    }()

    /// ".ADTSlabSoftNumeric" → "Slab Soft".
    private static func readable(_ family: String) -> String {
        var name = family.trimmingCharacters(in: CharacterSet(charactersIn: ". "))
        for part in ["ADT", "Numeric", "Num"] { name = name.replacingOccurrences(of: part, with: "") }
        var out = ""
        for character in name {
            if character.isUppercase, let last = out.last, last.isLowercase { out.append(" ") }
            out.append(character)
        }
        let trimmed = out.trimmingCharacters(in: .whitespaces)
        return trimmed.isEmpty ? L("Standard", "Default") : trimmed
    }

    /// The value on the face's own weight axis for a fraction 0…1; below 0
    /// keeps macOS's value (clamped into the face's range).
    static func axisWeight(for face: CTFont, fraction: Double, system: CGFloat) -> CGFloat {
        guard let range = weightRange(of: face) else { return fraction < 0 ? system : 0 }
        if fraction < 0 {
            return system > 0 ? min(max(system, range.lowerBound), range.upperBound) : 0
        }
        return range.lowerBound + (range.upperBound - range.lowerBound) * CGFloat(min(max(fraction, 0), 1))
    }

    static func weightRange(of face: CTFont) -> ClosedRange<CGFloat>? {
        guard let axes = CTFontCopyVariationAxes(face) as? [[String: Any]] else { return nil }
        let wght = 0x7767_6874
        for axis in axes where (axis[kCTFontVariationAxisIdentifierKey as String] as? NSNumber)?.intValue == wght {
            guard let low = (axis[kCTFontVariationAxisMinimumValueKey as String] as? NSNumber)?.doubleValue,
                  let high = (axis[kCTFontVariationAxisMaximumValueKey as String] as? NSNumber)?.doubleValue,
                  high > low else { return nil }
            return CGFloat(low)...CGFloat(high)
        }
        return nil
    }

    /// A face for the settings tiles and the hand-made clock: `id` is a
    /// system face, an "sf.…" design or "" (macOS's own).
    static func font(id: String, fraction: Double, size: CGFloat) -> NSFont {
        if id.hasPrefix("sf.") {
            let weights: [NSFont.Weight] = [.ultraLight, .thin, .light, .regular, .medium, .semibold, .bold, .heavy, .black]
            let weight: NSFont.Weight = fraction < 0 ? .semibold : weights[Int((min(max(fraction, 0), 1) * 8).rounded())]
            let design: NSFontDescriptor.SystemDesign = switch id {
            case "sf.rounded": .rounded
            case "sf.serif": .serif
            case "sf.mono": .monospaced
            default: .default
            }
            let base = NSFont.systemFont(ofSize: size, weight: weight)
            return base.fontDescriptor.withDesign(design).flatMap { NSFont(descriptor: $0, size: size) } ?? base
        }
        let name = id.isEmpty ? SystemClock.systemFontName : id
        let system = (SystemClock.settings?.value(forKey: "bigClockFontWeight") as? NSNumber).map { CGFloat($0.doubleValue) } ?? 0
        if let name, let face = ClockFont.systemFont(named: name, size: size) {
            return SystemClock.weighted(face, weight: axisWeight(for: face, fraction: fraction, system: system)) as NSFont
        }
        return NSFont.systemFont(ofSize: size, weight: .semibold).fontDescriptor.withDesign(.rounded)
            .flatMap { NSFont(descriptor: $0, size: size) } ?? .systemFont(ofSize: size, weight: .semibold)
    }
}

/// One of the two system views, centred in its frame.
struct SystemClockView: NSViewRepresentable {
    enum Part { case time, date }
    let part: Part
    /// Changes every minute so the time is redrawn.
    let minute: Date

    func makeCoordinator() -> NSViewController? {
        let controller = SystemClock.makeController(part == .time ? "LUI2BigTimeViewController" : "LUI2DateViewController")
        if part == .time, let controller {
            _ = controller.view
            SystemClock.applyFont(to: controller)
        }
        return controller
    }

    func makeNSView(context: Context) -> CenteringView {
        let view = CenteringView()
        if let controller = context.coordinator { view.addSubview(controller.view) }
        return view
    }

    func updateNSView(_ view: CenteringView, context: Context) {
        guard let controller = context.coordinator else { return }
        let selector = NSSelectorFromString(part == .time ? "_updateTime" : "_timerFired")
        if controller.responds(to: selector) { controller.perform(selector) }
        // LoginUIKit may set its own (unreachable) font again on updates.
        if part == .time { SystemClock.applyFont(to: controller) }
        view.needsLayout = true
    }

    final class CenteringView: NSView {
        override func hitTest(_ point: NSPoint) -> NSView? { nil }
        override func layout() {
            super.layout()
            guard let content = subviews.first else { return }
            let size = content.fittingSize
            content.frame = NSRect(x: (bounds.width - size.width) / 2, y: (bounds.height - size.height) / 2,
                                   width: size.width, height: size.height)
        }
    }
}
