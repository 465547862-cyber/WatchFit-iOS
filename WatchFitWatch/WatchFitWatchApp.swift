import SwiftUI
import WatchConnectivity
import WatchKit

@main
struct WatchFitWatchApp: App {
    @StateObject private var session = WatchSessionState()

    var body: some Scene {
        WindowGroup {
            WatchContentView()
                .environmentObject(session)
        }
    }
}

@MainActor
final class WatchSessionState: NSObject, ObservableObject, WCSessionDelegate {
    @Published var currentExercise: String = "杠铃平板卧推"
    @Published var weightKg: Double = 60
    @Published var reps: Int = 8
    @Published var completedSets: Int = 0
    @Published var restSeconds: Int = 0
    @Published var isResting: Bool = false

    private var timer: Timer?

    override init() {
        super.init()
        if WCSession.isSupported() {
            let s = WCSession.default
            s.delegate = self
            s.activate()
        }
    }

    func completeCurrentSet(defaultRest: Int = 90) {
        completedSets += 1
        WKInterfaceDevice.current().play(.click)
        startRest(seconds: defaultRest)
    }

    func startRest(seconds: Int) {
        stopRest()
        restSeconds = max(10, seconds)
        isResting = true
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                if self.restSeconds > 1 {
                    self.restSeconds -= 1
                } else {
                    self.stopRest()
                    WKInterfaceDevice.current().play(.notification)
                }
            }
        }
    }

    func stopRest() {
        timer?.invalidate()
        timer = nil
        restSeconds = 0
        isResting = false
    }

    // MARK: - WCSessionDelegate
    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {}

    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String : Any]) {
        Task { @MainActor in self.applyPayload(message) }
    }

    nonisolated func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String : Any]) {
        Task { @MainActor in self.applyPayload(applicationContext) }
    }

    private func applyPayload(_ msg: [String: Any]) {
        if let name = msg["exerciseName"] as? String {
            currentExercise = name
        }
        if let sec = msg["seconds"] as? Int, sec > 0 {
            startRest(seconds: sec)
        }
    }
}
