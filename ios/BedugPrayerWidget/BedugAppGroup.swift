import Foundation

/// App Group shared with the host app. Debug builds use a separate group so
/// they do not overwrite the store app's widgets.
enum BedugAppGroup {
  static var id: String {
    Bundle.main.object(forInfoDictionaryKey: "BedugAppGroup") as? String
      ?? "group.com.ardeman.bedug"
  }
}
