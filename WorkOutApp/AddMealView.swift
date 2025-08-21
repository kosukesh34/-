//
//  AddMealView.swift
//  WorkOutApp
//
//  Created by Kosuke Shigematsu on 8/21/25.
//

import SwiftUI

struct AddMealView: View {
    @ObservedObject var dataManager: WorkoutDataManager
    let date: Date
    
    @Environment(\.dismiss) private var dismiss
    @State private var mealType: MealType = .lunch
    @State private var foods: [FoodItem] = []
    @State private var notes: String = ""
    @State private var showingFoodPicker = false
    
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "M月d日"
        return formatter
    }()
    
    var body: some View {
        NavigationView {
            Form {
                Section("日付・食事タイプ") {
                    Text(dateFormatter.string(from: date))
                        .foregroundColor(.secondary)
                    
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
                                Text("\(Int(totalCalories))kcal")
                                    .fontWeight(.semibold)
                            }
                            
                            HStack {
                                Text("タンパク質")
                                Spacer()
                                Text("\(Int(totalProtein))g")
                                    .fontWeight(.semibold)
                            }
                            
                            HStack {
                                Text("炭水化物")
                                Spacer()
                                Text("\(Int(totalCarbs))g")
                                    .fontWeight(.semibold)
                            }
                            
                            HStack {
                                Text("脂質")
                                Spacer()
                                Text("\(Int(totalFat))g")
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
            }
            .navigationTitle("食事記録")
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
    
    private func deleteFood(offsets: IndexSet) {
        foods.remove(atOffsets: offsets)
    }
    
    private func saveMeal() {
        let mealRecord = MealRecord(
            date: date,
            mealType: mealType,
            foods: foods,
            notes: notes.isEmpty ? nil : notes
        )
        
        dataManager.addMealRecord(mealRecord)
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
                
                Text("\(Int(food.calories))kcal")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            HStack {
                Text("\(Int(food.protein))g タンパク質")
                Text("\(Int(food.carbs))g 炭水化物")
                Text("\(Int(food.fat))g 脂質")
            }
            .font(.caption)
            .foregroundColor(.secondary)
            
            if food.quantity != 1.0 {
                Text("量: \(String(format: "%.1f", food.quantity))\(food.unit)")
                    .font(.caption)
                    .foregroundColor(.orange)
            }
        }
    }
}

struct FoodPickerView: View {
    @Binding var foods: [FoodItem]
    
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    @State private var showingAddCustomFood = false
    
    private let commonFoods = [
        FoodItem(name: "鶏胸肉", calories: 165, protein: 31, carbs: 0, fat: 3.6, quantity: 100, unit: "g"),
        FoodItem(name: "白米", calories: 130, protein: 2.7, carbs: 28, fat: 0.3, quantity: 100, unit: "g"),
        FoodItem(name: "卵", calories: 155, protein: 13, carbs: 1.1, fat: 11, quantity: 100, unit: "g"),
        FoodItem(name: "鮭", calories: 208, protein: 25, carbs: 0, fat: 12, quantity: 100, unit: "g"),
        FoodItem(name: "ブロッコリー", calories: 34, protein: 2.8, carbs: 7, fat: 0.4, quantity: 100, unit: "g"),
        FoodItem(name: "アボカド", calories: 160, protein: 2, carbs: 9, fat: 15, quantity: 100, unit: "g"),
        FoodItem(name: "バナナ", calories: 89, protein: 1.1, carbs: 23, fat: 0.3, quantity: 100, unit: "g"),
        FoodItem(name: "ギリシャヨーグルト", calories: 59, protein: 10, carbs: 3.6, fat: 0.4, quantity: 100, unit: "g"),
        FoodItem(name: "アーモンド", calories: 579, protein: 21, carbs: 22, fat: 50, quantity: 100, unit: "g"),
        FoodItem(name: "オートミール", calories: 389, protein: 17, carbs: 66, fat: 7, quantity: 100, unit: "g"),
        FoodItem(name: "さつまいも", calories: 86, protein: 1.6, carbs: 20, fat: 0.1, quantity: 100, unit: "g"),
        FoodItem(name: "豆腐", calories: 76, protein: 8, carbs: 1.9, fat: 4.8, quantity: 100, unit: "g"),
        FoodItem(name: "キヌア", calories: 120, protein: 4.4, carbs: 22, fat: 1.9, quantity: 100, unit: "g"),
        FoodItem(name: "チアシード", calories: 486, protein: 17, carbs: 42, fat: 31, quantity: 100, unit: "g"),
        FoodItem(name: "ほうれん草", calories: 23, protein: 2.9, carbs: 3.6, fat: 0.4, quantity: 100, unit: "g")
    ]
    
    var body: some View {
        NavigationView {
            VStack {
                // 検索バー
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                    
                    TextField("食品を検索", text: $searchText)
                        .textFieldStyle(PlainTextFieldStyle())
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(10)
                .padding()
                
                // 食品リスト
                List {
                    ForEach(filteredFoods) { food in
                        Button(action: {
                            addFood(food)
                        }) {
                            FoodPickerRow(food: food)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
            }
            .navigationTitle("食品選択")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("カスタム追加") {
                        showingAddCustomFood = true
                    }
                }
            }
            .sheet(isPresented: $showingAddCustomFood) {
                AddCustomFoodView { customFood in
                    foods.append(customFood)
                }
            }
        }
    }
    
    private var filteredFoods: [FoodItem] {
        if searchText.isEmpty {
            return commonFoods
        } else {
            return commonFoods.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    private func addFood(_ food: FoodItem) {
        foods.append(food)
    }
}

struct FoodPickerRow: View {
    let food: FoodItem
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(food.name)
                    .font(.headline)
                
                HStack {
                    Text("\(Int(food.protein))g タンパク質")
                    Text("\(Int(food.carbs))g 炭水化物")
                    Text("\(Int(food.fat))g 脂質")
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(Int(food.calories))kcal")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Text("100g")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
}

struct AddCustomFoodView: View {
    let onAdd: (FoodItem) -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var calories: Double = 100
    @State private var protein: Double = 10
    @State private var carbs: Double = 20
    @State private var fat: Double = 5
    @State private var quantity: Double = 100
    @State private var unit = "g"
    
    var body: some View {
        NavigationView {
            Form {
                Section("基本情報") {
                    TextField("食品名", text: $name)
                    
                    HStack {
                        Text("量")
                        Spacer()
                        TextField("量", value: $quantity, format: .number)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .frame(width: 80)
                        Text(unit)
                    }
                }
                
                Section("栄養成分（100gあたり）") {
                    HStack {
                        Text("カロリー")
                        Spacer()
                        TextField("kcal", value: $calories, format: .number)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .frame(width: 80)
                        Text("kcal")
                    }
                    
                    HStack {
                        Text("タンパク質")
                        Spacer()
                        TextField("g", value: $protein, format: .number)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .frame(width: 80)
                        Text("g")
                    }
                    
                    HStack {
                        Text("炭水化物")
                        Spacer()
                        TextField("g", value: $carbs, format: .number)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .frame(width: 80)
                        Text("g")
                    }
                    
                    HStack {
                        Text("脂質")
                        Spacer()
                        TextField("g", value: $fat, format: .number)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .frame(width: 80)
                        Text("g")
                    }
                }
                
                if !name.isEmpty {
                    Section("プレビュー") {
                        let previewFood = FoodItem(
                            name: name,
                            calories: calories,
                            protein: protein,
                            carbs: carbs,
                            fat: fat,
                            quantity: quantity,
                            unit: unit
                        )
                        
                        FoodRow(food: previewFood)
                    }
                }
            }
            .navigationTitle("カスタム食品")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("追加") {
                        let customFood = FoodItem(
                            name: name,
                            calories: calories,
                            protein: protein,
                            carbs: carbs,
                            fat: fat,
                            quantity: quantity,
                            unit: unit
                        )
                        onAdd(customFood)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
}

#Preview {
    AddMealView(dataManager: WorkoutDataManager(), date: Date())
}
