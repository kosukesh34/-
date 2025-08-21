//
//  WorkoutDataManager.swift
//  WorkOutApp
//
//  Created by Kosuke Shigematsu on 8/21/25.
//

import Foundation
import SwiftUI
import UserNotifications
import HealthKit

@MainActor
class WorkoutDataManager: ObservableObject {
    @Published var workoutRecords: [WorkoutRecord] = []
    @Published var exercises: [Exercise] = []
    @Published var weightRecords: [WeightRecord] = []
    @Published var mealRecords: [MealRecord] = []
    @Published var hiitWorkouts: [HIITWorkout] = []
    @Published var activityRecords: [ActivityRecord] = []
    @Published var goals: [Goal] = []
    @Published var userProfile: UserProfile?
    @Published var todaySteps: Int = 0
    @Published var isHealthKitAuthorized = false
    @Published var todayWorkout: TodayWorkout?
    
    private let userDefaults = UserDefaults.standard
    private let healthStore = HKHealthStore()
    
    init() {
        loadData()
        setupDefaultExercises()
        requestNotificationPermission()
        setupHealthKit()
    }
    
    // MARK: - データの保存・読み込み
    private func saveData() {
        if let encoded = try? JSONEncoder().encode(workoutRecords) {
            userDefaults.set(encoded, forKey: "workoutRecords")
        }
        if let encoded = try? JSONEncoder().encode(exercises) {
            userDefaults.set(encoded, forKey: "exercises")
        }
        if let encoded = try? JSONEncoder().encode(weightRecords) {
            userDefaults.set(encoded, forKey: "weightRecords")
        }
        if let encoded = try? JSONEncoder().encode(mealRecords) {
            userDefaults.set(encoded, forKey: "mealRecords")
        }
        if let encoded = try? JSONEncoder().encode(hiitWorkouts) {
            userDefaults.set(encoded, forKey: "hiitWorkouts")
        }
        if let encoded = try? JSONEncoder().encode(activityRecords) {
            userDefaults.set(encoded, forKey: "activityRecords")
        }
        if let encoded = try? JSONEncoder().encode(goals) {
            userDefaults.set(encoded, forKey: "goals")
        }
        if let encoded = try? JSONEncoder().encode(userProfile) {
            userDefaults.set(encoded, forKey: "userProfile")
        }
        if let encoded = try? JSONEncoder().encode(todayWorkout) {
            userDefaults.set(encoded, forKey: "todayWorkout")
        }
    }
    
    private func loadData() {
        if let data = userDefaults.data(forKey: "workoutRecords"),
           let decoded = try? JSONDecoder().decode([WorkoutRecord].self, from: data) {
            workoutRecords = decoded
        }
        if let data = userDefaults.data(forKey: "exercises"),
           let decoded = try? JSONDecoder().decode([Exercise].self, from: data) {
            exercises = decoded
        }
        if let data = userDefaults.data(forKey: "weightRecords"),
           let decoded = try? JSONDecoder().decode([WeightRecord].self, from: data) {
            weightRecords = decoded
        }
        if let data = userDefaults.data(forKey: "mealRecords"),
           let decoded = try? JSONDecoder().decode([MealRecord].self, from: data) {
            mealRecords = decoded
        }
        if let data = userDefaults.data(forKey: "hiitWorkouts"),
           let decoded = try? JSONDecoder().decode([HIITWorkout].self, from: data) {
            hiitWorkouts = decoded
        }
        if let data = userDefaults.data(forKey: "activityRecords"),
           let decoded = try? JSONDecoder().decode([ActivityRecord].self, from: data) {
            activityRecords = decoded
        }
        if let data = userDefaults.data(forKey: "goals"),
           let decoded = try? JSONDecoder().decode([Goal].self, from: data) {
            goals = decoded
        }
        if let data = userDefaults.data(forKey: "userProfile"),
           let decoded = try? JSONDecoder().decode(UserProfile.self, from: data) {
            userProfile = decoded
        }
        if let data = userDefaults.data(forKey: "todayWorkout"),
           let decoded = try? JSONDecoder().decode(TodayWorkout.self, from: data) {
            todayWorkout = decoded
        }
    }
    
    // MARK: - デフォルト種目の設定
    private func setupDefaultExercises() {
        if exercises.isEmpty {
            exercises = [
                // 胸
                Exercise(
                    name: "プッシュアップ",
                    category: .strength,
                    description: "胸、肩、上腕三頭筋を鍛える基本的な自重トレーニング",
                    muscleGroups: [.chest, .shoulders, .triceps],
                    difficulty: .beginner,
                    equipment: [.bodyweight],
                    instructions: [
                        "腕立て伏せの姿勢を取る",
                        "手は肩幅より少し広めに置く",
                        "体を一直線に保つ",
                        "胸を床に近づける",
                        "腕を伸ばして体を持ち上げる"
                    ]
                ),
                Exercise(
                    name: "ベンチプレス",
                    category: .strength,
                    description: "胸の筋肉を効果的に鍛える代表的な種目",
                    muscleGroups: [.chest, .shoulders, .triceps],
                    difficulty: .intermediate,
                    equipment: [.barbell, .bench],
                    instructions: [
                        "ベンチに仰向けになる",
                        "バーベルを肩幅より少し広めに握る",
                        "バーベルを胸の上に下ろす",
                        "胸を張ってバーベルを押し上げる"
                    ]
                ),
                
                // 背中
                Exercise(
                    name: "懸垂",
                    category: .strength,
                    description: "背中の筋肉を鍛える効果的な自重トレーニング",
                    muscleGroups: [.back, .biceps],
                    difficulty: .intermediate,
                    equipment: [.pullUpBar],
                    instructions: [
                        "懸垂バーにぶら下がる",
                        "手のひらを前に向けて握る",
                        "肩甲骨を寄せながら体を引き上げる",
                        "顎がバーを超えるまで上げる"
                    ]
                ),
                
                // 脚
                Exercise(
                    name: "スクワット",
                    category: .strength,
                    description: "下半身全体を鍛える基本的な種目",
                    muscleGroups: [.quadriceps, .glutes, .hamstrings],
                    difficulty: .beginner,
                    equipment: [.bodyweight],
                    instructions: [
                        "足を肩幅に開いて立つ",
                        "胸を張って背筋を伸ばす",
                        "お尻を後ろに突き出すように腰を下ろす",
                        "太ももが床と平行になるまで下ろす",
                        "元の姿勢に戻る"
                    ]
                ),
                
                // 腹筋
                Exercise(
                    name: "クランチ",
                    category: .strength,
                    description: "腹直筋を鍛える基本的な種目",
                    muscleGroups: [.abs],
                    difficulty: .beginner,
                    equipment: [.bodyweight],
                    instructions: [
                        "仰向けに寝て膝を曲げる",
                        "手を頭の後ろに置く",
                        "腹筋を使って上半身を起こす",
                        "肩甲骨が床から離れるまで上げる",
                        "ゆっくりと元の姿勢に戻る"
                    ]
                ),
                
                // 有酸素運動
                Exercise(
                    name: "ランニング",
                    category: .cardio,
                    description: "心肺機能を向上させる有酸素運動",
                    muscleGroups: [.fullBody],
                    difficulty: .beginner,
                    equipment: [.none],
                    instructions: [
                        "適切なランニングシューズを履く",
                        "正しい姿勢で走る",
                        "呼吸を整える",
                        "無理のないペースで走る"
                    ]
                ),
                
                // HIIT
                Exercise(
                    name: "バーピー",
                    category: .hiit,
                    description: "全身を使った高強度インターバルトレーニング",
                    muscleGroups: [.fullBody],
                    difficulty: .intermediate,
                    equipment: [.bodyweight],
                    instructions: [
                        "立った状態から始める",
                        "しゃがんで手を床につける",
                        "足を後ろに蹴って腕立て伏せの姿勢になる",
                        "腕立て伏せをする",
                        "足を元の位置に戻す",
                        "ジャンプして立ち上がる"
                    ]
                ),
                
                // 胸の追加種目
                Exercise(
                    name: "ディップス",
                    category: .strength,
                    description: "胸と上腕三頭筋を鍛える自重トレーニング",
                    muscleGroups: [.chest, .triceps, .shoulders],
                    difficulty: .intermediate,
                    equipment: [.dipBars],
                    instructions: [
                        "ディップバーに手を置く",
                        "体を支えて腕を伸ばす",
                        "肘を曲げて体を下ろす",
                        "胸を張って体を持ち上げる"
                    ]
                ),
                Exercise(
                    name: "インクラインプッシュアップ",
                    category: .strength,
                    description: "上胸を重点的に鍛えるプッシュアップ",
                    muscleGroups: [.chest, .shoulders, .triceps],
                    difficulty: .beginner,
                    equipment: [.bodyweight],
                    instructions: [
                        "台やベンチに手を置く",
                        "体を斜めに保つ",
                        "胸を台に近づける",
                        "腕を伸ばして体を持ち上げる"
                    ]
                ),
                
                // 背中の追加種目
                Exercise(
                    name: "ラットプルダウン",
                    category: .strength,
                    description: "背中の幅を広げる効果的な種目",
                    muscleGroups: [.back, .biceps],
                    difficulty: .beginner,
                    equipment: [.cableMachine],
                    instructions: [
                        "シートに座ってバーを握る",
                        "胸を張って背筋を伸ばす",
                        "肩甲骨を寄せながらバーを胸に引き寄せる",
                        "ゆっくりとバーを戻す"
                    ]
                ),
                Exercise(
                    name: "デッドリフト",
                    category: .strength,
                    description: "全身の筋力を鍛える代表的な種目",
                    muscleGroups: [.back, .glutes, .hamstrings, .quadriceps],
                    difficulty: .advanced,
                    equipment: [.barbell],
                    instructions: [
                        "バーベルを肩幅で握る",
                        "胸を張って背筋を伸ばす",
                        "お尻を後ろに突き出す",
                        "バーベルを太ももに沿って下ろす",
                        "全身の力でバーベルを持ち上げる"
                    ]
                ),
                
                // 肩の種目
                Exercise(
                    name: "ショルダープレス",
                    category: .strength,
                    description: "肩の筋肉を鍛える基本的な種目",
                    muscleGroups: [.shoulders, .triceps],
                    difficulty: .intermediate,
                    equipment: [.dumbbells],
                    instructions: [
                        "ダンベルを肩の高さに持つ",
                        "胸を張って背筋を伸ばす",
                        "ダンベルを頭上に押し上げる",
                        "ゆっくりと肩の高さまで下ろす"
                    ]
                ),
                Exercise(
                    name: "サイドレイズ",
                    category: .strength,
                    description: "肩の側面を鍛える種目",
                    muscleGroups: [.shoulders],
                    difficulty: .beginner,
                    equipment: [.dumbbells],
                    instructions: [
                        "ダンベルを体の横に持つ",
                        "肘を軽く曲げる",
                        "ダンベルを横に上げる",
                        "肩の高さまで上げてゆっくり下ろす"
                    ]
                ),
                
                // 腕の種目
                Exercise(
                    name: "アームカール",
                    category: .strength,
                    description: "上腕二頭筋を鍛える基本的な種目",
                    muscleGroups: [.biceps],
                    difficulty: .beginner,
                    equipment: [.dumbbells],
                    instructions: [
                        "ダンベルを体の横に持つ",
                        "肘を固定してダンベルを上げる",
                        "肩の高さまで上げる",
                        "ゆっくりと元の位置に戻す"
                    ]
                ),
                Exercise(
                    name: "トライセップスディップ",
                    category: .strength,
                    description: "上腕三頭筋を鍛える自重トレーニング",
                    muscleGroups: [.triceps, .chest],
                    difficulty: .intermediate,
                    equipment: [.bodyweight],
                    instructions: [
                        "ベンチに手を置いて体を支える",
                        "足を前に伸ばす",
                        "肘を曲げて体を下ろす",
                        "腕を伸ばして体を持ち上げる"
                    ]
                ),
                
                // 脚の追加種目
                Exercise(
                    name: "レッグプレス",
                    category: .strength,
                    description: "脚の筋肉を鍛えるマシントレーニング",
                    muscleGroups: [.quadriceps, .glutes, .hamstrings],
                    difficulty: .beginner,
                    equipment: [.legPressMachine],
                    instructions: [
                        "シートに座って足をプレートに置く",
                        "足を肩幅に開く",
                        "膝を曲げてプレートを下ろす",
                        "脚の力でプレートを押し上げる"
                    ]
                ),
                Exercise(
                    name: "レッグカール",
                    category: .strength,
                    description: "太もも裏の筋肉を鍛える種目",
                    muscleGroups: [.hamstrings],
                    difficulty: .beginner,
                    equipment: [.legCurlMachine],
                    instructions: [
                        "マシンに腹ばいになる",
                        "足首をパッドに固定する",
                        "膝を曲げてかかとをお尻に近づける",
                        "ゆっくりと足を伸ばす"
                    ]
                ),
                Exercise(
                    name: "カーフレイズ",
                    category: .strength,
                    description: "ふくらはぎの筋肉を鍛える種目",
                    muscleGroups: [.calves],
                    difficulty: .beginner,
                    equipment: [.bodyweight],
                    instructions: [
                        "つま先立ちになる",
                        "かかとを上げる",
                        "ふくらはぎを収縮させる",
                        "ゆっくりとかかとを下ろす"
                    ]
                ),
                
                // 腹筋の追加種目
                Exercise(
                    name: "プランク",
                    category: .strength,
                    description: "体幹を鍛える効果的な種目",
                    muscleGroups: [.abs, .back],
                    difficulty: .beginner,
                    equipment: [.bodyweight],
                    instructions: [
                        "腕立て伏せの姿勢を取る",
                        "肘を床につける",
                        "体を一直線に保つ",
                        "30秒〜1分間キープする"
                    ]
                ),
                Exercise(
                    name: "サイドプランク",
                    category: .strength,
                    description: "腹斜筋を鍛える種目",
                    muscleGroups: [.abs, .obliques],
                    difficulty: .intermediate,
                    equipment: [.bodyweight],
                    instructions: [
                        "横向きに寝る",
                        "肘で体を支える",
                        "体を一直線に保つ",
                        "30秒〜1分間キープする"
                    ]
                ),
                
                // 有酸素運動の追加
                Exercise(
                    name: "サイクリング",
                    category: .cardio,
                    description: "脚の筋肉を鍛えながら有酸素運動",
                    muscleGroups: [.quadriceps, .glutes, .calves],
                    difficulty: .beginner,
                    equipment: [.bicycle],
                    instructions: [
                        "適切な高さにサドルを調整する",
                        "正しい姿勢でペダルを漕ぐ",
                        "呼吸を整える",
                        "無理のないペースで継続する"
                    ]
                ),
                Exercise(
                    name: "水泳",
                    category: .cardio,
                    description: "全身を使った低負荷の有酸素運動",
                    muscleGroups: [.fullBody],
                    difficulty: .intermediate,
                    equipment: [.none],
                    instructions: [
                        "正しい泳法で泳ぐ",
                        "呼吸を整える",
                        "無理のないペースで継続する",
                        "定期的に休憩を取る"
                    ]
                ),
                
                // ストレッチ
                Exercise(
                    name: "ハムストリングスストレッチ",
                    category: .flexibility,
                    description: "太もも裏の筋肉を伸ばすストレッチ",
                    muscleGroups: [.hamstrings],
                    difficulty: .beginner,
                    equipment: [.none],
                    instructions: [
                        "座って足を伸ばす",
                        "つま先に向かって体を倒す",
                        "太もも裏を伸ばす",
                        "30秒間キープする"
                    ]
                ),
                Exercise(
                    name: "股関節ストレッチ",
                    category: .flexibility,
                    description: "股関節の柔軟性を向上させるストレッチ",
                    muscleGroups: [.hipFlexors],
                    difficulty: .beginner,
                    equipment: [.none],
                    instructions: [
                        "片膝を立てて座る",
                        "反対の足を後ろに伸ばす",
                        "股関節を伸ばす",
                        "30秒間キープする"
                    ]
                )
            ]
            saveData()
        }
    }
    
    // MARK: - 通知設定
    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if granted {
                self.scheduleDailyNotification()
            }
        }
    }
    
    private func scheduleDailyNotification() {
        let content = UNMutableNotificationContent()
        content.title = "筋トレの時間です！"
        content.body = "今日も頑張ってトレーニングしましょう！"
        content.sound = .default
        
        var dateComponents = DateComponents()
        dateComponents.hour = 18 // 18時
        dateComponents.minute = 0
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "dailyWorkout", content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request)
    }
    
    // MARK: - データ操作メソッド
    func addWorkoutRecord(_ record: WorkoutRecord) {
        workoutRecords.append(record)
        saveData()
    }
    
    func addWeightRecord(_ record: WeightRecord) {
        weightRecords.append(record)
        saveData()
    }
    
    func addMealRecord(_ record: MealRecord) {
        mealRecords.append(record)
        saveData()
    }
    
    func addHIITWorkout(_ workout: HIITWorkout) {
        hiitWorkouts.append(workout)
        saveData()
    }
    
    func addActivityRecord(_ record: ActivityRecord) {
        activityRecords.append(record)
        saveData()
    }
    
    func addGoal(_ goal: Goal) {
        goals.append(goal)
        saveData()
    }
    
    func updateUserProfile(_ profile: UserProfile) {
        userProfile = profile
        saveData()
    }
    
    // MARK: - 今日の筋トレ管理
    func setTodayWorkout(_ workout: TodayWorkout) {
        todayWorkout = workout
        saveData()
    }
    
    func completeTodayWorkout() {
        if var workout = todayWorkout {
            workout.isCompleted = true
            todayWorkout = workout
            saveData()
        }
    }
    
    func getLastWorkout() -> WorkoutRecord? {
        return workoutRecords.sorted { $0.date > $1.date }.first
    }
    
    func importFromLastWorkout() -> [ExerciseRecord]? {
        guard let lastWorkout = getLastWorkout() else { return nil }
        return lastWorkout.exercises
    }
    
    // MARK: - HealthKit関連
    private func setupHealthKit() {
        guard HKHealthStore.isHealthDataAvailable() else {
            print("HealthKit is not available on this device")
            return
        }
        
        let typesToRead: Set<HKObjectType> = [
            HKObjectType.quantityType(forIdentifier: .stepCount)!,
            HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!,
            HKObjectType.quantityType(forIdentifier: .distanceWalkingRunning)!
        ]
        
        healthStore.requestAuthorization(toShare: nil, read: typesToRead) { success, error in
            DispatchQueue.main.async {
                self.isHealthKitAuthorized = success
                if success {
                    self.fetchTodaySteps()
                }
            }
        }
    }
    
    func fetchTodaySteps() {
        guard isHealthKitAuthorized else { return }
        
        let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount)!
        let now = Date()
        let startOfDay = Calendar.current.startOfDay(for: now)
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: now, options: .strictStartDate)
        
        let query = HKStatisticsQuery(quantityType: stepType, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, result, error in
            DispatchQueue.main.async {
                if let sum = result?.sumQuantity() {
                    self.todaySteps = Int(sum.doubleValue(for: HKUnit.count()))
                }
            }
        }
        
        healthStore.execute(query)
    }
    
    func requestHealthKitPermission() {
        setupHealthKit()
    }
    
    // MARK: - 統計データ
    func getWorkoutCount(for date: Date) -> Int {
        let calendar = Calendar.current
        return workoutRecords.filter { calendar.isDate($0.date, inSameDayAs: date) }.count
    }
    
    func getTotalWorkoutTime(for date: Date) -> TimeInterval {
        let calendar = Calendar.current
        return workoutRecords
            .filter { calendar.isDate($0.date, inSameDayAs: date) }
            .reduce(0) { $0 + $1.duration }
    }
    
    func getCurrentWeight() -> Double? {
        return weightRecords.last?.weight
    }
    
    func getDailyCalories(for date: Date) -> Double {
        let calendar = Calendar.current
        return mealRecords
            .filter { calendar.isDate($0.date, inSameDayAs: date) }
            .reduce(0) { $0 + $1.totalCalories }
    }
    
    func getWeeklyWorkoutCount() -> Int {
        let calendar = Calendar.current
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return workoutRecords.filter { $0.date >= weekAgo }.count
    }
}
