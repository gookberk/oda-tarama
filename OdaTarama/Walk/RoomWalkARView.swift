import RealityKit
import simd
import SwiftUI
import UIKit

struct RoomWalkARView: UIViewRepresentable {
    let modelURL: URL
    @ObservedObject var session: WalkSession

    func makeCoordinator() -> Coordinator {
        Coordinator(session: session)
    }

    func makeUIView(context: Context) -> ARView {
        let view = ARView(frame: .zero, cameraMode: .nonAR, automaticallyConfigureSession: false)
        view.environment.background = .color(UIColor(red: 0.05, green: 0.055, blue: 0.07, alpha: 1))
        view.renderOptions.insert(.disableMotionBlur)

        let camera = PerspectiveCamera()
        camera.camera.fieldOfViewInDegrees = 68
        let cameraAnchor = AnchorEntity(world: .zero)
        cameraAnchor.addChild(camera)
        view.scene.addAnchor(cameraAnchor)
        context.coordinator.camera = camera
        context.coordinator.cameraAnchor = cameraAnchor
        context.coordinator.arView = view

        let sun = DirectionalLight()
        sun.light.intensity = 1400
        sun.light.color = .white
        sun.shadow = nil
        sun.look(at: SIMD3<Float>(0, 0, 0), from: SIMD3<Float>(4, 8, 3), relativeTo: nil)
        let sunAnchor = AnchorEntity(world: .zero)
        sunAnchor.addChild(sun)
        view.scene.addAnchor(sunAnchor)

        let fill = PointLight()
        fill.light.intensity = 800
        fill.light.attenuationRadius = 18
        fill.position = SIMD3<Float>(0, 2.4, 0)
        let fillAnchor = AnchorEntity(world: .zero)
        fillAnchor.addChild(fill)
        view.scene.addAnchor(fillAnchor)
        context.coordinator.fillLight = fill

        let pan = UIPanGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handlePan(_:)))
        pan.maximumNumberOfTouches = 1
        view.addGestureRecognizer(pan)
        let pinch = UIPinchGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handlePinch(_:)))
        view.addGestureRecognizer(pinch)

        context.coordinator.load(from: modelURL, into: view)
        context.coordinator.start()
        return view
    }

    func updateUIView(_ uiView: ARView, context: Context) {
        context.coordinator.session = session
    }

    static func dismantleUIView(_ uiView: ARView, coordinator: Coordinator) {
        coordinator.stop()
    }

    final class Coordinator: NSObject {
        var session: WalkSession
        weak var arView: ARView?
        var camera: PerspectiveCamera?
        var cameraAnchor: AnchorEntity?
        var fillLight: PointLight?
        var displayLink: CADisplayLink?
        var lastTimestamp: TimeInterval = 0

        var yaw: Float = .pi / 4
        var pitch: Float = 0.40
        var distance: Float = 8
        var target = SIMD3<Float>(0, 1.1, 0)
        var eye = SIMD3<Float>(0, 1.55, 0)
        var lookYaw: Float = 0
        var lookPitch: Float = 0
        var boundsMin = SIMD3<Float>(-6, 0, -6)
        var boundsMax = SIMD3<Float>(6, 3, 6)
        var pinchStart: Float = 8

        init(session: WalkSession) {
            self.session = session
        }

        func start() {
            let link = CADisplayLink(target: self, selector: #selector(tick(_:)))
            link.add(to: .main, forMode: .common)
            displayLink = link
        }

        func stop() {
            displayLink?.invalidate()
            displayLink = nil
        }

        func load(from url: URL, into view: ARView) {
            let loaded: Entity
            do {
                loaded = try Entity.load(contentsOf: url)
            } catch {
                return
            }
            let anchor = AnchorEntity(world: .zero)
            anchor.addChild(loaded)
            view.scene.addAnchor(anchor)
            let bounds = loaded.visualBounds(relativeTo: nil)
            let center = bounds.center
            let extents = bounds.extents
            target = SIMD3(center.x, max(center.y, 0.9), center.z)
            eye = SIMD3(center.x, 1.55, center.z)
            let radius = max(max(extents.x, extents.z) * 1.15, 3.5)
            distance = radius
            boundsMin = SIMD3(bounds.min.x + 0.35, bounds.min.y, bounds.min.z + 0.35)
            boundsMax = SIMD3(bounds.max.x - 0.35, bounds.max.y, bounds.max.z - 0.35)
            fillLight?.position = SIMD3(center.x, max(bounds.max.y - 0.2, 2.2), center.z)
            applyCamera(animated: false)
        }

        @objc func tick(_ link: CADisplayLink) {
            let dt: Float
            if lastTimestamp == 0 {
                dt = 1 / 60
            } else {
                dt = Float(link.targetTimestamp - lastTimestamp)
            }
            lastTimestamp = link.targetTimestamp
            guard session.mode == .walk else {
                applyCamera(animated: false)
                return
            }

            let input = session.moveInput
            if simd_length(input) > 0.05 {
                let forward = SIMD3<Float>(-sin(lookYaw), 0, -cos(lookYaw))
                let right = SIMD3<Float>(cos(lookYaw), 0, -sin(lookYaw))
                let speed: Float = 1.45
                eye += (forward * input.y + right * input.x) * speed * dt
                eye.x = min(max(eye.x, boundsMin.x), boundsMax.x)
                eye.z = min(max(eye.z, boundsMin.z), boundsMax.z)
                eye.y = 1.55
            }
            applyCamera(animated: false)
        }

        func applyCamera(animated: Bool) {
            guard let camera else { return }
            let position: SIMD3<Float>
            let look: SIMD3<Float>
            if session.mode == .orbit {
                let clampedPitch = min(max(pitch, 0.08), 1.25)
                position = SIMD3(
                    target.x + distance * sin(yaw) * cos(clampedPitch),
                    target.y + distance * sin(clampedPitch),
                    target.z + distance * cos(yaw) * cos(clampedPitch)
                )
                look = target
            } else {
                let clampedPitch = min(max(lookPitch, -0.6), 0.55)
                let forward = SIMD3<Float>(
                    -sin(lookYaw) * cos(clampedPitch),
                    sin(clampedPitch),
                    -cos(lookYaw) * cos(clampedPitch)
                )
                position = eye
                look = eye + forward
            }
            camera.look(at: look, from: position, relativeTo: nil)
        }

        @objc func handlePan(_ gesture: UIPanGestureRecognizer) {
            let delta = gesture.translation(in: gesture.view)
            gesture.setTranslation(.zero, in: gesture.view)
            let dx = Float(delta.x)
            let dy = Float(delta.y)
            if session.mode == .orbit {
                yaw -= dx * 0.008
                pitch += dy * 0.006
                pitch = min(max(pitch, 0.08), 1.25)
            } else {
                lookYaw -= dx * 0.006
                lookPitch -= dy * 0.005
                lookPitch = min(max(lookPitch, -0.6), 0.55)
            }
            applyCamera(animated: false)
        }

        @objc func handlePinch(_ gesture: UIPinchGestureRecognizer) {
            guard session.mode == .orbit else { return }
            if gesture.state == .began {
                pinchStart = distance
            }
            distance = min(max(pinchStart / Float(gesture.scale), 2.2), 22)
            applyCamera(animated: false)
        }
    }
}
