//
//  NutritionView.swift
//  WorkOutApp
//
//  Created by Kosuke Shigematsu on 8/21/25.
//

import SwiftUI
import HealthKit

struct NutritionView: View {
    @EnvironmentObject var dataManager: WorkoutDataManager
    @State private var showingAddMeal = false
    @State private var selectedDate = Date()
    @State private var selectedMealType: MealType = .breakfast
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // HealthKit栄養データサマリー
                    if dataManager.isHealthKitAuthorized {
                        healthKitNutritionSummary
                    }
                    
                    // 今日の食事記録
                    todayMealsSection
                    
                    // 栄養素バランス
                    nutritionBalanceSection
                    
                    // カロリー目標
                    calorieGoalSection
                    
                    // 水分摂取
                    waterIntakeSection
                }
                .padding()
            }
            .navigationTitle("栄養管理")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddMeal = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddMeal) {
                AddMealView()
            }
            .refreshable {
                dataManager.fetchTodayHealthData()
            }
        }
    }
    
    private var healthKitNutritionSummary: some View {
        VStack(spacing: 16) {
            HStack {
                Text("HealthKit栄養データ")
                    .font(.headline)
                Spacer()
                Image(systemName: "heart.fill")
                    .foregroundColor(.red)
            }
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                if let dietaryCalories = dataManager.healthKitData["dietaryCalories"] as? Double {
                    NutritionCard(
                        title: "摂取カロリー",
                        value: String(format: "%.0f", dietaryCalories),
                        unit: "kcal",
                        icon: "flame.fill",
                        color: .orange
                    )
                }
                
                if let dietaryProtein = dataManager.healthKitData["dietaryProtein"] as? Double {
                    NutritionCard(
                        title: "タンパク質",
                        value: String(format: "%.1f", dietaryProtein),
                        unit: "g",
                        icon: "leaf.fill",
                        color: .green
                    )
                }
                
                if let dietaryCarbs = dataManager.healthKitData["dietaryCarbs"] as? Double {
                    NutritionCard(
                        title: "炭水化物",
                        value: String(format: "%.1f", dietaryCarbs),
                        unit: "g",
                        icon: "circle.fill",
                        color: .blue
                    )
                }
                
                if let dietaryFat = dataManager.healthKitData["dietaryFat"] as? Double {
                    NutritionCard(
                        title: "脂質",
                        value: String(format: "%.1f", dietaryFat),
                        unit: "g",
                        icon: "drop.fill",
                        color: .yellow
                    )
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
    
    private var todayMealsSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("今日の食事")
                    .font(.headline)
                Spacer()
            }
            
            let todayMeals = dataManager.mealRecords.filter { 
                Calendar.current.isDate($0.date, inSameDayAs: Date()) 
            }
            
            if todayMeals.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "fork.knife")
                        .font(.system(size: 40))
                        .foregroundColor(.secondary)
                    
                    Text("今日の食事記録がありません")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Button("食事を記録") {
                        showingAddMeal = true
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
            } else {
                VStack(spacing: 12) {
                    ForEach(todayMeals) { meal in
                        MealRow(meal: meal)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
    
    private var nutritionBalanceSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("栄養素バランス")
                    .font(.headline)
                Spacer()
            }
            
            let totalCalories = dataManager.mealRecords
                .filter { Calendar.current.isDate($0.date, inSameDayAs: Date()) }
                .reduce(0) { $0 + $1.totalCalories }
            
            let totalProtein = dataManager.mealRecords
                .filter { Calendar.current.isDate($0.date, inSameDayAs: Date()) }
                .reduce(0) { $0 + $1.totalProtein }
            
            let totalCarbs = dataManager.mealRecords
                .filter { Calendar.current.isDate($0.date, inSameDayAs: Date()) }
                .reduce(0) { $0 + $1.totalCarbs }
            
            let totalFat = dataManager.mealRecords
                .filter { Calendar.current.isDate($0.date, inSameDayAs: Date()) }
                .reduce(0) { $0 + $1.totalFat }
            
            VStack(spacing: 12) {
                NutritionBalanceRow(
                    title: "タンパク質",
                    value: totalProtein,
                    total: totalCalories,
                    color: .green,
                    icon: "leaf.fill"
                )
                
                NutritionBalanceRow(
                    title: "炭水化物",
                    value: totalCarbs,
                    total: totalCalories,
                    color: .blue,
                    icon: "circle.fill"
                )
                
                NutritionBalanceRow(
                    title: "脂質",
                    value: totalFat,
                    total: totalCalories,
                    color: .yellow,
                    icon: "drop.fill"
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
    
    private var calorieGoalSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("カロリー目標")
                    .font(.headline)
                Spacer()
            }
            
            if let userProfile = dataManager.userProfile {
                let consumedCalories = dataManager.mealRecords
                    .filter { Calendar.current.isDate($0.date, inSameDayAs: Date()) }
                    .reduce(0) { $0 + $1.totalCalories }
                
                let targetCalories = userProfile.dailyCalorieNeeds
                let progress = targetCalories > 0 ? consumedCalories / targetCalories : 0
                
                VStack(spacing: 12) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text("摂取カロリー")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Text("\(Int(consumedCalories)) kcal")
                                .font(.title2)
                                .fontWeight(.bold)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing) {
                            Text("目標")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Text("\(Int(targetCalories)) kcal")
                                .font(.title2)
                                .fontWeight(.bold)
                        }
                    }
                    
                    ProgressView(value: min(progress, 1.0))
                        .progressViewStyle(LinearProgressViewStyle(tint: .orange))
                        .scaleEffect(x: 1, y: 2, anchor: .center)
                    
                    Text("残り \(max(0, Int(targetCalories - consumedCalories))) kcal")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
    
    private var waterIntakeSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("水分摂取")
                    .font(.headline)
                Spacer()
            }
            
            if let dietaryWater = dataManager.healthKitData["dietaryWater"] as? Double {
                let waterLiters = dietaryWater / 1000
                let targetWater = 2.0 // 一般的な目標: 2L
                let progress = targetWater > 0 ? waterLiters / targetWater : 0
                
                VStack(spacing: 12) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text("摂取量")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Text(String(format: "%.1f L", waterLiters))
                                .font(.title2)
                                .fontWeight(.bold)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing) {
                            Text("目標")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Text("\(targetWater) L")
                                .font(.title2)
                                .fontWeight(.bold)
                        }
                    }
                    
                    ProgressView(value: min(progress, 1.0))
                        .progressViewStyle(LinearProgressViewStyle(tint: .cyan))
                        .scaleEffect(x: 1, y: 2, anchor: .center)
                    
                    Text("残り \(String(format: "%.1f", max(0, targetWater - waterLiters))) L")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            } else {
                Text("HealthKitから水分摂取データを取得できません")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
}

struct NutritionCard: View {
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

struct MealRow: View {
    let meal: MealRecord
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: meal.mealType.icon)
                    .foregroundColor(.orange)
                
                Text(meal.mealType.rawValue)
                    .font(.headline)
                
                Spacer()
                
                Text("\(Int(meal.totalCalories)) kcal")
                    .font(.subheadline)
                    .fontWeight(.semibold)
            }
            
            if !meal.foods.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(meal.foods.prefix(3)) { food in
                        Text("• \(food.name)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    if meal.foods.count > 3 {
                        Text("他 \(meal.foods.count - 3) 品目")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            if let notes = meal.notes, !notes.isEmpty {
                Text(notes)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .italic()
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

struct NutritionBalanceRow: View {
    let title: String
    let value: Double
    let total: Double
    let color: Color
    let icon: String
    
    private var percentage: Double {
        guard total > 0 else { return 0 }
        return (value * 4) / total * 100 // タンパク質・炭水化物は4kcal/g、脂質は9kcal/g
    }
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 24)
            
            Text(title)
                .foregroundColor(.primary)
            
            Spacer()
            
            VStack(alignment: .trailing) {
                Text(String(format: "%.1f", value))
                    .fontWeight(.semibold)
                Text("g")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            VStack(alignment: .trailing) {
                Text(String(format: "%.1f%%", percentage))
                    .fontWeight(.semibold)
                    .foregroundColor(color)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NutritionView()
        .environmentObject(WorkoutDataManager())
}
