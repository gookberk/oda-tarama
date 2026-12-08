import simd
import SwiftUI

enum WalkMode: String, CaseIterable {
    case orbit
    case walk

    var title: String {
        switch self {
        case .orbit: return "Dışarıdan"
        case .walk: return "İçeride"
        }
    }
}

final class WalkSession: ObservableObject {
    @Published var mode: WalkMode = .orbit
    var moveInput: SIMD2<Float> = .zero
}

struct WalkView: View {
    @EnvironmentObject private var router: AppRouter
    @StateObject private var session = WalkSession()

    var body: some View {
        ZStack {
            Palette.bg.ignoresSafeArea()

            if let url = router.snapshot?.usdzURL {
                RoomWalkARView(modelURL: url, session: session)
                    .ignoresSafeArea()
            } else {
                Text("Model yok")
                    .foregroundStyle(Palette.muted)
            }

            VStack {
                HStack {
                    BackChip(title: "Sonuç") {
                        router.screen = .result
                    }
                    Spacer()
                    modeToggle
                }
                .padding(.horizontal, 18)
                .padding(.top, 12)

                Spacer()

                HStack(alignment: .bottom) {
                    if session.mode == .walk {
                        JoystickPad { session.moveInput = $0 }
                            .frame(width: 128, height: 128)
                    }
                    Spacer()
                    caption
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 28)
            }
        }
        .onDisappear {
            session.moveInput = .zero
        }
    }

    private var modeToggle: some View {
        HStack(spacing: 0) {
            ForEach(WalkMode.allCases, id: \.self) { mode in
                Button {
                    session.mode = mode
                    session.moveInput = .zero
                } label: {
                    Text(mode.title)
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(session.mode == mode ? Palette.ink : Palette.cream)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 12)
                        .background(session.mode == mode ? Palette.gold : Color.clear, in: Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(Palette.surface.opacity(0.92), in: Capsule())
    }

    private var caption: some View {
        Text(session.mode == .orbit
             ? "Sürükle: çevir  ·  Çimdik: uzaklık"
             : "Sol: yürü  ·  Sağ: bak")
            .font(.system(size: 13, weight: .medium, design: .rounded))
            .foregroundStyle(Palette.cream.opacity(0.9))
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(.black.opacity(0.4), in: Capsule())
    }
}

struct JoystickPad: View {
    var onChange: (SIMD2<Float>) -> Void
    @State private var offset: CGSize = .zero

    private let radius: CGFloat = 48

    var body: some View {
        ZStack {
            Circle()
                .fill(.black.opacity(0.35))
                .overlay(Circle().stroke(Palette.gold.opacity(0.35), lineWidth: 1))
            Circle()
                .fill(Palette.gold)
                .frame(width: 44, height: 44)
                .offset(offset)
        }
        .contentShape(Circle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    let x = value.translation.width
                    let y = value.translation.height
                    let length = sqrt(x * x + y * y)
                    let clamped = min(length, radius)
                    let scale = length > 0 ? clamped / length : 0
                    offset = CGSize(width: x * scale, height: y * scale)
                    let nx = Float((x * scale) / radius)
                    let ny = Float((y * scale) / radius)
                    onChange(SIMD2(nx, -ny))
                }
                .onEnded { _ in
                    offset = .zero
                    onChange(.zero)
                }
        )
    }
}
