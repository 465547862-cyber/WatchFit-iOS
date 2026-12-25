import SwiftUI

struct WatchContentView: View {
    @EnvironmentObject var session: WatchSessionState

    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                Text(session.currentExercise)
                    .font(.headline)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white)

                if session.isResting {
                    VStack(spacing: 4) {
                        Text("组间休息")
                            .font(.caption2)
                            .foregroundColor(.cyan)
                        Text(String(format: "%02d:%02d", session.restSeconds / 60, session.restSeconds % 60))
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundColor(.cyan)
                            .monospacedDigit()
                        Button("跳过休息") {
                            session.stopRest()
                        }
                        .tint(.orange)
                    }
                    .padding(.vertical, 6)
                } else {
                    HStack(spacing: 12) {
                        VStack {
                            Text("\(String(format: "%g", session.weightKg)) kg")
                                .font(.title3.bold())
                                .foregroundColor(Color(red: 0.57, green: 0.91, blue: 0.16))
                            Text("重量").font(.caption2).foregroundColor(.gray)
                        }
                        VStack {
                            Text("\(session.reps) 次")
                                .font(.title3.bold())
                            Text("次数").font(.caption2).foregroundColor(.gray)
                        }
                    }

                    HStack(spacing: 6) {
                        Button("-2.5") { session.weightKg = max(0, session.weightKg - 2.5) }
                            .font(.caption2)
                        Button("+2.5") { session.weightKg += 2.5 }
                            .font(.caption2)
                    }

                    Button {
                        session.completeCurrentSet(defaultRest: 90)
                    } label: {
                        Text("完成第 \(session.completedSets + 1) 组")
                            .font(.headline)
                            .foregroundColor(.black)
                    }
                    .tint(Color(red: 0.57, green: 0.91, blue: 0.16))
                }
            }
            .padding(.horizontal, 6)
        }
    }
}
