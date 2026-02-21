import SwiftUI

struct ReadModuleHomeView: View {
    @Environment(AppRouter.self) private var router
    @State var viewModel: ReadModuleViewModel

    var body: some View {
        ZStack {
            ModuleGradientBackground(module: AppConstants.Module.read)
                .opacity(0.15)
            GradientBackground()

            ScrollView {
                VStack(spacing: AppTheme.Spacing.xl) {
                    // Header
                    VStack(spacing: AppTheme.Spacing.sm) {
                        Image(systemName: AppIcons.read)
                            .font(.system(size: 48, weight: .bold))
                            .foregroundColor(AppTheme.Colors.readModule)

                        Text("Reading")
                            .font(AppTheme.Typography.heading())
                            .foregroundColor(AppTheme.Colors.textPrimary)

                        Text("Let's learn letters, words, and stories!")
                            .font(AppTheme.Typography.body())
                            .foregroundColor(AppTheme.Colors.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, AppTheme.Spacing.xl)

                    if viewModel.isLoading {
                        LoadingView("Loading lessons...")
                    } else {
                        // Phonics Section
                        ReadSectionView(
                            title: "Phonics",
                            subtitle: "Learn letter sounds",
                            icon: AppIcons.phonics,
                            color: AppTheme.Colors.readModule,
                            items: viewModel.phonicsLessons.map { $0.letter }
                        ) { item in
                            router.push(.phonicsLesson(lessonID: item))
                        }

                        // Words Section
                        ReadSectionView(
                            title: "Words",
                            subtitle: "Learn new words",
                            icon: AppIcons.wordRecognition,
                            color: AppTheme.Colors.secondary,
                            items: viewModel.words.map { $0.word }
                        ) { item in
                            router.push(.wordRecognition(wordID: item))
                        }

                        // Stories Section
                        VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                            SectionHeaderView(title: "Stories", subtitle: "Read fun stories", icon: AppIcons.story, color: AppTheme.Colors.accent)

                            ForEach(viewModel.stories) { story in
                                Button {
                                    router.push(.storyReader(storyID: story.id))
                                } label: {
                                    StoryRowView(story: story)
                                }
                                .buttonStyle(BounceButtonStyle(scale: 0.97))
                            }
                        }
                        .padding(.horizontal, AppTheme.Spacing.lg)
                    }
                }
                .padding(.bottom, AppTheme.Spacing.xxxl)
            }
        }
        .navigationTitle("Read")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { viewModel.onAppear() }
    }
}

struct ReadSectionView: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let items: [String]
    let onSelect: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
            SectionHeaderView(title: title, subtitle: subtitle, icon: icon, color: color)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: AppTheme.Spacing.sm) {
                    ForEach(items, id: \.self) { item in
                        Button { onSelect(item) } label: {
                            Text(item)
                                .font(AppTheme.Typography.lesson(28))
                                .foregroundColor(.white)
                                .frame(width: 72, height: 72)
                                .background(color)
                                .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.md))
                                .anviShadow(AppTheme.Shadow.small)
                        }
                        .buttonStyle(BounceButtonStyle(scale: 0.93))
                    }
                }
                .padding(.horizontal, AppTheme.Spacing.lg)
            }
        }
    }
}

struct SectionHeaderView: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.system(size: 20, weight: .semibold))
                .frame(width: 36, height: 36)
                .background(color.opacity(0.12))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(AppTheme.Typography.subheading())
                    .foregroundColor(AppTheme.Colors.textPrimary)
                Text(subtitle)
                    .font(AppTheme.Typography.label())
                    .foregroundColor(AppTheme.Colors.textSecondary)
            }
        }
        .padding(.horizontal, AppTheme.Spacing.lg)
    }
}

struct StoryRowView: View {
    let story: StoryContent

    var body: some View {
        HStack(spacing: AppTheme.Spacing.md) {
            Image(systemName: AppIcons.story)
                .font(.system(size: 28, weight: .semibold))
                .foregroundColor(.white)
                .frame(width: 56, height: 56)
                .background(AppTheme.Colors.accent)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.sm))

            VStack(alignment: .leading, spacing: 4) {
                Text(story.title)
                    .font(AppTheme.Typography.body(15, weight: .semibold))
                    .foregroundColor(AppTheme.Colors.textPrimary)
                Text("\(story.pages.count) pages • ~\(story.estimatedReadingMinutes) min")
                    .font(AppTheme.Typography.label())
                    .foregroundColor(AppTheme.Colors.textSecondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundColor(AppTheme.Colors.textSecondary)
        }
        .padding(AppTheme.Spacing.md)
        .cardStyle()
    }
}
