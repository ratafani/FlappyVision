import SwiftUI

public struct RootCoordinatorView: View {
    @Environment(GameCoordinator.self) private var coordinator
    @Environment(\.openImmersiveSpace) private var openImmersiveSpace
    @Environment(\.dismissImmersiveSpace) private var dismissImmersiveSpace
    @Environment(\.openWindow) private var openWindow
    @Environment(\.dismissWindow) private var dismissWindow

    public init() {}

    public var body: some View {
        MenuView()
            .onChange(of: coordinator.currentRoute) { oldRoute, newRoute in
                Task {
                    if newRoute == .game {
                        await openImmersiveSpace(id: "ImmersiveSpace")
                        dismissWindow(id: "MenuWindow")
                    } else if newRoute == .menu {
                        openWindow(id: "MenuWindow")
                        await dismissImmersiveSpace()
                    }
                }
            }
    }
}
