import SwiftUI

struct QuickWorkoutView: View {
    @EnvironmentObject var dataManager: WorkoutDataManager
    @Environment(\.dismiss) private var dismiss
    @State private var selectedDuration: TimeInterval = 30 * 60 // 30分
    @State private var selectedIntensity: WorkoutIntensity = .moderate
    @State private var notes: String = ""
    
    enum WorkoutIntensity: String, CaseIterable {
        case light = "軽い"
        case moderate = "中程度"
        case intense = "激しい"
        
        var color: Color {
            switch self {
            case .light: return .green
            case .moderate: return .orange
            case .intense: return .red
            }
        }
        
        var icon: String {
            switch self {
            case .light: return "figure.walk"
            case .moderate: return "dumbbell.fill"
            case .intense: return "flame.fill"
            }
        }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.backgroundPrimary
                    .ignoresSafeArea()
                
                ScrollView {
                    LazyVStack(spacing: AppSpacing.lg) {
                        // ヘッダー
                        ModernCard {
                            VStack(spacing: AppSpacing.md) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("簡単筋トレ記録")
                                            .font(AppFont.headlineLarge)
                                            .foregroundColor(.textPrimary)
                                        
                                        Text("今日の筋トレを簡単に記録")
                                            .font(AppFont.captionLarge)
                                            .foregroundColor(.textSecondary)
                                    }
                                    
                                    Spacer()
                                }
                            }
                        }
                        
                        // 運動時間選択
                        ModernCard {
                            VStack(alignment: .leading, spacing: AppSpacing.md) {
                                SectionHeader(title: "運動時間", subtitle: "今日の筋トレ時間")
                                
                                VStack(spacing: AppSpacing.md) {
                                    HStack {
                                        Text("\(Int(selectedDuration / 60))分")
                                            .font(AppFont.displaySmall)
                                            .foregroundColor(.primaryOrange)
                                            .fontWeight(.bold)
                                        
                                        Spacer()
                                    }
                                    
                                    Slider(value: $selectedDuration, in: 5 * 60...180 * 60, step: 5 * 60)
                                        .accentColor(.primaryOrange)
                                    
                                    HStack {
                                        Text("5分")
                                            .font(AppFont.captionMedium)
                                            .foregroundColor(.textSecondary)
                                        
                                        Spacer()
                                        
                                        Text("3時間")
                                            .font(AppFont.captionMedium)
                                            .foregroundColor(.textSecondary)
                                    }
                                }
                            }
                        }
                        
                        // 運動強度選択
                        ModernCard {
                            VStack(alignment: .leading, spacing: AppSpacing.md) {
                                SectionHeader(title: "運動強度", subtitle: "今日の運動レベル")
                                
                                VStack(spacing: AppSpacing.sm) {
                                    ForEach(WorkoutIntensity.allCases, id: \.self) { intensity in
                                        Button {
                                            selectedIntensity = intensity
                                        } label: {
                                            HStack {
                                                Image(systemName: intensity.icon)
                                                    .foregroundColor(intensity.color)
                                                    .frame(width: 24)
                                                
                                                VStack(alignment: .leading, spacing: 2) {
                                                    Text(intensity.rawValue)
                                                        .font(AppFont.bodyLarge)
                                                        .foregroundColor(.textPrimary)
                                                        .fontWeight(selectedIntensity == intensity ? .semibold : .regular)
                                                    
                                                    Text(getIntensityDescription(intensity))
                                                        .font(AppFont.captionMedium)
                                                        .foregroundColor(.textSecondary)
                                                }
                                                
                                                Spacer()
                                                
                                                if selectedIntensity == intensity {
                                                    Image(systemName: "checkmark.circle.fill")
                                                        .foregroundColor(intensity.color)
                                                }
                                            }
                                            .padding(AppSpacing.md)
                                            .background(
                                                RoundedRectangle(cornerRadius: AppRadius.md)
                                                    .fill(selectedIntensity == intensity ? intensity.color.opacity(0.1) : Color.backgroundSecondary)
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: AppRadius.md)
                                                            .stroke(selectedIntensity == intensity ? intensity.color : Color.clear, lineWidth: 1)
                                                    )
                                            )
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                    }
                                }
                            }
                        }
                        
                        // メモ入力
                        ModernCard {
                            VStack(alignment: .leading, spacing: AppSpacing.md) {
                                SectionHeader(title: "メモ", subtitle: "今日の筋トレについて")
                                
                                TextField("例: 胸と腕を鍛えた、とても疲れた", text: $notes, axis: .vertical)
                                    .textFieldStyle(PlainTextFieldStyle())
                                    .font(AppFont.bodyMedium)
                                    .padding(AppSpacing.md)
                                    .background(
                                        RoundedRectangle(cornerRadius: AppRadius.md)
                                            .fill(Color.backgroundSecondary)
                                    )
                                    .lineLimit(3...6)
                            }
                        }
                        
                        // 記録ボタン
                        Button {
                            saveQuickWorkout()
                        } label: {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.title2)
                                
                                Text("筋トレを記録")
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
                    .padding(AppSpacing.md)
                }
            }
            .navigationTitle("簡単記録")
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
    
    private func getIntensityDescription(_ intensity: WorkoutIntensity) -> String {
        switch intensity {
        case .light:
            return "軽いストレッチ、ウォーキング程度"
        case .moderate:
            return "通常の筋トレ、有酸素運動"
        case .intense:
            return "高強度トレーニング、HIIT"
        }
    }
    
    private func saveQuickWorkout() {
        // 簡単な筋トレ記録を作成
        let quickExercise = Exercise(
            name: "簡単筋トレ",
            category: .strength,
            description: "\(selectedIntensity.rawValue)な運動",
            muscleGroups: [.fullBody],
            difficulty: .beginner,
            equipment: [.bodyweight]
        )
        
        let exerciseRecord = ExerciseRecord(
            exercise: quickExercise,
            sets: [
                SetRecord(
                    weight: nil,
                    reps: 1,
                    duration: selectedDuration,
                    distance: nil
                )
            ]
        )
        
        let workoutRecord = WorkoutRecord(
            date: Date(),
            exercises: [exerciseRecord],
            duration: selectedDuration,
            notes: notes.isEmpty ? "\(selectedIntensity.rawValue)な筋トレ" : notes
        )
        
        dataManager.addWorkoutRecord(workoutRecord)
        dismiss()
    }
}

#Preview {
    QuickWorkoutView()
        .environmentObject(WorkoutDataManager())
}
