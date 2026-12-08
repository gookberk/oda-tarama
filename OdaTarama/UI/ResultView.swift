import SwiftUI

struct ResultView: View {
    @EnvironmentObject private var router: AppRouter
    @EnvironmentObject private var store: ScanStore
    @State private var saveError: String?
    @State private var justSaved = false

    private var snapshot: ScanSnapshot? { router.snapshot }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                BackChip(title: "Başla") {
                    store.clearPending()
                    router.snapshot = nil
                    router.screen = .home
                }
                Spacer()
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)

            Spacer(minLength: 8)

            if let snapshot {
                VStack(spacing: 8) {
                    Eyebrow(text: "Taban alanı")
                    if snapshot.metrics.usedPolygon {
                        Text(Formatters.area(snapshot.metrics.floorAreaM2))
                            .font(.system(size: 88, weight: .ultraLight, design: .rounded))
                            .foregroundStyle(Palette.cream)
                            .minimumScaleFactor(0.5)
                            .lineLimit(1)
                            .padding(.horizontal, 16)
                        Text("m²")
                            .font(.system(size: 28, weight: .light, design: .rounded))
                            .foregroundStyle(Palette.gold)
                    } else {
                        Text("—")
                            .font(.system(size: 88, weight: .ultraLight, design: .rounded))
                            .foregroundStyle(Palette.cream.opacity(0.4))
                        Text("Poligon yok. Tüm köşeleri dolaşıp yeniden tara.")
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundStyle(Palette.muted)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 28)
                    }
                    Text("Taban poligonlarından ölçüldü")
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundStyle(Palette.muted)
                        .opacity(snapshot.metrics.usedPolygon ? 1 : 0)
                }

                Spacer(minLength: 20)

                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Text("En × boy (kontrol)")
                            .foregroundStyle(Palette.muted)
                        Spacer()
                        Text("\(Formatters.meters(snapshot.metrics.bboxLengthM)) × \(Formatters.meters(snapshot.metrics.bboxWidthM)) m")
                            .foregroundStyle(Palette.cream)
                    }
                    HStack {
                        Text("Dikdörtgen kutu")
                            .foregroundStyle(Palette.muted)
                        Spacer()
                        Text("\(Formatters.area(snapshot.metrics.bboxAreaM2)) m²")
                            .foregroundStyle(Palette.cream)
                    }
                    Rectangle()
                        .fill(Palette.line)
                        .frame(height: 1)
                    HStack {
                        metric("Duvar", snapshot.metrics.wallCount)
                        metric("Kapı", snapshot.metrics.doorCount)
                        metric("Pencere", snapshot.metrics.windowCount)
                    }
                    Text("L oda ve girintilerde gerçek m² kutudan küçük çıkar.")
                        .font(.system(size: 13, weight: .regular, design: .rounded))
                        .foregroundStyle(Palette.muted)
                }
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .padding(20)
                .background(Palette.surface, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                .padding(.horizontal, 22)
            }

            Spacer()

            if let saveError {
                Text(saveError)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(Palette.danger)
                    .padding(.bottom, 8)
            }

            VStack(spacing: 10) {
                Button("İçinde gez") {
                    router.screen = .walk
                }
                .buttonStyle(GoldButtonStyle())
                .disabled(snapshot == nil)
                .opacity(snapshot == nil ? 0.45 : 1)

                Button(snapshot?.isSaved == true || justSaved ? "Kaydedildi" : "Kaydet") {
                    save()
                }
                .buttonStyle(GhostButtonStyle())
                .disabled(snapshot?.isSaved == true || justSaved)

                Button("Yeniden tara") {
                    store.clearPending()
                    router.snapshot = nil
                    router.screen = .scan
                }
                .buttonStyle(QuietButtonStyle())
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 28)
        }
    }

    private func metric(_ title: String, _ value: Int) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundStyle(Palette.muted)
            Text("\(value)")
                .font(.system(size: 22, weight: .light, design: .rounded))
                .foregroundStyle(Palette.cream)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func save() {
        guard var snapshot else { return }
        do {
            snapshot = try store.save(snapshot)
            router.snapshot = snapshot
            justSaved = true
            saveError = nil
        } catch {
            saveError = "Kayıt yazılamadı."
        }
    }
}
