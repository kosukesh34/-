import SwiftUI

struct CalendarView: View {
    @EnvironmentObject var dataManager: WorkoutDataManager
    @EnvironmentObject var themeManager: ThemeManager
    @State private var currentDate = Date()
    @State private var selectedDate = Date()
    @State private var showingAddWorkout = false
    @State private var showingAddWeight = false
    
    private let calendar = Calendar.current
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.backgroundPrimary
                    .ignoresSafeArea()
                
                ScrollView {
                    LazyVStack(spacing: AppSpacing.lg) {
                        // Modern Calendar Header
                        ModernCard(padding: AppSpacing.lg) {
                            VStack(spacing: AppSpacing.md) {
                                HStack {
                                    Button {
                                        withAnimation(AppAnimation.spring) {
                                            currentDate = calendar.date(byAdding: .month, value: -1, to: currentDate) ?? currentDate
                                        }
                                    } label: {
                                        Image(systemName: "chevron.left")
                                            .font(.title3)
                                            .foregroundColor(.primaryBlue)
                                    }
                                    .buttonStyle(IconButtonStyle(color: .primaryBlue, size: 40))
                                    
                                    Spacer()
                                    
                                    VStack(spacing: 2) {
                                        Text(monthYearString(from: currentDate))
                                            .font(AppFont.displaySmall)
                                            .foregroundColor(.textPrimary)
                                        
                                        Text("今月の進捗")
                                            .font(AppFont.captionLarge)
                                            .foregroundColor(.textSecondary)
                                    }
                                    
                                    Spacer()
                                    
                                    Button {
                                        withAnimation(AppAnimation.spring) {
                                            currentDate = calendar.date(byAdding: .month, value: 1, to: currentDate) ?? currentDate
                                        }
                                    } label: {
                                        Image(systemName: "chevron.right")
                                            .font(.title3)
                                            .foregroundColor(.primaryBlue)
                                    }
                                    .buttonStyle(IconButtonStyle(color: .primaryBlue, size: 40))
                                }
                                
                                // Month Stats
                                HStack(spacing: AppSpacing.md) {
                                    VStack(spacing: 4) {
                                        Text("\(getMonthWorkoutCount())")
                                            .font(AppFont.headlineLarge)
                                            .foregroundColor(.primaryOrange)
                                            .fontWeight(.bold)
                                        Text("筋トレ回数")
                                            .font(AppFont.captionMedium)
                                            .foregroundColor(.textSecondary)
                                    }
                                    
                                    Divider()
                                        .frame(height: 30)
                                    
                                    VStack(spacing: 4) {
                                        Text(formatTime(getMonthTotalTime()))
                                            .font(AppFont.headlineLarge)
                                            .foregroundColor(.primaryGreen)
                                            .fontWeight(.bold)
                                        Text("運動時間")
                                            .font(AppFont.captionMedium)
                                            .foregroundColor(.textSecondary)
                                    }
                                    
                                    Divider()
                                        .frame(height: 30)
                                    
                                    VStack(spacing: 4) {
                                        Text("\(Int(getMonthCalories()))")
                                            .font(AppFont.headlineLarge)
                                            .foregroundColor(.primaryRed)
                                            .fontWeight(.bold)
                                        Text("消費カロリー")
                                            .font(AppFont.captionMedium)
                                            .foregroundColor(.textSecondary)
                                    }
                                }
                                .frame(maxWidth: .infinity)
                            }
                        }
                        
                        // Calendar Grid
                        ModernCard {
                            VStack(spacing: AppSpacing.sm) {
                                // Weekday headers
                                HStack {
                                    ForEach(["日", "月", "火", "水", "木", "金", "土"], id: \.self) { day in
                                        Text(day)
                                            .font(AppFont.captionLarge)
                                            .foregroundColor(.textSecondary)
                                            .fontWeight(.semibold)
                                            .frame(maxWidth: .infinity)
                                    }
                                }
                                .padding(.bottom, AppSpacing.xs)
                                
                                // Calendar days
                                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: AppSpacing.xs) {
                                    ForEach(getCalendarDays(), id: \.self) { date in
                                        DayCell(
                                            date: date,
                                            isSelected: calendar.isDate(date, inSameDayAs: selectedDate),
                                            isToday: calendar.isDateInToday(date),
                                            hasWorkout: hasWorkoutRecord(for: date),
                                            hasWeight: hasWeightRecord(for: date)
                                        ) {
                                            withAnimation(AppAnimation.spring) {
                                                selectedDate = date
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        
                        // Selected Date Summary
                        SelectedDateSummary(date: selectedDate)
                        
                        // Quick Actions
                        HStack(spacing: AppSpacing.md) {
                            Button {
                                showingAddWorkout = true
                            } label: {
                                Label("筋トレ記録", systemImage: "dumbbell.fill")
                            }
                            .buttonStyle(PrimaryButtonStyle(color: .primaryOrange))
                            .frame(maxWidth: .infinity)
                            
                            Button {
                                showingAddWeight = true
                            } label: {
                                Label("体重記録", systemImage: "scalemass.fill")
                            }
                            .buttonStyle(SecondaryButtonStyle(color: .primaryBlue))
                            .frame(maxWidth: .infinity)
                        }
                        .padding(.horizontal, AppSpacing.md)
                    }
                    .padding(AppSpacing.md)
                }
            }
            .navigationTitle("カレンダー")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingAddWorkout) {
                AddWorkoutView(dataManager: dataManager, date: selectedDate)
            }
            .sheet(isPresented: $showingAddWeight) {
                AddWeightView(dataManager: dataManager, date: selectedDate)
            }
        }
    }
    
    // MARK: - Helper Functions
    private func monthYearString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年M月"
        return formatter.string(from: date)
    }
    
    private func getCalendarDays() -> [Date] {
        let startOfMonth = calendar.dateInterval(of: .month, for: currentDate)?.start ?? currentDate
        let startOfWeek = calendar.dateInterval(of: .weekOfYear, for: startOfMonth)?.start ?? startOfMonth
        
        var days: [Date] = []
        for i in 0..<42 { // 6 weeks × 7 days
            if let day = calendar.date(byAdding: .day, value: i, to: startOfWeek) {
                days.append(day)
            }
        }
        return days
    }
    
    private func hasWorkoutRecord(for date: Date) -> Bool {
        dataManager.workoutRecords.contains { calendar.isDate($0.date, inSameDayAs: date) }
    }
    
    private func hasWeightRecord(for date: Date) -> Bool {
        dataManager.weightRecords.contains { calendar.isDate($0.date, inSameDayAs: date) }
    }
    
    private func getMonthWorkoutCount() -> Int {
        let startOfMonth = calendar.dateInterval(of: .month, for: currentDate)?.start ?? currentDate
        let endOfMonth = calendar.dateInterval(of: .month, for: currentDate)?.end ?? currentDate
        
        return dataManager.workoutRecords.filter { record in
            record.date >= startOfMonth && record.date < endOfMonth
        }.count
    }
    
    private func getMonthTotalTime() -> TimeInterval {
        let startOfMonth = calendar.dateInterval(of: .month, for: currentDate)?.start ?? currentDate
        let endOfMonth = calendar.dateInterval(of: .month, for: currentDate)?.end ?? currentDate
        
        return dataManager.workoutRecords.filter { record in
            record.date >= startOfMonth && record.date < endOfMonth
        }.reduce(0) { $0 + $1.duration }
    }
    
    private func getMonthCalories() -> Double {
        let startOfMonth = calendar.dateInterval(of: .month, for: currentDate)?.start ?? currentDate
        let endOfMonth = calendar.dateInterval(of: .month, for: currentDate)?.end ?? currentDate
        
        return dataManager.mealRecords.filter { record in
            record.date >= startOfMonth && record.date < endOfMonth
        }.reduce(0) { $0 + $1.totalCalories }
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

// MARK: - Day Cell
struct DayCell: View {
    let date: Date
    let isSelected: Bool
    let isToday: Bool
    let hasWorkout: Bool
    let hasWeight: Bool
    let onTap: () -> Void
    
    private let calendar = Calendar.current
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 2) {
                Text("\(calendar.component(.day, from: date))")
                    .font(AppFont.bodyMedium)
                    .foregroundColor(textColor)
                    .fontWeight(isToday ? .bold : .medium)
                
                HStack(spacing: 2) {
                    if hasWorkout {
                        Circle()
                            .fill(Color.primaryOrange)
                            .frame(width: 4, height: 4)
                    }
                    if hasWeight {
                        Circle()
                            .fill(Color.primaryBlue)
                            .frame(width: 4, height: 4)
                    }
                }
                .frame(height: 6)
            }
            .frame(width: 40, height: 40)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.sm)
                    .fill(backgroundColor)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppRadius.sm)
                            .stroke(borderColor, lineWidth: isToday ? 2 : 0)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isSelected ? 1.1 : 1.0)
        .animation(AppAnimation.spring, value: isSelected)
    }
    
    private var textColor: Color {
        if !calendar.isDate(date, equalTo: Date(), toGranularity: .month) {
            return .textTertiary
        }
        if isSelected {
            return .white
        }
        if isToday {
            return .primaryBlue
        }
        return .textPrimary
    }
    
    private var backgroundColor: Color {
        if isSelected {
            return .primaryBlue
        }
        return .clear
    }
    
    private var borderColor: Color {
        if isToday && !isSelected {
            return .primaryBlue
        }
        return .clear
    }
}

// MARK: - Selected Date Summary
struct SelectedDateSummary: View {
    @EnvironmentObject var dataManager: WorkoutDataManager
    let date: Date
    
    private let calendar = Calendar.current
    
    var body: some View {
        ModernCard {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                HStack {
                    Text(formatSelectedDate())
                        .font(AppFont.headlineMedium)
                        .foregroundColor(.textPrimary)
                    
                    Spacer()
                    
                    if calendar.isDateInToday(date) {
                        Text("今日")
                            .font(AppFont.captionMedium)
                            .foregroundColor(.white)
                            .padding(.horizontal, AppSpacing.sm)
                            .padding(.vertical, AppSpacing.xs)
                            .background(
                                Capsule()
                                    .fill(Color.primaryOrange)
                            )
                    }
                }
                
                let dayWorkouts = getDayWorkouts()
                let dayWeight = getDayWeight()
                let dayMeals = getDayMeals()
                
                if dayWorkouts.isEmpty && dayWeight == nil && dayMeals.isEmpty {
                    EmptyStateView(
                        icon: "calendar",
                        title: "記録がありません",
                        message: "この日の記録はまだありません"
                    )
                    .frame(height: 120)
                } else {
                    VStack(spacing: AppSpacing.sm) {
                        if !dayWorkouts.isEmpty {
                            SummarySection(
                                icon: "dumbbell.fill",
                                title: "筋トレ",
                                value: "\(dayWorkouts.count)回",
                                color: .primaryOrange
                            )
                        }
                        
                        if let weight = dayWeight {
                            SummarySection(
                                icon: "scalemass.fill",
                                title: "体重",
                                value: String(format: "%.1fkg", weight.weight),
                                color: .primaryBlue
                            )
                        }
                        
                        if !dayMeals.isEmpty {
                            let totalCalories = dayMeals.reduce(0) { $0 + $1.totalCalories }
                            SummarySection(
                                icon: "fork.knife",
                                title: "食事",
                                value: "\(Int(totalCalories))kcal",
                                color: .primaryGreen
                            )
                        }
                    }
                }
            }
        }
        .padding(.horizontal, AppSpacing.md)
    }
    
    private func formatSelectedDate() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M月d日(E)"
        formatter.locale = Locale(identifier: "ja_JP")
        return formatter.string(from: date)
    }
    
    private func getDayWorkouts() -> [WorkoutRecord] {
        dataManager.workoutRecords.filter { calendar.isDate($0.date, inSameDayAs: date) }
    }
    
    private func getDayWeight() -> WeightRecord? {
        dataManager.weightRecords.first { calendar.isDate($0.date, inSameDayAs: date) }
    }
    
    private func getDayMeals() -> [MealRecord] {
        dataManager.mealRecords.filter { calendar.isDate($0.date, inSameDayAs: date) }
    }
}

// MARK: - Summary Section
struct SummarySection: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack(spacing: AppSpacing.md) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(AppFont.captionLarge)
                    .foregroundColor(.textSecondary)
                
                Text(value)
                    .font(AppFont.bodyLarge)
                    .foregroundColor(.textPrimary)
                    .fontWeight(.semibold)
            }
            
            Spacer()
        }
        .padding(AppSpacing.sm)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.sm)
                .fill(color.opacity(0.05))
        )
    }
}

#Preview {
    CalendarView()
        .environmentObject(WorkoutDataManager())
        .environmentObject(ThemeManager())
}