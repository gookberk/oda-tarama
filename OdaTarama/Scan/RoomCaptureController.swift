import Combine
import Foundation
import RoomPlan
import SwiftUI

@MainActor
final class RoomCaptureController: NSObject, ObservableObject {
    let captureView = RoomCaptureView(frame: .zero)

    @Published var isRunning = false
    @Published var isProcessing = false
    @Published var processedRoom: CapturedRoom?
    @Published var resultGeneration = 0
    @Published var errorMessage: String?

    override init() {
        super.init()
        captureView.captureSession.delegate = self
        captureView.delegate = self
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

extension RoomCaptureController: RoomCaptureViewDelegate {
    nonisolated func captureView(
        shouldPresent roomDataForProcessing: CapturedRoomData,
        error: Error?
    ) -> Bool {
        if error != nil {
            Task { @MainActor in
                self.isProcessing = false
                self.errorMessage = "Tarama işlenemedi. Tüm köşeleri dolaşıp yeniden dene."
            }
            return false
        }
        return true
    }

    nonisolated func captureView(didPresent processedResult: CapturedRoom, error: Error?) {
        Task { @MainActor in
            self.isProcessing = false
            if let error {
                self.errorMessage = error.localizedDescription
                return
            }
            self.processedRoom = processedResult
            self.resultGeneration += 1
        }
    }
}

extension RoomCaptureController: RoomCaptureSessionDelegate {
    nonisolated func captureSession(_ session: RoomCaptureSession, didUpdate room: CapturedRoom) {}

    nonisolated func captureSession(
        _ session: RoomCaptureSession,
        didEndWith data: CapturedRoomData,
        error: Error?
    ) {
        guard let error else { return }
        Task { @MainActor in
            self.isProcessing = false
            self.isRunning = false
            self.errorMessage = error.localizedDescription
        }
    }
}
