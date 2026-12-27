import ChromaIntelligence
import SwiftUI

struct PromptBar: View {
    @Bindable var model: StudioModel
    @State private var replacement: String?
    let review: (DirectionProposal) -> Void

    var body: some View {
        switch model.availability {
        case .available:
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 12) {
                    Menu("Examples", systemImage: "sparkles") {
                        ForEach(StudioModel.promptExamples, id: \.self) { example in
                            Button(example) {
                                if model.hasCustomPrompt {
                                    replacement = example
                                } else {
                                    model.usePromptExample(example)
                                }
                            }
                        }
                    }
                    .fixedSize()
                    .disabled(model.isGenerating)
                    .help("Fill the description without sending it")
                    .confirmationDialog(
                        "Replace your description?",
                        isPresented: Binding(
                            get: { replacement != nil },
                            set: { if !$0 { replacement = nil } }
                        ), titleVisibility: .visible, presenting: replacement
                    ) { example in
                        Button("Replace Description", role: .destructive) {
                            model.usePromptExample(example, replacingDraft: true)
                        }
                        Button("Cancel", role: .cancel) {}
                    } message: { example in
                        Text(example)
                    }
                    TextField("Describe a palette, like a quiet ocean at dusk", text: $model.prompt)
                        .textFieldStyle(.plain)
                        .accessibilityLabel("Palette description")
                        .onSubmit { model.submit(review: review) }
                    if model.isGenerating {
                        ProgressView().controlSize(.small).accessibilityLabel("Creating palette")
                        Button("Cancel", action: model.cancel)
                            .keyboardShortcut(.cancelAction)
                    }
                    Button(model.isGenerating ? "Replace" : "Create with AI") {
                        model.submit(review: review)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .disabled(!model.canSubmit)
                    .help("Interpret the description on this Mac")
                }
                .padding(12)
                .background(.background.secondary, in: .rect(cornerRadius: 16))
                .overlay {
                    RoundedRectangle(cornerRadius: 16).stroke(.primary.opacity(0.11)).allowsHitTesting(false)
                }
                if model.promptBase != nil || model.harmony != nil {
                    HStack {
                        if let color = model.promptBase {
                            Circle().fill(color.display).stroke(.primary.opacity(0.1)).frame(
                                width: 12, height: 12)
                            Text("Base \(color.hex)")
                            if model.locked.contains(2) { Text("Middle swatch locked") }
                        }
                        if let harmony = model.harmony { Text(harmony.name) }
                    }.font(.caption).foregroundStyle(.secondary)
                }
                if let failure = model.failure {
                    Label(message(for: failure), systemImage: "exclamationmark.triangle")
                        .foregroundStyle(.secondary)
                }
            }
        case .unavailable(let reason):
            HStack {
                Label(message(for: reason), systemImage: "info.circle")
                    .foregroundStyle(.secondary)
                Spacer()
                Button("Check Again", action: model.refreshAvailability)
            }
        }
    }

    private func message(for reason: IntelligenceAvailability.Reason) -> String {
        switch reason {
        case .unsupportedDevice:
            "This Mac doesn’t support Apple Intelligence. Use Generate for a new palette."
        case .disabled: "Turn on Apple Intelligence in System Settings to create palettes from text."
        case .preparing: "Apple Intelligence is getting ready. You can still use Generate."
        case .unsupportedLanguage:
            "Apple Intelligence doesn’t support this language. You can still use Generate."
        case .unknown: "AI is unavailable. Use Generate for a new palette."
        }
    }

    private func message(for error: IntentError) -> String {
        switch error {
        case .unavailable(let reason): message(for: reason)
        case .invalidResponse: "The suggested colors were invalid. Try a different description."
        case .refused: "Apple Intelligence couldn’t use that description. Try rephrasing it."
        case .promptTooLong: "Shorten the description and try again."
        case .generationFailed: "Couldn’t create a palette. Try again or use Generate."
        }
    }
}
