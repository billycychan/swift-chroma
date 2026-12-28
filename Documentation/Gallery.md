# Gallery coverage

In **Gallery**, use **Jump to** to select a family. To find which examples use a role, search the [sample matrix](#sample-matrix) for its path, such as `action.primary`.

Each row is available in Light, Dark, Light High and Dark High. Every example sits on `background.primary`. The table lists additional explicit paints, including any nested background. Native SwiftUI controls receive `action.tint`. macOS decides which parts use it and applies its own system settings to internal colors and materials.

The custom examples show the palette in fixed visual states. UIKit previews approximate their iOS counterparts. They do not run UIKit or reproduce platform event handling. The catalog covers common app controls. It omits system-owned experiences such as keyboards, web content, permission prompts, platform-specific styles for watchOS and tvOS, and some combinations of style and state.

The inventory follows the [component guidelines](https://sosumi.ai/design/human-interface-guidelines/components), [SwiftUI controls](https://sosumi.ai/documentation/swiftui/controls-and-indicators), [button styles](https://sosumi.ai/documentation/swiftui/primitivebuttonstyle), [picker styles](https://sosumi.ai/documentation/swiftui/pickerstyle), [list styles](https://sosumi.ai/documentation/swiftui/liststyle), [UIKit button configurations](https://sosumi.ai/documentation/uikit/uibutton/configuration-swift.struct) and [control states](https://sosumi.ai/documentation/uikit/uicontrol/state-swift.struct).

## Audit scope

| Family | Coverage and limits |
|---|---|
| [UIKit controls](https://sosumi.ai/documentation/uikit/views-and-controls) | The twelve button configurations each show default, hovered, pressed, focused, selected, disabled and loading examples. Pressed represents UIKit highlighting. Hover and loading are visual treatments. Glass uses the Mac material. |
| [Cells](https://sosumi.ai/documentation/uikit/uilistcontentconfiguration-swift.struct) | The catalog separates [accessories](https://sosumi.ai/documentation/uikit/uicellaccessory-swift.struct) from [cell states](https://sosumi.ai/documentation/uikit/uicellconfigurationstate-swift.struct). Drag, drop, reorder and swipe are still previews. |
| [Bar buttons](https://sosumi.ai/documentation/uikit/uibarbuttonitem/systemitem) and [tab items](https://sosumi.ai/documentation/uikit/uitabbaritem/systemitem) | Bar icons show enabled, highlighted and disabled colors. Tabs pair unselected and selected labels. SF Symbols stand in for UIKit artwork. Layout spacers have no paint. |
| Input | Includes [search styles](https://sosumi.ai/documentation/uikit/uisearchbar/style), [date modes](https://sosumi.ai/documentation/uikit/uidatepicker/mode), [paste modes](https://sosumi.ai/documentation/uikit/uipastecontrol/displaymode), [slider tracks](https://sosumi.ai/documentation/uikit/uislider/trackconfiguration-swift.struct) and [page backgrounds](https://sosumi.ai/documentation/uikit/uipagecontrol/backgroundstyle-swift.enum). No sample reads the clipboard. |
| [SwiftUI styles](https://sosumi.ai/documentation/swiftui/view-styles) | Native references include [forms](https://sosumi.ai/documentation/swiftui/formstyle), [control groups](https://sosumi.ai/documentation/swiftui/controlgroupstyle), [labels](https://sosumi.ai/documentation/swiftui/labelstyle) and [symbol rendering](https://sosumi.ai/documentation/swiftui/symbolrenderingmode). The bordered field falls back to square on macOS 26. The iOS rounded editor is a custom preview. |
| [Text](https://sosumi.ai/documentation/swiftui/text-input-and-output) and layout | Includes font weights and widths, [line patterns](https://sosumi.ai/documentation/swiftui/text/linestyle/pattern), [tabs](https://sosumi.ai/documentation/swiftui/tabviewstyle), [split views](https://sosumi.ai/documentation/swiftui/navigationsplitviewstyle) and [table styles](https://sosumi.ai/documentation/swiftui/tablestyle). Image loading phases use local symbols. |

## Sample matrix

Run `./Scripts/build.sh` followed by `./Scripts/gallery-matrix.sh` to regenerate the table. The script checks role coverage, duplicate names within sections and empty custom samples.

| Section | Component, style or state | Explicit roles |
|---|---|---|
| Buttons | Plain | text.primary |
| Buttons | Borderless | action.tint |
| Buttons | Gray · UIKit | fill.secondary, text.primary |
| Buttons | Tinted · UIKit | action.tint, fill.tertiary |
| Buttons | Bordered | border.standard, surface.secondary, text.primary |
| Buttons | Bordered tinted · UIKit | action.tint, fill.quaternary |
| Buttons | Bordered prominent | action.onPrimary, action.primary, border.strong |
| Buttons | Filled · UIKit | action.onPrimary, action.primary |
| Buttons | Secondary | action.onSecondary, action.secondary |
| Buttons | Destructive | action.destructive, fill.quaternary |
| Buttons | Link | action.tint |
| Buttons | Icon only · Circle | action.onPrimary, action.primary |
| Buttons | Icon and label · Capsule | action.tint |
| Buttons | Subtitle | action.tint, border.subtle, surface.card, text.primary, text.secondary |
| Buttons | Edit and paste | action.tint |
| Buttons | Help and rename | action.tint |
| Button states | Default | action.onPrimary, action.primary |
| Button states | Hovered | action.onPrimary, action.primary, border.strong |
| Button states | Pressed | action.onSecondary, action.secondary |
| Button states | Focused | action.onPrimary, action.primary, border.focus |
| Button states | Selected | action.onPrimary, action.primary |
| Button states | Disabled | action.disabled, text.disabled |
| Button states | Loading | action.onPrimary, action.primary |
| Native SwiftUI · macOS | Automatic button | System rendering with action.tint |
| Native SwiftUI · macOS | Plain button | System rendering with action.tint |
| Native SwiftUI · macOS | Borderless button | System rendering with action.tint |
| Native SwiftUI · macOS | Bordered button | System rendering with action.tint |
| Native SwiftUI · macOS | Prominent button | System rendering with action.tint |
| Native SwiftUI · macOS | Link button | System rendering with action.tint |
| Native SwiftUI · macOS | Glass | System rendering with action.tint |
| Native SwiftUI · macOS | Prominent glass | System rendering with action.tint |
| Native SwiftUI · macOS | Clear glass | System rendering with action.tint |
| Native SwiftUI · macOS | Tinted clear glass | System rendering with action.tint |
| Native SwiftUI · macOS | Capsule button | System rendering with action.tint |
| Native SwiftUI · macOS | Circular button | System rendering with action.tint |
| Native SwiftUI · macOS | Rounded rectangle | System rendering with action.tint |
| Native SwiftUI · macOS | Disabled button | System rendering with action.tint |
| Native SwiftUI · macOS | Mini | System rendering with action.tint |
| Native SwiftUI · macOS | Small | System rendering with action.tint |
| Native SwiftUI · macOS | Regular | System rendering with action.tint |
| Native SwiftUI · macOS | Large | System rendering with action.tint |
| Native SwiftUI · macOS | Extra large | System rendering with action.tint |
| Native SwiftUI · macOS | Switch · On | System rendering with action.tint |
| Native SwiftUI · macOS | Switch · Off | System rendering with action.tint |
| Native SwiftUI · macOS | Switch · Disabled | System rendering with action.tint |
| Native SwiftUI · macOS | Checkbox · Checked | System rendering with action.tint |
| Native SwiftUI · macOS | Checkbox · Unchecked | System rendering with action.tint |
| Native SwiftUI · macOS | Button toggle | System rendering with action.tint |
| Native SwiftUI · macOS | Radio group | System rendering with action.tint |
| Native SwiftUI · macOS | Segmented | System rendering with action.tint |
| Native SwiftUI · macOS | Pop-up button | System rendering with action.tint |
| Native SwiftUI · macOS | Menu picker | System rendering with action.tint |
| Native SwiftUI · macOS | Plain text field | System rendering with action.tint |
| Native SwiftUI · macOS | Rounded text field | System rendering with action.tint |
| Native SwiftUI · macOS | Square text field | System rendering with action.tint |
| Native SwiftUI · macOS | Secure field | System rendering with action.tint |
| Native SwiftUI · macOS | Date field | System rendering with action.tint |
| Native SwiftUI · macOS | Date stepper | System rendering with action.tint |
| Native SwiftUI · macOS | Date picker | System rendering with action.tint |
| Native SwiftUI · macOS | Graphical date | System rendering with action.tint |
| Native SwiftUI · macOS | Time picker | System rendering with action.tint |
| Native SwiftUI · macOS | Slider | System rendering with action.tint |
| Native SwiftUI · macOS | Stepped slider | System rendering with action.tint |
| Native SwiftUI · macOS | Stepper | System rendering with action.tint |
| Native SwiftUI · macOS | Linear progress | System rendering with action.tint |
| Native SwiftUI · macOS | Circular progress | System rendering with action.tint |
| Native SwiftUI · macOS | Indeterminate | System rendering with action.tint |
| Native SwiftUI · macOS | Automatic gauge | System rendering with action.tint |
| Native SwiftUI · macOS | Accessory linear | System rendering with action.tint |
| Native SwiftUI · macOS | Accessory linear capacity | System rendering with action.tint |
| Native SwiftUI · macOS | Linear capacity | System rendering with action.tint |
| Native SwiftUI · macOS | Circular gauge | System rendering with action.tint |
| Native SwiftUI · macOS | Capacity gauge | System rendering with action.tint |
| Native SwiftUI · macOS | Regular material | System rendering with action.tint |
| Native SwiftUI · macOS | Thin material | System rendering with action.tint |
| Native SwiftUI · macOS | Thick material | System rendering with action.tint |
| Native SwiftUI · macOS | Ultra thin material | System rendering with action.tint |
| Native SwiftUI · macOS | Ultra thick material | System rendering with action.tint |
| Native SwiftUI styles · macOS | Accessory bar | System rendering with action.tint |
| Native SwiftUI styles · macOS | Accessory bar action | System rendering with action.tint |
| Native SwiftUI styles · macOS | Cancel role | System rendering with action.tint |
| Native SwiftUI styles · macOS | Confirm role | System rendering with action.tint |
| Native SwiftUI styles · macOS | Close role | System rendering with action.tint |
| Native SwiftUI styles · macOS | Destructive role | System rendering with action.tint |
| Native SwiftUI styles · macOS | Fitted button | System rendering with action.tint |
| Native SwiftUI styles · macOS | Flexible button | System rendering with action.tint |
| Native SwiftUI styles · macOS | Plain editor | System rendering with action.tint |
| Native SwiftUI styles · macOS | Automatic editor | System rendering with action.tint |
| Native SwiftUI styles · macOS | Bordered field · Square before macOS 27 | System rendering with action.tint |
| Native SwiftUI styles · macOS | Inline picker | System rendering with action.tint |
| Native SwiftUI styles · macOS | Color picker | System rendering with action.tint |
| Native SwiftUI styles · macOS | Automatic menu | System rendering with action.tint |
| Native SwiftUI styles · macOS | Button menu | System rendering with action.tint |
| Native SwiftUI styles · macOS | Control group | System rendering with action.tint |
| Native SwiftUI styles · macOS | Compact menu group | System rendering with action.tint |
| Native SwiftUI styles · macOS | Menu group | System rendering with action.tint |
| Native SwiftUI styles · macOS | Navigation group | System rendering with action.tint |
| Native SwiftUI styles · macOS | Palette group | System rendering with action.tint |
| Native SwiftUI styles · macOS | Group box | System rendering with action.tint |
| Native SwiftUI styles · macOS | Disclosure group | System rendering with action.tint |
| Native SwiftUI styles · macOS | Labeled content | System rendering with action.tint |
| Native SwiftUI styles · macOS | Icon only | System rendering with action.tint |
| Native SwiftUI styles · macOS | Title only | System rendering with action.tint |
| Native SwiftUI styles · macOS | Title and icon | System rendering with action.tint |
| Native SwiftUI styles · macOS | Monochrome | System rendering with action.tint |
| Native SwiftUI styles · macOS | Hierarchical | System rendering with action.tint |
| Native SwiftUI styles · macOS | Palette symbol | System rendering with action.tint |
| Native SwiftUI styles · macOS | Multicolor | System rendering with action.tint |
| Native SwiftUI styles · macOS | Symbol variants | System rendering with action.tint |
| Native SwiftUI styles · macOS | Image scales | System rendering with action.tint |
| Native SwiftUI styles · macOS | Automatic form | System rendering with action.tint |
| Native SwiftUI styles · macOS | Columns form | System rendering with action.tint |
| Native SwiftUI styles · macOS | Grouped form | System rendering with action.tint |
| Native SwiftUI styles · macOS | Small activity | System rendering with action.tint |
| Native SwiftUI styles · macOS | Large activity | System rendering with action.tint |
| Native SwiftUI styles · macOS | Disabled slider | System rendering with action.tint |
| Native SwiftUI styles · macOS | Disabled stepper | System rendering with action.tint |
| Native SwiftUI styles · macOS | Disabled picker | System rendering with action.tint |
| Native SwiftUI styles · macOS | Mixed checkbox | System rendering with action.tint |
| Native SwiftUI styles · macOS | Disabled checkbox | System rendering with action.tint |
| Native SwiftUI styles · macOS | Disabled text field | System rendering with action.tint |
| UIKit button configurations | Plain · Default | action.tint |
| UIKit button configurations | Plain · Hovered | action.tint, border.subtle |
| UIKit button configurations | Plain · Pressed | action.onSecondary, action.secondary |
| UIKit button configurations | Plain · Focused | action.tint, border.focus |
| UIKit button configurations | Plain · Selected | action.tint |
| UIKit button configurations | Plain · Disabled | action.disabled, text.disabled |
| UIKit button configurations | Plain · Loading | action.tint |
| UIKit button configurations | Gray · Default | fill.secondary, text.primary |
| UIKit button configurations | Gray · Hovered | border.subtle, fill.secondary, text.primary |
| UIKit button configurations | Gray · Pressed | action.onSecondary, action.secondary |
| UIKit button configurations | Gray · Focused | border.focus, fill.secondary, text.primary |
| UIKit button configurations | Gray · Selected | fill.secondary, text.primary |
| UIKit button configurations | Gray · Disabled | action.disabled, text.disabled |
| UIKit button configurations | Gray · Loading | fill.secondary, text.primary |
| UIKit button configurations | Tinted · Default | action.tint, fill.tertiary |
| UIKit button configurations | Tinted · Hovered | action.tint, border.subtle, fill.tertiary |
| UIKit button configurations | Tinted · Pressed | action.onSecondary, action.secondary |
| UIKit button configurations | Tinted · Focused | action.tint, border.focus, fill.tertiary |
| UIKit button configurations | Tinted · Selected | action.tint, fill.tertiary |
| UIKit button configurations | Tinted · Disabled | action.disabled, text.disabled |
| UIKit button configurations | Tinted · Loading | action.tint, fill.tertiary |
| UIKit button configurations | Filled · Default | action.onPrimary, action.primary |
| UIKit button configurations | Filled · Hovered | action.onPrimary, action.primary, border.subtle |
| UIKit button configurations | Filled · Pressed | action.onSecondary, action.secondary |
| UIKit button configurations | Filled · Focused | action.onPrimary, action.primary, border.focus |
| UIKit button configurations | Filled · Selected | action.onPrimary, action.primary |
| UIKit button configurations | Filled · Disabled | action.disabled, text.disabled |
| UIKit button configurations | Filled · Loading | action.onPrimary, action.primary |
| UIKit button configurations | Borderless · Default | text.primary |
| UIKit button configurations | Borderless · Hovered | border.subtle, text.primary |
| UIKit button configurations | Borderless · Pressed | action.onSecondary, action.secondary |
| UIKit button configurations | Borderless · Focused | border.focus, text.primary |
| UIKit button configurations | Borderless · Selected | text.primary |
| UIKit button configurations | Borderless · Disabled | action.disabled, text.disabled |
| UIKit button configurations | Borderless · Loading | text.primary |
| UIKit button configurations | Bordered · Default | border.standard, surface.secondary, text.primary |
| UIKit button configurations | Bordered · Hovered | border.standard, border.subtle, surface.secondary, text.primary |
| UIKit button configurations | Bordered · Pressed | action.onSecondary, action.secondary, border.standard |
| UIKit button configurations | Bordered · Focused | border.focus, border.standard, surface.secondary, text.primary |
| UIKit button configurations | Bordered · Selected | border.standard, surface.secondary, text.primary |
| UIKit button configurations | Bordered · Disabled | action.disabled, text.disabled |
| UIKit button configurations | Bordered · Loading | border.standard, surface.secondary, text.primary |
| UIKit button configurations | Bordered tinted · Default | action.tint, fill.tertiary |
| UIKit button configurations | Bordered tinted · Hovered | action.tint, border.subtle, fill.tertiary |
| UIKit button configurations | Bordered tinted · Pressed | action.onSecondary, action.secondary, action.tint |
| UIKit button configurations | Bordered tinted · Focused | action.tint, border.focus, fill.tertiary |
| UIKit button configurations | Bordered tinted · Selected | action.tint, fill.tertiary |
| UIKit button configurations | Bordered tinted · Disabled | action.disabled, text.disabled |
| UIKit button configurations | Bordered tinted · Loading | action.tint, fill.tertiary |
| UIKit button configurations | Bordered prominent · Default | action.onPrimary, action.primary, border.strong |
| UIKit button configurations | Bordered prominent · Hovered | action.onPrimary, action.primary, border.strong, border.subtle |
| UIKit button configurations | Bordered prominent · Pressed | action.onSecondary, action.secondary, border.strong |
| UIKit button configurations | Bordered prominent · Focused | action.onPrimary, action.primary, border.focus, border.strong |
| UIKit button configurations | Bordered prominent · Selected | action.onPrimary, action.primary, border.strong |
| UIKit button configurations | Bordered prominent · Disabled | action.disabled, text.disabled |
| UIKit button configurations | Bordered prominent · Loading | action.onPrimary, action.primary, border.strong |
| UIKit button configurations | Glass · Default | text.primary |
| UIKit button configurations | Glass · Hovered | border.subtle, text.primary |
| UIKit button configurations | Glass · Pressed | action.onSecondary, action.secondary |
| UIKit button configurations | Glass · Focused | border.focus, text.primary |
| UIKit button configurations | Glass · Selected | text.primary |
| UIKit button configurations | Glass · Disabled | action.disabled, text.disabled |
| UIKit button configurations | Glass · Loading | text.primary |
| UIKit button configurations | Prominent glass · Default | action.onPrimary, action.primary |
| UIKit button configurations | Prominent glass · Hovered | action.onPrimary, action.primary, border.subtle |
| UIKit button configurations | Prominent glass · Pressed | action.onSecondary, action.secondary |
| UIKit button configurations | Prominent glass · Focused | action.onPrimary, action.primary, border.focus |
| UIKit button configurations | Prominent glass · Selected | action.onPrimary, action.primary |
| UIKit button configurations | Prominent glass · Disabled | action.disabled, text.disabled |
| UIKit button configurations | Prominent glass · Loading | action.onPrimary, action.primary |
| UIKit button configurations | Clear glass · Default | text.primary |
| UIKit button configurations | Clear glass · Hovered | border.subtle, text.primary |
| UIKit button configurations | Clear glass · Pressed | action.onSecondary, action.secondary |
| UIKit button configurations | Clear glass · Focused | border.focus, text.primary |
| UIKit button configurations | Clear glass · Selected | text.primary |
| UIKit button configurations | Clear glass · Disabled | action.disabled, text.disabled |
| UIKit button configurations | Clear glass · Loading | text.primary |
| UIKit button configurations | Prominent clear glass · Default | action.onPrimary, action.primary |
| UIKit button configurations | Prominent clear glass · Hovered | action.onPrimary, action.primary, border.subtle |
| UIKit button configurations | Prominent clear glass · Pressed | action.onSecondary, action.secondary |
| UIKit button configurations | Prominent clear glass · Focused | action.onPrimary, action.primary, border.focus |
| UIKit button configurations | Prominent clear glass · Selected | action.onPrimary, action.primary |
| UIKit button configurations | Prominent clear glass · Disabled | action.disabled, text.disabled |
| UIKit button configurations | Prominent clear glass · Loading | action.onPrimary, action.primary |
| Button types and corners | System | action.tint |
| Button types and corners | Custom | brand.primary, brand.secondary |
| Button types and corners | Detail disclosure | action.tint, text.tertiary |
| Button types and corners | Info light | text.inverse, text.primary |
| Button types and corners | Info dark | text.primary |
| Button types and corners | Contact add | action.tint |
| Button types and corners | Close | text.secondary |
| Button types and corners | Leading image | action.tint |
| Button types and corners | Trailing image | action.tint |
| Button types and corners | Top image | action.tint |
| Button types and corners | Bottom image | action.tint |
| Button types and corners | Paste · Available | action.onPrimary, action.primary |
| Button types and corners | Paste · Unavailable | action.disabled, text.disabled |
| Button types and corners | Fixed | action.onPrimary, action.primary |
| Button types and corners | Small | action.onPrimary, action.primary |
| Button types and corners | Medium | action.onPrimary, action.primary |
| Button types and corners | Large | action.onPrimary, action.primary |
| Button types and corners | Capsule | action.onPrimary, action.primary |
| Typography | Large title | text.primary |
| Typography | Title | text.primary |
| Typography | Title 2 | text.primary |
| Typography | Title 3 | text.primary |
| Typography | Headline | text.primary |
| Typography | Subheadline | text.primary |
| Typography | Body | text.primary |
| Typography | Callout | text.primary |
| Typography | Footnote | text.secondary |
| Typography | Caption | text.tertiary |
| Typography | Caption 2 | text.quaternary |
| Typography | Bold | text.primary |
| Typography | Italic | text.primary |
| Typography | Underline | text.primary |
| Typography | Strikethrough | text.primary |
| Typography | Monospaced | text.primary |
| Typography | Inline link | action.tint, text.primary |
| Typography | Highlighted | fill.primary, text.primary |
| Typography | Selected | selection.background, selection.foreground |
| Typography | Inverse | text.inverse, text.primary |
| Weights, widths and decoration | Ultra light | text.primary |
| Weights, widths and decoration | Thin | text.primary |
| Weights, widths and decoration | Light | text.primary |
| Weights, widths and decoration | Regular | text.primary |
| Weights, widths and decoration | Medium | text.primary |
| Weights, widths and decoration | Semibold | text.primary |
| Weights, widths and decoration | Bold | text.primary |
| Weights, widths and decoration | Heavy | text.primary |
| Weights, widths and decoration | Black | text.primary |
| Weights, widths and decoration | Rounded | text.primary |
| Weights, widths and decoration | Serif | text.primary |
| Weights, widths and decoration | Monospaced digits | text.primary |
| Weights, widths and decoration | Compressed | text.primary |
| Weights, widths and decoration | Condensed | text.primary |
| Weights, widths and decoration | Expanded | text.primary |
| Weights, widths and decoration | Underline · Dot | text.primary |
| Weights, widths and decoration | Underline · Dash | text.primary |
| Weights, widths and decoration | Underline · Dash dot | text.primary |
| Weights, widths and decoration | Underline · Dash dot dot | text.primary |
| Weights, widths and decoration | Strike · Dot | text.primary |
| Weights, widths and decoration | Strike · Dash | text.primary |
| Weights, widths and decoration | Strike · Dash dot | text.primary |
| Weights, widths and decoration | Strike · Dash dot dot | text.primary |
| Text input | Plain | separator.standard, text.primary |
| Text input | Rounded border | border.standard, surface.primary, text.primary |
| Text input | Placeholder | border.standard, surface.primary, text.placeholder |
| Text input | Hovered | border.strong, surface.primary, text.primary |
| Text input | Focused | action.tint, border.focus, surface.primary, text.primary |
| Text input | Disabled | fill.quaternary, text.disabled |
| Text input | Secure | border.standard, surface.primary, text.primary |
| Text input | Search · Empty | border.standard, surface.primary, text.placeholder |
| Text input | Search · Active | border.focus, surface.primary, text.primary, text.secondary |
| Text input | Text editor | border.standard, surface.primary, text.primary |
| Text input | Invalid | status.error, surface.primary, text.primary |
| Text input | Valid | status.success, surface.primary |
| Text input | Token field | border.standard, selection.background, selection.foreground, surface.primary |
| Text input | Combo box | action.tint, border.standard, surface.primary, text.primary |
| Text input | Digit entry | border.standard, text.primary |
| Search and editing | Default search bar | border.standard, surface.primary, text.placeholder |
| Search and editing | Prominent | background.secondary, border.standard, surface.primary, text.placeholder |
| Search and editing | Minimal | fill.tertiary, text.placeholder |
| Search and editing | Cancel button | action.tint, border.focus, surface.primary, text.primary |
| Search and editing | Bookmarks | action.tint, border.standard, surface.primary, text.placeholder |
| Search and editing | Results list | action.tint, border.standard, surface.primary, text.primary |
| Search and editing | Scope bar | border.standard, selection.background, selection.foreground, surface.primary, text.primary |
| Search and editing | Selected token | border.standard, selection.background, selection.foreground, surface.primary, text.primary, text.tertiary |
| Search and editing | Suggestions | action.tint, separator.standard, surface.elevated, text.secondary |
| Search and editing | No results | action.tint, text.secondary |
| Search and editing | Line border | border.standard, surface.primary, text.primary |
| Search and editing | Bezel border | border.strong, border.subtle, fill.secondary, surface.primary, text.primary |
| Search and editing | Clear while editing | border.focus, surface.primary, text.primary, text.secondary |
| Search and editing | Text selection | border.focus, selection.background, selection.foreground, surface.primary, text.primary |
| Search and editing | Read only | border.subtle, surface.primary, text.secondary |
| Selection | Checkbox · Mixed | action.tint |
| Selection | Checkbox · Disabled | text.disabled |
| Selection | Radio · Selected and idle | action.tint, text.secondary |
| Selection | Segmented · Selected | fill.tertiary, selection.background, selection.foreground, text.disabled, text.primary |
| Selection | Segmented · Focused | border.focus, selection.background, selection.foreground, text.primary |
| Selection | Toggle · Off and on | action.tint, text.tertiary |
| Selection | Toggle · Pressed | action.onSecondary, action.secondary |
| Selection | Multiple selection | action.tint, text.secondary |
| Control states | Checkbox · Default | text.primary |
| Control states | Checkbox · Hovered | fill.tertiary, text.primary |
| Control states | Checkbox · Pressed | fill.primary, text.primary |
| Control states | Checkbox · Focused | border.focus, text.primary |
| Control states | Checkbox · Selected | selection.background, selection.foreground |
| Control states | Checkbox · Disabled | text.disabled |
| Control states | Radio · Default | text.primary |
| Control states | Radio · Hovered | fill.tertiary, text.primary |
| Control states | Radio · Pressed | fill.primary, text.primary |
| Control states | Radio · Focused | border.focus, text.primary |
| Control states | Radio · Selected | selection.background, selection.foreground |
| Control states | Radio · Disabled | text.disabled |
| Control states | Segment · Default | fill.quaternary, text.primary, text.secondary |
| Control states | Segment · Hovered | fill.quaternary, fill.tertiary, text.primary, text.secondary |
| Control states | Segment · Pressed | fill.primary, fill.quaternary, text.primary, text.secondary |
| Control states | Segment · Focused | border.focus, fill.quaternary, text.primary, text.secondary |
| Control states | Segment · Selected | fill.quaternary, selection.background, selection.foreground, text.secondary |
| Control states | Segment · Disabled | fill.quaternary, text.disabled, text.secondary |
| Control states | Tab · Default | text.primary |
| Control states | Tab · Hovered | fill.tertiary, text.primary |
| Control states | Tab · Pressed | fill.primary, text.primary |
| Control states | Tab · Focused | border.focus, text.primary |
| Control states | Tab · Selected | selection.background, selection.foreground |
| Control states | Tab · Disabled | text.disabled |
| Control states | Menu item · Default | text.primary |
| Control states | Menu item · Hovered | fill.tertiary, text.primary |
| Control states | Menu item · Pressed | fill.primary, text.primary |
| Control states | Menu item · Focused | border.focus, text.primary |
| Control states | Menu item · Selected | selection.background, selection.foreground |
| Control states | Menu item · Disabled | text.disabled |
| Control states | Sidebar row · Default | text.primary |
| Control states | Sidebar row · Hovered | fill.tertiary, text.primary |
| Control states | Sidebar row · Pressed | fill.primary, text.primary |
| Control states | Sidebar row · Focused | border.focus, text.primary |
| Control states | Sidebar row · Selected | selection.background, selection.foreground |
| Control states | Sidebar row · Disabled | text.disabled |
| Control states | Link · Default | action.tint |
| Control states | Link · Hovered | action.tint, fill.tertiary |
| Control states | Link · Pressed | action.tint, fill.primary |
| Control states | Link · Focused | action.tint, border.focus |
| Control states | Link · Selected | selection.background, selection.foreground |
| Control states | Link · Disabled | text.disabled |
| Control states | Disclosure · Default | text.primary |
| Control states | Disclosure · Hovered | fill.tertiary, text.primary |
| Control states | Disclosure · Pressed | fill.primary, text.primary |
| Control states | Disclosure · Focused | border.focus, text.primary |
| Control states | Disclosure · Selected | selection.background, selection.foreground, text.secondary |
| Control states | Disclosure · Disabled | text.disabled |
| Switches, segments and paste | Switch · On | action.onPrimary, action.primary |
| Switches, segments and paste | Switch · Off | fill.primary, surface.primary |
| Switches, segments and paste | Switch · Disabled on | action.disabled, text.disabled |
| Switches, segments and paste | Switch · Disabled off | action.disabled, text.disabled |
| Switches, segments and paste | Switch · Focused | action.onPrimary, action.primary, border.focus |
| Switches, segments and paste | Switch · Pressed | action.onSecondary, action.secondary |
| Switches, segments and paste | Checkbox · Off | text.secondary |
| Switches, segments and paste | Checkbox · On | action.tint |
| Switches, segments and paste | Segments · No selection | fill.tertiary, text.primary |
| Switches, segments and paste | Segments · Momentary press | action.onPrimary, action.primary, fill.secondary, text.primary |
| Switches, segments and paste | Segments · Icons | fill.tertiary, selection.background, selection.foreground, text.secondary |
| Switches, segments and paste | Segments · Disabled | fill.quaternary, text.disabled |
| Switches, segments and paste | Paste · Icon and label | action.onPrimary, action.primary |
| Switches, segments and paste | Paste · Icon only | action.onPrimary, action.primary |
| Switches, segments and paste | Paste · Label only | action.onPrimary, action.primary |
| Switches, segments and paste | Paste · Arrow and label | action.onPrimary, action.primary |
| Pickers | Inline | action.tint, separator.standard, text.primary |
| Pickers | Navigation link | text.primary, text.secondary, text.tertiary |
| Pickers | Palette | brand.accent, brand.primary, brand.secondary |
| Pickers | Tabs | action.tint, text.secondary |
| Pickers | Wheel · UIKit | fill.secondary, text.primary, text.tertiary |
| Pickers | Multiple dates | selection.background, selection.foreground, text.primary |
| Pickers | Color well | border.standard, brand.primary, text.primary |
| Pickers | Image well | action.tint, border.subtle, fill.quaternary |
| Pickers | Disabled | fill.tertiary, text.disabled |
| Dates and calendars | Date and time | selection.background, selection.foreground |
| Dates and calendars | Year and month | action.tint, text.primary |
| Dates and calendars | Countdown timer | text.primary, text.secondary |
| Dates and calendars | Wheels | fill.secondary, text.primary, text.tertiary |
| Dates and calendars | Inline · Today and selected | action.tint, selection.background, selection.foreground, text.disabled, text.primary |
| Dates and calendars | Calendar · Decorations | brand.accent, brand.secondary, status.error, text.primary |
| Dates and calendars | Calendar · Multiple selection | selection.background, selection.foreground, text.primary |
| Dates and calendars | Unavailable range | text.disabled, text.primary |
| Menus and actions | Pull-down | action.tint, fill.tertiary, text.primary |
| Menus and actions | Context menu | action.destructive, border.subtle, selection.background, selection.foreground, separator.standard, surface.elevated, text.disabled, text.primary |
| Menus and actions | Edit menu | surface.elevated, text.disabled, text.primary |
| Menus and actions | Menu bar | background.secondary, selection.background, selection.foreground, text.primary |
| Menus and actions | Submenu | text.primary, text.secondary |
| Menus and actions | Quick actions | action.tint, separator.standard, surface.card, text.primary |
| Navigation | Navigation bar · Inline | action.tint, background.secondary, text.primary |
| Navigation | Navigation bar · Large | border.standard, surface.primary, text.placeholder, text.primary |
| Navigation | Tab bar | action.tint, surface.elevated, text.secondary |
| Navigation | Toolbar | action.tint, surface.secondary, text.disabled, text.primary |
| Navigation | Sidebar | background.secondary, selection.background, selection.foreground, text.primary, text.secondary |
| Navigation | Breadcrumbs | action.tint, text.primary, text.tertiary |
| Navigation | Page control | action.tint, fill.primary |
| Navigation | Split view | background.secondary, selection.background, selection.foreground, text.primary, text.secondary |
| System bar buttons | Done and cancel | action.tint |
| System bar buttons | Edit and save | action.tint |
| System bar buttons | Add | action.tint, fill.secondary, text.disabled |
| System bar buttons | Compose | action.tint, fill.secondary, text.disabled |
| System bar buttons | Reply | action.tint, fill.secondary, text.disabled |
| System bar buttons | Action | action.tint, fill.secondary, text.disabled |
| System bar buttons | Organize | action.tint, fill.secondary, text.disabled |
| System bar buttons | Bookmarks | action.tint, fill.secondary, text.disabled |
| System bar buttons | Search | action.tint, fill.secondary, text.disabled |
| System bar buttons | Refresh | action.tint, fill.secondary, text.disabled |
| System bar buttons | Stop | action.tint, fill.secondary, text.disabled |
| System bar buttons | Camera | action.tint, fill.secondary, text.disabled |
| System bar buttons | Trash | action.tint, fill.secondary, text.disabled |
| System bar buttons | Play | action.tint, fill.secondary, text.disabled |
| System bar buttons | Pause | action.tint, fill.secondary, text.disabled |
| System bar buttons | Rewind | action.tint, fill.secondary, text.disabled |
| System bar buttons | Fast forward | action.tint, fill.secondary, text.disabled |
| System bar buttons | Undo | action.tint, fill.secondary, text.disabled |
| System bar buttons | Redo | action.tint, fill.secondary, text.disabled |
| System bar buttons | Close | action.tint, fill.secondary, text.disabled |
| System bar buttons | Writing tools | action.tint, fill.secondary, text.disabled |
| System bar buttons | Page curl | action.tint, fill.secondary, text.disabled |
| System tab items | Bookmarks | action.tint, fill.tertiary, text.secondary |
| System tab items | Contacts | action.tint, fill.tertiary, text.secondary |
| System tab items | Downloads | action.tint, fill.tertiary, text.secondary |
| System tab items | Favorites | action.tint, fill.tertiary, text.secondary |
| System tab items | Featured | action.tint, fill.tertiary, text.secondary |
| System tab items | History | action.tint, fill.tertiary, text.secondary |
| System tab items | More | action.tint, fill.tertiary, text.secondary |
| System tab items | Most recent | action.tint, fill.tertiary, text.secondary |
| System tab items | Most viewed | action.tint, fill.tertiary, text.secondary |
| System tab items | Recents | action.tint, fill.tertiary, text.secondary |
| System tab items | Search | action.tint, fill.tertiary, text.secondary |
| System tab items | Top rated | action.tint, fill.tertiary, text.secondary |
| Tabs, tables and split views | Tab bar only | action.tint, surface.secondary, text.secondary |
| Tabs, tables and split views | Grouped tabs | action.tint, fill.tertiary, selection.background, selection.foreground, text.primary |
| Tabs, tables and split views | Sidebar adaptable | action.tint, background.secondary, text.primary, text.secondary |
| Tabs, tables and split views | Page tabs | action.tint, brand.primary, fill.secondary, surface.card |
| Tabs, tables and split views | Balanced split | selection.background, selection.foreground, surface.primary, surface.secondary, text.primary, text.secondary |
| Tabs, tables and split views | Prominent detail | action.tint, surface.card, text.primary, text.secondary |
| Tabs, tables and split views | Inset table | separator.standard, text.primary, text.secondary |
| Tabs, tables and split views | Bordered table | border.standard, separator.opaque, text.primary |
| Tabs, tables and split views | Sorted descending | action.tint, fill.secondary, text.primary |
| Tabs, tables and split views | Inactive selection | fill.secondary, text.secondary |
| Tabs, tables and split views | Multiple rows selected | selection.background, selection.foreground, text.primary |
| Tabs, tables and split views | Navigation title · Subtitle | text.primary, text.secondary |
| Tabs, tables and split views | Navigation title · Menu | text.primary, text.secondary |
| Tabs, tables and split views | Toolbar · Overflow | action.tint, fill.tertiary |
| Tabs, tables and split views | Inspector | border.standard, separator.standard, surface.primary, surface.secondary, text.primary, text.secondary |
| Lists and tables | Plain | separator.standard, text.primary |
| Lists and tables | Inset | separator.standard, text.primary |
| Lists and tables | Grouped | background.grouped, background.groupedSecondary, separator.standard, text.primary, text.secondary |
| Lists and tables | Inset grouped | background.grouped, background.groupedSecondary, separator.standard, text.primary, text.secondary |
| Lists and tables | Bordered · Alternating | border.standard, fill.quaternary, text.primary, text.secondary |
| Lists and tables | Row states | border.focus, fill.tertiary, selection.background, selection.foreground, text.disabled, text.primary |
| Lists and tables | Swipe actions | action.destructive, action.onPrimary, action.primary, text.inverse, text.primary |
| Lists and tables | Editing | action.destructive, text.primary, text.tertiary |
| UIKit cells and headers | Default | text.primary |
| UIKit cells and headers | Value 1 | text.primary, text.secondary |
| UIKit cells and headers | Value 2 | action.tint, text.primary |
| UIKit cells and headers | Subtitle | action.tint, text.primary, text.secondary |
| UIKit cells and headers | Sidebar | action.tint, background.secondary |
| UIKit cells and headers | Sidebar subtitle | action.tint, background.secondary, text.secondary |
| UIKit cells and headers | Accompanied sidebar | action.tint, surface.secondary, text.primary, text.tertiary |
| UIKit cells and headers | Accompanied sidebar subtitle | action.tint, surface.secondary, text.primary, text.secondary, text.tertiary |
| UIKit cells and headers | Plain header | separator.opaque, text.primary |
| UIKit cells and headers | Plain footer | separator.standard, text.secondary |
| UIKit cells and headers | Grouped header | background.grouped, text.secondary |
| UIKit cells and headers | Grouped footer | background.grouped, text.secondary |
| UIKit cells and headers | Prominent inset header | background.grouped, text.primary |
| UIKit cells and headers | Extra prominent inset header | background.grouped, text.primary |
| UIKit cells and headers | Sidebar header | text.secondary, text.tertiary |
| Cell accessories | None | text.primary |
| Cell accessories | Disclosure indicator | text.primary, text.tertiary |
| Cell accessories | Detail disclosure | action.tint, text.primary, text.tertiary |
| Cell accessories | Detail | action.tint, text.primary |
| Cell accessories | Checkmark | action.tint, text.primary |
| Cell accessories | Outline disclosure | action.tint, text.primary |
| Cell accessories | Pop-up menu | action.tint, text.primary, text.secondary |
| Cell accessories | Delete | action.destructive |
| Cell accessories | Insert | status.success |
| Cell accessories | Reorder | text.primary, text.tertiary |
| Cell accessories | Multiselect | action.tint, text.primary |
| Cell accessories | Label | text.primary, text.secondary |
| Cell accessories | Custom view | selection.background, selection.foreground, text.primary |
| Cell states | Highlighted | fill.secondary, text.primary |
| Cell states | Selected | selection.background, selection.foreground |
| Cell states | Selected and focused | border.focus, selection.background, selection.foreground |
| Cell states | Disabled | fill.quaternary, text.disabled |
| Cell states | Pinned | brand.accent |
| Cell states | Editing | action.destructive, text.primary, text.secondary |
| Cell states | Swiped | action.destructive, text.inverse, text.primary |
| Cell states | Expanded | text.primary, text.secondary |
| Cell states | Reordering | border.strong, surface.elevated, text.primary |
| Cell states | Dragging | action.tint, border.subtle, surface.card |
| Cell states | Drop target | action.tint, border.focus, text.primary |
| Cell states | Drop into | action.tint, fill.tertiary |
| Collections and outlines | Grid · Selected | brand.secondary, selection.background, selection.foreground, surface.card, text.primary |
| Collections and outlines | Disclosure · Collapsed | text.primary |
| Collections and outlines | Disclosure · Expanded | brand.accent, text.primary |
| Collections and outlines | Outline | selection.background, selection.foreground, text.primary, text.secondary |
| Collections and outlines | Column view | selection.background, selection.foreground, text.primary, text.secondary |
| Collections and outlines | Empty view | text.primary, text.secondary, text.tertiary |
| Surfaces | Card | border.subtle, brand.primary, surface.card, text.secondary |
| Surfaces | Group box | surface.container, surface.secondary, text.primary |
| Surfaces | Standard backgrounds | background.primary, background.secondary, background.tertiary, text.primary |
| Surfaces | Grouped backgrounds | background.grouped, background.groupedSecondary, background.groupedTertiary, text.primary |
| Surfaces | Window | border.standard, status.error, status.success, status.warning, surface.primary, surface.secondary, text.primary |
| Surfaces | Panel | border.strong, separator.opaque, surface.elevated, text.primary, text.secondary |
| Presentations | Alert | action.tint, surface.elevated, text.primary, text.secondary |
| Presentations | Action sheet | action.destructive, action.tint, separator.opaque, separator.standard, surface.elevated |
| Presentations | Sheet | border.standard, fill.primary, surface.elevated, surface.primary, text.disabled, text.placeholder, text.primary |
| Presentations | Popover | action.tint, surface.elevated, text.primary |
| Presentations | Activity view | action.tint, status.success, surface.card, text.primary, text.secondary |
| Presentations | Tooltip | text.inverse, text.primary |
| Content and presentation states | Rounded editor · iOS | border.standard, surface.primary, text.primary |
| Content and presentation states | Async image · Empty | fill.quaternary, fill.secondary, text.tertiary |
| Content and presentation states | Async image · Success | brand.primary, surface.card |
| Content and presentation states | Async image · Failure | action.tint, surface.container, text.disabled |
| Content and presentation states | Image · Highlighted | selection.background, selection.foreground |
| Content and presentation states | Image · Template | action.tint |
| Content and presentation states | Content unavailable · Error | action.tint, status.warning, text.secondary |
| Content and presentation states | Sheet · Compact | fill.primary, surface.elevated, text.primary |
| Content and presentation states | Confirmation dialog | action.destructive, action.tint, separator.standard, surface.elevated, text.primary |
| Content and presentation states | Alert · Text entry | action.tint, border.focus, surface.card, surface.primary, text.primary |
| Content and presentation states | Find and replace | action.tint, border.standard, surface.primary, text.placeholder, text.primary |
| Content and presentation states | Menu · Destructive | action.destructive, surface.elevated |
| Content and presentation states | Menu · Mixed | text.primary |
| Content and presentation states | Menu · Keyboard shortcut | text.primary, text.secondary |
| Content and presentation states | Menu · Inline section | action.tint, surface.elevated, text.primary, text.secondary |
| Status and feedback | Success banner | fill.quaternary, status.success |
| Status and feedback | Warning banner | fill.quaternary, status.warning |
| Status and feedback | Error banner | action.tint, status.error, surface.card |
| Status and feedback | Information banner | status.information, surface.card |
| Status and feedback | Inline messages | status.error, status.information, status.success, status.warning |
| Status and feedback | Badges | selection.background, selection.foreground, status.error, text.inverse, text.primary |
| Progress and adjustment | Loading | action.tint, text.secondary |
| Progress and adjustment | Paused | action.primary, fill.secondary, status.warning |
| Progress and adjustment | Complete | status.success |
| Progress and adjustment | Slider · Dragging | action.tint, fill.secondary |
| Progress and adjustment | Slider · Disabled | action.disabled, fill.quaternary, text.disabled |
| Progress and adjustment | Stepper · Minimum | action.tint, fill.tertiary, text.disabled, text.primary |
| Progress and adjustment | Stepper · Maximum | action.tint, fill.tertiary, text.disabled, text.primary |
| Progress and adjustment | Rating | brand.accent, text.tertiary |
| Progress and adjustment | Bar chart | brand.primary, brand.secondary, brand.tertiary |
| Sliders and steppers | Slider · Minimum | action.tint, fill.secondary |
| Sliders and steppers | Slider · Maximum | action.tint |
| Sliders and steppers | Slider · End images | action.tint, fill.tertiary, text.secondary |
| Sliders and steppers | Slider · Neutral value | action.tint, border.strong, fill.secondary |
| Sliders and steppers | Slider · Enabled range | action.disabled, action.tint, fill.secondary |
| Sliders and steppers | Slider · Tick marks | action.tint, fill.secondary |
| Sliders and steppers | Slider · Focused | action.tint, border.focus, fill.secondary |
| Sliders and steppers | Stepper · Decrement pressed | action.onPrimary, action.primary, action.tint, fill.tertiary, text.primary |
| Sliders and steppers | Stepper · Increment pressed | action.onPrimary, action.primary, action.tint, fill.tertiary, text.primary |
| Sliders and steppers | Stepper · Focused | action.tint, border.focus, text.primary |
| Sliders and steppers | Stepper · Custom images | action.tint, border.subtle, surface.card, text.primary |
| Page, scroll and refresh | Page · Automatic | action.tint, fill.primary |
| Page, scroll and refresh | Page · Prominent | action.tint, fill.secondary, text.secondary |
| Page, scroll and refresh | Page · Minimal | action.tint, text.tertiary |
| Page, scroll and refresh | Page · Custom indicator | action.tint, fill.primary |
| Page, scroll and refresh | Page · Scrubbing | action.tint, fill.primary, fill.tertiary |
| Page, scroll and refresh | Scroll indicator | fill.primary, surface.container, text.secondary |
| Page, scroll and refresh | Pull to refresh | text.secondary |
| Page, scroll and refresh | Refresh active | action.tint |
| Page, scroll and refresh | Updated | status.success |
| Page, scroll and refresh | Progress · Bar | action.tint, fill.tertiary |
| Page, scroll and refresh | Progress · Failed | action.tint, status.error |
| Page, scroll and refresh | Content unavailable · Loading | fill.secondary, fill.tertiary, text.secondary |
| Symbols and brand | SF Symbols · Outline | text.primary, text.secondary, text.tertiary |
| Symbols and brand | SF Symbols · Filled | action.destructive, action.tint, brand.accent |
| Symbols and brand | Brand lockup | brand.primary |
| Symbols and brand | Category labels | brand.accent, brand.complementary, brand.secondary, brand.tertiary |
| Borders, fills and separators | Subtle border | border.subtle, surface.primary, text.primary |
| Borders, fills and separators | Standard border | border.standard, surface.primary, text.primary |
| Borders, fills and separators | Strong border | border.strong, surface.primary, text.primary |
| Borders, fills and separators | Focus ring | border.focus, surface.primary, text.primary |
| Borders, fills and separators | Primary fill | fill.primary, text.primary |
| Borders, fills and separators | Secondary fill | fill.secondary, text.primary |
| Borders, fills and separators | Tertiary fill | fill.tertiary, text.placeholder |
| Borders, fills and separators | Quaternary fill | fill.quaternary, text.secondary |
| Borders, fills and separators | Standard separator | separator.standard, text.primary |
| Borders, fills and separators | Opaque separator | separator.opaque, text.primary |
| In context | Account settings | action.disabled, action.onPrimary, action.primary, action.tint, background.grouped, background.groupedSecondary, background.groupedTertiary, background.primary, background.secondary, border.focus, border.standard, fill.quaternary, fill.tertiary, selection.background, selection.foreground, status.error, surface.primary, text.disabled, text.placeholder, text.primary, text.quaternary, text.secondary, text.tertiary |
| In context | Delete confirmation | action.destructive, action.onSecondary, action.secondary, background.primary, border.strong, separator.opaque, surface.container, surface.elevated, surface.secondary, text.inverse, text.primary, text.secondary, text.tertiary |
| In context | Sync status | background.primary, background.tertiary, border.subtle, brand.accent, brand.complementary, brand.primary, brand.secondary, brand.tertiary, fill.primary, fill.secondary, separator.standard, status.error, status.information, status.success, status.warning, surface.card, text.primary, text.secondary |
