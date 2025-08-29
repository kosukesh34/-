//
//  AddMealView.swift
//  WorkOutApp
//
//  Created by Kosuke Shigematsu on 8/21/25.
//

import SwiftUI
import HealthKit

struct AddMealView: View {
    @EnvironmentObject var dataManager: WorkoutDataManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var mealType: MealType = .lunch
    @State private var foods: [FoodItem] = []
    @State private var notes: String = ""
    @State private var showingFoodPicker = false
    @State private var selectedDate = Date()
    
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "M月d日"
        return formatter
    }()
    
    var body: some View {
        NavigationView {
            Form {
                Section("日付・食事タイプ") {
                    DatePicker("日付", selection: $selectedDate, displayedComponents: .date)
                    
                    Picker("食事タイプ", selection: $mealType) {
                        ForEach(MealType.allCases, id: \.self) { type in
                            HStack {
                                Image(systemName: type.icon)
                                Text(type.rawValue)
                            }
                            .tag(type)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                }
                
                Section("食品") {
                    ForEach(foods) { food in
                        FoodRow(food: food)
                    }
                    .onDelete(perform: deleteFood)
                    
                    Button("食品を追加") {
                        showingFoodPicker = true
                    }
                    .foregroundColor(.orange)
                }
                
                if !foods.isEmpty {
                    Section("栄養サマリー") {
                        let totalCalories = foods.reduce(0) { $0 + $1.calories }
                        let totalProtein = foods.reduce(0) { $0 + $1.protein }
                        let totalCarbs = foods.reduce(0) { $0 + $1.carbs }
                        let totalFat = foods.reduce(0) { $0 + $1.fat }
                        
                        VStack(spacing: 8) {
                            HStack {
                                Text("カロリー")
                                Spacer()
                                Text("\(Int(totalCalories)) kcal")
                                    .fontWeight(.semibold)
                            }
                            
                            HStack {
                                Text("タンパク質")
                                Spacer()
                                Text("\(Int(totalProtein)) g")
                                    .fontWeight(.semibold)
                            }
                            
                            HStack {
                                Text("炭水化物")
                                Spacer()
                                Text("\(Int(totalCarbs)) g")
                                    .fontWeight(.semibold)
                            }
                            
                            HStack {
                                Text("脂質")
                                Spacer()
                                Text("\(Int(totalFat)) g")
                                    .fontWeight(.semibold)
                            }
                        }
                        .font(.subheadline)
                    }
                }
                
                Section("メモ") {
                    TextField("メモを入力", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                if dataManager.isHealthKitAuthorized {
                    Section {
                        HStack {
                            Image(systemName: "heart.fill")
                                .foregroundColor(.red)
                            Text("HealthKitに保存されます")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("食事を追加")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        saveMeal()
                    }
                    .disabled(foods.isEmpty)
                }
            }
            .sheet(isPresented: $showingFoodPicker) {
                FoodPickerView(foods: $foods)
            }
        }
    }
    
    private func deleteFood(at offsets: IndexSet) {
        foods.remove(atOffsets: offsets)
    }
    
    private func saveMeal() {
        let meal = MealRecord(
            date: selectedDate,
            mealType: mealType,
            foods: foods,
            notes: notes.isEmpty ? nil : notes
        )
        
        dataManager.addMealRecord(meal)
        dismiss()
    }
}

struct FoodRow: View {
    let food: FoodItem
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(food.name)
                    .font(.headline)
                Spacer()
                Text("\(Int(food.calories)) kcal")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            HStack {
                Text("P: \(Int(food.protein))g")
                    .font(.caption)
                    .foregroundColor(.green)
                
                Text("C: \(Int(food.carbs))g")
                    .font(.caption)
                    .foregroundColor(.blue)
                
                Text("F: \(Int(food.fat))g")
                    .font(.caption)
                    .foregroundColor(.orange)
                
                Spacer()
                
                Text("\(Int(food.quantity))\(food.unit)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

struct FoodPickerView: View {
    @Binding var foods: [FoodItem]
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    
    private let commonFoods = [
        FoodItem(name: "白米", calories: 168, protein: 3.1, carbs: 36.8, fat: 0.3, quantity: 100, unit: "g"),
        FoodItem(name: "鶏胸肉", calories: 165, protein: 31, carbs: 0, fat: 3.6, quantity: 100, unit: "g"),
        FoodItem(name: "鮭", calories: 208, protein: 25, carbs: 0, fat: 12, quantity: 100, unit: "g"),
        FoodItem(name: "卵", calories: 74, protein: 6.3, carbs: 0.4, fat: 5.0, quantity: 1, unit: "個"),
        FoodItem(name: "ブロッコリー", calories: 34, protein: 2.8, carbs: 7, fat: 0.4, quantity: 100, unit: "g"),
        FoodItem(name: "バナナ", calories: 89, protein: 1.1, carbs: 23, fat: 0.3, quantity: 1, unit: "本"),
        FoodItem(name: "ヨーグルト", calories: 59, protein: 10, carbs: 3.6, fat: 0.4, quantity: 100, unit: "g"),
        FoodItem(name: "アーモンド", calories: 579, protein: 21, carbs: 22, fat: 50, quantity: 100, unit: "g"),
        FoodItem(name: "オートミール", calories: 389, protein: 17, carbs: 66, fat: 7, quantity: 100, unit: "g"),
        FoodItem(name: "牛乳", calories: 42, protein: 3.4, carbs: 5, fat: 1, quantity: 100, unit: "ml"),
        FoodItem(name: "パン", calories: 265, protein: 9, carbs: 49, fat: 3.2, quantity: 100, unit: "g"),
        FoodItem(name: "トマト", calories: 18, protein: 0.9, carbs: 3.9, fat: 0.2, quantity: 100, unit: "g"),
        FoodItem(name: "りんご", calories: 52, protein: 0.3, carbs: 14, fat: 0.2, quantity: 100, unit: "g"),
        FoodItem(name: "チーズ", calories: 402, protein: 25, carbs: 1.3, fat: 33, quantity: 100, unit: "g"),
        FoodItem(name: "豆腐", calories: 76, protein: 8, carbs: 1.9, fat: 4.8, quantity: 100, unit: "g")
    ]
    
    private var filteredFoods: [FoodItem] {
        if searchText.isEmpty {
            return commonFoods
        } else {
            return commonFoods.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    var body: some View {
        NavigationView {
            List {
                ForEach(filteredFoods, id: \.id) { food in
                    Button {
                        foods.append(food)
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(food.name)
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                
                                HStack {
                                    Text("\(Int(food.calories)) kcal")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    
                                    Text("P: \(Int(food.protein))g")
                                        .font(.caption)
                                        .foregroundColor(.green)
                                    
                                    Text("C: \(Int(food.carbs))g")
                                        .font(.caption)
                                        .foregroundColor(.blue)
                                    
                                    Text("F: \(Int(food.fat))g")
                                        .font(.caption)
                                        .foregroundColor(.orange)
                                }
                            }
                            
                            Spacer()
                            
                            Image(systemName: "plus.circle")
                                .foregroundColor(.orange)
                        }
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .searchable(text: $searchText, prompt: "食品を検索")
            .navigationTitle("食品を選択")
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

#Preview {
    AddMealView()
        .environmentObject(WorkoutDataManager())
}
