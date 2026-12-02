import AppKit
import Foundation
import os

public enum AppLanguage: String, CaseIterable, Codable, Sendable {
    case tr
    case en
    case de
    case es
    case fr
    case it

    public var nativeName: String {
        switch self {
        case .tr: return "Türkçe"
        case .en: return "English"
        case .de: return "Deutsch"
        case .es: return "Español"
        case .fr: return "Français"
        case .it: return "Italiano"
        }
    }

    public var shortCode: String {
        rawValue.uppercased()
    }

    public var flag: String {
        switch self {
        case .tr: return "🇹🇷"
        case .en: return "🇬🇧"
        case .de: return "🇩🇪"
        case .es: return "🇪🇸"
        case .fr: return "🇫🇷"
        case .it: return "🇮🇹"
        }
    }

    public var menuTitle: String {
        "\(flag) \(nativeName)"
    }

    public var compactTitle: String {
        "🌐 \(shortCode)"
    }

    public static func resolveSystemDefault() -> AppLanguage {
        for preferred in Locale.preferredLanguages {
            let code = preferred
                .lowercased()
                .split(whereSeparator: { $0 == "-" || $0 == "_" })
                .first
                .map(String.init) ?? ""
            if let matched = AppLanguage(rawValue: code) {
                return matched
            }
        }
        return .tr
    }
}

public extension Notification.Name {
    static let appLanguageDidChange = Notification.Name("StudioAppLanguageDidChange")
}

/// Uygulama genelinde eşzamanlılık açısından güvenli, kalıcı ve anlık çoklu dil yöneticisi.
public final class LocalizationManager: @unchecked Sendable {
    public static let shared = LocalizationManager()
    public static let defaultsKey = "com.faceforge.studio.selectedLanguage"

    private let languageLock: OSAllocatedUnfairLock<AppLanguage>

    private init() {
        let savedRaw = UserDefaults.standard.string(forKey: Self.defaultsKey)
        let initial = savedRaw.flatMap(AppLanguage.init(rawValue:)) ?? AppLanguage.resolveSystemDefault()
        self.languageLock = OSAllocatedUnfairLock(initialState: initial)
    }

    public var currentLanguage: AppLanguage {
        languageLock.withLock { $0 }
    }

    @MainActor
    public func setLanguage(_ language: AppLanguage, persist: Bool = true) {
        let changed = languageLock.withLock { state -> Bool in
            if state == language {
                return false
            }
            state = language
            return true
        }
        if persist {
            UserDefaults.standard.set(language.rawValue, forKey: Self.defaultsKey)
        }
        if changed {
            NotificationCenter.default.post(name: .appLanguageDidChange, object: self)
        }
    }

    public func text(_ key: String, language: AppLanguage? = nil) -> String {
        let lang = language ?? currentLanguage
        if let value = LocalizationStrings.tables[lang]?[key] {
            return value
        }
        if let enValue = LocalizationStrings.tables[.en]?[key] {
            return enValue
        }
        if let trValue = LocalizationStrings.tables[.tr]?[key] {
            return trValue
        }
        return key
    }

    public func format(_ key: String, _ args: CVarArg...) -> String {
        String(format: text(key), arguments: args)
    }
}

public func L(_ key: String) -> String {
    LocalizationManager.shared.text(key)
}

public func Lf(_ key: String, _ args: CVarArg...) -> String {
    String(format: LocalizationManager.shared.text(key), arguments: args)
}

/// Üst araç çubuğu için kompakt (`🌐 TR`) görünen, açıldığında tam dil adlarını listeleyen `NSPopUpButton` yardımcısı.
@MainActor
public final class CompactLanguagePopupController: NSObject, NSMenuDelegate {
    public let popup: NSPopUpButton

    public init(frame: NSRect = .zero) {
        self.popup = NSPopUpButton(frame: frame, pullsDown: false)
        super.init()
        popup.bezelStyle = .rounded
        popup.controlSize = .regular
        popup.font = .systemFont(ofSize: 11.5, weight: .semibold)
        popup.target = self
        popup.action = #selector(selectionChanged)
        popup.menu?.delegate = self
        popup.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            popup.widthAnchor.constraint(equalToConstant: 78)
        ])
        syncFromCurrentLanguage()
    }

    public func syncFromCurrentLanguage() {
        let current = LocalizationManager.shared.currentLanguage
        popup.removeAllItems()
        for lang in AppLanguage.allCases {
            let item = NSMenuItem(
                title: lang == current ? lang.compactTitle : lang.menuTitle,
                action: nil,
                keyEquivalent: ""
            )
            item.representedObject = lang.rawValue
            popup.menu?.addItem(item)
        }
        if let idx = AppLanguage.allCases.firstIndex(of: current) {
            popup.selectItem(at: idx)
        }
    }

    public func menuWillOpen(_ menu: NSMenu) {
        let current = LocalizationManager.shared.currentLanguage
        for item in menu.items {
            if let raw = item.representedObject as? String,
               let lang = AppLanguage(rawValue: raw) {
                item.title = lang.menuTitle
                item.state = (lang == current) ? .on : .off
            }
        }
    }

    public func menuDidClose(_ menu: NSMenu) {
        syncFromCurrentLanguage()
    }

    @objc private func selectionChanged() {
        guard let raw = popup.selectedItem?.representedObject as? String,
              let lang = AppLanguage(rawValue: raw) else { return }
        LocalizationManager.shared.setLanguage(lang)
        syncFromCurrentLanguage()
    }
}
