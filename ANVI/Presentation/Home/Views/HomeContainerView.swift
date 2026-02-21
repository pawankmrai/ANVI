import SwiftUI

struct HomeContainerView: View {
    @Environment(AppRouter.self) private var router
    @Environment(\.horizontalSizeClass) private var hSizeClass
    @State var viewModel: HomeViewModel
    @State var avatarViewModel: AvatarViewModel

    var body: some View {
        Group {
            if hSizeClass == .regular && DeviceInfo.isIPad {
                ipadLayout
            } else {
                iphoneLayout
            }
        }
        .onAppear { viewModel.onAppear() }
        .onDisappear { viewModel.onDisappear() }
        .overlay(alignment: .top) {
            if viewModel.isScreenTimeLimitReached {
                screenTimeBanner
            }
        }
    }

    // MARK: - iPad: NavigationSplitView with sidebar
    private var ipadLayout: some View {
        NavigationSplitView {
            SidebarMenuView(
                viewModel: viewModel,
                avatarViewModel: avatarViewModel
            )
        } detail: {
            HomeGridView(viewModel: viewModel)
        }
    }

    // MARK: - iPhone: Full screen with grid
    private var iphoneLayout: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    AvatarHeaderView(viewModel: viewModel, avatarViewModel: avatarViewModel)
                    HomeGridView(viewModel: viewModel)
                }
            }
            .background(GradientBackground())
            .navigationBarHidden(true)
        }
    }

    private var screenTimeBanner: some View {
        VStack {
            HStack {
                Image(systemName: AppIcons.timer)
                Text("Screen time limit reached for today!")
                    .font(AppTheme.Typography.body(14, weight: .semibold))
                Spacer()
            }
            .foregroundColor(.white)
            .padding(AppTheme.Spacing.sm)
            .background(AppTheme.Colors.warning)
        }
        .transition(.move(edge: .top))
    }
}

// MARK: - iPad Sidebar
struct SidebarMenuView: View {
    let viewModel: HomeViewModel
    let avatarViewModel: AvatarViewModel
    @Environment(AppRouter.self) private var router

    var body: some View {
        List {
            // Avatar + greeting header
            Section {
                VStack(spacing: AppTheme.Spacing.md) {
                    AvatarSceneView(viewModel: avatarViewModel, size: 120)
                    Text("\(viewModel.greeting), \(viewModel.childFirstName)!")
                        .font(AppTheme.Typography.heading(20))
                        .foregroundColor(AppTheme.Colors.textPrimary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, AppTheme.Spacing.lg)
            }

            // Module links
            Section("Learn") {
                ForEach(moduleItems, id: \.title) { item in
                    Button {
                        router.push(item.route)
                    } label: {
                        Label(item.title, systemImage: item.icon)
                            .foregroundColor(item.color)
                            .font(AppTheme.Typography.body(16, weight: .semibold))
                    }
                    .listRowBackground(item.color.opacity(0.08))
                }
            }

            Section("More") {
                Button {
                    router.push(.badgeGallery)
                } label: {
                    Label("My Badges", systemImage: AppIcons.badge)
                        .foregroundColor(AppTheme.Colors.accent)
                }

                Button {
                    router.presentParentGate()
                } label: {
                    Label("Parent Corner", systemImage: AppIcons.parent)
                        .foregroundColor(AppTheme.Colors.textSecondary)
                }
            }
        }
        .listStyle(.sidebar)
        .navigationTitle("ANVI")
    }

    private var moduleItems: [(title: String, icon: String, route: AppRoute, color: Color)] {
        [
            ("Read", AppIcons.read, .readModuleHome, AppTheme.Colors.readModule),
            ("Write", AppIcons.write, .writeModuleHome, AppTheme.Colors.writeModule),
            ("Draw", AppIcons.draw, .drawModuleHome, AppTheme.Colors.drawModule),
        ]
    }
}
