import SwiftUI

struct ContrastValue: View {
    let ratio: Double
    private var passes: Bool { ratio >= 4.5 }

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: passes ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                .foregroundStyle(passes ? .green : .orange)
            Text("\(ratio, format: .number.precision(.fractionLength(2))):1")
                .monospacedDigit()
        }
        .font(.callout)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(
            "\(ratio, format: .number.precision(.fractionLength(2))) to one, \(passes ? "passes" : "fails") AA for normal text"
        )
    }
}
