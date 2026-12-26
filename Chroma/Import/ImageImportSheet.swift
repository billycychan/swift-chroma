import ChromaCore
import SwiftUI

struct ImageImportSheet: View {
    let url: URL
    let model: StudioModel
    @Environment(\.dismiss) private var dismiss
    @State private var result: ExtractedPalette?
    @State private var failure: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Colors from image").font(.title2.bold())
            Text(url.lastPathComponent).lineLimit(1).truncationMode(.middle).foregroundStyle(.secondary)
            if let result {
                HStack(spacing: 4) {
                    ForEach(result.palette.colors.indices, id: \.self) { index in
                        let color = result.palette.colors[index]
                        VStack(spacing: 8) {
                            color.display.frame(height: 110).clipShape(.rect(cornerRadius: 9))
                            Text(color.hex).font(.caption.monospaced())
                            Text(index < result.sampledCount ? "Sampled" : "Generated")
                                .font(.caption2).foregroundStyle(.secondary)
                        }
                    }
                }
                Text(
                    "Applying this palette resets interface colors and clears locks. You can undo this change."
                )
                .foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            } else if let failure {
                Label(failure, systemImage: "exclamationmark.triangle").foregroundStyle(.secondary)
            } else {
                ProgressView("Finding colors…").frame(maxWidth: .infinity)
            }
            HStack {
                Spacer()
                Button("Cancel") { dismiss() }.keyboardShortcut(.cancelAction)
                Button("Use Palette") {
                    guard let result else { return }
                    model.load(result.palette, title: "From image")
                    dismiss()
                }.disabled(result == nil).keyboardShortcut(.defaultAction)
            }
        }.padding(24).frame(width: 490)
            .task {
                do {
                    let extraction = try await ImageSampler.read(url)
                    try Task.checkCancellation()
                    result = extraction
                } catch {
                    if !Task.isCancelled { failure = error.localizedDescription }
                }
            }
    }
}
