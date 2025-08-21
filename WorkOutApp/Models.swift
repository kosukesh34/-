//
//  Models.swift
//  WorkOutApp
//
//  Created by Kosuke Shigematsu on 8/21/25.
//

import Foundation
import SwiftUI

// MARK: - 筋トレ記録モデル
struct WorkoutRecord: Identifiable, Codable {
    let id = UUID()
    var date: Date
    var exercises: [ExerciseRecord]
    var duration: TimeInterval
    var notes: String?
    
    init(date: Date = Date(), exercises: [ExerciseRecord] = [], duration: TimeInterval = 0, notes: String? = nil) {
        self.date = date
        self.exercises = exercises
        self.duration = duration
        self.notes = notes
    }
}

// MARK: - 今日の筋トレモデル
struct TodayWorkout: Identifiable, Codable {
    let id = UUID()
    var date: Date
    var exercises: [ExerciseRecord]
    var duration: TimeInterval
    var notes: String?
    var isCompleted: Bool
    
    init(date: Date = Date(), exercises: [ExerciseRecord] = [], duration: TimeInterval = 0, notes: String? = nil, isCompleted: Bool = false) {
        self.date = date
        self.exercises = exercises
        self.duration = duration
        self.notes = notes
        self.isCompleted = isCompleted
    }
}

struct ExerciseRecord: Identifiable, Codable {
    let id = UUID()
    var exercise: Exercise
    var sets: [SetRecord]
    
    init(exercise: Exercise, sets: [SetRecord] = []) {
        self.exercise = exercise
        self.sets = sets
    }
}

struct SetRecord: Identifiable, Codable {
    let id = UUID()
    var weight: Double?
    var reps: Int
    var duration: TimeInterval?
    var distance: Double?
    
    init(weight: Double? = nil, reps: Int = 0, duration: TimeInterval? = nil, distance: Double? = nil) {
        self.weight = weight
        self.reps = reps
        self.duration = duration
        self.distance = distance
    }
}

// MARK: - 筋トレ種目モデル
struct Exercise: Identifiable, Codable {
    let id = UUID()
    var name: String
    var category: ExerciseCategory
    var description: String
    var muscleGroups: [MuscleGroup]
    var difficulty: Difficulty
    var equipment: [Equipment]
    var videoURL: String?
    var instructions: [String]
    
    init(name: String, category: ExerciseCategory, description: String = "", muscleGroups: [MuscleGroup] = [], difficulty: Difficulty = .beginner, equipment: [Equipment] = [], videoURL: String? = nil, instructions: [String] = []) {
        self.name = name
        self.category = category
        self.description = description
        self.muscleGroups = muscleGroups
        self.difficulty = difficulty
        self.equipment = equipment
        self.videoURL = videoURL
        self.instructions = instructions
    }
}

enum ExerciseCategory: String, CaseIterable, Codable {
    case strength = "筋力トレーニング"
    case cardio = "有酸素運動"
    case flexibility = "ストレッチ"
    case hiit = "HIIT"
    case yoga = "ヨガ"
    case pilates = "ピラティス"
    
    var icon: String {
        switch self {
        case .strength: return "dumbbell.fill"
        case .cardio: return "heart.fill"
        case .flexibility: return "figure.flexibility"
        case .hiit: return "timer"
        case .yoga: return "figure.mind.and.body"
        case .pilates: return "figure.core.training"
        }
    }
}

enum MuscleGroup: String, CaseIterable, Codable {
    case chest = "胸"
    case back = "背中"
    case shoulders = "肩"
    case biceps = "上腕二頭筋"
    case triceps = "上腕三頭筋"
    case forearms = "前腕"
    case abs = "腹筋"
    case obliques = "腹斜筋"
    case lowerBack = "腰"
    case glutes = "お尻"
    case quadriceps = "大腿四頭筋"
    case hamstrings = "ハムストリングス"
    case calves = "ふくらはぎ"
    case hipFlexors = "股関節屈筋"
    case fullBody = "全身"
}

enum Difficulty: String, CaseIterable, Codable {
    case beginner = "初級"
    case intermediate = "中級"
    case advanced = "上級"
    
    var color: Color {
        switch self {
        case .beginner: return .green
        case .intermediate: return .orange
        case .advanced: return .red
        }
    }
}

enum Equipment: String, CaseIterable, Codable {
    case none = "なし"
    case dumbbells = "ダンベル"
    case barbell = "バーベル"
    case resistanceBands = "レジスタンスバンド"
    case kettlebell = "ケトルベル"
    case pullUpBar = "懸垂バー"
    case bench = "ベンチ"
    case machine = "マシン"
    case bodyweight = "自重"
    case dipBars = "ディップバー"
    case cableMachine = "ケーブルマシン"
    case legPressMachine = "レッグプレスマシン"
    case legCurlMachine = "レッグカールマシン"
    case bicycle = "自転車"
}

// MARK: - 体重管理モデル
struct WeightRecord: Identifiable, Codable {
    let id = UUID()
    var date: Date
    var weight: Double
    var bodyFatPercentage: Double?
    var muscleMass: Double?
    var notes: String?
    
    init(date: Date = Date(), weight: Double, bodyFatPercentage: Double? = nil, muscleMass: Double? = nil, notes: String? = nil) {
        self.date = date
        self.weight = weight
        self.bodyFatPercentage = bodyFatPercentage
        self.muscleMass = muscleMass
        self.notes = notes
    }
}

// MARK: - 食事管理モデル
struct MealRecord: Identifiable, Codable {
    let id = UUID()
    var date: Date
    var mealType: MealType
    var foods: [FoodItem]
    var totalCalories: Double
    var totalProtein: Double
    var totalCarbs: Double
    var totalFat: Double
    var notes: String?
    
    init(date: Date = Date(), mealType: MealType, foods: [FoodItem] = [], notes: String? = nil) {
        self.date = date
        self.mealType = mealType
        self.foods = foods
        self.totalCalories = foods.reduce(0) { $0 + $1.calories }
        self.totalProtein = foods.reduce(0) { $0 + $1.protein }
        self.totalCarbs = foods.reduce(0) { $0 + $1.carbs }
        self.totalFat = foods.reduce(0) { $0 + $1.fat }
        self.notes = notes
    }
}

enum MealType: String, CaseIterable, Codable {
    case breakfast = "朝食"
    case lunch = "昼食"
    case dinner = "夕食"
    case snack = "間食"
    
    var icon: String {
        switch self {
        case .breakfast: return "sunrise.fill"
        case .lunch: return "sun.max.fill"
        case .dinner: return "moon.fill"
        case .snack: return "leaf.fill"
        }
    }
}

struct FoodItem: Identifiable, Codable {
    let id = UUID()
    var name: String
    var calories: Double
    var protein: Double
    var carbs: Double
    var fat: Double
    var fiber: Double?
    var sugar: Double?
    var sodium: Double?
    var quantity: Double
    var unit: String
    
    init(name: String, calories: Double, protein: Double, carbs: Double, fat: Double, fiber: Double? = nil, sugar: Double? = nil, sodium: Double? = nil, quantity: Double = 1.0, unit: String = "g") {
        self.name = name
        self.calories = calories
        self.protein = protein
        self.carbs = carbs
        self.fat = fat
        self.fiber = fiber
        self.sugar = sugar
        self.sodium = sodium
        self.quantity = quantity
        self.unit = unit
    }
}

// MARK: - HIITモデル
struct HIITWorkout: Identifiable, Codable {
    let id = UUID()
    var name: String
    var workInterval: TimeInterval
    var restInterval: TimeInterval
    var rounds: Int
    var exercises: [HIITExercise]
    var totalDuration: TimeInterval
    
    init(name: String, workInterval: TimeInterval, restInterval: TimeInterval, rounds: Int, exercises: [HIITExercise] = []) {
        self.name = name
        self.workInterval = workInterval
        self.restInterval = restInterval
        self.rounds = rounds
        self.exercises = exercises
        self.totalDuration = TimeInterval(rounds) * (workInterval + restInterval) * TimeInterval(exercises.count)
    }
}

struct HIITExercise: Identifiable, Codable {
    let id = UUID()
    var exercise: Exercise
    var workTime: TimeInterval
    var restTime: TimeInterval
    
    init(exercise: Exercise, workTime: TimeInterval, restTime: TimeInterval) {
        self.exercise = exercise
        self.workTime = workTime
        self.restTime = restTime
    }
}

// MARK: - ユーザープロフィールモデル
struct UserProfile: Identifiable, Codable {
    let id = UUID()
    var name: String
    var age: Int
    var gender: Gender
    var height: Double // cm
    var weight: Double // kg
    var activityLevel: ActivityLevel
    var userType: UserType
    var targetWeight: Double?
    var dailyStepGoal: Int
    var weeklyWorkoutGoal: Int
    
    init(name: String = "", age: Int = 25, gender: Gender = .male, height: Double = 170.0, weight: Double = 70.0, activityLevel: ActivityLevel = .moderate, userType: UserType = .light, targetWeight: Double? = nil, dailyStepGoal: Int = 8000, weeklyWorkoutGoal: Int = 3) {
        self.name = name
        self.age = age
        self.gender = gender
        self.height = height
        self.weight = weight
        self.activityLevel = activityLevel
        self.userType = userType
        self.targetWeight = targetWeight
        self.dailyStepGoal = dailyStepGoal
        self.weeklyWorkoutGoal = weeklyWorkoutGoal
    }
    
    // BMI計算
    var bmi: Double {
        let heightInMeters = height / 100
        return weight / (heightInMeters * heightInMeters)
    }
    
    // 基礎代謝率（BMR）計算
    var bmr: Double {
        if gender == .male {
            return 88.362 + (13.397 * weight) + (4.799 * height) - (5.677 * Double(age))
        } else {
            return 447.593 + (9.247 * weight) + (3.098 * height) - (4.330 * Double(age))
        }
    }
    
    // 1日の消費カロリー
    var dailyCalorieNeeds: Double {
        return bmr * activityLevel.multiplier
    }
}

enum Gender: String, CaseIterable, Codable {
    case male = "男性"
    case female = "女性"
    case other = "その他"
}

enum ActivityLevel: String, CaseIterable, Codable {
    case sedentary = "座りがち"
    case light = "軽い運動"
    case moderate = "中程度の運動"
    case active = "活発な運動"
    case veryActive = "非常に活発"
    
    var multiplier: Double {
        switch self {
        case .sedentary: return 1.2
        case .light: return 1.375
        case .moderate: return 1.55
        case .active: return 1.725
        case .veryActive: return 1.9
        }
    }
    
    var description: String {
        switch self {
        case .sedentary: return "デスクワーク中心、運動はほとんどしない"
        case .light: return "週1-3回の軽い運動"
        case .moderate: return "週3-5回の中程度の運動"
        case .active: return "週6-7回の活発な運動"
        case .veryActive: return "毎日激しい運動、肉体労働"
        }
    }
}

enum UserType: String, CaseIterable, Codable {
    case light = "ライトユーザー"
    case heavy = "ヘビーユーザー"
    
    var description: String {
        switch self {
        case .light: return "筋トレ記録を中心に、シンプルな管理"
        case .heavy: return "全ての機能を活用した詳細な管理"
        }
    }
}

// MARK: - 歩数・運動時間モデル
struct ActivityRecord: Identifiable, Codable {
    let id = UUID()
    var date: Date
    var steps: Int
    var distance: Double
    var activeMinutes: Int
    var caloriesBurned: Double
    var workoutMinutes: Int
    
    init(date: Date = Date(), steps: Int = 0, distance: Double = 0, activeMinutes: Int = 0, caloriesBurned: Double = 0, workoutMinutes: Int = 0) {
        self.date = date
        self.steps = steps
        self.distance = distance
        self.activeMinutes = activeMinutes
        self.caloriesBurned = caloriesBurned
        self.workoutMinutes = workoutMinutes
    }
}

// MARK: - 目標設定モデル
struct Goal: Identifiable, Codable {
    let id = UUID()
    var title: String
    var type: GoalType
    var targetValue: Double
    var currentValue: Double
    var deadline: Date?
    var isCompleted: Bool
    var notes: String?
    
    init(title: String, type: GoalType, targetValue: Double, currentValue: Double = 0, deadline: Date? = nil, notes: String? = nil) {
        self.title = title
        self.type = type
        self.targetValue = targetValue
        self.currentValue = currentValue
        self.deadline = deadline
        self.isCompleted = false
        self.notes = notes
    }
}

enum GoalType: String, CaseIterable, Codable {
    case weight = "体重"
    case bodyFat = "体脂肪率"
    case muscleMass = "筋肉量"
    case workoutFrequency = "筋トレ頻度"
    case steps = "歩数"
    case calories = "カロリー"
    case strength = "筋力"
    
    var icon: String {
        switch self {
        case .weight: return "scalemass.fill"
        case .bodyFat: return "percent"
        case .muscleMass: return "figure.strengthtraining.traditional"
        case .workoutFrequency: return "calendar.badge.clock"
        case .steps: return "figure.walk"
        case .calories: return "flame.fill"
        case .strength: return "dumbbell.fill"
        }
    }
}
