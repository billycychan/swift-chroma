import ChromaCore

enum StudioCanvas: String, CaseIterable {
    case summit = "Summit"
    case gallery = "Gallery"
}

struct GalleryInspection {
    var scenario = GalleryScenario.account
    var token = Token.actionPrimary
    var highlighting = false
    var hovered: Token?
    var focused: Token?
    var reveal: Reveal?

    struct Reveal: Equatable {
        let path: [Int]
        let appearance: Appearance
        let sequence: Int
    }

    var activeToken: Token? { hovered ?? focused ?? (highlighting ? token : nil) }
}

extension StudioModel {
    var canvasToken: Token { canvas == .gallery ? gallery.token : inspectedToken }
    var canvasVisibleTokens: Set<Token> { canvas == .gallery ? gallery.scenario.scene.roles : visibleTokens }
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
        let current = gallery.scenario
        guard
            let scene = ([current] + GalleryScenario.allCases).first(where: { $0.placement(of: token) != nil }
            ),
            let path = scene.placement(of: token)
        else { return }
        canvas = .gallery
        gallery.scenario = scene
        inspectCanvas(token, in: appearance)
        gallery.reveal = .init(path: path, appearance: appearance, sequence: tokenRevealRequest)
    }
}
