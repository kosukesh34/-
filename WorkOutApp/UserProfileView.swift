import SwiftUI

struct UserProfileView: View {
    @EnvironmentObject var dataManager: WorkoutDataManager
    @Environment(\.dismiss) private var dismiss
    @State private var profile: UserProfile
    @State private var showingUserTypeSelection = false
    
    init(profile: UserProfile?) {
        self._profile = State(initialValue: profile ?? UserProfile())
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.backgroundPrimary
                    .ignoresSafeArea()
                
                ScrollView {
                    LazyVStack(spacing: AppSpacing.lg) {
                        // ヘッダー
                        ModernCard {
                            VStack(spacing: AppSpacing.md) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("プロフィール設定")
                                            .font(AppFont.headlineLarge)
                                            .foregroundColor(.textPrimary)
                                        
                                        Text("あなたの情報を設定して、パーソナライズされた体験を")
                                            .font(AppFont.captionLarge)
                                            .foregroundColor(.textSecondary)
                                    }
                                    
                                    Spacer()
                                }
                            }
                        }
                        
                        // 基本情報
                        ModernCard {
                            VStack(alignment: .leading, spacing: AppSpacing.md) {
                                SectionHeader(title: "基本情報", subtitle: "あなたの基本データ")
                                
                                VStack(spacing: AppSpacing.md) {
                                    ModernTextField(
                                        title: "名前",
                                        text: $profile.name,
                                        placeholder: "あなたの名前"
                                    )
                                    
                                    HStack {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text("年齢")
                                                .font(AppFont.captionLarge)
                                                .foregroundColor(.textSecondary)
                                            
                                            HStack {
                                                Text("\(profile.age)歳")
                                                    .font(AppFont.bodyLarge)
                                                    .foregroundColor(.textPrimary)
                                                
                                                Spacer()
                                                
                                                Stepper("", value: $profile.age, in: 10...100)
                                            }
                                        }
                                    }
                                    .padding(AppSpacing.md)
                                    .background(
                                        RoundedRectangle(cornerRadius: AppRadius.md)
                                            .fill(Color.backgroundSecondary)
                                    )
                                    
                                    Picker("性別", selection: $profile.gender) {
                                        ForEach(Gender.allCases, id: \.self) { gender in
                                            Text(gender.rawValue).tag(gender)
                                        }
                                    }
                                    .pickerStyle(SegmentedPickerStyle())
                                }
                            }
                        }
                        
                        // 身体情報
                        ModernCard {
                            VStack(alignment: .leading, spacing: AppSpacing.md) {
                                SectionHeader(title: "身体情報", subtitle: "身長と体重を設定")
                                
                                VStack(spacing: AppSpacing.md) {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text("身長")
                                                .font(AppFont.captionLarge)
                                                .foregroundColor(.textSecondary)
                                            
                                            HStack {
                                                Text("\(Int(profile.height))cm")
                                                    .font(AppFont.bodyLarge)
                                                    .foregroundColor(.textPrimary)
                                                
                                                Spacer()
                                                
                                                Stepper("", value: $profile.height, in: 100...250, step: 1)
                                            }
                                        }
                                        
                                        Spacer()
                                        
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text("体重")
                                                .font(AppFont.captionLarge)
                                                .foregroundColor(.textSecondary)
                                            
                                            HStack {
                                                Text("\(String(format: "%.1f", profile.weight))kg")
                                                    .font(AppFont.bodyLarge)
                                                    .foregroundColor(.textPrimary)
                                                
                                                Spacer()
                                                
                                                Stepper("", value: $profile.weight, in: 30...200, step: 0.1)
                                            }
                                        }
                                    }
                                    .padding(AppSpacing.md)
                                    .background(
                                        RoundedRectangle(cornerRadius: AppRadius.md)
                                            .fill(Color.backgroundSecondary)
                                    )
                                    
                                    // BMI表示
                                    HStack {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text("BMI")
                                                .font(AppFont.captionLarge)
                                                .foregroundColor(.textSecondary)
                                            Text(String(format: "%.1f", profile.bmi))
                                                .font(AppFont.headlineSmall)
                                                .foregroundColor(getBMIColor(profile.bmi))
                                                .fontWeight(.bold)
                                        }
                                        
                                        Spacer()
                                        
                                        VStack(alignment: .trailing, spacing: 4) {
                                            Text("基礎代謝")
                                                .font(AppFont.captionLarge)
                                                .foregroundColor(.textSecondary)
                                            Text("\(Int(profile.bmr))kcal")
                                                .font(AppFont.headlineSmall)
                                                .foregroundColor(.textPrimary)
                                                .fontWeight(.bold)
                                        }
                                    }
                                    .padding(AppSpacing.md)
                                    .background(
                                        RoundedRectangle(cornerRadius: AppRadius.md)
                                            .fill(Color.backgroundSecondary)
                                    )
                                }
                            }
                        }
                        
                        // 活動レベル
                        ModernCard {
                            VStack(alignment: .leading, spacing: AppSpacing.md) {
                                SectionHeader(title: "活動レベル", subtitle: "日常の活動量を選択")
                                
                                VStack(spacing: AppSpacing.sm) {
                                    ForEach(ActivityLevel.allCases, id: \.self) { level in
                                        Button {
                                            profile.activityLevel = level
                                        } label: {
                                            HStack {
                                                VStack(alignment: .leading, spacing: 4) {
                                                    Text(level.rawValue)
                                                        .font(AppFont.bodyLarge)
                                                        .foregroundColor(.textPrimary)
                                                        .fontWeight(profile.activityLevel == level ? .semibold : .regular)
                                                    
                                                    Text(level.description)
                                                        .font(AppFont.captionMedium)
                                                        .foregroundColor(.textSecondary)
                                                }
                                                
                                                Spacer()
                                                
                                                if profile.activityLevel == level {
                                                    Image(systemName: "checkmark.circle.fill")
                                                        .foregroundColor(.primaryOrange)
                                                }
                                            }
                                            .padding(AppSpacing.md)
                                            .background(
                                                RoundedRectangle(cornerRadius: AppRadius.md)
                                                    .fill(profile.activityLevel == level ? Color.primaryOrange.opacity(0.1) : Color.backgroundSecondary)
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: AppRadius.md)
                                                            .stroke(profile.activityLevel == level ? Color.primaryOrange : Color.clear, lineWidth: 1)
                                                    )
                                            )
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                    }
                                }
                            }
                        }
                        
                        // ユーザータイプ
                        ModernCard {
                            VStack(alignment: .leading, spacing: AppSpacing.md) {
                                SectionHeader(title: "ユーザータイプ", subtitle: "あなたの使い方を選択")
                                
                                VStack(spacing: AppSpacing.sm) {
                                    ForEach(UserType.allCases, id: \.self) { type in
                                        Button {
                                            profile.userType = type
                                        } label: {
                                            HStack {
                                                VStack(alignment: .leading, spacing: 4) {
                                                    Text(type.rawValue)
                                                        .font(AppFont.bodyLarge)
                                                        .foregroundColor(.textPrimary)
                                                        .fontWeight(profile.userType == type ? .semibold : .regular)
                                                    
                                                    Text(type.description)
                                                        .font(AppFont.captionMedium)
                                                        .foregroundColor(.textSecondary)
                                                }
                                                
                                                Spacer()
                                                
                                                if profile.userType == type {
                                                    Image(systemName: "checkmark.circle.fill")
                                                        .foregroundColor(.primaryOrange)
                                                }
                                            }
                                            .padding(AppSpacing.md)
                                            .background(
                                                RoundedRectangle(cornerRadius: AppRadius.md)
                                                    .fill(profile.userType == type ? Color.primaryOrange.opacity(0.1) : Color.backgroundSecondary)
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: AppRadius.md)
                                                            .stroke(profile.userType == type ? Color.primaryOrange : Color.clear, lineWidth: 1)
                                                    )
                                            )
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                    }
                                }
                            }
                        }
                        
                        // 目標設定
                        ModernCard {
                            VStack(alignment: .leading, spacing: AppSpacing.md) {
                                SectionHeader(title: "目標設定", subtitle: "あなたの目標を設定")
                                
                                VStack(spacing: AppSpacing.md) {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text("目標体重")
                                                .font(AppFont.captionLarge)
                                                .foregroundColor(.textSecondary)
                                            
                                            HStack {
                                                Text(profile.targetWeight != nil ? "\(String(format: "%.1f", profile.targetWeight!))kg" : "設定なし")
                                                    .font(AppFont.bodyLarge)
                                                    .foregroundColor(.textPrimary)
                                                
                                                Spacer()
                                                
                                                Button("設定") {
                                                    // 目標体重設定モーダル
                                                }
                                                .buttonStyle(SecondaryButtonStyle())
                                            }
                                        }
                                    }
                                    .padding(AppSpacing.md)
                                    .background(
                                        RoundedRectangle(cornerRadius: AppRadius.md)
                                            .fill(Color.backgroundSecondary)
                                    )
                                    
                                    HStack {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text("1日の歩数目標")
                                                .font(AppFont.captionLarge)
                                                .foregroundColor(.textSecondary)
                                            
                                            HStack {
                                                Text("\(profile.dailyStepGoal)歩")
                                                    .font(AppFont.bodyLarge)
                                                    .foregroundColor(.textPrimary)
                                                
                                                Spacer()
                                                
                                                Stepper("", value: $profile.dailyStepGoal, in: 1000...20000, step: 500)
                                            }
                                        }
                                    }
                                    .padding(AppSpacing.md)
                                    .background(
                                        RoundedRectangle(cornerRadius: AppRadius.md)
                                            .fill(Color.backgroundSecondary)
                                    )
                                    
                                    HStack {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text("週間筋トレ目標")
                                                .font(AppFont.captionLarge)
                                                .foregroundColor(.textSecondary)
                                            
                                            HStack {
                                                Text("\(profile.weeklyWorkoutGoal)回")
                                                    .font(AppFont.bodyLarge)
                                                    .foregroundColor(.textPrimary)
                                                
                                                Spacer()
                                                
                                                Stepper("", value: $profile.weeklyWorkoutGoal, in: 1...7)
                                            }
                                        }
                                    }
                                    .padding(AppSpacing.md)
                                    .background(
                                        RoundedRectangle(cornerRadius: AppRadius.md)
                                            .fill(Color.backgroundSecondary)
                                    )
                                }
                            }
                        }
                        
                        // 保存ボタン
                        Button {
                            dataManager.updateUserProfile(profile)
                            dismiss()
                        } label: {
                            Text("プロフィールを保存")
                                .font(AppFont.buttonLarge)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(AppSpacing.md)
                                .background(
                                    RoundedRectangle(cornerRadius: AppRadius.md)
                                        .fill(Color.primaryOrange)
                                )
                        }
                        .buttonStyle(PlainButtonStyle())
                        .padding(.horizontal, AppSpacing.md)
                    }
                    .padding(AppSpacing.md)
                }
            }
            .navigationTitle("プロフィール")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func getBMIColor(_ bmi: Double) -> Color {
        switch bmi {
        case ..<18.5:
            return .blue
        case 18.5..<25:
            return .green
        case 25..<30:
            return .orange
        default:
            return .red
        }
    }
}

#Preview {
    UserProfileView(profile: nil)
        .environmentObject(WorkoutDataManager())
}
