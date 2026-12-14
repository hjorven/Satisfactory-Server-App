import Foundation

/// Settings shared between the app and the widget extension through an App Group.
enum SharedConfig {
    static let defaultAppGroup = "group.com.hjorven.satisfactoryserverapp"
    static let serverURLsKey = "widgetServerURLs"

    /// SideStore and AltStore rename App Groups when they re-sign the app
    /// (they append the team ID). The real name is read from the bundle's
    /// embedded provisioning profile; older SideStore and AltStore versions
    /// also list it under ALTAppGroups in Info.plist. Xcode builds keep the
    /// original name.
    static let appGroup: String = {
        let candidates = provisionedAppGroups
            + (Bundle.main.object(forInfoDictionaryKey: "ALTAppGroups") as? [String] ?? [])
        return candidates.first(where: { $0.hasPrefix(defaultAppGroup) }) ?? defaultAppGroup
    }()

    static var defaults: UserDefaults? { UserDefaults(suiteName: appGroup) }

    /// Addresses the widget tries in order.
    static var serverURLs: [URL] {
        (defaults?.stringArray(forKey: serverURLsKey) ?? []).compactMap { URL(string: $0) }
    }

    /// App Groups from embedded.mobileprovision (a signed CMS blob with an
    /// XML plist inside).
    private static var provisionedAppGroups: [String] {
        guard let url = Bundle.main.url(forResource: "embedded", withExtension: "mobileprovision"),
              let data = try? Data(contentsOf: url),
              let start = data.range(of: Data("<?xml".utf8)),
              let end = data.range(of: Data("</plist>".utf8), in: start.lowerBound..<data.endIndex),
              let plist = try? PropertyListSerialization.propertyList(
                  from: data.subdata(in: start.lowerBound..<end.upperBound), format: nil) as? [String: Any],
              let entitlements = plist["Entitlements"] as? [String: Any],
              let groups = entitlements["com.apple.security.application-groups"] as? [String]
        else { return [] }
        return groups
    }
}
