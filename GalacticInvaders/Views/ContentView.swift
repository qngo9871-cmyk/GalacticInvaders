import SwiftUI
import SpriteKit

struct ContentView: View {
    @State private var scene: SKScene?

    var body: some View {
        GeometryReader { geo in
            Group {
                if let scene {
                    SpriteView(scene: scene)
                } else {
                    Color.black
                        .onAppear { scene = makeScene(size: geo.size) }
                }
            }
        }
        .ignoresSafeArea()
        .statusBarHidden()
    }

    private func makeScene(size: CGSize) -> SKScene {
        // Scene is sized to exactly match the device viewport (not a fixed logical
        // size) so HUD elements anchored near the edges never get cropped by
        // aspect-ratio scaling across different iPhone screen sizes.
        let scene: SKScene
        #if DEBUG
        if let capture = ProcessInfo.processInfo.environment["GI_CAPTURE"] {
            let gameScene = GameScene(size: size)
            gameScene.debugCaptureMode = capture
            scene = gameScene
        } else if ProcessInfo.processInfo.environment["GI_START_IN_GAME"] != nil {
            scene = GameScene(size: size)
        } else {
            scene = TitleScene(size: size)
        }
        #else
        scene = TitleScene(size: size)
        #endif
        scene.scaleMode = .resizeFill
        return scene
    }
}
