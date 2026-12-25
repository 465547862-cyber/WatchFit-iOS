import WidgetKit
import SwiftUI
import ActivityKit

@main
struct WatchFitWidgetsBundle: WidgetBundle {
    var body: some Widget {
        RestTimerLiveActivity()
    }
}

struct RestTimerLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: RestTimerAttributes.self) { context in
            // Lock Screen / Notification Banner
            HStack(spacing: 12) {
                Image(systemName: "timer")
                    .font(.title2)
                    .foregroundColor(Color(red: 0.57, green: 0.91, blue: 0.16))
                VStack(alignment: .leading, spacing: 2) {
                    Text("组间休息 · \(context.state.exerciseName)")
                        .font(.subheadline.bold())
                        .foregroundColor(.white)
                    Text("倒计时结束准备下一组")
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
                Spacer()
                Text(timerInterval: Date()...context.state.endTime, countsDown: true)
                    .font(.title2.bold().monospacedDigit())
                    .foregroundColor(Color(red: 0.57, green: 0.91, blue: 0.16))
                    .frame(width: 72, alignment: .trailing)
            }
            .padding(14)
            .activityBackgroundTint(Color.black.opacity(0.9))
            .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Label("组间休息", systemImage: "dumbbell.fill")
                        .font(.caption.bold())
                        .foregroundColor(Color(red: 0.57, green: 0.91, blue: 0.16))
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(timerInterval: Date()...context.state.endTime, countsDown: true)
                        .font(.title3.bold().monospacedDigit())
                        .foregroundColor(.cyan)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text(context.state.exerciseName)
                        .font(.subheadline.bold())
                        .foregroundColor(.white)
                }
            } compactLeading: {
                Image(systemName: "timer")
                    .foregroundColor(Color(red: 0.57, green: 0.91, blue: 0.16))
            } compactTrailing: {
                Text(timerInterval: Date()...context.state.endTime, countsDown: true)
                    .font(.caption.bold().monospacedDigit())
                    .foregroundColor(.cyan)
                    .frame(width: 44)
            } minimal: {
                Image(systemName: "timer")
                    .foregroundColor(Color(red: 0.57, green: 0.91, blue: 0.16))
            }
        }
    }
}
