//
//  WorkoutView.swift
//  WorkOutApp
//
//  Created by Kosuke Shigematsu on 8/21/25.
//

import SwiftUI

struct WorkoutView: View {
    @EnvironmentObject var dataManager: WorkoutDataManager
    @State private var selectedCategory: ExerciseCategory?
    @State private var searchText = ""
    @State private var showingAddExercise = false
    @State private var showingExerciseDetail: Exercise?
    @State private var showingTodayWorkout = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.backgroundPrimary
                    .ignoresSafeArea()
                
                ScrollView {
                    LazyVStack(spacing: AppSpacing.lg) {
                        todayWorkoutCard
                        searchSection
                        categoryFilterSection
                        exerciseListSection
                    }
                    .padding(AppSpacing.md)
                }
            }
            .navigationTitle("筋トレ")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                toolbarContent
            }
            .sheet(isPresented: $showingTodayWorkout) {
                TodayWorkoutView()
            }
            .sheet(item: $showingExerciseDetail) { exercise in
                ExerciseDetailView(exercise: exercise)
            }
        }
    }
    
    private var todayWorkoutCard: some View {
        Group {
            if let todayWorkout = dataManager.todayWorkout {
                ModernCard {
                    VStack(alignment: .leading, spacing: AppSpacing.md) {
                        HStack {
                            VStack(alignment: .leading) {
                                Text("今日の筋トレ")
                                    .font(AppFont.headlineMedium)
                                    .foregroundColor(.textPrimary)
                                
                                Text("\(todayWorkout.exercises.count)種目")
                                    .font(AppFont.bodyMedium)
                                    .foregroundColor(.textSecondary)
                            }
                            
                            Spacer()
                            
                            if todayWorkout.isCompleted {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.title2)
                                    .foregroundColor(.primaryGreen)
                            }
                        }
                        
                        Button {
                            showingTodayWorkout = true
                        } label: {
                            HStack {
                                Text(todayWorkout.isCompleted ? "詳細を見る" : "続きをやる")
                                    .font(AppFont.buttonMedium)
                                    .foregroundColor(.white)
                                
                                Spacer()
                                
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundColor(.white)
                            }
                            .padding(AppSpacing.sm)
                            .background(
                                RoundedRectangle(cornerRadius: AppRadius.sm)
                                    .fill(todayWorkout.isCompleted ? Color.primaryBlue : Color.primaryOrange)
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
            } else {
                ModernCard {
                    VStack(alignment: .leading, spacing: AppSpacing.md) {
                        HStack {
                            VStack(alignment: .leading) {
                                Text("今日の筋トレ")
                                    .font(AppFont.headlineMedium)
                                    .foregroundColor(.textPrimary)
                                
                                Text("新しい筋トレを開始しましょう")
                                    .font(AppFont.bodyMedium)
                                    .foregroundColor(.textSecondary)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "dumbbell.fill")
                                .font(.title2)
                                .foregroundColor(.primaryOrange)
                        }
                        
                        Button {
                            showingTodayWorkout = true
                        } label: {
                            HStack {
                                Text("筋トレを開始")
                                    .font(AppFont.buttonMedium)
                                    .foregroundColor(.white)
                                
                                Spacer()
                                
                                Image(systemName: "plus.circle.fill")
                                    .font(.caption)
                                    .foregroundColor(.white)
                            }
                            .padding(AppSpacing.sm)
                            .background(
                                RoundedRectangle(cornerRadius: AppRadius.sm)
                                    .fill(Color.primaryOrange)
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
            }
        }
    }
    
    private var searchSection: some View {
        ModernCard {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                SectionHeader(title: "種目検索", subtitle: "種目を検索して詳細を確認")
                
                SearchBar(text: $searchText)
            }
        }
    }
    
    private var categoryFilterSection: some View {
        ModernCard {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                SectionHeader(title: "カテゴリ", subtitle: "種目のカテゴリで絞り込み")
                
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
                }
            }
        }
    }
    
    private var exerciseListSection: some View {
        Group {
            if !filteredExercises.isEmpty {
                ModernCard {
                    VStack(alignment: .leading, spacing: AppSpacing.md) {
                        SectionHeader(title: "種目一覧", subtitle: "\(filteredExercises.count)種目")
                        
                        LazyVStack(spacing: AppSpacing.sm) {
                            ForEach(filteredExercises) { exercise in
                                ExerciseListRow(exercise: exercise) {
                                    showingExerciseDetail = exercise
                                }
                            }
                        }
                    }
                }
            } else {
                EmptyStateView(
                    icon: "magnifyingglass",
                    title: "種目が見つかりません",
                    message: "検索条件を変更してください"
                )
            }
        }
    }
    
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .navigationBarTrailing) {
            Button {
                showingTodayWorkout = true
            } label: {
                Image(systemName: "plus.circle.fill")
                    .foregroundColor(.primaryOrange)
            }
        }
    }
    
    private var filteredExercises: [Exercise] {
        var exercises = dataManager.exercises
        
        if let category = selectedCategory {
            exercises = exercises.filter { $0.category == category }
        }
        
        if !searchText.isEmpty {
            exercises = exercises.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
        
        return exercises
    }
}

struct ExerciseListRow: View {
    let exercise: Exercise
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: AppSpacing.md) {
                // アイコン
                Image(systemName: exercise.category.icon)
                    .font(.title2)
                    .foregroundColor(.primaryOrange)
                    .frame(width: 40, height: 40)
                    .background(Color.primaryOrange.opacity(0.1))
                    .cornerRadius(AppRadius.sm)
                
                // 情報
                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    Text(exercise.name)
                        .font(AppFont.bodyLarge)
                        .foregroundColor(.textPrimary)
                    
                    Text(exercise.category.rawValue)
                        .font(AppFont.bodySmall)
                        .foregroundColor(.textSecondary)
                    
                    HStack {
                        ForEach(exercise.muscleGroups, id: \.self) { muscle in
                            Text(muscle.rawValue)
                                .font(AppFont.bodySmall)
                                .foregroundColor(.white)
                                .padding(.horizontal, AppSpacing.xs)
                                .padding(.vertical, 2)
                                .background(
                                    RoundedRectangle(cornerRadius: AppRadius.xs)
                                        .fill(Color.primaryBlue)
                                )
                        }
                        
                        Spacer()
                        
                        Text(exercise.difficulty.rawValue)
                            .font(AppFont.bodySmall)
                            .foregroundColor(exercise.difficulty.color)
                            .padding(.horizontal, AppSpacing.xs)
                            .padding(.vertical, 2)
                            .background(
                                RoundedRectangle(cornerRadius: AppRadius.xs)
                                    .fill(exercise.difficulty.color.opacity(0.1))
                            )
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }
            .padding(AppSpacing.sm)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.sm)
                    .fill(Color.backgroundSecondary)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct ExerciseDetailView: View {
    let exercise: Exercise
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // ヘッダー
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: exercise.category.icon)
                                .font(.title)
                                .foregroundColor(.orange)
                            
                            VStack(alignment: .leading) {
                                Text(exercise.name)
                                    .font(.title)
                                    .fontWeight(.bold)
                                
                                Text(exercise.category.rawValue)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                        }
                        
                        Text(exercise.description)
                            .font(.body)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(12)
                    
                    // 詳細情報
                    VStack(alignment: .leading, spacing: 16) {
                        DetailSection(title: "鍛えられる筋肉", icon: "figure.strengthtraining.traditional") {
                            ForEach(exercise.muscleGroups, id: \.self) { muscle in
                                Text("• \(muscle.rawValue)")
                            }
                        }
                        
                        DetailSection(title: "難易度", icon: "star.fill") {
                            HStack {
                                Text(exercise.difficulty.rawValue)
                                Spacer()
                                Circle()
                                    .fill(exercise.difficulty.color)
                                    .frame(width: 12, height: 12)
                            }
                        }
                        
                        DetailSection(title: "必要な器具", icon: "wrench.and.screwdriver.fill") {
                            ForEach(exercise.equipment, id: \.self) { equipment in
                                Text("• \(equipment.rawValue)")
                            }
                        }
                        
                        if !exercise.instructions.isEmpty {
                            DetailSection(title: "やり方", icon: "list.number") {
                                ForEach(Array(exercise.instructions.enumerated()), id: \.offset) { index, instruction in
                                    Text("\(index + 1). \(instruction)")
                                }
                            }
                        }
                        
                        if let videoURL = exercise.videoURL {
                            DetailSection(title: "動画", icon: "play.circle.fill") {
                                Button("YouTubeで見る") {
                                    // YouTube動画を開く処理
                                    if let url = URL(string: videoURL) {
                                        UIApplication.shared.open(url)
                                    }
                                }
                                .foregroundColor(.orange)
                            }
                        }
                    }
                    .padding()
                }
                .padding()
            }
            .navigationTitle("種目詳細")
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

struct DetailSection<Content: View>: View {
    let title: String
    let icon: String
    let content: Content
    
    init(title: String, icon: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.icon = icon
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(.orange)
                Text(title)
                    .font(.headline)
            }
            
            content
                .font(.body)
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(8)
    }
}

struct AddExerciseView: View {
    @ObservedObject var dataManager: WorkoutDataManager
    
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var category: ExerciseCategory = .strength
    @State private var description = ""
    @State private var selectedMuscleGroups: Set<MuscleGroup> = []
    @State private var difficulty: Difficulty = .beginner
    @State private var selectedEquipment: Set<Equipment> = []
    @State private var videoURL = ""
    @State private var instructions: [String] = [""]
    
    var body: some View {
        NavigationView {
            Form {
                Section("基本情報") {
                    TextField("種目名", text: $name)
                    
                    Picker("カテゴリ", selection: $category) {
                        ForEach(ExerciseCategory.allCases, id: \.self) { category in
                            Text(category.rawValue).tag(category)
                        }
                    }
                    
                    TextField("説明", text: $description, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                Section("筋肉群") {
                    ForEach(MuscleGroup.allCases, id: \.self) { muscle in
                        Button(action: {
                            if selectedMuscleGroups.contains(muscle) {
                                selectedMuscleGroups.remove(muscle)
                            } else {
                                selectedMuscleGroups.insert(muscle)
                            }
                        }) {
                            HStack {
                                Text(muscle.rawValue)
                                Spacer()
                                if selectedMuscleGroups.contains(muscle) {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.orange)
                                }
                            }
                        }
                        .foregroundColor(.primary)
                    }
                }
                
                Section("難易度・器具") {
                    Picker("難易度", selection: $difficulty) {
                        ForEach(Difficulty.allCases, id: \.self) { difficulty in
                            Text(difficulty.rawValue).tag(difficulty)
                        }
                    }
                    
                    ForEach(Equipment.allCases, id: \.self) { equipment in
                        Button(action: {
                            if selectedEquipment.contains(equipment) {
                                selectedEquipment.remove(equipment)
                            } else {
                                selectedEquipment.insert(equipment)
                            }
                        }) {
                            HStack {
                                Text(equipment.rawValue)
                                Spacer()
                                if selectedEquipment.contains(equipment) {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.orange)
                                }
                            }
                        }
                        .foregroundColor(.primary)
                    }
                }
                
                Section("動画URL（オプション）") {
                    TextField("YouTube URL", text: $videoURL)
                }
                
                Section("やり方") {
                    ForEach(instructions.indices, id: \.self) { index in
                        TextField("手順 \(index + 1)", text: $instructions[index])
                    }
                    .onDelete(perform: deleteInstruction)
                    
                    Button("手順を追加") {
                        instructions.append("")
                    }
                    .foregroundColor(.orange)
                }
            }
            .navigationTitle("種目追加")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        saveExercise()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
    
    private func deleteInstruction(offsets: IndexSet) {
        instructions.remove(atOffsets: offsets)
    }
    
    private func saveExercise() {
        let exercise = Exercise(
            name: name,
            category: category,
            description: description,
            muscleGroups: Array(selectedMuscleGroups),
            difficulty: difficulty,
            equipment: Array(selectedEquipment),
            videoURL: videoURL.isEmpty ? nil : videoURL,
            instructions: instructions.filter { !$0.isEmpty }
        )
        
        dataManager.exercises.append(exercise)
        dismiss()
    }
}

#Preview {
    WorkoutView()
}
