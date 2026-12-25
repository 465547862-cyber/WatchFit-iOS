import Foundation
import ActivityKit

public struct RestTimerAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        public var exerciseName: String
        public var endTime: Date

        public init(exerciseName: String, endTime: Date) {
            self.exerciseName = exerciseName
            self.endTime = endTime
        }
    }

    public var planName: String

    public init(planName: String) {
        self.planName = planName
    }
}
