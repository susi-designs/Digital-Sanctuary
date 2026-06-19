import SwiftUI
import CoreData

// MARK: - Tab Identifiers
enum AppTab: Int, CaseIterable {
    case timeline
    case compose
    case insights
    case settings

    var title: String {
        switch self {
        case .timeline: return "Timeline"
        case .compose:  return "Compose"
        case .insights: return "Insights"
        case .settings: return "Settings"
        }
    }

    var icon: String {
        switch self {
        case .timeline: return "chart.bar.doc.horizontal"
        case .compose:  return "scribble.variable"
        case .insights: return "chart.bar"
        case .settings: return "gearshape"
        }
    }

    var activeIcon: String {
        switch self {
        case .timeline: return "chart.bar.doc.horizontal.fill"
        case .compose:  return "scribble.variable"
        case .insights: return "chart.bar.fill"
        case .settings: return "gearshape.fill"
        }
    }
}

// MARK: - Root Content View
struct ContentView: View {
    @State private var selectedTab: AppTab = .timeline
    @State private var showCompose: Bool = false

    var body: some View {
        ZStack(alignment: .bottom) {
            // Screen content — padded so scroll views don't hide behind tab bar
            Group {
                switch selectedTab {
                case .timeline:
                    TimelineView(onComposeTap: { showCompose = true })
                case .compose:
                    TimelineView(onComposeTap: { showCompose = true })
                case .insights:
                    InsightsView()
                case .settings:
                    SettingsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .safeAreaInset(edge: .bottom) {
                // Reserve space equal to the tab bar so content isn't hidden behind it
                Color.clear.frame(height: 72)
            }

            // Tab bar always on top
            DSTabBar(selectedTab: $selectedTab, onComposeTap: {
                showCompose = true
            })
        }
        .ignoresSafeArea(edges: .bottom)
        .sheet(isPresented: $showCompose) {
            ComposeView()
        }
        .tint(.dsPrimaryDark)
        .onChange(of: selectedTab) {
            if selectedTab == .compose {
                showCompose = true
                selectedTab = .timeline
            }
        }
    }
}

// MARK: - Tab Bar
struct DSTabBar: View {
    @Binding var selectedTab: AppTab
    let onComposeTap: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 0) {
            ForEach(AppTab.allCases, id: \.self) { tab in
                Button {
                    if tab == .compose {
                        onComposeTap()
                    } else {
                        selectedTab = tab
                    }
                } label: {
                    tabItem(tab: tab, isActive: selectedTab == tab)
                }
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.top, DSSpacing.sm)
        .padding(.bottom, DSSpacing.xl)          // extra bottom for home indicator
        .padding(.horizontal, DSSpacing.xs)
        .background(
            Color.dsBackground
                .shadow(color: .black.opacity(0.07), radius: 16, x: 0, y: -2)
                .ignoresSafeArea(edges: .bottom)
        )
    }

    @ViewBuilder
    private func tabItem(tab: AppTab, isActive: Bool) -> some View {
        if isActive && tab != .compose {
            // Active: horizontal pill with icon + label
            HStack(spacing: DSSpacing.xxs + 2) {
                Image(systemName: tab.activeIcon)
                    .font(.system(size: 15, weight: .semibold))
                Text(tab.title)
                    .font(.dsLabelS)
            }
            .foregroundColor(.white)
            .padding(.horizontal, DSSpacing.sm)
            .padding(.vertical, DSSpacing.xs)
            .background(Color.dsPrimaryDark)
            .clipShape(Capsule())
        } else {
            // Inactive (or Compose): stacked icon + label
            VStack(spacing: 3) {
                Image(systemName: tab == .compose ? tab.icon : (isActive ? tab.activeIcon : tab.icon))
                    .font(.system(size: 18, weight: .medium))
                Text(tab.title)
                    .font(.dsLabelXS)
            }
            .foregroundColor(isActive ? .dsPrimaryDark : .dsTextTertiary)
            .padding(.vertical, DSSpacing.xxs)
        }
    }
}

// MARK: - Preview
#Preview {
    ContentView()
        .environment(\.managedObjectContext, PersistenceController.previewWithEntries.container.viewContext)
}
