//
//  AddWeightView.swift
//  WorkOutApp
//
//  Created by Kosuke Shigematsu on 8/21/25.
//

import SwiftUI

struct AddWeightView: View {
    @ObservedObject var dataManager: WorkoutDataManager
    let date: Date
    
    @Environment(\.dismiss) private var dismiss
    @State private var weight: Double = 70.0
    @State private var bodyFatPercentage: Double?
    @State private var muscleMass: Double?
    @State private var notes: String = ""
    @State private var showingBodyFatInput = false
    @State private var showingMuscleMassInput = false
    
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "M月d日"
        return formatter
    }()
    
    var body: some View {
        NavigationView {
            Form {
                Section("日付") {
                    Text(dateFormatter.string(from: date))
                        .foregroundColor(.secondary)
                }
                
                Section("体重") {
                    HStack {
                        Text("\(String(format: "%.1f", weight))kg")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Spacer()
                        
                        Stepper("", value: $weight, in: 30...200, step: 0.1)
                    }
                    
                    Slider(value: $weight, in: 30...200, step: 0.1)
                        .accentColor(.orange)
                }
                
                Section("体脂肪率（オプション）") {
                    HStack {
                        if let bodyFat = bodyFatPercentage {
                            Text("\(String(format: "%.1f", bodyFat))%")
                                .font(.title2)
                                .fontWeight(.bold)
                        } else {
                            Text("未設定")
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Button(bodyFatPercentage == nil ? "設定" : "変更") {
                            showingBodyFatInput = true
                        }
                        .foregroundColor(.orange)
                    }
                }
                
                Section("筋肉量（オプション）") {
                    HStack {
                        if let muscle = muscleMass {
                            Text("\(String(format: "%.1f", muscle))kg")
                                .font(.title2)
                                .fontWeight(.bold)
                        } else {
                            Text("未設定")
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Button(muscleMass == nil ? "設定" : "変更") {
                            showingMuscleMassInput = true
                        }
                        .foregroundColor(.orange)
                    }
                }
                
                Section("メモ") {
                    TextField("メモを入力", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                if let currentWeight = dataManager.getCurrentWeight() {
                    Section("前回の記録") {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("前回の体重: \(String(format: "%.1f", currentWeight))kg")
                            
                            let difference = weight - currentWeight
                            if difference != 0 {
                                Text("変化: \(difference > 0 ? "+" : "")\(String(format: "%.1f", difference))kg")
                                    .foregroundColor(difference > 0 ? .red : .green)
                            }
                        }
                    }
                }
            }
            .navigationTitle("体重記録")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        saveWeight()
                    }
                }
            }
            .sheet(isPresented: $showingBodyFatInput) {
                BodyFatInputView(bodyFatPercentage: $bodyFatPercentage)
            }
            .sheet(isPresented: $showingMuscleMassInput) {
                MuscleMassInputView(muscleMass: $muscleMass)
            }
        }
    }
    
    private func saveWeight() {
        let weightRecord = WeightRecord(
            date: date,
            weight: weight,
            bodyFatPercentage: bodyFatPercentage,
            muscleMass: muscleMass,
            notes: notes.isEmpty ? nil : notes
        )
        
        dataManager.addWeightRecord(weightRecord)
        dismiss()
    }
}

struct BodyFatInputView: View {
    @Binding var bodyFatPercentage: Double?
    
    @Environment(\.dismiss) private var dismiss
    @State private var inputValue: Double = 15.0
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("体脂肪率を入力")
                    .font(.title2)
                    .fontWeight(.bold)
                
                HStack {
                    Text("\(String(format: "%.1f", inputValue))%")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.orange)
                    
                    Spacer()
                    
                    Stepper("", value: $inputValue, in: 5...50, step: 0.1)
                }
                .padding()
                
                Slider(value: $inputValue, in: 5...50, step: 0.1)
                    .accentColor(.orange)
                    .padding()
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("体脂肪率の目安:")
                        .font(.headline)
                    
                    Text("男性: 10-20%")
                    Text("女性: 18-28%")
                    Text("アスリート: 6-13%")
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(8)
                .padding()
                
                Spacer()
            }
            .navigationTitle("体脂肪率")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        bodyFatPercentage = inputValue
                        dismiss()
                    }
                }
            }
        }
    }
}

struct MuscleMassInputView: View {
    @Binding var muscleMass: Double?
    
    @Environment(\.dismiss) private var dismiss
    @State private var inputValue: Double = 50.0
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("筋肉量を入力")
                    .font(.title2)
                    .fontWeight(.bold)
                
                HStack {
                    Text("\(String(format: "%.1f", inputValue))kg")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                    
                    Spacer()
                    
                    Stepper("", value: $inputValue, in: 20...100, step: 0.1)
                }
                .padding()
                
                Slider(value: $inputValue, in: 20...100, step: 0.1)
                    .accentColor(.blue)
                    .padding()
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("筋肉量の目安:")
                        .font(.headline)
                    
                    Text("男性: 体重の40-50%")
                    Text("女性: 体重の30-40%")
                    Text("アスリート: 体重の50-60%")
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(8)
                .padding()
                
                Spacer()
            }
            .navigationTitle("筋肉量")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        muscleMass = inputValue
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    AddWeightView(dataManager: WorkoutDataManager(), date: Date())
}
