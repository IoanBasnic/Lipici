import ServiceManagement

/// Opens Lipici when you log in (START-5). You can change it later in System Settings, under Login Items.
enum LoginItem {
    /// Returns false when macOS did not accept the change.
    static func setEnabled(_ isEnabled: Bool) -> Bool {
        let service = SMAppService.mainApp
        do {
            if isEnabled {
                try service.register()
            } else if service.status == .enabled {
                try service.unregister()
            }
        } catch {
            return false
        }
        // Somebody may have switched Lipici off in System Settings before. macOS then waits for them.
        return !isEnabled || service.status == .enabled
    }

    static func openSystemSettings() {
        SMAppService.openSystemSettingsLoginItems()
    }
}
