import SwiftUI

struct WriteModuleHomeView: View {
    @Environment(AppRouter.self) private var router

    private let letters = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZ").map { String($0) }

    var body: some View {
        ZStack {
            GradientBackground()

            ScrollView {
                VStack(spacing: AppTheme.Spacing.xl) {
                    // Header
                    VStack(spacing: AppTheme.Spacing.sm) {
                        Image(systemName: AppIcons.write)
                            .font(.system(size: 48, weight: .bold))
                            .foregroundColor(AppTheme.Colors.writeModule)

                        Text("Writing")
                            .font(AppTheme.Typography.heading())
                            .foregroundColor(AppTheme.Colors.textPrimary)

                        Text("Trace letters and write words!")
                            .font(AppTheme.Typography.body())
                            .foregroundColor(AppTheme.Colors.textSecondary)
                    }
                    .padding(.top, AppTheme.Spacing.xl)

                    // Letter tracing grid
                    VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                        SectionHeaderView(
                            title: "Letter Tracing",
                            subtitle: "Trace each letter",
                            icon: AppIcons.letterTrace,
                            color: AppTheme.Colors.writeModule
                        )

                        AdaptiveLayoutContainer { layout in
                            LazyVGrid(
                                columns: Array(repeating: GridItem(.flexible()), count: layout.columns + 2),
                                spacing: AppTheme.Spacing.sm
                            ) {
                                ForEach(letters, id: \.self) { letter in
                                    Button {
                                        router.push(.letterTracing(letter: letter))
                                    } label: {
                                        Text(letter)
                                            .font(AppTheme.Typography.heading(28))
                                            .foregroundColor(.white)
                                            .frame(width: 56, height: 56)
                                            .background(AppTheme.Colors.writeModule)
                                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.sm))
                                    }
                                    .buttonStyle(BounceButtonStyle(scale: 0.92))
                                }
                            }
                            .padding(.horizontal, layout.horizontalPadding)
                        }
                        .frame(minHeight: 300)
                    }
                }
                .padding(.bottom, AppTheme.Spacing.xxxl)
            }
        }
        .navigationTitle("Write")
        .navigationBarTitleDisplayMode(.inline)
    }
}
