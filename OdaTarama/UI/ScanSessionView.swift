import SwiftUI

struct ScanSessionView: View {
    @EnvironmentObject private var router: AppRouter
    @EnvironmentObject private var store: ScanStore
    @StateObject private var capture = RoomCaptureController()
    @State private var exportError: String?

    var body: some View {
        ZStack {
            Palette.bg.ignoresSafeArea()
            RoomCaptureHost(controller: capture)
                .ignoresSafeArea()

            VStack {
                HStack {
                    BackChip(title: "İptal") {
                        capture.cancel()
                        router.screen = .home
                    }
                    Spacer()
                }
                .padding(.horizontal, 18)
                .padding(.top, 12)

                Spacer()

                VStack(spacing: 14) {
                    Text(capture.isProcessing
                         ? "Model işleniyor…"
                         : "Yavaşça dolaş. Tüm köşeleri, tabanı ve duvarları göster.")
                        .font(.system(size: 15, weight: .medium, design: .rounded))
                        .foregroundStyle(Palette.cream)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 10)
                        .background(.black.opacity(0.45), in: Capsule())

                    if let exportError {
                        Text(exportError)
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundStyle(Palette.danger)
                            .multilineTextAlignment(.center)
                    }

                    Button(capture.isProcessing ? "İşleniyor" : "Bitir") {
                        capture.stopAndProcess()
                    }
                    .buttonStyle(GoldButtonStyle())
                    .disabled(capture.isProcessing || !capture.isRunning)
                    .opacity(capture.isProcessing ? 0.55 : 1)
                    .padding(.horizontal, 22)
                }
                .padding(.bottom, 28)
            }
        }
        .onAppear {
            capture.start()
        }
        .onDisappear {
            capture.cancel()
        }
        .onChange(of: capture.resultGeneration) { _, generation in
            guard generation > 0, let room = capture.processedRoom else { return }
            do {
                let snapshot = try store.makePendingSnapshot(from: room)
                router.snapshot = snapshot
                router.screen = .result
            } catch {
                exportError = "Model kaydedilemedi. Yeniden taramayı dene."
            }
        }
        .onChange(of: capture.errorMessage) { _, message in
            if let message {
                exportError = message
            }
        }
    }
}
