import AppKit
import LiveSwapCore

MainActor.assumeIsolated {
    let app = NSApplication.shared
    let delegate = LiveSwapAppDelegate()
    app.delegate = delegate
    withExtendedLifetime(delegate) {
        app.run()
    }
}
