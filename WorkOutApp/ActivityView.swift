import SwiftUI
import HealthKit

struct ActivityView: View {
    @EnvironmentObject var dataManager: WorkoutDataManager
    @EnvironmentObject var themeManager: ThemeManager
    @State private var showingHealthKitPermission = false
    @State private var selectedDate = Date()
    @State private var showingQuickWorkout = false
    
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
                                        Text("アクティビティ")
                                            .font(AppFont.headlineLarge)
                                            .foregroundColor(.textPrimary)
                                        
                                        Text("今日の活動を確認しましょう")
                                            .font(AppFont.captionLarge)
                                            .foregroundColor(.textSecondary)
                                    }
                                    
                                    Spacer()
                                    
                                    Button {
                                        dataManager.requestHealthKitPermission()
                                    } label: {
                                        Image(systemName: dataManager.isHealthKitAuthorized ? "heart.fill" : "heart")
                                            .font(.title3)
                                            .foregroundColor(dataManager.isHealthKitAuthorized ? .primaryGreen : .textTertiary)
                                    }
                                    .buttonStyle(IconButtonStyle(color: .primaryGreen))
                                }
                            }
                        }
                        
                        // 今日の歩数
                        ModernCard {
                            VStack(alignment: .leading, spacing: AppSpacing.md) {
                                SectionHeader(title: "今日の歩数", subtitle: "HealthKitと連携")
                                
                                if dataManager.isHealthKitAuthorized {
                                    VStack(spacing: AppSpacing.md) {
                                        HStack {
                                            VStack(alignment: .leading, spacing: 4) {
                                                Text("\(dataManager.todaySteps)")
                                                    .font(AppFont.displayMedium)
                                                    .foregroundColor(.primaryGreen)
                                                    .fontWeight(.bold)
                                                
                                                Text("歩")
                                                    .font(AppFont.captionLarge)
                                                    .foregroundColor(.textSecondary)
                                            }
                                            
                                            Spacer()
                                            
                                            VStack(alignment: .trailing, spacing: 4) {
                                                if let profile = dataManager.userProfile {
                                                    let progress = Double(dataManager.todaySteps) / Double(profile.dailyStepGoal)
                                                    ProgressRing(
                                                        progress: min(progress, 1.0),
                                                        color: .primaryGreen,
                                                        lineWidth: 8,
                                                        size: 80
                                                    )
                                                    
                                                    Text("\(Int(progress * 100))%")
                                                        .font(AppFont.captionLarge)
                                                        .foregroundColor(.textSecondary)
                                                }
                                            }
                                        }
                                        
                                        if let profile = dataManager.userProfile {
                                            HStack {
                                                Text("目標: \(profile.dailyStepGoal)歩")
                                                    .font(AppFont.captionMedium)
                                                    .foregroundColor(.textSecondary)
                                                
                                                Spacer()
                                                
                                                Text("残り: \(max(0, profile.dailyStepGoal - dataManager.todaySteps))歩")
                                                    .font(AppFont.captionMedium)
                                                    .foregroundColor(.textSecondary)
                                            }
                                        }
                                    }
                                } else {
                                    VStack(spacing: AppSpacing.md) {
                                        EmptyStateView(
                                            icon: "heart.slash",
                                            title: "HealthKitの許可が必要です",
                                            message: "歩数を自動取得するには、HealthKitへのアクセス許可を設定してください",
                                            actionTitle: "許可を設定",
                                            action: {
                                                dataManager.requestHealthKitPermission()
                                            }
                                        )
                                        .frame(height: 150)
                                    }
                                }
                            }
                        }
                        
                        // 手動入力（ライトユーザー向け）
                        ModernCard {
                            VStack(alignment: .leading, spacing: AppSpacing.md) {
                                SectionHeader(title: "手動入力", subtitle: "簡単な記録")
                                
                                VStack(spacing: AppSpacing.md) {
                                    Button {
                                        showingQuickWorkout = true
                                    } label: {
                                        HStack {
                                            Image(systemName: "dumbbell.fill")
                                                .foregroundColor(.primaryOrange)
                                            
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text("筋トレした")
                                                    .font(AppFont.bodyLarge)
                                                    .foregroundColor(.textPrimary)
                                                    .fontWeight(.semibold)
                                                
                                                Text("今日の筋トレを記録")
                                                    .font(AppFont.captionMedium)
                                                    .foregroundColor(.textSecondary)
                                            }
                                            
                                            Spacer()
                                            
                                            Image(systemName: "plus.circle.fill")
                                                .foregroundColor(.primaryOrange)
                                        }
                                        .padding(AppSpacing.md)
                                        .background(
                                            RoundedRectangle(cornerRadius: AppRadius.md)
                                                .fill(Color.primaryOrange.opacity(0.1))
                                        )
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                    
                                    Button {
                                        // 簡単な歩数記録
                                    } label: {
                                        HStack {
                                            Image(systemName: "figure.walk")
                                                .foregroundColor(.primaryGreen)
                                            
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text("歩数を記録")
                                                    .font(AppFont.bodyLarge)
                                                    .foregroundColor(.textPrimary)
                                                    .fontWeight(.semibold)
                                                
                                                Text("今日の歩数を手動入力")
                                                    .font(AppFont.captionMedium)
                                                    .foregroundColor(.textSecondary)
                                            }
                                            
                                            Spacer()
                                            
                                            Image(systemName: "plus.circle.fill")
                                                .foregroundColor(.primaryGreen)
                                        }
                                        .padding(AppSpacing.md)
                                        .background(
                                            RoundedRectangle(cornerRadius: AppRadius.md)
                                                .fill(Color.primaryGreen.opacity(0.1))
                                        )
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                        }
                        
                        // 週間サマリー
                        ModernCard {
                            VStack(alignment: .leading, spacing: AppSpacing.md) {
                                SectionHeader(title: "週間サマリー", subtitle: "今週の活動")
                                
                                VStack(spacing: AppSpacing.sm) {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text("\(getWeeklyWorkoutCount())")
                                                .font(AppFont.headlineLarge)
                                                .foregroundColor(.primaryOrange)
                                                .fontWeight(.bold)
                                            Text("筋トレ回数")
                                                .font(AppFont.captionMedium)
                                                .foregroundColor(.textSecondary)
                                        }
                                        
                                        Spacer()
                                        
                                        VStack(alignment: .trailing, spacing: 4) {
                                            Text("\(getWeeklySteps())")
                                                .font(AppFont.headlineLarge)
                                                .foregroundColor(.primaryGreen)
                                                .fontWeight(.bold)
                                            Text("総歩数")
                                                .font(AppFont.captionMedium)
                                                .foregroundColor(.textSecondary)
                                        }
                                    }
                                    
                                    HStack {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(formatTime(getWeeklyWorkoutTime()))
                                                .font(AppFont.headlineLarge)
                                                .foregroundColor(.primaryBlue)
                                                .fontWeight(.bold)
                                            Text("運動時間")
                                                .font(AppFont.captionMedium)
                                                .foregroundColor(.textSecondary)
                                        }
                                        
                                        Spacer()
                                        
                                        VStack(alignment: .trailing, spacing: 4) {
                                            Text("\(Int(getWeeklyCalories()))")
                                                .font(AppFont.headlineLarge)
                                                .foregroundColor(.primaryRed)
                                                .fontWeight(.bold)
                                            Text("消費カロリー")
                                                .font(AppFont.captionMedium)
                                                .foregroundColor(.textSecondary)
                                        }
                                    }
                                }
                            }
                        }
                        
                        // 目標達成状況
                        if let profile = dataManager.userProfile {
                            ModernCard {
                                VStack(alignment: .leading, spacing: AppSpacing.md) {
                                    SectionHeader(title: "目標達成状況", subtitle: "今週の目標")
                                    
                                    VStack(spacing: AppSpacing.sm) {
                                        GoalProgressRow(
                                            title: "週間筋トレ",
                                            current: getWeeklyWorkoutCount(),
                                            target: profile.weeklyWorkoutGoal,
                                            color: .primaryOrange,
                                            icon: "dumbbell.fill"
                                        )
                                        
                                        GoalProgressRow(
                                            title: "1日平均歩数",
                                            current: getWeeklySteps() / 7,
                                            target: profile.dailyStepGoal,
                                            color: .primaryGreen,
                                            icon: "figure.walk"
                                        )
                                    }
                                }
                            }
                        }
                        
                        // ヘビーユーザー向け詳細機能
                        if let profile = dataManager.userProfile, profile.userType == .heavy {
                            ModernCard {
                                VStack(alignment: .leading, spacing: AppSpacing.md) {
                                    SectionHeader(title: "詳細分析", subtitle: "ヘビーユーザー向け")
                                    
                                    VStack(spacing: AppSpacing.sm) {
                                        DetailRow(title: "平均運動強度", value: "中程度", icon: "flame.fill", color: .primaryRed)
                                        DetailRow(title: "アクティブ時間", value: "\(getActiveMinutes())分", icon: "clock.fill", color: .primaryBlue)
                                        DetailRow(title: "距離", value: "\(String(format: "%.1f", getDistance()))km", icon: "location.fill", color: .primaryGreen)
                                        DetailRow(title: "カロリー効率", value: "\(Int(getCalorieEfficiency()))kcal/分", icon: "bolt.fill", color: .primaryOrange)
                                    }
                                }
                            }
                        }
                    }
                    .padding(AppSpacing.md)
                }
            }
            .navigationTitle("アクティビティ")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                if dataManager.isHealthKitAuthorized {
                    dataManager.fetchTodaySteps()
                }
            }
            .sheet(isPresented: $showingQuickWorkout) {
                QuickWorkoutView()
            }
        }
    }
    
    // MARK: - Helper Methods
    private func getWeeklyWorkoutCount() -> Int {
        let calendar = Calendar.current
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return dataManager.workoutRecords.filter { $0.date >= weekAgo }.count
    }
    
    private func getWeeklySteps() -> Int {
        let calendar = Calendar.current
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return dataManager.activityRecords
            .filter { $0.date >= weekAgo }
            .reduce(0) { $0 + $1.steps }
    }
    
    private func getWeeklyWorkoutTime() -> TimeInterval {
        let calendar = Calendar.current
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return dataManager.workoutRecords
            .filter { $0.date >= weekAgo }
            .reduce(0) { $0 + $1.duration }
    }
    
    private func getWeeklyCalories() -> Double {
        let calendar = Calendar.current
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return dataManager.mealRecords
            .filter { $0.date >= weekAgo }
            .reduce(0) { $0 + $1.totalCalories }
    }
    
    private func getActiveMinutes() -> Int {
        let calendar = Calendar.current
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return dataManager.activityRecords
            .filter { $0.date >= weekAgo }
            .reduce(0) { $0 + $1.activeMinutes }
    }
    
    private func getDistance() -> Double {
        let calendar = Calendar.current
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return dataManager.activityRecords
            .filter { $0.date >= weekAgo }
            .reduce(0) { $0 + $1.distance }
    }
    
    private func getCalorieEfficiency() -> Double {
        let totalCalories = getWeeklyCalories()
        let totalTime = getWeeklyWorkoutTime() / 60 // 分に変換
        return totalTime > 0 ? totalCalories / totalTime : 0
    }
    
    private func formatTime(_ timeInterval: TimeInterval) -> String {
        let hours = Int(timeInterval) / 3600
        let minutes = Int(timeInterval) % 3600 / 60
        
        if hours > 0 {
            return "\(hours)時間\(minutes)分"
        } else {
            return "\(minutes)分"
        }
    }
}

// MARK: - Supporting Views
struct GoalProgressRow: View {
    let title: String
    let current: Int
    let target: Int
    let color: Color
    let icon: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(AppFont.bodyMedium)
                    .foregroundColor(.textPrimary)
                
                Text("\(current)/\(target)")
                    .font(AppFont.captionMedium)
                    .foregroundColor(.textSecondary)
            }
            
            Spacer()
            
            let progress = Double(current) / Double(target)
            ProgressRing(
                progress: min(progress, 1.0),
                color: color,
                lineWidth: 4,
                size: 40
            )
        }
        .padding(AppSpacing.sm)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.sm)
                .fill(color.opacity(0.05))
        )
    }
}

struct DetailRow: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 24)
            
            Text(title)
                .font(AppFont.bodyMedium)
                .foregroundColor(.textPrimary)
            
            Spacer()
            
            Text(value)
                .font(AppFont.bodyMedium)
                .foregroundColor(.textPrimary)
                .fontWeight(.semibold)
        }
        .padding(AppSpacing.sm)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.sm)
                .fill(color.opacity(0.05))
        )
    }
}

#Preview {
    ActivityView()
        .environmentObject(WorkoutDataManager())
        .environmentObject(ThemeManager())
}
