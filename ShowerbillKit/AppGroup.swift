import Foundation

public enum AppGroup {
    public static let identifier = "group.io.mietto.showerbill"

    public static func containerURL(fileManager: FileManager = .default) -> URL {
        if let url = fileManager.containerURL(forSecurityApplicationGroupIdentifier: identifier) {
            return url
        }
        let base = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory())
        return base.appendingPathComponent("ShowerbillFallback", isDirectory: true)
    }

    public static func storeURL(fileManager: FileManager = .default) -> URL {
        containerURL(fileManager: fileManager).appendingPathComponent("Showerbill.store")
    }

    public static func defaults(fileManager: FileManager = .default) -> UserDefaults {
        if fileManager.containerURL(forSecurityApplicationGroupIdentifier: identifier) != nil,
           let suite = UserDefaults(suiteName: identifier) {
            return suite
        }
        return .standard
    }
}

public enum LaunchFlags {
    public static var demoData: Bool {
        #if DEBUG
        ProcessInfo.processInfo.arguments.contains("-demoData")
        #else
        false
        #endif
    }

    public static var unlocked: Bool {
        #if DEBUG
        ProcessInfo.processInfo.arguments.contains("-unlocked")
        #else
        false
        #endif
    }
}
