import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var router: AppRouter
    @EnvironmentObject private var store: ScanStore

    private var supported: Bool { RoomCaptureController.isSupported }

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 24)

            VStack(spacing: 28) {
                FloorPlanMark()
                    .frame(width: 96, height: 96)
                    .padding(22)
                    .background(Palette.goldSoft, in: RoundedRectangle(cornerRadius: 28, style: .continuous))

                VStack(spacing: 10) {
                    Text("Oda Tarama")
                        .font(.system(size: 40, weight: .light, design: .serif))
                        .foregroundStyle(Palette.cream)
                    Text("LiDAR ile gerçek taban alanı")
                        .font(.system(size: 17, weight: .regular, design: .rounded))
                        .foregroundStyle(Palette.muted)
                }
            }

            Spacer()

            VStack(alignment: .leading, spacing: 14) {
                hintRow(symbol: "figure.walk", text: "Odayı dolaş, tüm köşeleri göster.")
                hintRow(symbol: "square.dashed", text: "m² taban poligonlarından hesaplanır; en × boy değil.")
                hintRow(symbol: "exclamationmark.triangle", text: "Cam, ayna ve karanlık köşeler sapıtabilir.")
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.surface, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .padding(.horizontal, 22)

            Spacer()

            VStack(spacing: 12) {
                if supported {
                    Button("Odayı tara") {
                        store.clearPending()
                        router.snapshot = nil
                        router.screen = .scan
                    }
                    .buttonStyle(GoldButtonStyle())
                } else {
                    Text("Bu cihazda LiDAR yok. iPhone 12 Pro ve sonrası Pro modeller gerekir.")
                        .font(.system(size: 15, weight: .medium, design: .rounded))
                        .foregroundStyle(Palette.muted)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 12)
                }

                Button("Kayıtlar") {
                    router.screen = .saved
                }
                .buttonStyle(GhostButtonStyle())
                .overlay(alignment: .trailing) {
                    if !store.records.isEmpty {
                        Text("\(store.records.count)")
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .foregroundStyle(Palette.ink)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(Palette.gold, in: Capsule())
                            .padding(.trailing, 18)
                    }
                }
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 28)
        }
    }

    private func hintRow(symbol: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Palette.gold)
                .frame(width: 22)
            Text(text)
                .font(.system(size: 15, weight: .regular, design: .rounded))
                .foregroundStyle(Palette.cream.opacity(0.86))
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
