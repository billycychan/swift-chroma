import ChromaCore
import SwiftUI

enum GalleryControl: String, CaseIterable {
    case automatic = "Automatic button"
    case plain = "Plain button"
    case borderless = "Borderless button"
    case bordered = "Bordered button"
    case prominent = "Prominent button"
    case link = "Link button"
    case glass = "Glass"
    case glassProminent = "Prominent glass"
    case clear = "Clear glass"
    case tintedClear = "Tinted clear glass"
    case capsule = "Capsule button"
    case circle = "Circular button"
    case rounded = "Rounded rectangle"
    case disabledButton = "Disabled button"
    case mini = "Mini"
    case small = "Small"
    case regular = "Regular"
    case large = "Large"
    case extraLarge = "Extra large"
    case toggle = "Switch · On"
    case off = "Switch · Off"
    case disabled = "Switch · Disabled"
    case check = "Checkbox · Checked"
    case unchecked = "Checkbox · Unchecked"
    case button = "Button toggle"
    case radio = "Radio group"
    case segment = "Segmented"
    case popup = "Pop-up button"
    case menu = "Menu picker"
    case plainField = "Plain text field"
    case roundField = "Rounded text field"
    case squareField = "Square text field"
    case secureField = "Secure field"
    case fieldDate = "Date field"
    case stepDate = "Date stepper"
    case date = "Date picker"
    case calendar = "Graphical date"
    case time = "Time picker"
    case slider = "Slider"
    case steps = "Stepped slider"
    case stepper = "Stepper"
    case linear = "Linear progress"
    case circular = "Circular progress"
    case spinner = "Indeterminate"
    case line = "Automatic gauge"
    case accessory = "Accessory linear"
    case accessoryCapacity = "Accessory linear capacity"
    case gauge = "Linear capacity"
    case ring = "Circular gauge"
    case capacity = "Capacity gauge"
    case material = "Regular material"
    case thin = "Thin material"
    case thick = "Thick material"
    case ultraThin = "Ultra thin material"
    case ultraThick = "Ultra thick material"

    @MainActor @ViewBuilder func preview(tint: Color) -> some View {
        switch self {
        case .automatic: Button("Save") {}.buttonStyle(.automatic)
        case .plain: Button("Save") {}.buttonStyle(.plain)
        case .borderless: Button("Save") {}.buttonStyle(.borderless)
        case .bordered: Button("Save") {}.buttonStyle(.bordered)
        case .prominent: save
        case .link: Button("Save") {}.buttonStyle(.link)
        case .glass: Button("Save") {}.buttonStyle(.glass)
        case .glassProminent: Button("Save") {}.buttonStyle(.glassProminent)
        case .clear: Button("Save") {}.buttonStyle(.glass(.clear))
        case .tintedClear: Button("Save") {}.buttonStyle(.glass(.clear.tint(tint)))
        case .capsule: save.buttonBorderShape(.capsule)
        case .circle:
            Button("Add", systemImage: "plus") {}.labelStyle(.iconOnly).buttonStyle(.borderedProminent)
                .buttonBorderShape(.circle)
        case .rounded: save.buttonBorderShape(.roundedRectangle(radius: 5))
        case .disabledButton: save.disabled(true)
        case .mini: save.controlSize(.mini)
        case .small: save.controlSize(.small)
        case .regular: save.controlSize(.regular)
        case .large: save.controlSize(.large)
        case .extraLarge: save.controlSize(.extraLarge)
        case .toggle, .off, .disabled:
            Toggle("Sync", isOn: .constant(self != .off)).toggleStyle(.switch).disabled(self == .disabled)
        case .check, .unchecked: Toggle("Sync", isOn: .constant(self == .check)).toggleStyle(.checkbox)
        case .button: Toggle("Sync", isOn: .constant(true)).toggleStyle(.button)
        case .radio: picker.pickerStyle(.radioGroup)
        case .segment: picker.pickerStyle(.segmented)
        case .popup: picker.pickerStyle(.automatic)
        case .menu: picker.pickerStyle(.menu)
        case .plainField: field.textFieldStyle(.plain)
        case .roundField: field.textFieldStyle(.roundedBorder)
        case .squareField: field.textFieldStyle(.squareBorder)
        case .secureField: SecureField("Password", text: .constant("sample")).textFieldStyle(.roundedBorder)
        case .fieldDate: datePicker.datePickerStyle(.field)
        case .stepDate: datePicker.datePickerStyle(.stepperField)
        case .date: datePicker.datePickerStyle(.compact)
        case .calendar: datePicker.datePickerStyle(.graphical)
        case .time: DatePicker("Start", selection: .constant(Self.start), displayedComponents: .hourAndMinute)
        case .slider: Slider(value: .constant(0.6))
        case .steps: Slider(value: .constant(0.6), in: 0...1, step: 0.2)
        case .stepper: Stepper("3 stops", value: .constant(3), in: 1...5)
        case .linear: ProgressView(value: 0.6).progressViewStyle(.linear)
        case .circular: ProgressView(value: 0.6).progressViewStyle(.circular)
        case .spinner: ProgressView().controlSize(.small)
        case .line: gauge.gaugeStyle(.automatic)
        case .accessory: gauge.gaugeStyle(.accessoryLinear)
        case .accessoryCapacity: gauge.gaugeStyle(.accessoryLinearCapacity)
        case .gauge: gauge.gaugeStyle(.linearCapacity)
        case .ring: gauge.gaugeStyle(.accessoryCircular)
        case .capacity: gauge.gaugeStyle(.accessoryCircularCapacity)
        case .material: surface(.regularMaterial)
        case .thin: surface(.thinMaterial)
        case .thick: surface(.thickMaterial)
        case .ultraThin: surface(.ultraThinMaterial)
        case .ultraThick: surface(.ultraThickMaterial)
        }
    }

    private static let start = Date(timeIntervalSince1970: 1_781_524_800)
    @MainActor private var field: some View { TextField("Route", text: .constant("Alpine lake")) }
    @MainActor private var datePicker: some View {
        DatePicker("Start", selection: .constant(Self.start), displayedComponents: .date).labelsHidden()
    }
    @MainActor private var save: some View { Button("Save") {}.buttonStyle(.borderedProminent) }
    @MainActor private var picker: some View {
        Picker("View", selection: .constant(0)) {
            Text("Map").tag(0)
            Text("List").tag(1)
        }.labelsHidden()
    }
    @MainActor private var gauge: some View {
        Gauge(value: 0.6) {
            Text("Distance")
        } currentValueLabel: {
            Text("60%")
        }
    }
    @MainActor private func surface(_ material: Material) -> some View {
        Text("Trail guide").padding(10).frame(maxWidth: .infinity).background(
            material, in: .rect(cornerRadius: 8)
        ).padding(6).background(.tint, in: .rect(cornerRadius: 10))
    }
}

extension GallerySection {
    static let native = Self(
        "Native SwiftUI · macOS",
        GalleryControl.allCases.map {
            .init($0.rawValue, .init(content: .native($0)))
        })
}
