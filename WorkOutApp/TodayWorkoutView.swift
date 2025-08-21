import SwiftUI

struct TodayWorkoutView: View {
    @EnvironmentObject var dataManager: WorkoutDataManager
    @Environment(\.dismiss) private var dismiss
    @State private var showingAddExercise = false
    @State private var showingImportAlert = false
    @State private var showingCompleteAlert = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.backgroundPrimary
                    .ignoresSafeArea()
                
                if let todayWorkout = dataManager.todayWorkout {
                    TodayWorkoutContentView(
                        todayWorkout: todayWorkout,
                        showingAddExercise: $showingAddExercise,
                        showingImportAlert: $showingImportAlert,
                        showingCompleteAlert: $showingCompleteAlert,
                        onImport: importLastWorkout,
                        onComplete: { dataManager.completeTodayWorkout() },
                        onSave: {
                            let workoutRecord = WorkoutRecord(
                                date: todayWorkout.date,
                                exercises: todayWorkout.exercises,
                                duration: todayWorkout.duration,
                                notes: todayWorkout.notes
                            )
                            dataManager.addWorkoutRecord(workoutRecord)
                            dataManager.todayWorkout = nil
                            dismiss()
                        }
                    )
                } else {
                    TodayWorkoutEmptyView(
                        onCreateNew: createNewTodayWorkout,
                        onImport: importLastWorkout,
                        hasLastWorkout: dataManager.getLastWorkout() != nil
                    )
                }
            }
            .navigationTitle("今日の筋トレ")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("閉じる") {
                        dismiss()
                    }
                }
            }
        }
        .sheet(isPresented: $showingAddExercise) {
            AddExerciseToTodayView()
        }
        .alert("前回の種目をインポート", isPresented: $showingImportAlert) {
            Button("キャンセル", role: .cancel) { }
            Button("インポート") {
                importLastWorkout()
            }
        } message: {
            Text("前回の筋トレで使用した種目を今日の筋トレに追加しますか？")
        }
        .alert("筋トレ完了", isPresented: $showingCompleteAlert) {
            Button("キャンセル", role: .cancel) { }
            Button("完了") {
                dataManager.completeTodayWorkout()
            }
        } message: {
            Text("今日の筋トレを完了としてマークしますか？")
        }
    }
    
    private func createNewTodayWorkout() {
        let newWorkout = TodayWorkout()
        dataManager.setTodayWorkout(newWorkout)
    }
    
    private func importLastWorkout() {
        guard let lastExercises = dataManager.importFromLastWorkout() else { return }
        let newWorkout = TodayWorkout(exercises: lastExercises)
        dataManager.setTodayWorkout(newWorkout)
    }
}

struct TodayWorkoutContentView: View {
    let todayWorkout: TodayWorkout
    @Binding var showingAddExercise: Bool
    @Binding var showingImportAlert: Bool
    @Binding var showingCompleteAlert: Bool
    let onImport: () -> Void
    let onComplete: () -> Void
    let onSave: () -> Void
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: AppSpacing.lg) {
                // ヘッダー
                ModernCard {
                    VStack(alignment: .leading, spacing: AppSpacing.md) {
                        HStack {
                            VStack(alignment: .leading) {
                                Text("今日の筋トレ")
                                    .font(AppFont.headlineLarge)
                                    .foregroundColor(.textPrimary)
                                
                                Text(DateFormatter.today.string(from: todayWorkout.date))
                                    .font(AppFont.bodyMedium)
                                    .foregroundColor(.textSecondary)
                            }
                            
                            Spacer()
                            
                            if todayWorkout.isCompleted {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.title)
                                    .foregroundColor(.primaryGreen)
                            }
                        }
                        
                        if let notes = todayWorkout.notes, !notes.isEmpty {
                            Text(notes)
                                .font(AppFont.bodyMedium)
                                .foregroundColor(.textSecondary)
                                .padding(.top, AppSpacing.sm)
                        }
                    }
                }
                
                // 種目リスト
                if !todayWorkout.exercises.isEmpty {
                    ModernCard {
                        VStack(alignment: .leading, spacing: AppSpacing.md) {
                            SectionHeader(title: "種目", subtitle: "\(todayWorkout.exercises.count)種目")
                            
                            ForEach(todayWorkout.exercises) { exerciseRecord in
                                ExerciseRecordRow(exerciseRecord: exerciseRecord)
                            }
                        }
                    }
                } else {
                    EmptyStateView(
                        icon: "dumbbell.fill",
                        title: "種目がありません",
                        message: "今日の筋トレに種目を追加しましょう"
                    )
                }
                
                // アクションボタン
                VStack(spacing: AppSpacing.md) {
                    if !todayWorkout.isCompleted {
                        Button {
                            showingAddExercise = true
                        } label: {
                            HStack {
                                Image(systemName: "plus.circle.fill")
                                    .font(.title2)
                                Text("種目を追加")
                                    .font(AppFont.buttonLarge)
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(AppSpacing.md)
                            .background(
                                RoundedRectangle(cornerRadius: AppRadius.md)
                                    .fill(Color.primaryOrange)
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        Button {
                            showingImportAlert = true
                        } label: {
                            HStack {
                                Image(systemName: "arrow.down.circle.fill")
                                    .font(.title2)
                                Text("前回の種目をインポート")
                                    .font(AppFont.buttonLarge)
                            }
                            .foregroundColor(.primaryOrange)
                            .frame(maxWidth: .infinity)
                            .padding(AppSpacing.md)
                            .background(
                                RoundedRectangle(cornerRadius: AppRadius.md)
                                    .stroke(Color.primaryOrange, lineWidth: 2)
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        Button {
                            showingCompleteAlert = true
                        } label: {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.title2)
                                Text("筋トレ完了")
                                    .font(AppFont.buttonLarge)
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(AppSpacing.md)
                            .background(
                                RoundedRectangle(cornerRadius: AppRadius.md)
                                    .fill(Color.primaryGreen)
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                        .disabled(todayWorkout.exercises.isEmpty)
                    } else {
                        Button {
                            onSave()
                        } label: {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.title2)
                                Text("記録に保存")
                                    .font(AppFont.buttonLarge)
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(AppSpacing.md)
                            .background(
                                RoundedRectangle(cornerRadius: AppRadius.md)
                                    .fill(Color.primaryBlue)
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.horizontal, AppSpacing.md)
            }
            .padding(AppSpacing.md)
        }
    }
}

struct TodayWorkoutEmptyView: View {
    let onCreateNew: () -> Void
    let onImport: () -> Void
    let hasLastWorkout: Bool
    
    var body: some View {
        VStack(spacing: AppSpacing.xl) {
            Spacer()
            
            EmptyStateView(
                icon: "dumbbell.fill",
                title: "今日の筋トレがありません",
                message: "新しい筋トレを開始しましょう"
            )
            
            VStack(spacing: AppSpacing.md) {
                Button {
                    onCreateNew()
                } label: {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                        Text("新しい筋トレを開始")
                            .font(AppFont.buttonLarge)
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(AppSpacing.md)
                    .background(
                        RoundedRectangle(cornerRadius: AppRadius.md)
                            .fill(Color.primaryOrange)
                    )
                }
                .buttonStyle(PlainButtonStyle())
                
                if hasLastWorkout {
                    Button {
                        onImport()
                    } label: {
                        HStack {
                            Image(systemName: "arrow.down.circle.fill")
                                .font(.title2)
                            Text("前回の種目で開始")
                                .font(AppFont.buttonLarge)
                        }
                        .foregroundColor(.primaryOrange)
                        .frame(maxWidth: .infinity)
                        .padding(AppSpacing.md)
                        .background(
                            RoundedRectangle(cornerRadius: AppRadius.md)
                                .stroke(Color.primaryOrange, lineWidth: 2)
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(.horizontal, AppSpacing.md)
            
            Spacer()
        }
    }
}

struct ExerciseRecordRow: View {
    let exerciseRecord: ExerciseRecord
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            HStack {
                VStack(alignment: .leading) {
                    Text(exerciseRecord.exercise.name)
                        .font(AppFont.bodyLarge)
                        .foregroundColor(.textPrimary)
                    
                    Text(exerciseRecord.exercise.description)
                        .font(AppFont.bodySmall)
                        .foregroundColor(.textSecondary)
                        .lineLimit(2)
                }
                
                Spacer()
                
                Text("\(exerciseRecord.sets.count)セット")
                    .font(AppFont.bodyMedium)
                    .foregroundColor(.primaryOrange)
                    .padding(.horizontal, AppSpacing.sm)
                    .padding(.vertical, AppSpacing.xs)
                    .background(
                        RoundedRectangle(cornerRadius: AppRadius.sm)
                            .fill(Color.primaryOrange.opacity(0.1))
                    )
            }
            
            if !exerciseRecord.sets.isEmpty {
                VStack(spacing: AppSpacing.xs) {
                    ForEach(Array(exerciseRecord.sets.enumerated()), id: \.element.id) { index, set in
                        HStack {
                            Text("セット\(index + 1)")
                                .font(AppFont.bodySmall)
                                .foregroundColor(.textSecondary)
                            
                            Spacer()
                            
                            if let weight = set.weight {
                                Text("\(Int(weight))kg")
                                    .font(AppFont.bodySmall)
                                    .foregroundColor(.textSecondary)
                            }
                            
                            Text("\(set.reps)回")
                                .font(AppFont.bodySmall)
                                .foregroundColor(.textSecondary)
                            
                            if let duration = set.duration {
                                Text("\(Int(duration))秒")
                                    .font(AppFont.bodySmall)
                                    .foregroundColor(.textSecondary)
                            }
                        }
                        .padding(.horizontal, AppSpacing.sm)
                        .padding(.vertical, AppSpacing.xs)
                        .background(
                            RoundedRectangle(cornerRadius: AppRadius.xs)
                                .fill(Color.backgroundSecondary)
                        )
                    }
                }
            }
        }
        .padding(AppSpacing.sm)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.sm)
                .fill(Color.backgroundSecondary)
        )
    }
}

struct AddExerciseToTodayView: View {
    @EnvironmentObject var dataManager: WorkoutDataManager
    @Environment(\.dismiss) private var dismiss
    @State private var selectedExercise: Exercise?
    @State private var sets: [SetRecord] = []
    @State private var showingExercisePicker = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.backgroundPrimary
                    .ignoresSafeArea()
                
                ScrollView {
                    LazyVStack(spacing: AppSpacing.lg) {
                        // 種目選択
                        ModernCard {
                            VStack(alignment: .leading, spacing: AppSpacing.md) {
                                SectionHeader(title: "種目選択", subtitle: "追加する種目を選択してください")
                                
                                if let exercise = selectedExercise {
                                    VStack(alignment: .leading, spacing: AppSpacing.sm) {
                                        Text(exercise.name)
                                            .font(AppFont.bodyLarge)
                                            .foregroundColor(.textPrimary)
                                        
                                        Text(exercise.description)
                                            .font(AppFont.bodyMedium)
                                            .foregroundColor(.textSecondary)
                                        
                                        HStack {
                                            ForEach(exercise.muscleGroups, id: \.self) { muscle in
                                                Text(muscle.rawValue)
                                                    .font(AppFont.bodySmall)
                                                    .foregroundColor(.white)
                                                    .padding(.horizontal, AppSpacing.sm)
                                                    .padding(.vertical, AppSpacing.xs)
                                                    .background(
                                                        RoundedRectangle(cornerRadius: AppRadius.sm)
                                                            .fill(Color.primaryBlue)
                                                    )
                                            }
                                        }
                                    }
                                    .padding(AppSpacing.sm)
                                    .background(
                                        RoundedRectangle(cornerRadius: AppRadius.sm)
                                            .fill(Color.backgroundSecondary)
                                    )
                                }
                                
                                Button {
                                    showingExercisePicker = true
                                } label: {
                                    HStack {
                                        Image(systemName: "plus.circle.fill")
                                        Text(selectedExercise == nil ? "種目を選択" : "種目を変更")
                                    }
                                    .foregroundColor(.primaryOrange)
                                    .frame(maxWidth: .infinity)
                                    .padding(AppSpacing.md)
                                    .background(
                                        RoundedRectangle(cornerRadius: AppRadius.md)
                                            .stroke(Color.primaryOrange, lineWidth: 2)
                                    )
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        
                        // セット設定
                        if selectedExercise != nil {
                            ModernCard {
                                VStack(alignment: .leading, spacing: AppSpacing.md) {
                                    SectionHeader(title: "セット設定", subtitle: "セット数と重量・回数を設定してください")
                                    
                                    SetConfigurationView(sets: $sets)
                                }
                            }
                        }
                        
                        // 追加ボタン
                        if selectedExercise != nil && !sets.isEmpty {
                            Button {
                                addExerciseToTodayWorkout()
                            } label: {
                                HStack {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.title2)
                                    Text("今日の筋トレに追加")
                                        .font(AppFont.buttonLarge)
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(AppSpacing.md)
                                .background(
                                    RoundedRectangle(cornerRadius: AppRadius.md)
                                        .fill(Color.primaryOrange)
                                )
                            }
                            .buttonStyle(PlainButtonStyle())
                            .padding(.horizontal, AppSpacing.md)
                        }
                    }
                    .padding(AppSpacing.md)
                }
            }
            .navigationTitle("種目追加")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }
            }
        }
        .sheet(isPresented: $showingExercisePicker) {
            ExercisePickerView(selectedExercise: $selectedExercise)
        }
    }
    
    private func addExerciseToTodayWorkout() {
        guard let exercise = selectedExercise, !sets.isEmpty else { return }
        
        let exerciseRecord = ExerciseRecord(exercise: exercise, sets: sets)
        
        if var todayWorkout = dataManager.todayWorkout {
            todayWorkout.exercises.append(exerciseRecord)
            dataManager.setTodayWorkout(todayWorkout)
        }
        
        dismiss()
    }
}

struct SetConfigurationView: View {
    @Binding var sets: [SetRecord]
    @State private var numberOfSets = 3
    @State private var weight = ""
    @State private var reps = ""
    @State private var duration = ""
    
    var body: some View {
        VStack(spacing: AppSpacing.md) {
            // セット数設定
            HStack {
                Text("セット数")
                    .font(AppFont.bodyMedium)
                    .foregroundColor(.textPrimary)
                
                Spacer()
                
                Stepper("\(numberOfSets)セット", value: $numberOfSets, in: 1...10)
                    .font(AppFont.bodyMedium)
            }
            
            // 重量・回数設定
            VStack(spacing: AppSpacing.sm) {
                ModernTextField(
                    title: "重量 (kg)",
                    text: $weight,
                    placeholder: "例: 50"
                )
                
                ModernTextField(
                    title: "回数",
                    text: $reps,
                    placeholder: "例: 10"
                )
                
                ModernTextField(
                    title: "時間 (秒)",
                    text: $duration,
                    placeholder: "例: 30"
                )
            }
            
            // セット生成ボタン
            Button {
                generateSets()
            } label: {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("セットを生成")
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(AppSpacing.md)
                .background(
                    RoundedRectangle(cornerRadius: AppRadius.md)
                        .fill(Color.primaryBlue)
                )
            }
            .buttonStyle(PlainButtonStyle())
            
            // 生成されたセット表示
            if !sets.isEmpty {
                VStack(alignment: .leading, spacing: AppSpacing.sm) {
                    Text("生成されたセット")
                        .font(AppFont.bodyMedium)
                        .foregroundColor(.textPrimary)
                    
                    ForEach(Array(sets.enumerated()), id: \.element.id) { index, set in
                        HStack {
                            Text("セット\(index + 1)")
                                .font(AppFont.bodySmall)
                                .foregroundColor(.textSecondary)
                            
                            Spacer()
                            
                            if let weight = set.weight {
                                Text("\(Int(weight))kg")
                                    .font(AppFont.bodySmall)
                                    .foregroundColor(.textSecondary)
                            }
                            
                            Text("\(set.reps)回")
                                .font(AppFont.bodySmall)
                                .foregroundColor(.textSecondary)
                            
                            if let duration = set.duration {
                                Text("\(Int(duration))秒")
                                    .font(AppFont.bodySmall)
                                    .foregroundColor(.textSecondary)
                            }
                        }
                        .padding(AppSpacing.sm)
                        .background(
                            RoundedRectangle(cornerRadius: AppRadius.sm)
                                .fill(Color.backgroundSecondary)
                        )
                    }
                }
            }
        }
    }
    
    private func generateSets() {
        sets.removeAll()
        
        let weightValue = Double(weight) ?? 0
        let repsValue = Int(reps) ?? 0
        let durationValue = Double(duration) ?? 0
        
        for _ in 0..<numberOfSets {
            let set = SetRecord(
                weight: weightValue > 0 ? weightValue : nil,
                reps: repsValue,
                duration: durationValue > 0 ? durationValue : nil
            )
            sets.append(set)
        }
    }
}

struct ExercisePickerView: View {
    @Binding var selectedExercise: Exercise?
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    @State private var selectedCategory: ExerciseCategory?
    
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
                                ExerciseRow(
                                    exercise: exercise,
                                    isSelected: selectedExercise?.id == exercise.id
                                ) {
                                    selectedExercise = exercise
                                    dismiss()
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
            }
        }
    }
}

struct ExerciseRow: View {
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
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(.primaryGreen)
                }
            }
            .padding(AppSpacing.md)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.md)
                    .fill(isSelected ? Color.primaryGreen.opacity(0.1) : Color.backgroundSecondary)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppRadius.md)
                            .stroke(isSelected ? Color.primaryGreen : Color.clear, lineWidth: 2)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct CategoryFilterButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(AppFont.bodyMedium)
                .foregroundColor(isSelected ? .white : .primaryOrange)
                .padding(.horizontal, AppSpacing.md)
                .padding(.vertical, AppSpacing.sm)
                .background(
                    RoundedRectangle(cornerRadius: AppRadius.md)
                        .fill(isSelected ? Color.primaryOrange : Color.clear)
                        .overlay(
                            RoundedRectangle(cornerRadius: AppRadius.md)
                                .stroke(Color.primaryOrange, lineWidth: 1)
                        )
                )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct SearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.textSecondary)
            
            TextField("種目を検索", text: $text)
                .textFieldStyle(PlainTextFieldStyle())
            
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.textSecondary)
                }
            }
        }
        .padding(AppSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.md)
                .fill(Color.backgroundSecondary)
        )
    }
}

extension DateFormatter {
    static let today: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .full
        formatter.locale = Locale(identifier: "ja_JP")
        return formatter
    }()
}
