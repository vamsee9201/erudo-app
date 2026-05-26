import DeviceActivity
import ExtensionKit
import SwiftUI

extension DeviceActivityReport.Context {
    static let totalActivity = Self("Total Activity")
}

struct TotalActivityReport: DeviceActivityReportScene {
    let context: DeviceActivityReport.Context = .totalActivity
    let content: (TimeInterval) -> TotalActivityView

    func makeConfiguration(representing data: DeviceActivityResults<DeviceActivityData>) async -> TimeInterval {
        var total: TimeInterval = 0
        var appCount = 0
        for await result in data {
            for await segment in result.activitySegments {
                for await category in segment.categories {
                    for await application in category.applications {
                        total += application.totalActivityDuration
                        appCount += 1
                    }
                }
            }
        }
        print("[TotalActivityReport] summed \(appCount) app-segments = \(Int(total))s")
        return total
    }
}
