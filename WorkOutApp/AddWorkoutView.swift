//
//  AddWorkoutView.swift
//  WorkOutApp
//
//  Created by Kosuke Shigematsu on 8/21/25.
//

import SwiftUI

struct AddWorkoutView: View {
    @ObservedObject var dataManager: WorkoutDataManager
    @State private var date: Date
    
    @Environment(\.dismiss) private var dismiss
    @State private var selectedExercises: [Exercise] = []
    @State private var exerciseRecords: [ExerciseRecord] = []
    @State private var duration: TimeInterval = 0
    @State private var notes: String = ""
    @State private var showingExercisePicker = false
    
    init(dataManager: WorkoutDataManager, date: Date) {
        self.dataManager = dataManager
        self._date = State(initialValue: date)
    }
    
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "M月d日"
        return formatter
    }()
    
    var body: some View {
        NavigationView {
            AddWorkoutFormView(
                date: $date,
                exerciseRecords: $exerciseRecords,
                duration: $duration,
                notes: $notes,
                showingExercisePicker: $showingExercisePicker,
                onDeleteExercise: deleteExercise,
                onAddSelectedExercises: addSelectedExercises,
                onSave: saveWorkout
            )
        }
    }
    
    private func addSelectedExercises() {
        for exercise in selectedExercises {
            let record = ExerciseRecord(exercise: exercise, sets: [])
            exerciseRecords.append(record)
        }
        selectedExercises.removeAll()
    }
    
    private func deleteExercise(offsets: IndexSet) {
        exerciseRecords.remove(atOffsets: offsets)
    }
    
    private func saveWorkout() {
        let workoutRecord = WorkoutRecord(
            date: date,
            exercises: exerciseRecords,
            duration: duration,
            notes: notes.isEmpty ? nil : notes
        )
        
        dataManager.addWorkoutRecord(workoutRecord)
        dismiss()
    }
}

struct AddWorkoutFormView: View {
    @Binding var date: Date
    @Binding var exerciseRecords: [ExerciseRecord]
    @Binding var duration: TimeInterval
    @Binding var notes: String
    @Binding var showingExercisePicker: Bool
    @State private var selectedExercises: [Exercise] = []
    let onDeleteExercise: (IndexSet) -> Void
    let onAddSelectedExercises: () -> Void
    let onSave: () -> Void
    
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()
    
    var body: some View {
        Form {
            dateSection
            exerciseSection
            durationSection
            notesSection
        }
        .navigationTitle("筋トレ記録")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            toolbarContent
        }
        .sheet(isPresented: $showingExercisePicker) {
            AddWorkoutExercisePickerView(selectedExercises: $selectedExercises) {
                onAddSelectedExercises()
            }
        }
    }
    
    private var dateSection: some View {
        Section("日付") {
            Text(dateFormatter.string(from: date))
                .foregroundColor(.secondary)
        }
    }
    
    private var exerciseSection: some View {
        Section("種目") {
            ForEach(exerciseRecords) { record in
                ExerciseRecordRow(exerciseRecord: record)
            }
            .onDelete(perform: onDeleteExercise)
            
            Button("種目を追加") {
                showingExercisePicker = true
            }
            .foregroundColor(.orange)
        }
    }
    
    private var durationSection: some View {
        Section("運動時間") {
            HStack {
                Text("\(Int(duration / 60))分\(Int(duration.truncatingRemainder(dividingBy: 60)))秒")
                Spacer()
                Button("時間を設定") {
                    // 時間設定のロジック
                }
                .foregroundColor(.orange)
            }
        }
    }
    
    private var notesSection: some View {
        Section("メモ") {
            TextField("メモを入力", text: $notes, axis: .vertical)
                .lineLimit(3...6)
        }
    }
    
    private var toolbarContent: some ToolbarContent {
        Group {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("キャンセル") {
                    // キャンセル処理
                }
            }
            
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("保存") {
                    onSave()
                }
                .disabled(exerciseRecords.isEmpty)
            }
        }
    }
}

struct AddWorkoutExercisePickerView: View {
    @Binding var selectedExercises: [Exercise]
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    @State private var selectedCategory: ExerciseCategory?
    let onAdd: () -> Void
    
    var filteredExercises: [Exercise] {
        let exercises = WorkoutDataManager().exercises
        var filtered = exercises
        
        if let category = selectedCategory {
            filtered = filtered.filter { $0.category == category }
        }
        
        if !searchText.isEmpty {
            filtered = filtered.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
        
        return filtered
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.backgroundPrimary
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // 検索バー
                    SearchBar(text: $searchText)
                        .padding(AppSpacing.md)
                    
                    // カテゴリフィルター
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: AppSpacing.sm) {
                            CategoryFilterButton(
                                title: "全て",
                                isSelected: selectedCategory == nil
                            ) {
                                selectedCategory = nil
                            }
                            
                            ForEach(ExerciseCategory.allCases, id: \.self) { category in
                                CategoryFilterButton(
                                    title: category.rawValue,
                                    isSelected: selectedCategory == category
                                ) {
                                    selectedCategory = selectedCategory == category ? nil : category
                                }
                            }
                        }
                        .padding(.horizontal, AppSpacing.md)
                    }
                    .padding(.bottom, AppSpacing.sm)
                    
                    // 種目リスト
                    ScrollView {
                        LazyVStack(spacing: AppSpacing.sm) {
                            ForEach(filteredExercises) { exercise in
                                AddWorkoutExerciseRow(
                                    exercise: exercise,
                                    isSelected: selectedExercises.contains { $0.id == exercise.id }
                                ) {
                                    if selectedExercises.contains(where: { $0.id == exercise.id }) {
                                        selectedExercises.removeAll { $0.id == exercise.id }
                                    } else {
                                        selectedExercises.append(exercise)
                                    }
                                }
                            }
                        }
                        .padding(AppSpacing.md)
                    }
                }
            }
            .navigationTitle("種目選択")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("追加") {
                        onAdd()
                        dismiss()
                    }
                    .disabled(selectedExercises.isEmpty)
                }
            }
        }
    }
}

struct AddWorkoutExerciseRow: View {
    let exercise: Exercise
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    Text(exercise.name)
                        .font(AppFont.bodyLarge)
                        .foregroundColor(.textPrimary)
                    
                    Text(exercise.description)
                        .font(AppFont.bodySmall)
                        .foregroundColor(.textSecondary)
                        .lineLimit(2)
                }
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(.primaryGreen)
                }
            }
            .padding(AppSpacing.sm)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.sm)
                    .fill(isSelected ? Color.primaryGreen.opacity(0.1) : Color.backgroundSecondary)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}





#Preview {
    AddWorkoutView(dataManager: WorkoutDataManager(), date: Date())
}
