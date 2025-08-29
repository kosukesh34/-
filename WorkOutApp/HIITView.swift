//
//  HIITView.swift
//  WorkOutApp
//
//  Created by Kosuke Shigematsu on 8/21/25.
//

import SwiftUI
import AVFoundation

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
                        VStack(spacing: 30) {
                            Image(systemName: "timer")
                                .font(.system(size: 80))
                                .foregroundColor(.orange)
                                .padding()
                                .background(Color.orange.opacity(0.1))
                                .clipShape(Circle())
                            
                            VStack(spacing: 12) {
                                Text("HIITワークアウトがありません")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.primary)
                                
                                Text("新しいHIITワークアウトを作成して、高強度インターバルトレーニングを始めましょう！")
                                    .font(.body)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal)
                            }
                            
                            Button(action: {
                                showingAddHIIT = true
                            }) {
                                HStack {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.headline)
                                    Text("HIITを作成")
                                        .font(.headline)
                                        .fontWeight(.bold)
                                }
                                .foregroundColor(.white)
                                .padding()
                                .background(
                                    LinearGradient(
                                        gradient: Gradient(colors: [.orange, .red]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(15)
                                .shadow(radius: 3)
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .padding()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 16) {
                                ForEach(dataManager.hiitWorkouts) { workout in
                                    HIITWorkoutRow(workout: workout) {
                                        showingHIITDetail = workout
                                    } onStart: {
                                        activeWorkout = workout
                                        isWorkoutActive = true
                                    }
                                }
                            }
                            .padding()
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
        VStack(alignment: .leading, spacing: 16) {
            // ヘッダー
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text(workout.name)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    
                    HStack(spacing: 12) {
                        Label("\(workout.exercises.count)種目", systemImage: "figure.strengthtraining.traditional")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Label("\(workout.rounds)ラウンド", systemImage: "repeat")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(formatTime(workout.totalDuration))
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.orange)
                    
                    Text("総時間")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            // 設定情報
            HStack(spacing: 20) {
                VStack(spacing: 6) {
                    Image(systemName: "flame.fill")
                        .font(.title2)
                        .foregroundColor(.red)
                    
                    Text("\(Int(workout.workInterval))秒")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.red)
                    
                    Text("作業時間")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.red.opacity(0.1))
                .cornerRadius(10)
                
                VStack(spacing: 6) {
                    Image(systemName: "pause.fill")
                        .font(.title2)
                        .foregroundColor(.blue)
                    
                    Text("\(Int(workout.restInterval))秒")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                    
                    Text("休憩時間")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.blue.opacity(0.1))
                .cornerRadius(10)
            }
            
            // 開始ボタン
            Button(action: onStart) {
                HStack {
                    Image(systemName: "play.fill")
                        .font(.headline)
                    Text("HIIT開始")
                        .font(.headline)
                        .fontWeight(.bold)
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [.orange, .red]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(15)
                .shadow(radius: 3)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(radius: 5, x: 0, y: 2)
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
    @State private var audioPlayer: AVAudioPlayer?
    
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    init(workout: HIITWorkout, onComplete: @escaping () -> Void) {
        self.workout = workout
        self.onComplete = onComplete
        self._timeRemaining = State(initialValue: workout.workInterval)
    }
    
    var body: some View {
        ZStack {
            // 背景グラデーション
            LinearGradient(
                gradient: Gradient(colors: currentPhase == .work ? 
                    [Color.red.opacity(0.1), Color.orange.opacity(0.1)] : 
                    [Color.blue.opacity(0.1), Color.cyan.opacity(0.1)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 30) {
                // ヘッダー
                HStack {
                    Button("終了") {
                        showingPauseMenu = true
                    }
                    .foregroundColor(.red)
                    .font(.headline)
                    
                    Spacer()
                    
                    Text("HIIT ワークアウト")
                        .font(.headline)
                        .fontWeight(.bold)
                    
                    Spacer()
                    
                    Button(isPaused ? "再開" : "一時停止") {
                        isPaused.toggle()
                    }
                    .foregroundColor(.orange)
                    .font(.headline)
                }
                .padding()
                .background(Color.white.opacity(0.9))
                .cornerRadius(15)
                .shadow(radius: 5)
                .padding(.horizontal)
                
                // 進捗表示
                VStack(spacing: 15) {
                    HStack {
                        VStack(spacing: 8) {
                            Text("ラウンド")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text("\(currentRound)/\(workout.rounds)")
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(.orange)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white.opacity(0.9))
                        .cornerRadius(12)
                        .shadow(radius: 3)
                        
                        VStack(spacing: 8) {
                            Text("種目")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text("\(currentExerciseIndex + 1)/\(workout.exercises.count)")
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(.blue)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white.opacity(0.9))
                        .cornerRadius(12)
                        .shadow(radius: 3)
                    }
                }
                .padding(.horizontal)
                
                // 現在の種目
                if currentExerciseIndex < workout.exercises.count {
                    let currentExercise = workout.exercises[currentExerciseIndex]
                    VStack(spacing: 20) {
                        Text(currentExercise.exercise.name)
                            .font(.system(size: 28, weight: .bold))
                            .multilineTextAlignment(.center)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.white.opacity(0.9))
                            .cornerRadius(15)
                            .shadow(radius: 5)
                        
                        HStack {
                            Image(systemName: currentPhase == .work ? "flame.fill" : "pause.fill")
                                .font(.title2)
                                .foregroundColor(currentPhase == .work ? .red : .blue)
                            
                            Text(currentPhase == .work ? "作業中" : "休憩中")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(currentPhase == .work ? .red : .blue)
                        }
                        .padding()
                        .background(currentPhase == .work ? Color.red.opacity(0.1) : Color.blue.opacity(0.1))
                        .cornerRadius(12)
                    }
                    .padding(.horizontal)
                }
                
                // タイマー
                VStack(spacing: 25) {
                    Text(formatTime(timeRemaining))
                        .font(.system(size: 72, weight: .bold, design: .monospaced))
                        .foregroundColor(currentPhase == .work ? .red : .blue)
                        .padding()
                        .background(Color.white.opacity(0.9))
                        .cornerRadius(20)
                        .shadow(radius: 8)
                    
                    // プログレスバー
                    VStack(spacing: 8) {
                        ProgressView(value: getProgress())
                            .progressViewStyle(LinearProgressViewStyle(tint: currentPhase == .work ? .red : .blue))
                            .scaleEffect(x: 1, y: 4, anchor: .center)
                            .padding(.horizontal)
                        
                        Text("残り \(Int(timeRemaining))秒")
                            .font(.headline)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
            }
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
        .onAppear {
            playSound(for: .work)
        }
    }
    
    private func updateTimer() {
        if timeRemaining > 0 {
            timeRemaining -= 1
            
            // 残り3秒で音を鳴らす
            if timeRemaining <= 3 && timeRemaining > 0 {
                playCountdownSound()
            }
        } else {
            nextPhase()
        }
    }
    
    private func nextPhase() {
        if currentPhase == .work {
            currentPhase = .rest
            timeRemaining = workout.restInterval
            playSound(for: .rest)
        } else {
            currentPhase = .work
            currentExerciseIndex += 1
            
            if currentExerciseIndex >= workout.exercises.count {
                currentExerciseIndex = 0
                currentRound += 1
                
                if currentRound > workout.rounds {
                    playSound(for: .complete)
                    onComplete()
                    return
                }
            }
            
            timeRemaining = workout.workInterval
            playSound(for: .work)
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
    
    // 音機能
    private func playSound(for phase: WorkoutPhase) {
        var soundName = ""
        switch phase {
        case .work:
            soundName = "work_start"
        case .rest:
            soundName = "rest_start"
        case .complete:
            soundName = "workout_complete"
        }
        
        if let soundURL = Bundle.main.url(forResource: soundName, withExtension: "wav") {
            do {
                audioPlayer = try AVAudioPlayer(contentsOf: soundURL)
                audioPlayer?.play()
            } catch {
                print("音の再生に失敗しました: \(error)")
            }
        } else {
            // システムサウンドを使用
            let systemSoundID: SystemSoundID
            switch phase {
            case .work:
                systemSoundID = 1005 // システムサウンド
            case .rest:
                systemSoundID = 1006
            case .complete:
                systemSoundID = 1007
            }
            AudioServicesPlaySystemSound(systemSoundID)
        }
    }
    
    private func playCountdownSound() {
        AudioServicesPlaySystemSound(1103) // カウントダウン音
    }
}

enum WorkoutPhase {
    case work
    case rest
    case complete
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
                
                Section("プレビュー") {
                    let totalDuration = TimeInterval(rounds) * (workInterval + restInterval)
                    Text("総時間: \(formatTime(totalDuration))")
                        .font(.subheadline)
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
                    .disabled(name.isEmpty)
                }
            }
        }
    }
    
    private func saveHIIT() {
        // デフォルトの種目を作成（種目名を入力する必要がないため）
        let defaultExercise = Exercise(name: "HIIT運動", category: .cardio)
        let hiitExercise = HIITExercise(exercise: defaultExercise, workTime: workInterval, restTime: restInterval)
        
        let hiitWorkout = HIITWorkout(
            name: name,
            workInterval: workInterval,
            restInterval: restInterval,
            rounds: rounds,
            exercises: [hiitExercise]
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



#Preview {
    HIITView()
}
