import SwiftUI

struct GoldButtonStyle: ButtonStyle {
    var fullWidth: Bool = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 17, weight: .semibold, design: .rounded))
            .foregroundStyle(Palette.ink)
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .padding(.vertical, 16)
            .padding(.horizontal, fullWidth ? 0 : 22)
            .background(Palette.gold, in: Capsule())
            .opacity(configuration.isPressed ? 0.82 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}

struct GhostButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .semibold, design: .rounded))
            .foregroundStyle(Palette.cream)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Palette.surface, in: Capsule())
            .overlay(
                Capsule().stroke(Palette.line, lineWidth: 1)
            )
            .opacity(configuration.isPressed ? 0.82 : 1)
    }
}

struct QuietButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .medium, design: .rounded))
            .foregroundStyle(Palette.muted)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

struct BackChip: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 13, weight: .semibold))
                Text(title)
                    .font(.system(size: 15, weight: .medium, design: .rounded))
            }
            .foregroundStyle(Palette.cream)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Palette.surface.opacity(0.92), in: Capsule())
        }
        .buttonStyle(.plain)
    }
}

struct Eyebrow: View {
    let text: String

    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 12, weight: .semibold, design: .rounded))
            .tracking(2.2)
            .foregroundStyle(Palette.gold)
    }
}

struct FloorPlanMark: View {
    var body: some View {
        Canvas { context, size in
            let inset: CGFloat = 8
            let w = size.width - inset * 2
            let h = size.height - inset * 2
            var path = Path()
            path.move(to: CGPoint(x: inset, y: inset))
            path.addLine(to: CGPoint(x: inset + w * 0.72, y: inset))
            path.addLine(to: CGPoint(x: inset + w * 0.72, y: inset + h * 0.46))
            path.addLine(to: CGPoint(x: inset + w * 0.42, y: inset + h * 0.46))
            path.addLine(to: CGPoint(x: inset + w * 0.42, y: inset + h))
            path.addLine(to: CGPoint(x: inset, y: inset + h))
            path.closeSubpath()

            context.stroke(
                path,
                with: .color(Palette.gold.opacity(0.85)),
                style: StrokeStyle(lineWidth: 3, lineJoin: .round)
            )
            context.fill(path, with: .color(Palette.gold.opacity(0.08)))
        }
        .aspectRatio(1, contentMode: .fit)
    }
}
