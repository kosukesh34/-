import SwiftUI

struct ProgressView: View {
    @EnvironmentObject var dataManager: WorkoutDataManager
    @EnvironmentObject var themeManager: ThemeManager
    @State private var selectedTimeRange: TimeRange = .month
    @State private var showingAddGoal = false
    
    enum TimeRange: String, CaseIterable {
        case week = "1週間"
        case month = "1ヶ月"
        case threeMonths = "3ヶ月"
        case year = "1年"
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.backgroundPrimary
                    .ignoresSafeArea()
                
                ScrollView {
                    LazyVStack(spacing: AppSpacing.lg) {
                        // Header with time range picker
                        ModernCard {
                            VStack(spacing: AppSpacing.md) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("進捗ダッシュボード")
                                            .font(AppFont.headlineLarge)
                                            .foregroundColor(.textPrimary)
                                        
                                        Text("あなたの成長を確認しましょう")
                                            .font(AppFont.captionLarge)
                                            .foregroundColor(.textSecondary)
                                    }
                                    
                                    Spacer()
                                    
                                    Button {
                                        themeManager.toggleTheme()
                                    } label: {
                                        Image(systemName: themeManager.isDarkMode ? "sun.max.fill" : "moon.fill")
                                            .font(.title3)
                                            .foregroundColor(.primaryOrange)
                                    }
                                    .buttonStyle(IconButtonStyle(color: .primaryOrange))
                                }
                                
                                // Time range picker
                                Picker("時間範囲", selection: $selectedTimeRange) {
                                    ForEach(TimeRange.allCases, id: \.self) { range in
                                        Text(range.rawValue).tag(range)
                                    }
                                }
                                .pickerStyle(SegmentedPickerStyle())
                            }
                        }
                        
                        // Stats Cards
                        ModernSummaryCardsView(timeRange: selectedTimeRange)
                        
                        // Weight Chart
                        ModernWeightChartView(timeRange: selectedTimeRange)
                        
                        // Goals Section
                        ModernGoalsView(showingAddGoal: $showingAddGoal)
                        
                        // Statistics
                        ModernStatisticsView(timeRange: selectedTimeRange)
                    }
                    .padding(AppSpacing.md)
                }
            }
            .navigationTitle("進捗")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingAddGoal) {
                AddGoalView()
            }
        }
    }
}

// MARK: - Modern Summary Cards
struct ModernSummaryCardsView: View {
    @EnvironmentObject var dataManager: WorkoutDataManager
    let timeRange: ProgressView.TimeRange
    
    var body: some View {
        VStack(spacing: AppSpacing.md) {
            SectionHeader(title: "概要", subtitle: "期間内の活動サマリー")
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: AppSpacing.md) {
                StatsCard(
                    title: "筋トレ回数",
                    value: "\(getWorkoutCount())",
                    icon: "dumbbell.fill",
                    color: .primaryOrange,
                    trend: getWorkoutTrend()
                )
                
                StatsCard(
                    title: "総運動時間",
                    value: formatTime(getTotalWorkoutTime()),
                    icon: "clock.fill",
                    color: .primaryGreen,
                    trend: getTimeTrend()
                )
                
                StatsCard(
                    title: "平均カロリー",
                    value: "\(Int(getAverageCalories()))kcal",
                    icon: "flame.fill",
                    color: .primaryRed,
                    trend: getCalorieTrend()
                )
                
                StatsCard(
                    title: "体重変化",
                    value: formatWeightChange(),
                    icon: "scalemass.fill",
                    color: .primaryBlue,
                    trend: nil
                )
            }
        }
    }
    
    // Helper methods
    private func getWorkoutCount() -> Int {
        let startDate = getStartDate()
        return dataManager.workoutRecords.filter { $0.date >= startDate }.count
    }
    
    private func getTotalWorkoutTime() -> TimeInterval {
        let startDate = getStartDate()
        return dataManager.workoutRecords
            .filter { $0.date >= startDate }
            .reduce(0) { $0 + $1.duration }
    }
    
    private func getAverageCalories() -> Double {
        let startDate = getStartDate()
        let meals = dataManager.mealRecords.filter { $0.date >= startDate }
        guard !meals.isEmpty else { return 0 }
        
        let totalCalories = meals.reduce(0) { $0 + $1.totalCalories }
        let days = Calendar.current.dateComponents([.day], from: startDate, to: Date()).day ?? 1
        return totalCalories / Double(max(days, 1))
    }
    
    private func formatWeightChange() -> String {
        let weights = dataManager.weightRecords.sorted { $0.date < $1.date }
        guard weights.count >= 2 else { return "記録なし" }
        
        let startDate = getStartDate()
        let recentWeights = weights.filter { $0.date >= startDate }
        
        if let first = recentWeights.first, let last = recentWeights.last {
            let change = last.weight - first.weight
            return String(format: "%+.1fkg", change)
        }
        return "記録なし"
    }
    
    private func getWorkoutTrend() -> String {
        // 前期間との比較
        let currentCount = getWorkoutCount()
        let previousCount = getPreviousWorkoutCount()
        
        if previousCount == 0 { return currentCount > 0 ? "+100%" : "0%" }
        
        let change = Double(currentCount - previousCount) / Double(previousCount) * 100
        return String(format: "%+.0f%%", change)
    }
    
    private func getTimeTrend() -> String {
        let currentTime = getTotalWorkoutTime()
        let previousTime = getPreviousTotalTime()
        
        if previousTime == 0 { return currentTime > 0 ? "+100%" : "0%" }
        
        let change = (currentTime - previousTime) / previousTime * 100
        return String(format: "%+.0f%%", change)
    }
    
    private func getCalorieTrend() -> String {
        let currentCalories = getAverageCalories()
        let previousCalories = getPreviousAverageCalories()
        
        if previousCalories == 0 { return currentCalories > 0 ? "+100%" : "0%" }
        
        let change = (currentCalories - previousCalories) / previousCalories * 100
        return String(format: "%+.0f%%", change)
    }
    
    private func getPreviousWorkoutCount() -> Int {
        let previousStartDate = getPreviousStartDate()
        let currentStartDate = getStartDate()
        return dataManager.workoutRecords.filter { 
            $0.date >= previousStartDate && $0.date < currentStartDate 
        }.count
    }
    
    private func getPreviousTotalTime() -> TimeInterval {
        let previousStartDate = getPreviousStartDate()
        let currentStartDate = getStartDate()
        return dataManager.workoutRecords
            .filter { $0.date >= previousStartDate && $0.date < currentStartDate }
            .reduce(0) { $0 + $1.duration }
    }
    
    private func getPreviousAverageCalories() -> Double {
        let previousStartDate = getPreviousStartDate()
        let currentStartDate = getStartDate()
        let meals = dataManager.mealRecords.filter { 
            $0.date >= previousStartDate && $0.date < currentStartDate 
        }
        guard !meals.isEmpty else { return 0 }
        
        let totalCalories = meals.reduce(0) { $0 + $1.totalCalories }
        let days = Calendar.current.dateComponents([.day], from: previousStartDate, to: currentStartDate).day ?? 1
        return totalCalories / Double(max(days, 1))
    }
    
    private func getStartDate() -> Date {
        let calendar = Calendar.current
        let now = Date()
        
        switch timeRange {
        case .week:
            return calendar.date(byAdding: .day, value: -7, to: now) ?? now
        case .month:
            return calendar.date(byAdding: .month, value: -1, to: now) ?? now
        case .threeMonths:
            return calendar.date(byAdding: .month, value: -3, to: now) ?? now
        case .year:
            return calendar.date(byAdding: .year, value: -1, to: now) ?? now
        }
    }
    
    private func getPreviousStartDate() -> Date {
        let currentStart = getStartDate()
        let calendar = Calendar.current
        
        switch timeRange {
        case .week:
            return calendar.date(byAdding: .day, value: -7, to: currentStart) ?? currentStart
        case .month:
            return calendar.date(byAdding: .month, value: -1, to: currentStart) ?? currentStart
        case .threeMonths:
            return calendar.date(byAdding: .month, value: -3, to: currentStart) ?? currentStart
        case .year:
            return calendar.date(byAdding: .year, value: -1, to: currentStart) ?? currentStart
        }
    }
    
    private func formatTime(_ timeInterval: TimeInterval) -> String {
        let hours = Int(timeInterval) / 3600
        let minutes = Int(timeInterval) % 3600 / 60
        
        if hours > 0 {
            return "\(hours)h\(minutes)m"
        } else {
            return "\(minutes)分"
        }
    }
}

// MARK: - Modern Weight Chart
struct ModernWeightChartView: View {
    @EnvironmentObject var dataManager: WorkoutDataManager
    let timeRange: ProgressView.TimeRange
    
    var body: some View {
        ModernCard {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                SectionHeader(title: "体重推移", subtitle: "期間内の体重変化")
                
                let weightData = getWeightData()
                
                if weightData.isEmpty {
                    EmptyStateView(
                        icon: "chart.line.uptrend.xyaxis",
                        title: "体重データがありません",
                        message: "体重を記録して推移を確認しましょう"
                    )
                    .frame(height: 150)
                } else {
                    VStack(spacing: AppSpacing.sm) {
                        // Simple line chart representation
                        HStack(alignment: .bottom, spacing: 2) {
                            ForEach(Array(weightData.enumerated()), id: \.offset) { index, data in
                                Rectangle()
                                    .fill(Color.primaryBlue.opacity(0.7))
                                    .frame(height: getBarHeight(data: data, maxWeight: weightData.map(\.weight).max() ?? 100))
                                    .cornerRadius(2)
                            }
                        }
                        .frame(height: 80)
                        .padding(.horizontal, AppSpacing.sm)
                        
                        // Weight info
                        HStack {
                            if let first = weightData.first, let last = weightData.last {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("開始時")
                                        .font(AppFont.captionMedium)
                                        .foregroundColor(.textSecondary)
                                    Text(String(format: "%.1fkg", first.weight))
                                        .font(AppFont.bodyLarge)
                                        .foregroundColor(.textPrimary)
                                        .fontWeight(.semibold)
                                }
                                
                                Spacer()
                                
                                VStack(spacing: 2) {
                                    let change = last.weight - first.weight
                                    Text(String(format: "%+.1fkg", change))
                                        .font(AppFont.headlineSmall)
                                        .foregroundColor(change >= 0 ? .success : .error)
                                        .fontWeight(.bold)
                                    Text("変化")
                                        .font(AppFont.captionMedium)
                                        .foregroundColor(.textSecondary)
                                }
                                
                                Spacer()
                                
                                VStack(alignment: .trailing, spacing: 2) {
                                    Text("現在")
                                        .font(AppFont.captionMedium)
                                        .foregroundColor(.textSecondary)
                                    Text(String(format: "%.1fkg", last.weight))
                                        .font(AppFont.bodyLarge)
                                        .foregroundColor(.textPrimary)
                                        .fontWeight(.semibold)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    
    private func getWeightData() -> [WeightDataPoint] {
        let startDate = getStartDate()
        let weights = dataManager.weightRecords
            .filter { $0.date >= startDate }
            .sorted { $0.date < $1.date }
        
        return weights.map { record in
            WeightDataPoint(
                date: record.date,
                dateString: formatDate(record.date),
                weight: record.weight
            )
        }
    }
    
    private func getBarHeight(data: WeightDataPoint, maxWeight: Double) -> CGFloat {
        let minHeight: CGFloat = 10
        let maxHeight: CGFloat = 80
        
        let ratio = data.weight / maxWeight
        return minHeight + (maxHeight - minHeight) * CGFloat(ratio)
    }
    
    private func getStartDate() -> Date {
        let calendar = Calendar.current
        let now = Date()
        
        switch timeRange {
        case .week:
            return calendar.date(byAdding: .day, value: -7, to: now) ?? now
        case .month:
            return calendar.date(byAdding: .month, value: -1, to: now) ?? now
        case .threeMonths:
            return calendar.date(byAdding: .month, value: -3, to: now) ?? now
        case .year:
            return calendar.date(byAdding: .year, value: -1, to: now) ?? now
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M/d"
        return formatter.string(from: date)
    }
}

struct WeightDataPoint: Identifiable {
    let id = UUID()
    let date: Date
    let dateString: String
    let weight: Double
}

// MARK: - Modern Goals View
struct ModernGoalsView: View {
    @EnvironmentObject var dataManager: WorkoutDataManager
    @Binding var showingAddGoal: Bool
    
    var body: some View {
        ModernCard {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                SectionHeader(
                    title: "目標管理",
                    subtitle: "設定した目標の進捗状況",
                    actionTitle: "新規追加",
                    action: { showingAddGoal = true }
                )
                
                if dataManager.goals.isEmpty {
                    EmptyStateView(
                        icon: "target",
                        title: "目標を設定しましょう",
                        message: "目標を設定してモチベーションを維持しましょう",
                        actionTitle: "目標を追加",
                        action: { showingAddGoal = true }
                    )
                    .frame(height: 150)
                } else {
                    VStack(spacing: AppSpacing.sm) {
                        ForEach(dataManager.goals) { goal in
                            ModernGoalRow(goal: goal)
                        }
                    }
                }
            }
        }
    }
}

struct ModernGoalRow: View {
    @EnvironmentObject var dataManager: WorkoutDataManager
    let goal: Goal
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            HStack {
                Text(goal.title)
                    .font(AppFont.bodyLarge)
                    .foregroundColor(.textPrimary)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Text("\(Int(getCurrentValue()))/\(Int(goal.targetValue))")
                    .font(AppFont.captionLarge)
                    .foregroundColor(.textSecondary)
            }
            
            ProgressRing(
                progress: min(getCurrentValue() / goal.targetValue, 1.0),
                color: getGoalColor(),
                lineWidth: 6,
                size: 50
            )
            
            if let deadline = goal.deadline {
                Text("期限: \(formatDate(deadline))")
                    .font(AppFont.captionMedium)
                    .foregroundColor(.textSecondary)
            }
        }
        .padding(AppSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.md)
                .fill(getGoalColor().opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: AppRadius.md)
                        .stroke(getGoalColor().opacity(0.2), lineWidth: 1)
                )
        )
    }
    
    private func getCurrentValue() -> Double {
        switch goal.type {
        case .weight:
            return dataManager.weightRecords.last?.weight ?? 0
        case .workoutFrequency:
            let startOfWeek = Calendar.current.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
            return Double(dataManager.workoutRecords.filter { $0.date >= startOfWeek }.count)
        case .calories:
            return dataManager.mealRecords.filter { Calendar.current.isDate($0.date, inSameDayAs: Date()) }.reduce(0) { $0 + $1.totalCalories }
        case .steps:
            return 0 // アクティビティ記録から取得する場合
        case .bodyFat:
            return dataManager.weightRecords.last?.bodyFatPercentage ?? 0
        case .muscleMass:
            return dataManager.weightRecords.last?.muscleMass ?? 0
        case .strength:
            return 0 // 筋力記録から取得する場合
        }
    }
    
    private func getGoalColor() -> Color {
        switch goal.type {
        case .weight:
            return .primaryBlue
        case .workoutFrequency:
            return .primaryOrange
        case .calories:
            return .primaryRed
        case .steps:
            return .primaryGreen
        case .bodyFat:
            return .primaryPurple
        case .muscleMass:
            return .primaryBlue
        case .strength:
            return .primaryOrange
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M月d日"
        return formatter.string(from: date)
    }
}

// MARK: - Modern Statistics View
struct ModernStatisticsView: View {
    @EnvironmentObject var dataManager: WorkoutDataManager
    let timeRange: ProgressView.TimeRange
    
    var body: some View {
        ModernCard {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                SectionHeader(title: "詳細統計", subtitle: "期間内の詳細な分析")
                
                VStack(spacing: AppSpacing.sm) {
                    StatRow(title: "最もよく行った種目", value: getMostFrequentExercise())
                    StatRow(title: "平均筋トレ時間", value: formatTime(getAverageWorkoutTime()))
                    StatRow(title: "最長筋トレ時間", value: formatTime(getLongestWorkoutTime()))
                    StatRow(title: "筋トレ頻度", value: getWorkoutFrequency())
                    StatRow(title: "アクティブ日数", value: "\(getActiveDays())日")
                    StatRow(title: "1回あたりの平均種目数", value: String(format: "%.1f種目", getAverageExercisesPerWorkout()))
                }
            }
        }
    }
    
    private func getMostFrequentExercise() -> String {
        let startDate = getStartDate()
        let exerciseCounts = dataManager.workoutRecords
            .filter { $0.date >= startDate }
            .flatMap { $0.exercises }
            .reduce(into: [String: Int]()) { result, exerciseRecord in
                result[exerciseRecord.exercise.name, default: 0] += 1
            }
        
        return exerciseCounts.max(by: { $0.value < $1.value })?.key ?? "記録なし"
    }
    
    private func getAverageWorkoutTime() -> TimeInterval {
        let startDate = getStartDate()
        let workouts = dataManager.workoutRecords.filter { $0.date >= startDate }
        
        if workouts.isEmpty { return 0 }
        return workouts.reduce(0) { $0 + $1.duration } / Double(workouts.count)
    }
    
    private func getLongestWorkoutTime() -> TimeInterval {
        let startDate = getStartDate()
        return dataManager.workoutRecords
            .filter { $0.date >= startDate }
            .map { $0.duration }
            .max() ?? 0
    }
    
    private func getWorkoutFrequency() -> String {
        let startDate = getStartDate()
        let workoutCount = dataManager.workoutRecords.filter { $0.date >= startDate }.count
        
        let calendar = Calendar.current
        let days = calendar.dateComponents([.day], from: startDate, to: Date()).day ?? 1
        
        let frequency = Double(workoutCount) / Double(days)
        return String(format: "%.1f回/日", frequency)
    }
    
    private func getActiveDays() -> Int {
        let startDate = getStartDate()
        let activeDates = Set(dataManager.workoutRecords
            .filter { $0.date >= startDate }
            .map { Calendar.current.startOfDay(for: $0.date) })
        return activeDates.count
    }
    
    private func getAverageExercisesPerWorkout() -> Double {
        let startDate = getStartDate()
        let workouts = dataManager.workoutRecords.filter { $0.date >= startDate }
        
        if workouts.isEmpty { return 0 }
        let totalExercises = workouts.reduce(0) { $0 + $1.exercises.count }
        return Double(totalExercises) / Double(workouts.count)
    }
    
    private func getStartDate() -> Date {
        let calendar = Calendar.current
        let now = Date()
        
        switch timeRange {
        case .week:
            return calendar.date(byAdding: .day, value: -7, to: now) ?? now
        case .month:
            return calendar.date(byAdding: .month, value: -1, to: now) ?? now
        case .threeMonths:
            return calendar.date(byAdding: .month, value: -3, to: now) ?? now
        case .year:
            return calendar.date(byAdding: .year, value: -1, to: now) ?? now
        }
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

struct StatRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(AppFont.bodyMedium)
                .foregroundColor(.textSecondary)
            
            Spacer()
            
            Text(value)
                .font(AppFont.bodyMedium)
                .foregroundColor(.textPrimary)
                .fontWeight(.semibold)
        }
        .padding(.vertical, AppSpacing.xs)
    }
}

// MARK: - Add Goal View
struct AddGoalView: View {
    @EnvironmentObject var dataManager: WorkoutDataManager
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var selectedType: GoalType = .workoutFrequency
    @State private var targetValue: Double = 0
    @State private var hasDeadline = false
    @State private var deadline = Date()
    
    var body: some View {
        NavigationView {
            Form {
                Section("目標設定") {
                    ModernTextField(title: "目標名", text: $title, placeholder: "例: 週3回筋トレ")
                    
                    Picker("目標の種類", selection: $selectedType) {
                        ForEach([GoalType.workoutFrequency, .weight, .calories, .steps], id: \.self) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    
                    HStack {
                        Text("目標値")
                        Spacer()
                        TextField("目標値", value: $targetValue, format: .number)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .frame(width: 100)
                        Text(getUnit())
                    }
                }
                
                Section("期限設定") {
                    Toggle("期限を設定", isOn: $hasDeadline)
                    
                    if hasDeadline {
                        DatePicker("期限", selection: $deadline, displayedComponents: .date)
                    }
                }
            }
            .navigationTitle("新しい目標")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        saveGoal()
                    }
                    .disabled(title.isEmpty || targetValue <= 0)
                }
            }
        }
    }
    
    private func getUnit() -> String {
        switch selectedType {
        case .weight:
            return "kg"
        case .workoutFrequency:
            return "回/週"
        case .calories:
            return "kcal"
        case .steps:
            return "歩"
        case .bodyFat:
            return "%"
        case .muscleMass:
            return "kg"
        case .strength:
            return "kg"
        }
    }
    
    private func saveGoal() {
        let newGoal = Goal(
            title: title,
            type: selectedType,
            targetValue: targetValue,
            deadline: hasDeadline ? deadline : nil
        )
        
        dataManager.addGoal(newGoal)
        dismiss()
    }
}

#Preview {
    ProgressView()
        .environmentObject(WorkoutDataManager())
        .environmentObject(ThemeManager())
}