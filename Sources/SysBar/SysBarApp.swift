import SwiftUI

@main
struct SysBarApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // Settings is presented via AppDelegate in a dedicated window so it
        // can receive keyboard focus; this empty scene satisfies the App protocol.
        Settings {
            EmptyView()
        }
    }
}
