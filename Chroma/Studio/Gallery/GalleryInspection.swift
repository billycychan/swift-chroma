import ChromaCore

enum StudioCanvas: String, CaseIterable {
    case summit = "Summit"
    case gallery = "Gallery"
}

struct GalleryInspection {
    var token = Token.actionPrimary
    var highlighting = false
    var hovered: Token?
    var focused: Token?
    var reveal: Reveal?

    struct Reveal: Equatable {
        let section: String
        let index: Int
        let appearance: Appearance
        let sequence: Int
    }

    var activeToken: Token? { hovered ?? focused ?? (highlighting ? token : nil) }
}

extension StudioModel {
    var canvasToken: Token { canvas == .gallery ? gallery.token : inspectedToken }
    var canvasVisibleTokens: Set<Token> { canvas == .gallery ? GallerySection.roles : visibleTokens }
    var canvasPaintsMac: Bool { canvas == .gallery || desktop }

    var canvasHoveredToken: Token? {
        get { canvas == .gallery ? gallery.hovered : hoveredToken }
        set {
            if canvas == .gallery { gallery.hovered = newValue } else { hoveredToken = newValue }
        }
    }

    func inspectCanvas(_ token: Token, in appearance: Appearance, revealInBrowser: Bool = true) {
        guard canvas == .gallery else {
            inspect(token, in: appearance, revealInBrowser: revealInBrowser)
            return
        }
        focusedSource = false
        gallery.token = token
        gallery.highlighting = true
        gallery.hovered = nil
        gallery.focused = nil
        self.appearance = appearance
        focusedCanvas = false
        if revealInBrowser { tokenRevealRequest += 1 }
    }

    func clearGalleryInspection() {
        gallery.highlighting = false
        gallery.hovered = nil
        gallery.focused = nil
    }

    func showInGallery(_ token: Token) {
        for section in GallerySection.catalog {
            if let index = section.samples.firstIndex(where: { $0.node.roles.contains(token) }) {
                canvas = .gallery
                inspectCanvas(token, in: appearance)
                jumpToGallery(section, index: index)
                return
            }
        }
    }

    func jumpToGallery(_ section: GallerySection, index: Int = 0) {
        gallery.reveal = .init(
            section: section.title, index: index, appearance: appearance,
            sequence: (gallery.reveal?.sequence ?? 0) + 1)
    }
}
