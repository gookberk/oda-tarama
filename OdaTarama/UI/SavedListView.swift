import SwiftUI

struct SavedListView: View {
    @EnvironmentObject private var router: AppRouter
    @EnvironmentObject private var store: ScanStore

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                BackChip(title: "Başla") {
                    router.screen = .home
                }
                Spacer()
                Text("Kayıtlar")
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .foregroundStyle(Palette.cream)
                Spacer()
                Color.clear.frame(width: 76, height: 1)
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)
            .padding(.bottom, 8)

            if store.records.isEmpty {
                Spacer()
                VStack(spacing: 10) {
                    Image(systemName: "tray")
                        .font(.system(size: 28, weight: .light))
                        .foregroundStyle(Palette.gold)
                    Text("Henüz kayıt yok")
                        .font(.system(size: 18, weight: .medium, design: .rounded))
                        .foregroundStyle(Palette.cream)
                    Text("Bir oda tarayıp kaydet.")
                        .font(.system(size: 15, weight: .regular, design: .rounded))
                        .foregroundStyle(Palette.muted)
                }
                Spacer()
            } else {
                List {
                    ForEach(store.records) { record in
                        Button {
                            if let snapshot = store.snapshot(for: record) {
                                router.snapshot = snapshot
                                router.screen = .result
                            }
                        } label: {
                            HStack(spacing: 16) {
                                Text(record.metrics.usedPolygon
                                     ? Formatters.area(record.metrics.floorAreaM2)
                                     : "—")
                                    .font(.system(size: 28, weight: .light, design: .rounded))
                                    .foregroundStyle(Palette.gold)
                                    .frame(width: 88, alignment: .leading)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("m²")
                                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                                        .foregroundStyle(Palette.muted)
                                    Text(Formatters.dateTime(record.createdAt))
                                        .font(.system(size: 15, weight: .medium, design: .rounded))
                                        .foregroundStyle(Palette.cream)
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(Palette.muted)
                            }
                        }
                        .listRowBackground(Palette.surface)
                        .listRowSeparatorTint(Palette.line)
                    }
                    .onDelete { offsets in
                        offsets.map { store.records[$0] }.forEach { store.delete($0) }
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .padding(.top, 8)
            }
        }
    }
}
