import SwiftUI

struct HiveTabBar: View {
    @Binding var selectedTab: MainTabView.Tab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(MainTabView.Tab.allCases, id: \.self) { tab in
                Button {
                    selectedTab = tab
                    let impact = UIImpactFeedbackGenerator(style: .light)
                    impact.impactOccurred()
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: selectedTab == tab ? tab.selectedIconName : tab.iconName)
                            .font(.system(size: 22, weight: selectedTab == tab ? .semibold : .regular))
                        Text(tab.title)
                            .font(.hiveCaptionSemibold)
                    }
                    .foregroundStyle(selectedTab == tab ? Color.hiveAccent : Color.hiveTextMuted)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                }
                .buttonStyle(.plain)
                .animation(.easeInOut(duration: 0.15), value: selectedTab)
            }
        }
        .padding(.horizontal, HiveSpacing.md)
        .padding(.vertical, HiveSpacing.sm)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: HiveRadius.lg))
        .shadow(color: .black.opacity(0.08), radius: 12, y: 4)
        .padding(.horizontal, HiveSpacing.lg)
        .padding(.bottom, 8)
    }
}
