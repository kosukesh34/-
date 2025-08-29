//
//  ActivityView.swift
//  WorkOutApp
//
//  Created by Kosuke Shigematsu on 8/21/25.
//

import SwiftUI
import HealthKit

struct ActivityView: View {
    @EnvironmentObject var dataManager: WorkoutDataManager
    @State private var selectedTimeRange: TimeRange = .today
    @State private var showingHealthKitPermission = false
    
    enum TimeRange: String, CaseIterable {
        case today = "今日"
        case week = "今週"
        case month = "今月"
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // HealthKit権限の確認
                    if !dataManager.isHealthKitAuthorized {
                        healthKitPermissionCard
                    }
                    
                    // 時間範囲選択
                    timeRangePicker
                    
                    // 今日のアクティビティサマリー
                    todayActivitySummary
                    
                    // 詳細なアクティビティデータ
                    activityDetails
                    
                    // 週間・月間統計
                    if selectedTimeRange != .today {
                        weeklyMonthlyStats
                    }
                    
                    // 目標達成状況
                    goalProgress
                }
                .padding()
            }
            .navigationTitle("アクティビティ")
            .navigationBarTitleDisplayMode(.large)
            .refreshable {
                dataManager.fetchTodayHealthData()
            }
        }
    }
    
    private var healthKitPermissionCard: some View {
        VStack(spacing: 12) {
            Image(systemName: "heart.fill")
                .font(.system(size: 40))
                .foregroundColor(.red)
            
            Text("HealthKitの権限が必要です")
                .font(.headline)
                .multilineTextAlignment(.center)
            
            Text("アクティビティデータを表示するには、HealthKitへのアクセス権限を許可してください。")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button("権限を許可") {
                dataManager.requestHealthKitPermission()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private var timeRangePicker: some View {
        Picker("時間範囲", selection: $selectedTimeRange) {
            ForEach(TimeRange.allCases, id: \.self) { range in
                Text(range.rawValue).tag(range)
            }
        }
        .pickerStyle(SegmentedPickerStyle())
    }
    
    private var todayActivitySummary: some View {
        VStack(spacing: 16) {
            HStack {
                Text("今日のアクティビティ")
                    .font(.headline)
                Spacer()
            }
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                ActivityCard(
                    title: "歩数",
                    value: "\(dataManager.todaySteps)",
                    unit: "歩",
                    icon: "figure.walk",
                    color: .blue
                )
                
                ActivityCard(
                    title: "消費カロリー",
                    value: String(format: "%.0f", dataManager.todayCalories),
                    unit: "kcal",
                    icon: "flame.fill",
                    color: .orange
                )
                
                ActivityCard(
                    title: "距離",
                    value: String(format: "%.1f", dataManager.todayDistance / 1000),
                    unit: "km",
                    icon: "location.fill",
                    color: .green
                )
                
                ActivityCard(
                    title: "アクティブ時間",
                    value: "\(dataManager.todayActiveMinutes)",
                    unit: "分",
                    icon: "clock.fill",
                    color: .purple
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
    
    private var activityDetails: some View {
        VStack(spacing: 16) {
            HStack {
                Text("詳細データ")
                    .font(.headline)
                Spacer()
            }
            
            VStack(spacing: 12) {
                if let heartRate = dataManager.healthKitData["heartRate"] as? Double {
                    DetailRow(
                        title: "心拍数",
                        value: String(format: "%.0f", heartRate),
                        unit: "bpm",
                        icon: "heart.fill",
                        color: .red
                    )
                }
                
                if let weight = dataManager.healthKitData["weight"] as? Double {
                    DetailRow(
                        title: "体重",
                        value: String(format: "%.1f", weight),
                        unit: "kg",
                        icon: "scalemass.fill",
                        color: .blue
                    )
                }
                
                if let dietaryCalories = dataManager.healthKitData["dietaryCalories"] as? Double {
                    DetailRow(
                        title: "摂取カロリー",
                        value: String(format: "%.0f", dietaryCalories),
                        unit: "kcal",
                        icon: "fork.knife",
                        color: .green
                    )
                }
                
                if let dietaryProtein = dataManager.healthKitData["dietaryProtein"] as? Double {
                    DetailRow(
                        title: "タンパク質",
                        value: String(format: "%.1f", dietaryProtein),
                        unit: "g",
                        icon: "leaf.fill",
                        color: .orange
                    )
                }
                
                if let dietaryWater = dataManager.healthKitData["dietaryWater"] as? Double {
                    DetailRow(
                        title: "水分摂取",
                        value: String(format: "%.1f", dietaryWater / 1000),
                        unit: "L",
                        icon: "drop.fill",
                        color: .cyan
                    )
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
    
    private var weeklyMonthlyStats: some View {
        VStack(spacing: 16) {
            HStack {
                Text(selectedTimeRange == .week ? "週間統計" : "月間統計")
                    .font(.headline)
                Spacer()
            }
            
            let stats = selectedTimeRange == .week ? 
                dataManager.fetchWeeklyHealthData() : 
                dataManager.fetchMonthlyHealthData()
            
            VStack(spacing: 12) {
                if let steps = stats["\(selectedTimeRange == .week ? "weekly" : "monthly")Steps"] as? Int {
                    DetailRow(
                        title: "総歩数",
                        value: "\(steps)",
                        unit: "歩",
                        icon: "figure.walk",
                        color: .blue
                    )
                }
                
                if let calories = stats["\(selectedTimeRange == .week ? "weekly" : "monthly")Calories"] as? Double {
                    DetailRow(
                        title: "総消費カロリー",
                        value: String(format: "%.0f", calories),
                        unit: "kcal",
                        icon: "flame.fill",
                        color: .orange
                    )
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
    
    private var goalProgress: some View {
        VStack(spacing: 16) {
            HStack {
                Text("目標達成状況")
                    .font(.headline)
                Spacer()
            }
            
            VStack(spacing: 12) {
                if let userProfile = dataManager.userProfile {
                    let stepProgress = userProfile.dailyStepGoal > 0 ? 
                        Double(dataManager.todaySteps) / Double(userProfile.dailyStepGoal) : 0.0
                    ProgressRow(
                        title: "日次歩数目標",
                        current: dataManager.todaySteps,
                        target: userProfile.dailyStepGoal,
                        unit: "歩",
                        progress: stepProgress,
                        icon: "figure.walk",
                        color: .blue
                    )
                }
                
                let weeklyWorkoutCount = dataManager.getWeeklyWorkoutCount()
                if let userProfile = dataManager.userProfile {
                    let workoutProgress = userProfile.weeklyWorkoutGoal > 0 ? 
                        Double(weeklyWorkoutCount) / Double(userProfile.weeklyWorkoutGoal) : 0.0
                    ProgressRow(
                        title: "週次筋トレ目標",
                        current: weeklyWorkoutCount,
                        target: userProfile.weeklyWorkoutGoal,
                        unit: "回",
                        progress: workoutProgress,
                        icon: "dumbbell.fill",
                        color: .purple
                    )
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
}

struct ActivityCard: View {
    let title: String
    let value: String
    let unit: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
            
            Text(unit)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(color.opacity(0.1))
        .cornerRadius(8)
    }
}

struct DetailRow: View {
    let title: String
    let value: String
    let unit: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 24)
            
            Text(title)
                .foregroundColor(.primary)
            
            Spacer()
            
            VStack(alignment: .trailing) {
                Text(value)
                    .fontWeight(.semibold)
                Text(unit)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

struct ProgressRow: View {
    let title: String
    let current: Int
    let target: Int
    let unit: String
    let progress: Double
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .frame(width: 24)
                
                Text(title)
                    .foregroundColor(.primary)
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text("\(current)/\(target)")
                        .fontWeight(.semibold)
                    Text(unit)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            ProgressView(value: min(progress, 1.0))
                .progressViewStyle(LinearProgressViewStyle(tint: color))
                .scaleEffect(x: 1, y: 2, anchor: .center)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    ActivityView()
        .environmentObject(WorkoutDataManager())
}
