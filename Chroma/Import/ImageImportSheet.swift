import ChromaCore
import SwiftUI

struct ImageImportSheet: View {
    let url: URL
    let model: StudioModel
    @Environment(\.dismiss) private var dismiss
    @State private var selected = 0
    @State private var proposal: DirectionProposal?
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
                            Button {
                                selected = index
                            } label: {
                                color.display.frame(height: 110).overlay {
                                    if selected == index {
                                        Image(systemName: "checkmark.circle.fill").font(.title)
                                            .foregroundStyle(color.ink)
                                    }
                                }.clipShape(.rect(cornerRadius: 9))
                            }.buttonStyle(.plain).accessibilityLabel("Use \(color.hex) as brand seed")
                                .accessibilityAddTraits(selected == index ? .isSelected : [])
                            Text(color.hex).font(.caption.monospaced())
                            Text(index < result.sampledCount ? "Sampled" : "Generated")
                                .font(.caption2).foregroundStyle(.secondary)
                        }
                    }
                }
                Text(
                    "Choose a seed for three brand directions, or keep the extracted palette in its original order."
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
                Button("Review Directions…") {
                    guard let result else { return }
                    proposal = DirectionProposal(
                        seed: result.palette.colors[selected], source: result.palette, recommended: nil,
                        title: "From image")
                }.disabled(result == nil).keyboardShortcut(.defaultAction)
            }
        }.padding(24).frame(width: 490)
            .sheet(item: $proposal) { candidate in
                DirectionReview(model: model, proposal: candidate, applied: { dismiss() })
            }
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
