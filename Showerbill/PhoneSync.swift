import ShowerbillKit
import WatchConnectivity
import WidgetKit

@MainActor
final class PhoneSync: NSObject, WCSessionDelegate {
    static let shared = PhoneSync()

    private var controller: ShowerController?
    private var isApplying = false

    private override init() {
        super.init()
    }

    func attach(_ controller: ShowerController) {
        self.controller = controller
        controller.onChange = { [weak self] shouldPush in
            guard let self else { return }
            WidgetCenter.shared.reloadAllTimelines()
            Task { await LiveShower.sync(controller: controller) }
            if shouldPush, !self.isApplying {
                self.push()
            }
        }
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        session.delegate = self
        session.activate()
    }

    func push() {
        guard let controller else { return }
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        guard session.activationState == .activated else { return }
        guard let data = SyncCoding.encode(controller.snapshot(origin: .iphone)) else { return }
        let message = [SyncCoding.payloadKey: data]
        if session.isReachable {
            session.sendMessage(message, replyHandler: nil, errorHandler: nil)
        }
        do {
            try session.updateApplicationContext(message)
        } catch {
            session.transferUserInfo(message)
        }
    }

    private func receive(_ data: Data) {
        guard let controller, let snapshot = SyncCoding.decode(data) else { return }
        guard snapshot.origin == .watch else { return }
        isApplying = true
        let result = controller.apply(snapshot: snapshot)
        isApplying = false
        WidgetCenter.shared.reloadAllTimelines()
        Task { await LiveShower.sync(controller: controller) }
        if result.shouldPushBack {
            push()
        }
    }

    nonisolated func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: Error?
    ) {
        guard activationState == .activated else { return }
        Task { @MainActor in
            self.push()
        }
    }

    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}

    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        WCSession.default.activate()
    }

    nonisolated func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        guard let data = SyncCoding.data(from: applicationContext) else { return }
        Task { @MainActor in
            self.receive(data)
        }
    }

    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        guard let data = SyncCoding.data(from: message) else { return }
        Task { @MainActor in
            self.receive(data)
        }
    }

    nonisolated func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
        guard let data = SyncCoding.data(from: userInfo) else { return }
        Task { @MainActor in
            self.receive(data)
        }
    }
}
