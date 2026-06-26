import SwiftUI
import FVDomain

public struct GameOverOverlayView: View {
    @Bindable var viewModel: GameViewModel
    let onSave: () -> Void
    
    public init(viewModel: GameViewModel, onSave: @escaping () -> Void) {
        self.viewModel = viewModel
        self.onSave = onSave
    }
    
    public var body: some View {
        VStack(spacing: 20) {
            Text("GAME OVER")
                .font(.system(size: 100, weight: .heavy))
                .foregroundStyle(.red)
                .shadow(color: .black, radius: 10)
            
            TextField("Enter your name", text: $viewModel.playerName)
                .font(.largeTitle)
                .padding()
                .frame(maxWidth: 400)
                .background(.white.opacity(0.9))
                .cornerRadius(15)
                .foregroundStyle(.black)
            
            Button(action: onSave) {
                Text("Save & Main Menu")
                    .font(.largeTitle)
                    .padding()
            }
            .glassBackgroundEffect()
        }
    }
}
