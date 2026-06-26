import SwiftUI
import RealityKit
import ILSEngine
import ILSFoundation
import ILSHandTracking
import SwiftData
import FVUI
import FVDomain
import FVSimulation
import FVCore

@main
struct FlappyVisionApp: App {
    @State private var handTrackingService = HandTrackingService.shared
    @State private var coordinator = GameCoordinator()
    
    var body: some SwiftUI.Scene {
        WindowGroup(id: "MenuWindow") {
            RootCoordinatorView()
                .environment(coordinator)
        }
        .modelContainer(for: LeaderboardEntry.self)
        
        ImmersiveSpace(id: "ImmersiveSpace") {
            ContentView()
                .environment(coordinator)
        }
        .immersionStyle(selection: .constant(.mixed), in: .mixed)
        .modelContainer(for: LeaderboardEntry.self)
    }
}
