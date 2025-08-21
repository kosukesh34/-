//
//  NutritionView.swift
//  WorkOutApp
//
//  Created by Kosuke Shigematsu on 8/21/25.
//

import SwiftUI

struct NutritionView: View {
    @StateObject private var dataManager = WorkoutDataManager()
    @State private var selectedDate = Date()
    @State private var showingAddMeal = false
    @State private var showingNutritionInfo = false
    
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "M月d日"
        return formatter
    }()
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // 日付選択
                HStack {
                    Button(action: previousDay) {
                        Image(systemName: "chevron.left")
                    }
                    
                    Spacer()
                    
                    Text(dateFormatter.string(from: selectedDate))
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Spacer()
                    
                    Button(action: nextDay) {
                        Image(systemName: "chevron.right")
                    }
                }
                .padding()
                .background(Color.orange.opacity(0.1))
                
                // 栄養サマリー
                NutritionSummaryView(dataManager: dataManager, date: selectedDate)
                
                // 食事記録
                MealListView(dataManager: dataManager, date: selectedDate)
                
                Spacer()
            }
            .navigationTitle("食事管理")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button("食事を追加") {
                            showingAddMeal = true
                        }
                        Button("栄養学情報") {
                            showingNutritionInfo = true
                        }
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddMeal) {
                AddMealView(dataManager: dataManager, date: selectedDate)
            }
            .sheet(isPresented: $showingNutritionInfo) {
                NutritionInfoView()
            }
        }
    }
    
    private func previousDay() {
        if let newDate = Calendar.current.date(byAdding: .day, value: -1, to: selectedDate) {
            selectedDate = newDate
        }
    }
    
    private func nextDay() {
        if let newDate = Calendar.current.date(byAdding: .day, value: 1, to: selectedDate) {
            selectedDate = newDate
        }
    }
}

struct NutritionSummaryView: View {
    @ObservedObject var dataManager: WorkoutDataManager
    let date: Date
    
    var body: some View {
        VStack(spacing: 16) {
            Text("栄養サマリー")
                .font(.headline)
                .padding(.top)
            
            let dailyMeals = getDailyMeals()
            let totalCalories = dailyMeals.reduce(0) { $0 + $1.totalCalories }
            let totalProtein = dailyMeals.reduce(0) { $0 + $1.totalProtein }
            let totalCarbs = dailyMeals.reduce(0) { $0 + $1.totalCarbs }
            let totalFat = dailyMeals.reduce(0) { $0 + $1.totalFat }
            
            HStack(spacing: 20) {
                NutritionCard(
                    title: "カロリー",
                    value: "\(Int(totalCalories))",
                    unit: "kcal",
                    color: .red,
                    icon: "flame.fill"
                )
                
                NutritionCard(
                    title: "タンパク質",
                    value: "\(Int(totalProtein))",
                    unit: "g",
                    color: .blue,
                    icon: "leaf.fill"
                )
            }
            
            HStack(spacing: 20) {
                NutritionCard(
                    title: "炭水化物",
                    value: "\(Int(totalCarbs))",
                    unit: "g",
                    color: .green,
                    icon: "circle.fill"
                )
                
                NutritionCard(
                    title: "脂質",
                    value: "\(Int(totalFat))",
                    unit: "g",
                    color: .orange,
                    icon: "drop.fill"
                )
            }
            
            // 推奨摂取量との比較
            NutritionComparisonView(
                calories: totalCalories,
                protein: totalProtein,
                carbs: totalCarbs,
                fat: totalFat
            )
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
        .padding()
    }
    
    private func getDailyMeals() -> [MealRecord] {
        let calendar = Calendar.current
        return dataManager.mealRecords.filter { calendar.isDate($0.date, inSameDayAs: date) }
    }
}

struct NutritionCard: View {
    let title: String
    let value: String
    let unit: String
    let color: Color
    let icon: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            VStack(spacing: 2) {
                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text(unit)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.white)
        .cornerRadius(8)
        .shadow(radius: 2)
    }
}

struct NutritionComparisonView: View {
    let calories: Double
    let protein: Double
    let carbs: Double
    let fat: Double
    
    // 推奨摂取量（例：70kgの成人男性）
    private let recommendedCalories: Double = 2000
    private let recommendedProtein: Double = 140 // 体重の2g/kg
    private let recommendedCarbs: Double = 250
    private let recommendedFat: Double = 65
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("推奨摂取量との比較")
                .font(.subheadline)
                .fontWeight(.semibold)
            
            VStack(spacing: 8) {
                ProgressRow(
                    title: "カロリー",
                    current: calories,
                    recommended: recommendedCalories,
                    unit: "kcal",
                    color: .red
                )
                
                ProgressRow(
                    title: "タンパク質",
                    current: protein,
                    recommended: recommendedProtein,
                    unit: "g",
                    color: .blue
                )
                
                ProgressRow(
                    title: "炭水化物",
                    current: carbs,
                    recommended: recommendedCarbs,
                    unit: "g",
                    color: .green
                )
                
                ProgressRow(
                    title: "脂質",
                    current: fat,
                    recommended: recommendedFat,
                    unit: "g",
                    color: .orange
                )
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(8)
    }
}

struct ProgressRow: View {
    let title: String
    let current: Double
    let recommended: Double
    let unit: String
    let color: Color
    
    private var progress: Double {
        min(current / recommended, 1.0)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Text("\(Int(current))/\(Int(recommended))\(unit)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            ProgressView()
                .progressViewStyle(LinearProgressViewStyle(tint: color))
                .scaleEffect(x: 1, y: 2, anchor: .center)
        }
    }
}

struct MealListView: View {
    @ObservedObject var dataManager: WorkoutDataManager
    let date: Date
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("食事記録")
                .font(.headline)
                .padding(.horizontal)
            
            let dailyMeals = getDailyMeals()
            
            if dailyMeals.isEmpty {
                VStack {
                    Image(systemName: "fork.knife")
                        .font(.largeTitle)
                        .foregroundColor(.secondary)
                    
                    Text("この日の食事記録がありません")
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding()
            } else {
                ForEach(dailyMeals) { meal in
                    MealRow(meal: meal)
                }
            }
        }
    }
    
    private func getDailyMeals() -> [MealRecord] {
        let calendar = Calendar.current
        return dataManager.mealRecords.filter { calendar.isDate($0.date, inSameDayAs: date) }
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
                
                Text("\(Int(meal.totalCalories))kcal")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            if !meal.foods.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(meal.foods.prefix(3)) { food in
                        Text("• \(food.name)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    if meal.foods.count > 3 {
                        Text("他 \(meal.foods.count - 3)品目")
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
        .background(Color.white)
        .cornerRadius(8)
        .shadow(radius: 1)
        .padding(.horizontal)
    }
}

struct NutritionInfoView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    NutritionInfoSection(
                        title: "タンパク質",
                        description: "筋肉の修復と成長に不可欠な栄養素です。",
                        benefits: [
                            "筋肉の修復と成長",
                            "免疫機能の向上",
                            "満腹感の維持"
                        ],
                        sources: [
                            "鶏肉、魚、卵",
                            "豆類、ナッツ",
                            "乳製品"
                        ],
                        recommended: "体重1kgあたり1.6-2.2g"
                    )
                    
                    NutritionInfoSection(
                        title: "炭水化物",
                        description: "運動時の主要なエネルギー源です。",
                        benefits: [
                            "運動時のエネルギー供給",
                            "グリコーゲンの補充",
                            "脳の機能維持"
                        ],
                        sources: [
                            "米、パン、パスタ",
                            "果物、野菜",
                            "豆類"
                        ],
                        recommended: "総カロリーの45-65%"
                    )
                    
                    NutritionInfoSection(
                        title: "脂質",
                        description: "ホルモン産生と栄養素の吸収に重要です。",
                        benefits: [
                            "ホルモン産生",
                            "脂溶性ビタミンの吸収",
                            "細胞膜の構成"
                        ],
                        sources: [
                            "オリーブオイル、アボカド",
                            "ナッツ、種子",
                            "魚の脂"
                        ],
                        recommended: "総カロリーの20-35%"
                    )
                }
                .padding()
            }
            .navigationTitle("栄養学情報")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完了") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct NutritionInfoSection: View {
    let title: String
    let description: String
    let benefits: [String]
    let sources: [String]
    let recommended: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.title2)
                .fontWeight(.bold)
            
            Text(description)
                .font(.body)
                .foregroundColor(.secondary)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("効果:")
                    .font(.headline)
                
                ForEach(benefits, id: \.self) { benefit in
                    Text("• \(benefit)")
                        .font(.body)
                }
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("主な摂取源:")
                    .font(.headline)
                
                ForEach(sources, id: \.self) { source in
                    Text("• \(source)")
                        .font(.body)
                }
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text("推奨摂取量:")
                    .font(.headline)
                
                Text(recommended)
                    .font(.body)
                    .foregroundColor(.orange)
                    .fontWeight(.semibold)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
}

#Preview {
    NutritionView()
}
