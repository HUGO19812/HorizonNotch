import AppKit
import SwiftUI
import Combine

enum AppLanguage: String, CaseIterable, Identifiable {
    case system, de, en
    var id: String { rawValue }
}

/// How the shelf sends files: the small square next to the shelf.
enum ShareService: String, CaseIterable, Identifiable {
    case airdrop, mail, messages
    var id: String { rawValue }
}

enum SneakPeekStyle: String, CaseIterable, Identifiable {
    /// A line with the song below the notch.
    case standard
    /// Title and artist in the widened wings beside the notch.
    case inline
    var id: String { rawValue }
}

/// What a sideways swipe on the music tab does.
/// Which player the island follows.
enum MediaSourceChoice: String, CaseIterable, Identifiable {
    case auto, spotify, music
    var id: String { rawValue }

    /// nil = whatever plays.
    var bundleID: String? {
        switch self {
        case .auto: return nil
        case .spotify: return "com.spotify.client"
        case .music: return "com.apple.Music"
        }
    }
}

enum MusicGesture: String, CaseIterable, Identifiable {
    /// tabs = switch the island's pages (on every page).
    case off, track, seek, tabs
    var id: String { rawValue }
}

/// Which tab the island shows when it opens.
enum OpenPageBehavior: String, CaseIterable, Identifiable {
    case first, last
    var id: String { rawValue }
}

/// Colour of the volume/brightness/keyboard bar.
enum HUDBarColor: String, CaseIterable, Identifiable {
    case white
    /// Volume in the accent colour, brightness yellow, keyboard light blue.
    case colorful
    var id: String { rawValue }
}

/// What the lock screen player shows first after locking.
/// When the large clock is drawn by Horizon Notch (the system's own clock
/// stays as macOS shows it).
enum LockClockShow: String, CaseIterable, Identifiable {
    /// On the screen saver and over the large cover on the lock screen.
    case everywhere
    /// Only on the screen saver.
    case screenSaver
    /// Never.
    case never
    var id: String { rawValue }
}

enum LockScreenStart: String, CaseIterable, Identifiable {
    /// The small glass card.
    case compact
    /// Large cover under the clock.
    case cover
    /// Large cover and the lyrics beside it.
    case lyrics
    var id: String { rawValue }
}

/// Background behind the large lock screen player.
/// On which screens the island lives.
enum DisplayMode: String, CaseIterable, Identifiable {
    /// One screen: the one picked under Displays (or automatic).
    case chosen
    /// Every connected screen gets its own island.
    case all
    /// One island that moves to the screen the pointer is on.
    case followMouse
    var id: String { rawValue }
}

/// Notch: hangs from the top edge out of the camera housing. Dynamic
/// Island: a capsule floating just below the edge, like on iPhone.
enum IslandDesign: String, CaseIterable, Identifiable {
    case notch, dynamicIsland
    var id: String { rawValue }
}

/// How connected headphones are drawn on the device card.
enum AccessoryStyle: String, CaseIterable, Identifiable {
    case model3D, glyph
    var id: String { rawValue }
}

/// The lock screen card's glass.
enum LockGlassStyle: String, CaseIterable, Identifiable {
    /// See-through, only the rim bends the picture.
    case clear
    /// Milky: the picture behind is blurred and lightened.
    case frosted
    var id: String { rawValue }
}

/// Behind the large lock screen player.
enum LockScreenBackground: String, CaseIterable, Identifiable {
    /// Soft clouds in the cover's colours, drifting and swelling with the beat.
    case colors
    /// The cover itself, hugely blurred and slowly turning (like Spicetify).
    case cover
    var id: String { rawValue }
}

/// Colour of the sung lyrics.
enum LyricsColorMode: String, CaseIterable, Identifiable {
    /// White on grey, like Apple Music.
    case music
    case cover
    case fixed
    var id: String { rawValue }
}

enum IslandAppearance: String, CaseIterable, Identifiable {
    case black, glass
    /// Solid fill in a colour of your choice.
    case tinted
    var id: String { rawValue }
}

/// All user preferences. Every property is written to UserDefaults on change.
final class AppSettings: ObservableObject {
    static let shared = AppSettings()

    private let defaults = UserDefaults.standard

    @Published var language: AppLanguage { didSet { defaults.set(language.rawValue, forKey: "language") } }
    @Published var appearance: IslandAppearance { didSet { defaults.set(appearance.rawValue, forKey: "appearance") } }
    /// Seconds the pointer has to rest on the island before it opens.
    @Published var hoverDelay: Double { didSet { defaults.set(hoverDelay, forKey: "hoverDelay") } }
    /// 1 = default; higher is faster.
    @Published var animationSpeed: Double { didSet { defaults.set(animationSpeed, forKey: "animationSpeed") } }
    /// 0 = automatic (built-in display with notch, else main display).
    @Published var displayID: UInt32 { didSet { defaults.set(Int(displayID), forKey: "displayID") } }
    @Published var replaceSystemHUD: Bool { didSet { defaults.set(replaceSystemHUD, forKey: "replaceSystemHUD") } }
    @Published var showVisualizer: Bool { didSet { defaults.set(showVisualizer, forKey: "showVisualizer") } }
    @Published var compactIndicator: CompactMusicIndicator { didSet { defaults.set(compactIndicator.rawValue, forKey: "compactIndicator") } }
    @Published var moduleOrder: [String] { didSet { defaults.set(moduleOrder, forKey: "moduleOrder") } }
    @Published var disabledModules: Set<String> { didSet { defaults.set(Array(disabledModules), forKey: "disabledModules") } }
    @Published var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: "onboardingDone") } }
    @Published var weatherUsesLocation: Bool { didSet { defaults.set(weatherUsesLocation, forKey: "weatherUsesLocation") } }
    @Published var weatherCity: String { didSet { defaults.set(weatherCity, forKey: "weatherCity") } }
    /// Coordinates of the place picked from the search; nil = look up weatherCity by name.
    @Published var weatherCoordinate: [Double]? { didSet { defaults.set(weatherCoordinate, forKey: "weatherCoordinate") } }
    @Published var useFahrenheit: Bool { didSet { defaults.set(useFahrenheit, forKey: "useFahrenheit") } }
    @Published var showLyrics: Bool { didSet { defaults.set(showLyrics, forKey: "showLyrics") } }
    @Published var connectivityAllBluetooth: Bool { didSet { defaults.set(connectivityAllBluetooth, forKey: "connectivityAllBluetooth") } }
    @Published var connectivityFocus: Bool { didSet { defaults.set(connectivityFocus, forKey: "connectivityFocus") } }
    @Published var notifyDownloads: Bool { didSet { defaults.set(notifyDownloads, forKey: "notifyDownloads") } }
    @Published var lockScreenWidgets: Bool { didSet { defaults.set(lockScreenWidgets, forKey: "lockScreenWidgets") } }
    /// Weather, battery and headphones under the lock screen clock.
    @Published var lockScreenStatusRow: Bool { didSet { defaults.set(lockScreenStatusRow, forKey: "lockScreenStatusRow") } }
    /// Which widgets the row under the lock screen clock shows.
    @Published var lockWidgetWeather: Bool { didSet { defaults.set(lockWidgetWeather, forKey: "lockWidgetWeather") } }
    @Published var lockWidgetBattery: Bool { didSet { defaults.set(lockWidgetBattery, forKey: "lockWidgetBattery") } }
    @Published var lockWidgetHeadphones: Bool { didSet { defaults.set(lockWidgetHeadphones, forKey: "lockWidgetHeadphones") } }
    @Published var lockWidgetEvent: Bool { didSet { defaults.set(lockWidgetEvent, forKey: "lockWidgetEvent") } }
    /// The clock over the large cover takes the cover's colour.
    @Published var lockClockTint: Bool { didSet { defaults.set(lockClockTint, forKey: "lockClockTint") } }
    /// Where the large clock is shown.
    @Published var lockClockShow: LockClockShow { didSet { defaults.set(lockClockShow.rawValue, forKey: "lockClockShow") } }
    /// The clock's face: "" = as set in macOS, otherwise the PostScript name
    /// of one of the system's clock faces or "sf.<design>".
    @Published var lockClockFont: String { didSet { defaults.set(lockClockFont, forKey: "lockClockFont") } }
    /// Weight from 0 (thinnest) to 1 (boldest); below 0 = as set in macOS.
    @Published var lockClockWeight: Double { didSet { defaults.set(lockClockWeight, forKey: "lockClockWeight") } }
    /// Cover and lyrics on the lock screen in the Spicy Lyrics look (off =
    /// the cover with the card and the lyrics beside it).
    @Published var lockScreenStart: LockScreenStart { didSet { defaults.set(lockScreenStart.rawValue, forKey: "lockScreenStart") } }
    /// How see-through the lock screen player card is (0 = solid glass, 1 = almost invisible).
    @Published var lockScreenTransparency: Double { didSet { defaults.set(lockScreenTransparency, forKey: "lockScreenTransparency") } }
    /// Background once the cover is shown large.
    /// Progress of large copies (Finder) next to the notch.
    @Published var notifyCopies: Bool { didSet { defaults.set(notifyCopies, forKey: "notifyCopies") } }
    /// Short notice when rain starts soon where you are.
    @Published var weatherRainAlert: Bool { didSet { defaults.set(weatherRainAlert, forKey: "weatherRainAlert") } }
    @Published var displayMode: DisplayMode { didSet { defaults.set(displayMode.rawValue, forKey: "displayMode") } }
    @Published var islandDesign: IslandDesign { didSet { defaults.set(islandDesign.rawValue, forKey: "islandDesign") } }
    @Published var accessoryStyle: AccessoryStyle { didSet { defaults.set(accessoryStyle.rawValue, forKey: "accessoryStyle") } }
    @Published var lockGlassStyle: LockGlassStyle { didSet { defaults.set(lockGlassStyle.rawValue, forKey: "lockGlassStyle") } }
    /// Test mode: the lock screen's live wallpaper inside our window and the
    /// system's own Liquid Glass on the card (macOS 26).
    @Published var lockScreenBackground: LockScreenBackground { didSet { defaults.set(lockScreenBackground.rawValue, forKey: "lockScreenBackground") } }
    /// Hide the island while another app or a video fills the screen.
    @Published var hideInFullscreen: Bool { didSet { defaults.set(hideInFullscreen, forKey: "hideInFullscreen") } }
    /// The large lock screen player as a screen saver while music plays.
    @Published var screenSaverEnabled: Bool { didSet { defaults.set(screenSaverEnabled, forKey: "screenSaverEnabled") } }
    /// Idle minutes before it starts.
    @Published var screenSaverDelay: Double { didSet { defaults.set(screenSaverDelay, forKey: "screenSaverDelay") } }
    @Published var screenSaverLyrics: Bool { didSet { defaults.set(screenSaverLyrics, forKey: "screenSaverLyrics") } }
    /// Look for a new release on GitHub after launch and every six hours.
    @Published var autoUpdateCheck: Bool { didSet { defaults.set(autoUpdateCheck, forKey: "autoUpdateCheck") } }
    @Published var sneakPeek: Bool { didSet { defaults.set(sneakPeek, forKey: "sneakPeek") } }
    @Published var sneakPeekOnSeek: Bool { didSet { defaults.set(sneakPeekOnSeek, forKey: "sneakPeekOnSeek") } }
    @Published var sneakPeekDuration: Double { didSet { defaults.set(sneakPeekDuration, forKey: "sneakPeekDuration") } }
    @Published var sneakPeekStyle: SneakPeekStyle { didSet { defaults.set(sneakPeekStyle.rawValue, forKey: "sneakPeekStyle") } }
    /// Trackpad click when a date strip (calendar, weather) snaps to a day.
    @Published var scrollHaptics: Bool { didSet { defaults.set(scrollHaptics, forKey: "scrollHaptics") } }
    /// 1 (barely noticeable) … TrackpadHaptics.levels (strongest).
    @Published var hapticLevel: Int { didSet { defaults.set(hapticLevel, forKey: "hapticLevel") } }
    @Published var openPage: OpenPageBehavior { didSet { defaults.set(openPage.rawValue, forKey: "openPage") } }
    @Published var hiddenTabs: Set<String> { didSet { defaults.set(Array(hiddenTabs), forKey: "hiddenTabs") } }
    @Published var hudShowPercent: Bool { didSet { defaults.set(hudShowPercent, forKey: "hudShowPercent") } }
    /// Where a Bluetooth device connecting or disconnecting shows.
    @Published var hudBarColor: HUDBarColor { didSet { defaults.set(hudBarColor.rawValue, forKey: "hudBarColor") } }
    @Published var musicGesture: MusicGesture { didSet { defaults.set(musicGesture.rawValue, forKey: "musicGesture") } }
    @Published var mediaSource: MediaSourceChoice { didSet { defaults.set(mediaSource.rawValue, forKey: "mediaSource") } }
    /// Seconds the lyrics run ahead (+) or behind (−) the music.
    @Published var lyricsOffset: Double { didSet { defaults.set(lyricsOffset, forKey: "lyricsOffset") } }
    @Published var keepAwakeIcon: Bool { didSet { defaults.set(keepAwakeIcon, forKey: "keepAwakeIcon") } }
    /// Stay awake switches itself off after this many hours; 0 = no limit.
    /// Keep awake, but switch the screen off when the lid is closed.
    @Published var keepAwakeScreenOffWhenClosed: Bool { didSet { defaults.set(keepAwakeScreenOffWhenClosed, forKey: "keepAwakeScreenOffWhenClosed") } }
    @Published var keepAwakeLimitHours: Int { didSet { defaults.set(keepAwakeLimitHours, forKey: "keepAwakeLimitHours") } }
    @Published var batteryInHeader: Bool { didSet { defaults.set(batteryInHeader, forKey: "batteryInHeader") } }
    @Published var batteryShowPercent: Bool { didSet { defaults.set(batteryShowPercent, forKey: "batteryShowPercent") } }
    @Published var showSource: Bool { didSet { defaults.set(showSource, forKey: "showSource") } }
    @Published var lyricsColorMode: LyricsColorMode { didSet { defaults.set(lyricsColorMode.rawValue, forKey: "lyricsColorMode") } }
    @Published var lyricsFixedColor: String { didSet { defaults.set(lyricsFixedColor, forKey: "lyricsFixedColor") } }
    @Published var albumTint: Bool { didSet { defaults.set(albumTint, forKey: "albumTint") } }
    @Published var lyricsLarge: Bool { didSet { defaults.set(lyricsLarge, forKey: "lyricsLarge") } }
    @Published var shareService: ShareService { didSet { defaults.set(shareService.rawValue, forKey: "shareService") } }
    @Published var calendarDaysAhead: Int { didSet { defaults.set(calendarDaysAhead, forKey: "calendarDaysAhead") } }
    @Published var calendarShowAllDay: Bool { didSet { defaults.set(calendarShowAllDay, forKey: "calendarShowAllDay") } }
    @Published var calendarCountdown: Bool { didSet { defaults.set(calendarCountdown, forKey: "calendarCountdown") } }
    /// System sound when Claude Code is done ("" = silent).
    @Published var claudeDoneSound: String { didSet { defaults.set(claudeDoneSound, forKey: "claudeDoneSound") } }
    @Published var calendarLeadMinutes: Int { didSet { defaults.set(calendarLeadMinutes, forKey: "calendarLeadMinutes") } }
    /// Module colours (HUD bars, battery, timer …) or plain white.
    @Published var colorfulAccents: Bool { didSet { defaults.set(colorfulAccents, forKey: "colorfulAccents") } }
    @Published var accentMode: AccentMode { didSet { defaults.set(accentMode.rawValue, forKey: "accentMode") } }
    @Published var accentFixedColor: String { didSet { defaults.set(accentFixedColor, forKey: "accentFixedColor") } }
    @Published var islandTintColor: String { didSet { defaults.set(islandTintColor, forKey: "islandTintColor") } }
    /// Points added to the measured notch height so the closed island
    /// lines up with the camera housing (negative = shorter).
    @Published var notchHeightAdjust: Double { didSet { defaults.set(notchHeightAdjust, forKey: "notchHeightAdjust") } }
    /// Width of the open island in points.
    @Published var islandWidth: Double { didSet { defaults.set(islandWidth, forKey: "islandWidth") } }
    /// Height of the open island below the notch.
    @Published var islandHeight: Double { didSet { defaults.set(islandHeight, forKey: "islandHeight") } }
    /// Radius of the lower corners of the open island.
    @Published var islandCornerRadius: Double { didSet { defaults.set(islandCornerRadius, forKey: "islandCornerRadius") } }
    /// 0 = no shadow under the open island, 1 = strong.
    @Published var islandShadow: Double { didSet { defaults.set(islandShadow, forKey: "islandShadow") } }
    /// Thin light edge around the island.
    @Published var islandBorder: Bool { didSet { defaults.set(islandBorder, forKey: "islandBorder") } }
    @Published var fontDesign: IslandFontDesign { didSet { defaults.set(fontDesign.rawValue, forKey: "fontDesign") } }
    /// Draws all island text one step bolder.
    @Published var boldText: Bool { didSet { defaults.set(boldText, forKey: "boldText") } }
    @Published var visualizerColor: VisualizerColorMode { didSet { defaults.set(visualizerColor.rawValue, forKey: "visualizerColor") } }
    @Published var headerIconStyle: HeaderIconStyle { didSet { defaults.set(headerIconStyle.rawValue, forKey: "headerIconStyle") } }
    /// The active tab shows its name beside the icon.
    @Published var headerActiveLabel: Bool { didSet { defaults.set(headerActiveLabel, forKey: "headerActiveLabel") } }
    /// Tabs show live info (timer, temperature, date, shelf count).
    @Published var headerLiveInfo: Bool { didSet { defaults.set(headerLiveInfo, forKey: "headerLiveInfo") } }
    /// Keep-awake and battery sit together in a glass capsule.
    @Published var headerStatusGroup: Bool { didSet { defaults.set(headerStatusGroup, forKey: "headerStatusGroup") } }
    /// Recent calculator results, newest first.
    @Published var calculatorHistory: [String] { didSet { defaults.set(calculatorHistory, forKey: "calculatorHistory") } }

    private init() {
        language = AppLanguage(rawValue: defaults.string(forKey: "language") ?? "") ?? .system
        // The glass style is gone; a stored glass falls back to black.
        let storedAppearance = IslandAppearance(rawValue: defaults.string(forKey: "appearance") ?? "") ?? .black
        appearance = storedAppearance == .glass ? .black : storedAppearance
        hoverDelay = defaults.object(forKey: "hoverDelay") as? Double ?? 0.12
        animationSpeed = defaults.object(forKey: "animationSpeed") as? Double ?? 1.0
        displayID = UInt32(defaults.integer(forKey: "displayID"))
        replaceSystemHUD = defaults.object(forKey: "replaceSystemHUD") as? Bool ?? true
        showVisualizer = defaults.object(forKey: "showVisualizer") as? Bool ?? true
        compactIndicator = CompactMusicIndicator(rawValue: defaults.string(forKey: "compactIndicator") ?? "") ?? .waves
        moduleOrder = defaults.stringArray(forKey: "moduleOrder") ?? []
        disabledModules = Set(defaults.stringArray(forKey: "disabledModules") ?? [])
        onboardingDone = defaults.bool(forKey: "onboardingDone")
        weatherUsesLocation = defaults.object(forKey: "weatherUsesLocation") as? Bool ?? true
        weatherCity = defaults.string(forKey: "weatherCity") ?? ""
        weatherCoordinate = (defaults.array(forKey: "weatherCoordinate") as? [Double]).flatMap { $0.count == 2 ? $0 : nil }
        useFahrenheit = defaults.bool(forKey: "useFahrenheit")
        showLyrics = defaults.bool(forKey: "showLyrics")
        connectivityAllBluetooth = defaults.bool(forKey: "connectivityAllBluetooth")
        connectivityFocus = defaults.bool(forKey: "connectivityFocus")
        notifyDownloads = defaults.bool(forKey: "notifyDownloads")
        lockScreenWidgets = defaults.object(forKey: "lockScreenWidgets") as? Bool ?? true
        lockScreenStatusRow = defaults.object(forKey: "lockScreenStatusRow") as? Bool ?? true
        lockWidgetWeather = defaults.object(forKey: "lockWidgetWeather") as? Bool ?? true
        lockWidgetBattery = defaults.object(forKey: "lockWidgetBattery") as? Bool ?? true
        lockWidgetHeadphones = defaults.object(forKey: "lockWidgetHeadphones") as? Bool ?? true
        lockWidgetEvent = defaults.object(forKey: "lockWidgetEvent") as? Bool ?? false
        lockClockTint = defaults.bool(forKey: "lockClockTint")
        lockClockShow = LockClockShow(rawValue: defaults.string(forKey: "lockClockShow") ?? "") ?? .everywhere
        lockClockFont = defaults.string(forKey: "lockClockFont") ?? ""
        lockClockWeight = defaults.object(forKey: "lockClockWeight") as? Double ?? -1
        lockScreenStart = LockScreenStart(rawValue: defaults.string(forKey: "lockScreenStart") ?? "") ?? .compact
        // Clearer glass by default; the old default 0.6 moves up once.
        let storedTransparency = defaults.object(forKey: "lockScreenTransparency") as? Double
        if defaults.bool(forKey: "lockScreenTransparencyV2") {
            lockScreenTransparency = storedTransparency ?? 0.85
        } else {
            defaults.set(true, forKey: "lockScreenTransparencyV2")
            lockScreenTransparency = (storedTransparency == nil || storedTransparency == 0.6) ? 0.85 : storedTransparency!
        }
        notifyCopies = defaults.object(forKey: "notifyCopies") as? Bool ?? true
        weatherRainAlert = defaults.object(forKey: "weatherRainAlert") as? Bool ?? true
        displayMode = DisplayMode(rawValue: defaults.string(forKey: "displayMode") ?? "") ?? .chosen
        islandDesign = IslandDesign(rawValue: defaults.string(forKey: "islandDesign") ?? "") ?? .notch
        // The drawn 3D model was not liked: the glyph is the default now.
        if defaults.bool(forKey: "accessoryStyleV2") {
            accessoryStyle = AccessoryStyle(rawValue: defaults.string(forKey: "accessoryStyle") ?? "") ?? .glyph
        } else {
            defaults.set(true, forKey: "accessoryStyleV2")
            defaults.set(AccessoryStyle.glyph.rawValue, forKey: "accessoryStyle")
            accessoryStyle = .glyph
        }
        lockGlassStyle = LockGlassStyle(rawValue: defaults.string(forKey: "lockGlassStyle") ?? "") ?? .clear
        lockScreenBackground = LockScreenBackground(rawValue: defaults.string(forKey: "lockScreenBackground") ?? "") ?? .colors
        hideInFullscreen = defaults.object(forKey: "hideInFullscreen") as? Bool ?? true
        autoUpdateCheck = defaults.object(forKey: "autoUpdateCheck") as? Bool ?? true
        screenSaverEnabled = defaults.bool(forKey: "screenSaverEnabled")
        screenSaverDelay = defaults.object(forKey: "screenSaverDelay") as? Double ?? 5
        screenSaverLyrics = defaults.object(forKey: "screenSaverLyrics") as? Bool ?? true
        sneakPeek = defaults.object(forKey: "sneakPeek") as? Bool ?? true
        sneakPeekOnSeek = defaults.object(forKey: "sneakPeekOnSeek") as? Bool ?? true
        sneakPeekDuration = defaults.object(forKey: "sneakPeekDuration") as? Double ?? 3
        sneakPeekStyle = SneakPeekStyle(rawValue: defaults.string(forKey: "sneakPeekStyle") ?? "") ?? .standard
        scrollHaptics = defaults.object(forKey: "scrollHaptics") as? Bool ?? true
        openPage = OpenPageBehavior(rawValue: defaults.string(forKey: "openPage") ?? "") ?? .first
        hiddenTabs = Set(defaults.stringArray(forKey: "hiddenTabs") ?? [])
        hudShowPercent = defaults.bool(forKey: "hudShowPercent")
        hudBarColor = HUDBarColor(rawValue: defaults.string(forKey: "hudBarColor") ?? "") ?? .colorful
        // Swiping switches tabs now; moved over once for everyone.
        if defaults.bool(forKey: "swipeTabsV2") {
            musicGesture = MusicGesture(rawValue: defaults.string(forKey: "musicGesture") ?? "") ?? .tabs
        } else {
            defaults.set(true, forKey: "swipeTabsV2")
            defaults.set(MusicGesture.tabs.rawValue, forKey: "musicGesture")
            musicGesture = .tabs
        }
        lyricsOffset = defaults.object(forKey: "lyricsOffset") as? Double ?? 0
        mediaSource = MediaSourceChoice(rawValue: defaults.string(forKey: "mediaSource") ?? "") ?? .auto
        keepAwakeIcon = defaults.object(forKey: "keepAwakeIcon") as? Bool ?? true
        keepAwakeLimitHours = defaults.object(forKey: "keepAwakeLimitHours") as? Int ?? 0
        keepAwakeScreenOffWhenClosed = defaults.object(forKey: "keepAwakeScreenOffWhenClosed") as? Bool ?? true
        batteryInHeader = defaults.object(forKey: "batteryInHeader") as? Bool ?? true
        batteryShowPercent = defaults.object(forKey: "batteryShowPercent") as? Bool ?? true
        showSource = defaults.object(forKey: "showSource") as? Bool ?? true
        lyricsColorMode = LyricsColorMode(rawValue: defaults.string(forKey: "lyricsColorMode") ?? "") ?? .cover
        lyricsFixedColor = defaults.string(forKey: "lyricsFixedColor") ?? "#FFD60A"
        hapticLevel = defaults.object(forKey: "hapticLevel") as? Int ?? TrackpadHaptics.levels
        albumTint = defaults.object(forKey: "albumTint") as? Bool ?? true
        lyricsLarge = defaults.object(forKey: "lyricsLarge") as? Bool ?? true
        shareService = ShareService(rawValue: defaults.string(forKey: "shareService") ?? "") ?? .airdrop
        calendarDaysAhead = defaults.object(forKey: "calendarDaysAhead") as? Int ?? 14
        calendarShowAllDay = defaults.object(forKey: "calendarShowAllDay") as? Bool ?? true
        calendarCountdown = defaults.object(forKey: "calendarCountdown") as? Bool ?? true
        claudeDoneSound = defaults.string(forKey: "claudeDoneSound") ?? "Glass"
        calendarLeadMinutes = defaults.object(forKey: "calendarLeadMinutes") as? Int ?? 10
        colorfulAccents = defaults.object(forKey: "colorfulAccents") as? Bool ?? true
        accentMode = AccentMode(rawValue: defaults.string(forKey: "accentMode") ?? "") ?? .cover
        accentFixedColor = defaults.string(forKey: "accentFixedColor") ?? "#FF9F0A"
        islandTintColor = defaults.string(forKey: "islandTintColor") ?? "#1C1C3A"
        notchHeightAdjust = defaults.object(forKey: "notchHeightAdjust") as? Double ?? 0
        islandWidth = defaults.object(forKey: "islandWidth") as? Double ?? 540
        islandHeight = defaults.object(forKey: "islandHeight") as? Double ?? 150
        islandCornerRadius = defaults.object(forKey: "islandCornerRadius") as? Double ?? 34
        islandShadow = defaults.object(forKey: "islandShadow") as? Double ?? 0.45
        islandBorder = defaults.bool(forKey: "islandBorder")
        fontDesign = IslandFontDesign(rawValue: defaults.string(forKey: "fontDesign") ?? "") ?? .standard
        boldText = defaults.bool(forKey: "boldText")
        visualizerColor = VisualizerColorMode(rawValue: defaults.string(forKey: "visualizerColor") ?? "") ?? .cover
        // Page dots (like Pro Notch) become the look once for everyone.
        if defaults.bool(forKey: "headerPageDotsV2") {
            headerIconStyle = HeaderIconStyle(rawValue: defaults.string(forKey: "headerIconStyle") ?? "") ?? .pageDots
        } else {
            defaults.set(true, forKey: "headerPageDotsV2")
            defaults.set(HeaderIconStyle.pageDots.rawValue, forKey: "headerIconStyle")
            headerIconStyle = .pageDots
        }
        headerActiveLabel = defaults.object(forKey: "headerActiveLabel") as? Bool ?? true
        headerLiveInfo = defaults.object(forKey: "headerLiveInfo") as? Bool ?? true
        headerStatusGroup = defaults.object(forKey: "headerStatusGroup") as? Bool ?? true
        calculatorHistory = defaults.stringArray(forKey: "calculatorHistory") ?? []
    }

    var isGerman: Bool {
        switch language {
        case .de: return true
        case .en: return false
        case .system: return Locale.preferredLanguages.first?.hasPrefix("de") ?? false
        }
    }

    func isEnabled(_ moduleID: String) -> Bool { !disabledModules.contains(moduleID) }

    func setEnabled(_ moduleID: String, _ enabled: Bool) {
        if enabled { disabledModules.remove(moduleID) } else { disabledModules.insert(moduleID) }
    }
}

/// Picks the German or English string according to the language setting.
/// Kept as plain code (no string catalog) so the language can switch live.
func L(_ de: String, _ en: String) -> String {
    AppSettings.shared.isGerman ? de : en
}

extension Color {
    /// "#RRGGBB" → colour; nil if the string is not a hex colour.
    init?(hex: String) {
        let digits = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        guard digits.count == 6, let value = UInt32(digits, radix: 16) else { return nil }
        self.init(.sRGB, red: Double((value >> 16) & 0xFF) / 255, green: Double((value >> 8) & 0xFF) / 255,
                  blue: Double(value & 0xFF) / 255)
    }

    var hexString: String {
        guard let rgb = NSColor(self).usingColorSpace(.sRGB) else { return "#FFFFFF" }
        return String(format: "#%02X%02X%02X", Int(rgb.redComponent * 255), Int(rgb.greenComponent * 255),
                      Int(rgb.blueComponent * 255))
    }
}
