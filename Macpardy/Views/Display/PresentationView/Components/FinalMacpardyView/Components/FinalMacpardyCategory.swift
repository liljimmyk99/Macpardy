import SwiftUI

extension FinalMacpardyView {
    @ViewBuilder
    func finalMacpardyCategory() -> some View {
        if let categoryTitle = gameState.currentCategoryTitle {
            Text(categoryTitle.uppercased())
                .font(.system(size: 48, weight: .bold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
        }
    }
}
