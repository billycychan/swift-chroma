import AppKit
import SwiftUI

struct CopyButton<Content: View>: View {
    let value: String
    @ContentBuilder let label: (String?) -> Content
    @State private var status: String?

    var body: some View {
        Button {
            let pasteboard = NSPasteboard.general
            pasteboard.clearContents()
            let copied = pasteboard.setString(value, forType: .string)
            status = copied ? "Copied" : "Copy failed"
            AccessibilityNotification.Announcement(
                copied ? (value.count > 32 ? "Copied code" : "Copied \(value)") : "Copy failed"
            ).post()
        } label: {
            label(status)
        }
        .onChange(of: value) { status = nil }
        .task(id: status) {
            guard status != nil else { return }
            do {
                try await Task.sleep(for: .seconds(1.5))
                status = nil
            } catch { return }
        }
    }
}
