import SwiftUI

struct ChildProfileSetupView: View {
    @Environment(AppRouter.self) private var router
    @Bindable var viewModel: OnboardingViewModel
    @FocusState private var nameFieldFocused: Bool

    var body: some View {
        ZStack {
            GradientBackground()

            ScrollView {
                VStack(spacing: AppTheme.Spacing.xl) {
                    // Header
                    VStack(spacing: AppTheme.Spacing.sm) {
                        Text("👶")
                            .font(.system(size: 60))
                        Text("Tell us about your child")
                            .font(AppTheme.Typography.heading())
                            .foregroundColor(AppTheme.Colors.textPrimary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, AppTheme.Spacing.xl)

                    // Avatar picker
                    VStack(spacing: AppTheme.Spacing.sm) {
                        Text("Choose an avatar")
                            .font(AppTheme.Typography.body(14, weight: .semibold))
                            .foregroundColor(AppTheme.Colors.textSecondary)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: AppTheme.Spacing.md) {
                                ForEach(viewModel.availableAvatars, id: \.self) { avatar in
                                    AvatarOptionView(
                                        identifier: avatar,
                                        isSelected: viewModel.selectedAvatar == avatar
                                    ) {
                                        HapticManager.shared.selection()
                                        viewModel.selectedAvatar = avatar
                                    }
                                }
                            }
                            .padding(.horizontal, AppTheme.Spacing.lg)
                        }
                    }

                    // Name field
                    VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                        Text("Child's name")
                            .font(AppTheme.Typography.body(14, weight: .semibold))
                            .foregroundColor(AppTheme.Colors.textSecondary)
                            .padding(.horizontal, AppTheme.Spacing.lg)

                        TextField("Enter name", text: $viewModel.childName)
                            .font(AppTheme.Typography.body(18))
                            .focused($nameFieldFocused)
                            .padding(AppTheme.Spacing.md)
                            .background(AppTheme.Colors.surface)
                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.md))
                            .anviShadow(AppTheme.Shadow.small)
                            .padding(.horizontal, AppTheme.Spacing.lg)
                    }

                    // Age group
                    VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                        Text("Age group")
                            .font(AppTheme.Typography.body(14, weight: .semibold))
                            .foregroundColor(AppTheme.Colors.textSecondary)
                            .padding(.horizontal, AppTheme.Spacing.lg)

                        HStack(spacing: AppTheme.Spacing.sm) {
                            ForEach(AgeGroup.allCases, id: \.rawValue) { group in
                                AgeGroupButton(
                                    group: group,
                                    isSelected: viewModel.selectedAgeGroup == group.rawValue
                                ) {
                                    HapticManager.shared.selection()
                                    viewModel.selectedAgeGroup = group.rawValue
                                }
                            }
                        }
                        .padding(.horizontal, AppTheme.Spacing.lg)
                    }

                    // Language
                    VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                        Text("Language")
                            .font(AppTheme.Typography.body(14, weight: .semibold))
                            .foregroundColor(AppTheme.Colors.textSecondary)
                            .padding(.horizontal, AppTheme.Spacing.lg)

                        HStack(spacing: AppTheme.Spacing.sm) {
                            ForEach(viewModel.availableLanguages, id: \.0) { lang in
                                LanguageButton(
                                    code: lang.0,
                                    name: lang.1,
                                    isSelected: viewModel.selectedLanguage == lang.0
                                ) {
                                    viewModel.selectedLanguage = lang.0
                                }
                            }
                        }
                        .padding(.horizontal, AppTheme.Spacing.lg)
                    }

                    ANVIButton(
                        "Set PIN & Finish",
                        icon: "arrow.right",
                        isLoading: viewModel.isLoading
                    ) {
                        nameFieldFocused = false
                        router.push(.ageGroupSelection)
                    }
                    .disabled(!viewModel.canSubmitProfile)
                    .padding(.horizontal, AppTheme.Spacing.xl)
                    .padding(.bottom, AppTheme.Spacing.xl)
                }
            }
            .hideKeyboard()
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button { router.pop() } label: {
                    Image(systemName: AppIcons.back).foregroundColor(AppTheme.Colors.textPrimary)
                }
            }
        }
    }
}

struct AvatarOptionView: View {
    let identifier: String
    let isSelected: Bool
    let action: () -> Void

    private let emojiMap = [
        "avatar_robot": "🤖", "avatar_cat": "🐱", "avatar_dog": "🐶",
        "avatar_bear": "🐻", "avatar_bunny": "🐰", "avatar_owl": "🦉"
    ]

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(isSelected ? AppTheme.Colors.primary.opacity(0.15) : AppTheme.Colors.backgroundSecondary)
                    .frame(width: 80, height: 80)
                    .overlay(
                        Circle().stroke(isSelected ? AppTheme.Colors.primary : .clear, lineWidth: 3)
                    )

                Text(emojiMap[identifier] ?? "🤖")
                    .font(.system(size: 40))
            }
            .scaleEffect(isSelected ? 1.1 : 1.0)
            .animation(AppAnimations.bouncy, value: isSelected)
        }
        .buttonStyle(.plain)
    }
}

struct AgeGroupButton: View {
    let group: AgeGroup
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(group.rawValue)
                    .font(AppTheme.Typography.body(14, weight: .bold))
                Text(ageName)
                    .font(AppTheme.Typography.label(10))
            }
            .foregroundColor(isSelected ? .white : AppTheme.Colors.textPrimary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, AppTheme.Spacing.sm)
            .background(isSelected ? AppTheme.Colors.primary : AppTheme.Colors.surface)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.md))
            .anviShadow(AppTheme.Shadow.small)
        }
        .buttonStyle(BounceButtonStyle(scale: 0.95))
    }

    private var ageName: String {
        switch group {
        case .early: "LKG–UKG"
        case .middle: "Gr. 1–3"
        case .upper: "Gr. 4–5"
        }
    }
}

struct LanguageButton: View {
    let code: String
    let name: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(name)
                .font(AppTheme.Typography.body(15, weight: .semibold))
                .foregroundColor(isSelected ? .white : AppTheme.Colors.textPrimary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, AppTheme.Spacing.sm)
                .background(isSelected ? AppTheme.Colors.secondary : AppTheme.Colors.surface)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.md))
                .anviShadow(AppTheme.Shadow.small)
        }
        .buttonStyle(BounceButtonStyle(scale: 0.95))
    }
}
