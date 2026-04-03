import SwiftUI

@MainActor
struct ApprovedView: View {
    var body: some View {
        Text("Approved ✓")
            .font(.system(size: 13))
            .foregroundStyle(AIColors.statusDone)
            .frame(width: PanelSize.approved.width, height: PanelSize.approved.height)
    }
}
