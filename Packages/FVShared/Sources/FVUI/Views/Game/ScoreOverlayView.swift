import SwiftUI

public struct ScoreOverlayView: View {
    let score: Int
    
    public init(score: Int) {
        self.score = score
    }
    
    public var body: some View {
        Text("Score: \(score)")
            .font(.system(size: 80, weight: .bold))
            .foregroundStyle(.white)
    }
}
