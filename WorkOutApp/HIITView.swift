//
//  HIITView.swift
//  WorkOutApp
//
//  Created by Kosuke Shigematsu on 8/21/25.
//

import SwiftUI

struct HIITView: View {
    @StateObject private var dataManager = WorkoutDataManager()
    @State private var showingAddHIIT = false
    @State private var showingHIITDetail: HIITWorkout?
    @State private var isWorkoutActive = false
    @State private var activeWorkout: HIITWorkout?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                if isWorkoutActive, let workout = activeWorkout {
                    ActiveHIITView(workout: workout) {
                        isWorkoutActive = false
                        activeWorkout = nil
                    }
                } else {
                    // HIITワークアウトリスト
                    if dataManager.hiitWorkouts.isEmpty {
                        VStack(spacing: 20) {
                            Image(systemName: "timer")
                                .font(.system(size: 60))
                                .foregroundColor(.secondary)
                            
                            Text("HIITワークアウトがありません")
                                .font(.title2)
                                .foregroundColor(.secondary)
                            
                            Text("新しいHIITワークアウトを作成して、高強度インターバルトレーニングを始めましょう！")
                                .font(.body)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                            
                            Button("HIITを作成") {
                                showingAddHIIT = true
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.orange)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        List {
                            ForEach(dataManager.hiitWorkouts) { workout in
                                HIITWorkoutRow(workout: workout) {
                                    showingHIITDetail = workout
                                } onStart: {
                                    activeWorkout = workout
                                    isWorkoutActive = true
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("HIIT")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if !isWorkoutActive {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("追加") {
                            showingAddHIIT = true
                        }
                    }
                }
            }
            .sheet(isPresented: $showingAddHIIT) {
                AddHIITView(dataManager: dataManager)
            }
            .sheet(item: $showingHIITDetail) { workout in
                HIITDetailView(workout: workout)
            }
        }
    }
}

struct HIITWorkoutRow: View {
    let workout: HIITWorkout
    let onTap: () -> Void
    let onStart: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(workout.name)
                        .font(.headline)
                    
                    Text("\(workout.exercises.count)種目 • \(workout.rounds)ラウンド")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(formatTime(workout.totalDuration))
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.orange)
                    
                    Text("総時間")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("作業時間")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(Int(workout.workInterval))秒")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                }
                
                Spacer()
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("休憩時間")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(Int(workout.restInterval))秒")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                }
                
                Spacer()
                
                Button("開始") {
                    onStart()
                }
                .buttonStyle(.borderedProminent)
                .tint(.orange)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
        .onTapGesture {
            onTap()
        }
    }
    
    private func formatTime(_ timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

struct ActiveHIITView: View {
    let workout: HIITWorkout
    let onComplete: () -> Void
    
    @State private var currentRound = 1
    @State private var currentExerciseIndex = 0
    @State private var currentPhase: WorkoutPhase = .work
    @State private var timeRemaining: TimeInterval
    @State private var isPaused = false
    @State private var showingPauseMenu = false
    
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    init(workout: HIITWorkout, onComplete: @escaping () -> Void) {
        self.workout = workout
        self.onComplete = onComplete
        self._timeRemaining = State(initialValue: workout.workInterval)
    }
    
    var body: some View {
        VStack(spacing: 30) {
            // ヘッダー
            HStack {
                Button("終了") {
                    showingPauseMenu = true
                }
                .foregroundColor(.red)
                
                Spacer()
                
                Text("HIIT ワークアウト")
                    .font(.headline)
                
                Spacer()
                
                Button(isPaused ? "再開" : "一時停止") {
                    isPaused.toggle()
                }
                .foregroundColor(.orange)
            }
            .padding()
            
            // 進捗表示
            VStack(spacing: 20) {
                Text("ラウンド \(currentRound)/\(workout.rounds)")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("種目 \(currentExerciseIndex + 1)/\(workout.exercises.count)")
                    .font(.title3)
                    .foregroundColor(.secondary)
            }
            
            // 現在の種目
            if currentExerciseIndex < workout.exercises.count {
                let currentExercise = workout.exercises[currentExerciseIndex]
                VStack(spacing: 16) {
                    Text(currentExercise.exercise.name)
                        .font(.title)
                        .fontWeight(.bold)
                    
                    Text(currentPhase == .work ? "作業中" : "休憩中")
                        .font(.headline)
                        .foregroundColor(currentPhase == .work ? .green : .blue)
                }
            }
            
            // タイマー
            VStack(spacing: 20) {
                Text(formatTime(timeRemaining))
                    .font(.system(size: 60, weight: .bold, design: .monospaced))
                    .foregroundColor(currentPhase == .work ? .green : .blue)
                
                ProgressView()
                    .progressViewStyle(LinearProgressViewStyle(tint: currentPhase == .work ? .green : .blue))
                    .scaleEffect(x: 1, y: 3, anchor: .center)
                    .padding(.horizontal)
            }
            
            Spacer()
        }
        .onReceive(timer) { _ in
            if !isPaused {
                updateTimer()
            }
        }
        .alert("ワークアウトを終了しますか？", isPresented: $showingPauseMenu) {
            Button("続行", role: .cancel) { }
            Button("終了", role: .destructive) {
                onComplete()
            }
        }
    }
    
    private func updateTimer() {
        if timeRemaining > 0 {
            timeRemaining -= 1
        } else {
            nextPhase()
        }
    }
    
    private func nextPhase() {
        if currentPhase == .work {
            currentPhase = .rest
            timeRemaining = workout.restInterval
        } else {
            currentPhase = .work
            currentExerciseIndex += 1
            
            if currentExerciseIndex >= workout.exercises.count {
                currentExerciseIndex = 0
                currentRound += 1
                
                if currentRound > workout.rounds {
                    onComplete()
                    return
                }
            }
            
            timeRemaining = workout.workInterval
        }
    }
    
    private func getProgress() -> Double {
        let totalTime = currentPhase == .work ? workout.workInterval : workout.restInterval
        return 1.0 - (timeRemaining / totalTime)
    }
    
    private func formatTime(_ timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

enum WorkoutPhase {
    case work
    case rest
}

struct HIITDetailView: View {
    let workout: HIITWorkout
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // ヘッダー
                    VStack(alignment: .leading, spacing: 12) {
                        Text(workout.name)
                            .font(.title)
                            .fontWeight(.bold)
                        
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("総時間")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text(formatTime(workout.totalDuration))
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.orange)
                            }
                            
                            Spacer()
                            
                            VStack(alignment: .trailing, spacing: 4) {
                                Text("ラウンド")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text("\(workout.rounds)")
                                    .font(.title2)
                                    .fontWeight(.bold)
                            }
                        }
                    }
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(12)
                    
                    // 設定
                    VStack(alignment: .leading, spacing: 16) {
                        Text("設定")
                            .font(.headline)
                        
                        HStack {
                            SettingCard(
                                title: "作業時間",
                                value: "\(Int(workout.workInterval))秒",
                                icon: "flame.fill",
                                color: .green
                            )
                            
                            SettingCard(
                                title: "休憩時間",
                                value: "\(Int(workout.restInterval))秒",
                                icon: "pause.fill",
                                color: .blue
                            )
                        }
                    }
                    
                    // 種目リスト
                    VStack(alignment: .leading, spacing: 16) {
                        Text("種目 (\(workout.exercises.count)種目)")
                            .font(.headline)
                        
                        ForEach(Array(workout.exercises.enumerated()), id: \.offset) { index, hiitExercise in
                            HStack {
                                Text("\(index + 1)")
                                    .font(.headline)
                                    .foregroundColor(.orange)
                                    .frame(width: 30)
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(hiitExercise.exercise.name)
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                    
                                    Text("\(Int(hiitExercise.workTime))秒作業 / \(Int(hiitExercise.restTime))秒休憩")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                
                                Spacer()
                            }
                            .padding()
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(8)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("HIIT詳細")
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
    
    private func formatTime(_ timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%d分%d秒", minutes, seconds)
    }
}

struct SettingCard: View {
    let title: String
    let value: String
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

struct AddHIITView: View {
    @ObservedObject var dataManager: WorkoutDataManager
    
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var workInterval: TimeInterval = 30
    @State private var restInterval: TimeInterval = 15
    @State private var rounds = 3
    @State private var selectedExercises: [Exercise] = []
    @State private var showingExercisePicker = false
    
    var body: some View {
        NavigationView {
            Form {
                Section("基本情報") {
                    TextField("ワークアウト名", text: $name)
                    
                    HStack {
                        Text("作業時間")
                        Spacer()
                        Text("\(Int(workInterval))秒")
                    }
                    Slider(value: $workInterval, in: 10...120, step: 5)
                        .accentColor(.green)
                    
                    HStack {
                        Text("休憩時間")
                        Spacer()
                        Text("\(Int(restInterval))秒")
                    }
                    Slider(value: $restInterval, in: 5...60, step: 5)
                        .accentColor(.blue)
                    
                    Stepper("ラウンド数: \(rounds)", value: $rounds, in: 1...10)
                }
                
                Section("種目") {
                    ForEach(selectedExercises, id: \.id) { exercise in
                        Text(exercise.name)
                    }
                    .onDelete(perform: deleteExercise)
                    
                    Button("種目を追加") {
                        showingExercisePicker = true
                    }
                    .foregroundColor(.orange)
                }
                
                if !selectedExercises.isEmpty {
                    Section("プレビュー") {
                        let totalDuration = TimeInterval(rounds) * (workInterval + restInterval) * TimeInterval(selectedExercises.count)
                        Text("総時間: \(formatTime(totalDuration))")
                            .font(.subheadline)
                    }
                }
            }
            .navigationTitle("HIIT作成")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        saveHIIT()
                    }
                    .disabled(name.isEmpty || selectedExercises.isEmpty)
                }
            }
            .sheet(isPresented: $showingExercisePicker) {
                HIITExercisePickerView(selectedExercises: $selectedExercises)
            }
        }
    }
    
    private func deleteExercise(offsets: IndexSet) {
        selectedExercises.remove(atOffsets: offsets)
    }
    
    private func saveHIIT() {
        let hiitExercises = selectedExercises.map { exercise in
            HIITExercise(exercise: exercise, workTime: workInterval, restTime: restInterval)
        }
        
        let hiitWorkout = HIITWorkout(
            name: name,
            workInterval: workInterval,
            restInterval: restInterval,
            rounds: rounds,
            exercises: hiitExercises
        )
        
        dataManager.addHIITWorkout(hiitWorkout)
        dismiss()
    }
    
    private func formatTime(_ timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%d分%d秒", minutes, seconds)
    }
}

struct HIITExercisePickerView: View {
    @Binding var selectedExercises: [Exercise]
    
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    
    var body: some View {
        NavigationView {
            VStack {
                TextField("種目を検索", text: $searchText)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding()
                
                List {
                    ForEach(filteredExercises) { exercise in
                        Button(action: {
                            if selectedExercises.contains(where: { $0.id == exercise.id }) {
                                selectedExercises.removeAll { $0.id == exercise.id }
                            } else {
                                selectedExercises.append(exercise)
                            }
                        }) {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(exercise.name)
                                        .font(.headline)
                                    Text(exercise.category.rawValue)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                
                                Spacer()
                                
                                if selectedExercises.contains(where: { $0.id == exercise.id }) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.orange)
                                }
                            }
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
            }
            .navigationTitle("種目選択")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完了") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private var filteredExercises: [Exercise] {
        let exercises = WorkoutDataManager().exercises
        if searchText.isEmpty {
            return exercises
        } else {
            return exercises.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
    }
}

#Preview {
    HIITView()
}
