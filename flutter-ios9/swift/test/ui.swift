import Foundation
import QuartzCore
import UIKit
@objc(T) public class T: NSObject {
  private var link: CADisplayLink?
  @objc public func info() -> [String] {
    let l = CADisplayLink(target: self, selector: #selector(tick(_:))); l.isPaused = true; link = l
    var fps = 60
    if #available(iOS 10.3, *) { fps = UIScreen.main.maximumFramesPerSecond }
    let d = NSDictionary(object: NSNumber(value: 7), forKey: "k" as NSString) as? [String: Int]
    return ["fps \(fps)", "bundle \(Bundle.main.bundlePath)", "bridged \(String(describing: d))", "reduce \(UIAccessibility.isReduceMotionEnabled)"]
  }
  @objc func tick(_ l: CADisplayLink) {}
}
