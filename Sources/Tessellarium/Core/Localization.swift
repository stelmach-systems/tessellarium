import Foundation

/// UI language. `.system` follows the macOS language list (Polish if it comes first, otherwise English).
enum AppLanguage: String, Codable, CaseIterable, Identifiable {
    case system, en, pl

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: return L("Systemowy", "System")
        case .en: return "English"
        case .pl: return "Polski"
        }
    }
}

enum Localization {
    /// Set from the settings store; read by `L(_:_:)`.
    nonisolated(unsafe) static var language: AppLanguage = .system

    static var isPolish: Bool {
        switch language {
        case .pl: return true
        case .en: return false
        case .system: return Locale.preferredLanguages.first?.lowercased().hasPrefix("pl") ?? false
        }
    }
}

/// Inline translation: `L("Polski tekst", "English text")`.
/// Add a parameter here when a third language is added.
func L(_ pl: String, _ en: String) -> String {
    Localization.isPolish ? pl : en
}
