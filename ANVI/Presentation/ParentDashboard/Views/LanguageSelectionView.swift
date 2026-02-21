import SwiftUI

struct LanguageSelectionView: View {
    @Bindable var viewModel: DashboardViewModel
    @State private var selectedLanguage = "en"

    private let languages = [("en", "English", "🇺🇸"), ("hi", "हिंदी", "🇮🇳")]

    var body: some View {
        List {
            ForEach(languages, id: \.0) { code, name, flag in
                Button {
                    selectedLanguage = code
                } label: {
                    HStack {
                        Text(flag).font(.system(size: 28))
                        Text(name).font(AppTheme.Typography.body(16, weight: .medium))
                            .foregroundColor(AppTheme.Colors.textPrimary)
                        Spacer()
                        if selectedLanguage == code {
                            Image(systemName: "checkmark")
                                .foregroundColor(AppTheme.Colors.primary)
                        }
                    }
                }
            }
        }
        .navigationTitle("Language")
        .onAppear {
            selectedLanguage = viewModel.parentSettings?.languageCode ?? "en"
        }
    }
}
