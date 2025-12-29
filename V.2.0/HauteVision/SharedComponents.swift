import SwiftUI

// MARK: - Shared Tooltip Types
enum SharedTooltipType: String, CaseIterable {
    case ecd = "ecd"
    case pachymetry = "pachymetry"
    case iop = "iop"
    case medication = "medication"
    case vision = "vision"
    case crt = "crt"
    case reminder = "reminder"
    case k2 = "k2"
    case kMax = "kMax"
    case epithelial = "epithelial"
    case riskScore = "riskScore"
    case score = "score"
    case vfuchs = "vfuchs"
    case questionnaire = "questionnaire"
    case osmolarity = "osmolarity"
    case meibography = "meibography"
    case tmh = "tmh"
    case mmp9 = "mmp9"
    case ipl = "ipl"
    case rf = "rf"
    case md = "md"
    case psd = "psd"
    case rnfl = "rnfl"
    case gcc = "gcc"
    case regraft = "regraft"
}

// MARK: - Shared Data Entry Base Protocol
protocol DataEntryViewProtocol {
    var isEditing: Bool { get }
    var showingError: Bool { get set }
    var errorMessage: String { get set }
    var isSaving: Bool { get set }
    var showingEditWarning: Bool { get set }
    var showingDatePicker: Bool { get set }
    var activeTooltip: SharedTooltipType? { get set }
}

// MARK: - Shared Constants
struct AppConstants {
    // Colors
    static let primaryBlue = Color(red: 68/255, green: 55/255, blue: 235/255)
    static let backgroundGray = Color(.systemGray6)
    static let textGray = Color.gray
    
    // Spacing
    static let standardPadding: CGFloat = 16
    static let smallPadding: CGFloat = 8
    static let largePadding: CGFloat = 24
    static let cardSpacing: CGFloat = 20
    
    // Corner Radius
    static let cardCornerRadius: CGFloat = 12
    static let buttonCornerRadius: CGFloat = 10
    
    // Font Sizes
    static let titleFont = Font.largeTitle
    static let headlineFont = Font.headline
    static let subheadlineFont = Font.subheadline
    static let bodyFont = Font.body
    static let captionFont = Font.caption
    
    // Animation
    static let standardAnimation = Animation.easeInOut(duration: 0.2)
}

// MARK: - Shared Error Alert Component
struct ErrorAlert: View {
    @Binding var isPresented: Bool
    let message: String
    let onDismiss: (() -> Void)?
    
    init(isPresented: Binding<Bool>, message: String, onDismiss: (() -> Void)? = nil) {
        self._isPresented = isPresented
        self.message = message
        self.onDismiss = onDismiss
    }
    
    var body: some View {
        EmptyView()
            .alert(LocalizedStringKey.error.localized(), isPresented: $isPresented) {
                Button(LocalizedStringKey.ok.localized()) {
                    onDismiss?()
                }
            } message: {
                Text(message)
            }
    }
}

// MARK: - Shared Loading Overlay
struct LoadingOverlay: View {
    let isVisible: Bool
    let message: String
    
    init(isVisible: Bool, message: String? = nil) {
        self.isVisible = isVisible
        self.message = message ?? LocalizedStringKey.saving.localized()
    }
    
    var body: some View {
        if isVisible {
            ZStack {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                
                VStack(spacing: AppConstants.smallPadding) {
                    ProgressView()
                        .scaleEffect(1.2)
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    
                    Text(message)
                        .font(AppConstants.bodyFont)
                        .foregroundColor(.white)
                }
                .padding(AppConstants.largePadding)
                .background(Color.black.opacity(0.8))
                .cornerRadius(AppConstants.cardCornerRadius)
            }
        }
    }
}

// MARK: - Shared Info Button
struct InfoButton: View {
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: "info.circle")
                .foregroundColor(AppConstants.primaryBlue)
                .font(.title2)
        }
        .buttonStyle(PlainButtonStyle())
        .accessibilityLabel(LocalizedStringKey.showInformation.localized())
        .accessibilityHint(LocalizedStringKey.tapViewAdditionalInfo.localized())
    }
}

// MARK: - Shared Section Header
struct SectionHeader: View {
    let title: String
    let showInfoButton: Bool
    let infoAction: (() -> Void)?
    
    init(title: String, showInfoButton: Bool = false, infoAction: (() -> Void)? = nil) {
        self.title = title
        self.showInfoButton = showInfoButton
        self.infoAction = infoAction
    }
    
    var body: some View {
        HStack {
            Text(title)
                .font(AppConstants.headlineFont)
            Spacer()
            if showInfoButton, let infoAction = infoAction {
                InfoButton(action: infoAction)
            }
        }
    }
}

// MARK: - Shared Card Container
struct CardContainer<Content: View>: View {
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        content
            .padding(AppConstants.standardPadding)
            .background(AppConstants.backgroundGray)
            .cornerRadius(AppConstants.cardCornerRadius)
            .padding(.horizontal, AppConstants.standardPadding)
    }
}

// MARK: - Shared Tooltip Overlay
struct TooltipOverlay: View {
    let tooltip: SharedTooltipType?
    let onDismiss: () -> Void
    
    var body: some View {
        if let tooltip = tooltip {
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture {
                    onDismiss()
                }
                .overlay(
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            TooltipContent(tooltip: tooltip)
                                .padding()
                                .background(Color.black.opacity(0.8))
                                .cornerRadius(AppConstants.cardCornerRadius)
                                .foregroundColor(.white)
                            Spacer()
                        }
                        Spacer()
                    }
                )
        }
    }
}

// MARK: - Tooltip Content
struct TooltipContent: View {
    let tooltip: SharedTooltipType
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppConstants.smallPadding) {
            Text(tooltipTitle)
                .font(AppConstants.headlineFont)
                .fontWeight(.bold)
            
            Text(tooltipDescription)
                .font(AppConstants.bodyFont)
        }
        .frame(maxWidth: 300)
    }
    
    private var tooltipTitle: String {
        switch tooltip {
        case .ecd: return LocalizedStringKey.tooltipTitleEcd.localized()
        case .pachymetry: return LocalizedStringKey.tooltipTitlePachymetry.localized()
        case .iop: return LocalizedStringKey.tooltipTitleIop.localized()
        case .medication: return LocalizedStringKey.tooltipTitleMedication.localized()
        case .vision: return LocalizedStringKey.tooltipTitleVision.localized()
        case .crt: return LocalizedStringKey.tooltipTitleCrt.localized()
        case .reminder: return LocalizedStringKey.tooltipTitleReminder.localized()
        case .k2: return LocalizedStringKey.tooltipTitleK2.localized()
        case .kMax: return LocalizedStringKey.tooltipTitleKMax.localized()
        case .epithelial: return LocalizedStringKey.tooltipTitleEpithelial.localized()
        case .riskScore: return LocalizedStringKey.tooltipTitleRiskScore.localized()
        case .score: return LocalizedStringKey.tooltipTitleScore.localized()
        case .vfuchs: return LocalizedStringKey.tooltipTitleVfuchs.localized()
        case .questionnaire: return LocalizedStringKey.tooltipTitleQuestionnaire.localized()
        case .osmolarity: return LocalizedStringKey.tooltipTitleOsmolarity.localized()
        case .meibography: return LocalizedStringKey.tooltipTitleMeibography.localized()
        case .tmh: return LocalizedStringKey.tooltipTitleTmh.localized()
        case .mmp9: return LocalizedStringKey.tooltipTitleMmp9.localized()
        case .ipl: return LocalizedStringKey.tooltipTitleIpl.localized()
        case .rf: return LocalizedStringKey.tooltipTitleRf.localized()
        case .md: return LocalizedStringKey.tooltipTitleMd.localized()
        case .psd: return LocalizedStringKey.tooltipTitlePsd.localized()
        case .rnfl: return LocalizedStringKey.tooltipTitleRnfl.localized()
        case .gcc: return LocalizedStringKey.tooltipTitleGcc.localized()
        case .regraft: return LocalizedStringKey.tooltipTitleRegraft.localized()
        }
    }
    
    private var tooltipDescription: String {
        switch tooltip {
        case .ecd: return LocalizedStringKey.tooltipDescEcd.localized()
        case .pachymetry: return LocalizedStringKey.tooltipDescPachymetry.localized()
        case .iop: return LocalizedStringKey.tooltipDescIop.localized()
        case .medication: return LocalizedStringKey.tooltipDescMedication.localized()
        case .vision: return LocalizedStringKey.tooltipDescVision.localized()
        case .crt: return LocalizedStringKey.tooltipDescCrt.localized()
        case .reminder: return LocalizedStringKey.tooltipDescReminder.localized()
        case .k2: return LocalizedStringKey.tooltipDescK2.localized()
        case .kMax: return LocalizedStringKey.tooltipDescKMax.localized()
        case .epithelial: return LocalizedStringKey.tooltipDescEpithelial.localized()
        case .riskScore: return LocalizedStringKey.tooltipDescRiskScore.localized()
        case .score: return LocalizedStringKey.tooltipDescScore.localized()
        case .vfuchs: return LocalizedStringKey.tooltipDescVfuchs.localized()
        case .questionnaire: return LocalizedStringKey.tooltipDescQuestionnaire.localized()
        case .osmolarity: return LocalizedStringKey.tooltipDescOsmolarity.localized()
        case .meibography: return LocalizedStringKey.tooltipDescMeibography.localized()
        case .tmh: return LocalizedStringKey.tooltipDescTmh.localized()
        case .mmp9: return LocalizedStringKey.tooltipDescMmp9.localized()
        case .ipl: return LocalizedStringKey.tooltipDescIpl.localized()
        case .rf: return LocalizedStringKey.tooltipDescRf.localized()
        case .md: return LocalizedStringKey.tooltipDescMd.localized()
        case .psd: return LocalizedStringKey.tooltipDescPsd.localized()
        case .rnfl: return LocalizedStringKey.tooltipDescRnfl.localized()
        case .gcc: return LocalizedStringKey.tooltipDescGcc.localized()
        case .regraft: return LocalizedStringKey.tooltipDescRegraft.localized()
        }
    }
}
