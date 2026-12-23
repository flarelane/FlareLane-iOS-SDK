//
//  Globals.swift
//  FlareLane
//
//  Copyright © 2021 FlareLabs. All rights reserved.
//

import Foundation

public enum SdkType: String {
  case native
  case reactnative
  case flutter
  case unity
}

final class Globals {
  static var sdkVersion = "1.12.1"
  static var sdkType: SdkType = .native
  static var sdkPlatform = "ios"
  
  /// App Group Suite Name
  private static var appGroupSuiteName: String {
    "group.\(bundleIdentifier ?? "").flarelane".trimmingCharacters(in: .whitespaces)
  }
  
  /// Shared UserDefaults instance for App Group
  private static var sharedUserDefaults: UserDefaults? {
    UserDefaults(suiteName: appGroupSuiteName)
  }
  
  /// Standard UserDefaults fallback
  private static var standardDefaults: UserDefaults {
    UserDefaults.standard
  }
  
  // MARK: - Keys
  private enum DefaultsKey: String {
    case projectId = "flarelane_projectIdKey"
    case region = "flarelane_regionKey"
    case deviceId = "flarelane_deviceIdKey"
    case userId = "flarelane_userIdKey"
    case pushToken = "flarelane_pushTokenKey"
    case isSubscribed = "flarelane_isSubscribedKey"
    case badgeCount = "flarelane_badgeCount"
    // Comma-separated `<notificationId>#<eventType>` dedup keys consumed by
    // `NotificationEventDedup`. Stored via the same dual app-group + standard
    // path as the other identifiers so the NSE-side BACKGROUND_RECEIVED dedup
    // is visible to the main app's CLICKED dedup (and survives process restart).
    case processedEventKeys = "flarelane_processedEventKeysKey"
    // Lets an app extension (a separate process) adopt the level the app set.
    case logLevel = "flarelane_logLevelKey"
  }
  
  /// Generalized Dual Storage Getter
  private static func getValue<T>(forKey key: DefaultsKey) -> T? {
    let sharedValue = sharedUserDefaults?.object(forKey: key.rawValue) as? T
    let standardValue = standardDefaults.object(forKey: key.rawValue) as? T
    
    if sharedValue == nil, let standardValue = standardValue {
      sharedUserDefaults?.set(standardValue, forKey: key.rawValue)
      return standardValue
    }
    
    if standardValue == nil, let sharedValue = sharedValue {
      standardDefaults.set(sharedValue, forKey: key.rawValue)
    }
    
    return sharedValue ?? standardValue
  }
  
  /// Generalized Dual Storage Setter
  private static func setValue<T>(_ value: T?, forKey key: DefaultsKey) {
    sharedUserDefaults?.set(value, forKey: key.rawValue)
    standardDefaults.set(value, forKey: key.rawValue)
  }
  
  /// projectId
  static var projectIdInUserDefaults: String? {
    get { getValue(forKey: .projectId) }
    set { setValue(newValue, forKey: .projectId) }
  }

  /// region of the project, normalized. nil on installs that predate the option, which means "us".
  /// Stored next to projectId so the extension and cold-start paths resolve the same host.
  static var regionInUserDefaults: String? {
    get { getValue(forKey: .region) }
    set { setValue(newValue, forKey: .region) }
  }

  /// deviceId
  static var deviceIdInUserDefaults: String? {
    get { getValue(forKey: .deviceId) }
    set { setValue(newValue, forKey: .deviceId) }
  }
  
  /// userId
  static var userIdInUserDefaults: String? {
    get { getValue(forKey: .userId) }
    set { setValue(newValue, forKey: .userId) }
  }
  
  /// pushToken
  static var pushTokenInUserDefaults: String? {
    get { getValue(forKey: .pushToken) }
    set { setValue(newValue, forKey: .pushToken) }
  }
  
  /// isSubscribed
  static var isSubscribedInUserDefaults: Bool? {
    get { getValue(forKey: .isSubscribed) }
    set { setValue(newValue, forKey: .isSubscribed) }
  }
  
  /// badgeCount
  static var badgeCountUserDefaults: Int? {
    get { getValue(forKey: .badgeCount) }
    set { setValue(newValue, forKey: .badgeCount) }
  }

  /// Persisted dedup keys for `NotificationEventDedup` (comma-joined).
  /// Lives in the same dual storage as the other identifiers so the dedup
  /// decision survives process restart and is shared between main app ↔ NSE.
  static var processedEventKeysInUserDefaults: String? {
    get { getValue(forKey: .processedEventKeys) }
    set { setValue(newValue, forKey: .processedEventKeys) }
  }

  /// logLevel published by `FlareLane.setLogLevel` so an app extension — a separate process that
  /// never sees that call — can adopt the same level. Nothing in the host app reads it.
  static var logLevelInUserDefaults: Int? {
    get { getValue(forKey: .logLevel) }
    set { setValue(newValue, forKey: .logLevel) }
  }
  
  static var bundleIdentifier: String? {
    var bundle = Bundle.main
    
    if bundle.bundleURL.pathExtension == "appex" {
      bundle = Bundle(url: bundle.bundleURL.deletingLastPathComponent().deletingLastPathComponent())!
    }
    
    return bundle.bundleIdentifier
  }
  
  /// Current logLevel
  static var logLevel: LogLevel = .verbose
}
