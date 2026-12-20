"iPhone10,2": "iPhone 8 Plus",
            "iPhone10,5": "iPhone 8 Plus"
        ]
        return map[id] ?? id
    }

    static func chipName() -> String {
        machineIdentifier().hasPrefix("iPhone10,") ? "Apple A11 Bionic" : "Apple Silicon"
    }

    static func archName() -> String {
        #if arch(arm64)
        return "arm64"
        #else
        return "x86_64"
        #endif
    }

    static func formatBytes(_ bytes: UInt64) -> String {
        String(format: "%.2f ГБ", Double(bytes) / 1024 / 1024 / 1024)
    }

    static func diskSpace() -> (total: String, free: String) {
        let url = URL(fileURLWithPath: NSHomeDirectory())
        do {
            let values = try url.resourceValues(forKeys: [
                .volumeTotalCapacityKey,
                .volumeAvailableCapacityForImportantUsageKey
            ])
            let total = Double(values.volumeTotalCapacity ?? 0)
            let free = Double(values.volumeAvailableCapacityForImportantUsage ?? 0)
            return (
                String(format: "%.1f ГБ", total / 1024 / 1024 / 1024),
                String(format: "%.1f ГБ", free / 1024 / 1024 / 1024)
            )
        } catch {
            return ("—", "—")
        }
    

    static func isJailbroken() -> Bool {
        FileManager.default.fileExists(atPath: "/var/jb") ||
        FileManager.default.fileExists(atPath: "/bin/bash") ||
        FileManager.default.fileExists(atPath: "/usr/sbin/sshd")
    }
}
