import Foundation
import ActivityKit

@MainActor
final class LiveActivityManager {
    static let shared = LiveActivityManager()
    private var currentActivity: Activity<RestTimerAttributes>?

    private init() {}

    func startOrUpdate(exerciseName: String, secondsRemaining: Int) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        let endTime = Date().addingTimeInterval(TimeInterval(secondsRemaining))
        let state = RestTimerAttributes.ContentState(exerciseName: exerciseName, endTime: endTime)

        if let activity = currentActivity {
            Task {
                await activity.update(ActivityContent(state: state, staleDate: endTime))
            }
        } else {
            let attrs = RestTimerAttributes(planName: "WatchFit 组间休息")
            do {
                currentActivity = try Activity.request(
                    attributes: attrs,
                    content: ActivityContent(state: state, staleDate: endTime),
                    pushType: nil
                )
            } catch {
                // Ignore if Live Activities unavailable
            }
        }
    }

    func endAll() {
        let activity = currentActivity
        currentActivity = nil
        Task {
            await activity?.end(nil, dismissalPolicy: .immediate)
            for running in Activity<RestTimerAttributes>.activities {
                await running.end(nil, dismissalPolicy: .immediate)
            }
        }
    }
}
