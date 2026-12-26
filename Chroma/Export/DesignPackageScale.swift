import ChromaCore

extension DesignPackage {
    /// Static art colors never change with appearance. Emit the exact source separately.
    var scaleSource: String {
        var source = "\nextension Theme {\n    public static let scale = Scales()\n"
        source += "    public struct Scales: Sendable {\n"
        for family in BrandFamily.allCases {
            source += "        public let \(family.rawValue) = \(family.rawValue.capitalized)Scale()\n"
        }
        source += "    }\n"
        for family in BrandFamily.allCases {
            let scale = system.foundations.scale(family)
            source += "    public struct \(family.rawValue.capitalized)Scale: Sendable {\n"
            source += "        public var source: Color { tone\(TonalScale.levels[scale.sourceIndex]) }\n"
            for (level, rgb) in zip(TonalScale.levels, scale.colors) {
                let components =
                    "red: \(rgb.red) / 255.0, green: \(rgb.green) / 255.0, blue: \(rgb.blue) / 255.0"
                source += "        public var tone\(level): Color { Color(.sRGB, \(components)) }\n"
            }
            source += "    }\n"
        }
        return source + "}\n"
    }
}
