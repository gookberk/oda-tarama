import Combine
import Foundation
import RoomPlan
import SwiftUI

@MainActor
final class RoomCaptureController: ObservableObject {
    let captureView = RoomCaptureView(frame: .zero)
    private let bridge = RoomCaptureBridge()

    @Published var isRunning = false
    @Published var isProcessing = false
    @Published var processedRoom: CapturedRoom?
    @Published var resultGeneration = 0
    @Published var errorMessage: String?

    init() {
        captureView.captureSession.delegate = bridge
        captureView.delegate = bridge
        bridge.onShouldPresentError = { [weak self] in
            self?.isProcessing = false
            self?.errorMessage = "Tarama işlenemedi. Tüm köşeleri dolaşıp yeniden dene."
        }
        bridge.onDidPresent = { [weak self] room, error in
            guard let self else { return }
            self.isProcessing = false
            if let error {
                self.errorMessage = error.localizedDescription
                return
            }
            self.processedRoom = room
            self.resultGeneration += 1
        }
        bridge.onSessionError = { [weak self] error in
            self?.isProcessing = false
            self?.isRunning = false
            self?.errorMessage = error.localizedDescription
        }
    }

    static var isSupported: Bool {
        RoomCaptureSession.isSupported
    }

    func start() {
        processedRoom = nil
        errorMessage = nil
        isProcessing = false
        let configuration = RoomCaptureSession.Configuration()
        captureView.captureSession.run(configuration: configuration)
        isRunning = true
    }

    func stopAndProcess() {
        guard isRunning else { return }
        isProcessing = true
        captureView.captureSession.stop()
        isRunning = false
    }

    func cancel() {
        if isRunning {
            captureView.captureSession.stop()
        }
        isRunning = false
        isProcessing = false
    }
}

/// RoomPlan's ObjC delegates inherit NSCoding via iOS 18.5 `NSObject.h`
/// `initWithCoder:`. Keep that NSObject off the SwiftUI model; Xcode 16.4
/// otherwise fails with "type does not conform to protocol 'NSCoding'".
@objc(OTRoomCaptureBridge)
private final class RoomCaptureBridge: NSObject, RoomCaptureViewDelegate, RoomCaptureSessionDelegate {
    var onShouldPresentError: (@MainActor () -> Void)?
    var onDidPresent: (@MainActor (CapturedRoom, Error?) -> Void)?
    var onSessionError: (@MainActor (Error) -> Void)?

    override init() {
        super.init()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func encode(with coder: NSCoder) {}

    nonisolated func captureView(
        shouldPresent roomDataForProcessing: CapturedRoomData,
        error: Error?
    ) -> Bool {
        if error != nil {
            Task { @MainActor in
                self.onShouldPresentError?()
            }
            return false
        }
        return true
    }

    nonisolated func captureView(didPresent processedResult: CapturedRoom, error: Error?) {
        Task { @MainActor in
            self.onDidPresent?(processedResult, error)
        }
    }

    nonisolated func captureSession(_ session: RoomCaptureSession, didUpdate room: CapturedRoom) {}

    nonisolated func captureSession(
        _ session: RoomCaptureSession,
        didEndWith data: CapturedRoomData,
        error: Error?
    ) {
        guard let error else { return }
        Task { @MainActor in
            self.onSessionError?(error)
        }
    }
}
