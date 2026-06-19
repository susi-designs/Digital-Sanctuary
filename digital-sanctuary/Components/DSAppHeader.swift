import SwiftUI

// MARK: - App Navigation Header (shared across all tabs)
struct DSAppHeader: View {
    var body: some View {
        HStack {
            Text("Digital Sanctuary")
                .font(.dsH3)
                .foregroundColor(.dsTextPrimary)
            Spacer()
        }
        .padding(.horizontal, DSSpacing.md)
        .padding(.vertical, DSSpacing.sm)
        .background(Color.dsBackground)
    }
}

// MARK: - Preview
#Preview {
    DSAppHeader()
        .background(Color.dsBackground)
}
