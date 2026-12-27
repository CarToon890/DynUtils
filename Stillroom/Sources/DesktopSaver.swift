import AppKit
import IOKit.pwr_mgt

/// An app-owned presentation, never a replacement for the macOS lock screen.
@MainActor
final class DesktopSaver {
    static let delays = [0, 1, 2, 5, 10, 15, 30]
    private var windows: [NSWindow] = []

    static func idleThresholdReached(delay: Int, idleSeconds: TimeInterval,
                                     sinceReset: TimeInterval, systemSleepMinutes: Int?) -> Bool {
        guard delays.contains(delay), delay > 0,
              systemSleepMinutes.map({ delay < $0 }) ?? true else { return false }
        let threshold = Double(delay) * 60
        return idleSeconds >= threshold && sinceReset >= threshold
    }

    /// True once the user has touched anything after the first half second, which belongs to the click or key that started it.
    nonisolated static func inputArrived(idleSeconds: TimeInterval, sinceStart: TimeInterval) -> Bool {
        sinceStart - idleSeconds > 0.5
    }

    static var idleSeconds: TimeInterval {
        let types: [CGEventType] = [.keyDown, .keyUp, .flagsChanged, .mouseMoved, .leftMouseDown,
                                    .rightMouseDown, .otherMouseDown, .leftMouseDragged,
                                    .rightMouseDragged, .otherMouseDragged, .scrollWheel, .tabletPointer]
        return types.map {
            CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: $0)
        }.min() ?? 0
    }

    static var mediaKeepsDisplayAwake: Bool {
        var raw: Unmanaged<CFDictionary>?
        guard IOPMCopyAssertionsStatus(&raw) == kIOReturnSuccess,
              let values = raw?.takeRetainedValue() as? [String: NSNumber] else { return true }
        return ["PreventUserIdleDisplaySleep", "NoDisplaySleepAssertion", "PreventSystemSleep"]
            .contains { values[$0]?.intValue ?? 0 > 0 }
    }

    static func readDisplaySleepMinutes() -> Int? {
        let command = Process()
        command.executableURL = URL(fileURLWithPath: "/usr/bin/pmset")
        command.arguments = ["-g"]
        let output = Pipe()
        command.standardOutput = output
        command.standardError = FileHandle.nullDevice
        guard (try? command.run()) != nil else { return nil }
        let data = output.fileHandleForReading.readDataToEndOfFile()
        let lines = String(decoding: data, as: UTF8.self).split(separator: "\n")
        for line in lines {
            let fields = line.split(whereSeparator: \.isWhitespace)
            if fields.count >= 2, fields[0] == "displaysleep",
               let minutes = Int(fields[1]), minutes > 0 { return minutes }
        }
        return nil
    }
    private var inputMonitor: Any?
    private var inputTimer: Timer?
    private var startedAt: TimeInterval = 0
    private weak var previousKeyWindow: NSWindow?
    private var previousApp: NSRunningApplication?
    var isRunning: Bool { !windows.isEmpty }
    var onDismiss: (() -> Void)?

    func show(_ scene: Wallpaper) -> Bool {
        guard !isRunning else { return true }
        let screens = NSScreen.screens
        guard !screens.isEmpty else { return false }
        let presentations: [(NSScreen, NSImage)] = screens.compactMap { screen in
            let ratio = screen.frame.width / max(screen.frame.height, 1)
            guard let url = scene.url(for: .auto, aspectRatio: ratio),
                  let image = NSImage(contentsOf: url) else { return nil }
            return (screen, image)
        }
        guard presentations.count == screens.count else { return false }

        previousKeyWindow = NSApp.keyWindow
        previousApp = NSWorkspace.shared.frontmostApplication
        windows = presentations.map { screen, image in
            let window = SaverWindow(contentRect: screen.frame, styleMask: [.borderless, .nonactivatingPanel],
                                     backing: .buffered, defer: false, screen: screen)
            window.setFrame(screen.frame, display: false)
            window.title = "DynUtils Screen Saver"
            window.isReleasedWhenClosed = false
            window.backgroundColor = .black
            // Above the Dock and the menu bar. macOS keeps its lock screen higher still.
            window.level = .screenSaver
            window.hidesOnDeactivate = false
            window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
            window.acceptsMouseMovedEvents = true
            let imageView = NSImageView(frame: CGRect(origin: .zero, size: screen.frame.size))
            imageView.image = image
            imageView.imageScaling = .scaleProportionallyUpOrDown
            imageView.setAccessibilityLabel(scene.title + " screen saver. Press Escape to exit.")
            window.contentView = imageView
            return window
        }

        let mask: NSEvent.EventTypeMask = [.keyDown, .leftMouseDown, .rightMouseDown, .otherMouseDown,
                                          .mouseMoved, .leftMouseDragged, .rightMouseDragged, .scrollWheel, .flagsChanged]
        startedAt = ProcessInfo.processInfo.systemUptime
        inputMonitor = NSEvent.addLocalMonitorForEvents(matching: mask) { [weak self] event in
            let dismissed = MainActor.assumeIsolated {
                guard let self, self.isRunning else { return false }
                // An event delivered here is new by itself; only the starting click or key is skipped.
                if Self.inputArrived(idleSeconds: 0, sinceStart: ProcessInfo.processInfo.systemUptime - self.startedAt) {
                    self.stop(restoreFocus: true)
                }
                return true
            }
            return dismissed ? nil : event
        }
        // Events can still go elsewhere, for example when another app takes the keyboard while this
        // is showing. The system's idle clock sees all input, so the display is never left covered.
        let timer = Timer(timeInterval: 0.1, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.stopAfterInput() }
        }
        RunLoop.main.add(timer, forMode: .common)
        inputTimer = timer

        // macOS does not let a background app take the front, so the panel takes the keyboard without it.
        for window in windows { window.orderFrontRegardless() }
        let primaryFrame = NSScreen.main?.frame
        (windows.first { $0.frame == primaryFrame } ?? windows.first)?.makeKeyAndOrderFront(nil)
        return true
    }

    private func stopAfterInput() {
        let elapsed = ProcessInfo.processInfo.systemUptime - startedAt
        if Self.inputArrived(idleSeconds: Self.idleSeconds, sinceStart: elapsed) { stop(restoreFocus: true) }
    }

    func stop(restoreFocus: Bool) {
        guard isRunning else { return }
        inputTimer?.invalidate()
        inputTimer = nil
        if let inputMonitor {
            NSEvent.removeMonitor(inputMonitor)
            self.inputMonitor = nil
        }
        let active = windows
        windows.removeAll()
        for window in active { window.orderOut(nil); window.close() }
        if restoreFocus {
            if let previousApp, previousApp.processIdentifier != ProcessInfo.processInfo.processIdentifier {
                previousApp.activate()
            } else {
                previousKeyWindow?.makeKeyAndOrderFront(nil)
            }
        }
        previousApp = nil
        previousKeyWindow = nil
        onDismiss?()
    }
}

private final class SaverWindow: NSPanel {
    override var canBecomeKey: Bool { true }
}
