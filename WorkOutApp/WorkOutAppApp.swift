//
//  WorkOutAppApp.swift
//  WorkOutApp
//
//  Created by Kosuke Shigematsu on 8/21/25.
//

import SwiftUI
import HealthKit

@main
struct WorkOutAppApp: App {
    @StateObject private var dataManager = WorkoutDataManager()
    @StateObject private var themeManager = ThemeManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(dataManager)
                .environmentObject(themeManager)
                .onAppear {
                    // アプリ起動時にHealthKitデータを取得
                    if dataManager.isHealthKitAuthorized {
                        dataManager.fetchTodayHealthData()
                    }
                }
        }
    }
}
