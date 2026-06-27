import Foundation

enum UITesting {
  static var isEnabled: Bool {
    ProcessInfo.processInfo.arguments.contains("-UITesting")
  }
}
