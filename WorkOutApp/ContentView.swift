//
//  ContentView.swift
//  WorkOutApp
//
//  Created by Kosuke Shigematsu on 8/21/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var themeManager = ThemeManager()
    @State private var selectedTab = 0
    
    var body: some View {
        ZStack {
            Color.backgroundPrimary
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Main Content
                Group {
                    switch selectedTab {
                    case 0:
                        CalendarView()
                    case 1:
                        WorkoutView()
                    case 2:
                        ActivityView()
                    case 3:
                        NutritionView()
                    case 4:
                        HIITView()
                    case 5:
                        ProgressView()
                    default:
                        CalendarView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                
                // Custom Tab Bar
                CustomTabBar(selectedTab: $selectedTab)
            }
        }
        .environmentObject(themeManager)
        .preferredColorScheme(themeManager.isDarkMode ? .dark : .light)
    }
}

struct CustomTabBar: View {
    @Binding var selectedTab: Int
    
    private let tabs = [
        TabItem(icon: "calendar", title: "カレンダー", color: .primaryBlue),
        TabItem(icon: "dumbbell.fill", title: "筋トレ", color: .primaryOrange),
        TabItem(icon: "figure.walk", title: "アクティビティ", color: .primaryGreen),
        TabItem(icon: "fork.knife", title: "食事管理", color: .primaryPurple),
        TabItem(icon: "timer", title: "HIIT", color: .primaryRed),
        TabItem(icon: "chart.line.uptrend.xyaxis", title: "進捗", color: .primaryBlue)
    ]
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(tabs.enumerated()), id: \.offset) { index, tab in
                Button {
                    withAnimation(AppAnimation.spring) {
                        selectedTab = index
                    }
                } label: {
                    VStack(spacing: AppSpacing.xs) {
                        ZStack {
                            if selectedTab == index {
                                Circle()
                                    .fill(tab.color.opacity(0.15))
                                    .frame(width: 40, height: 40)
                                    .transition(.scale.combined(with: .opacity))
                            }
                            
                            Image(systemName: tab.icon)
                                .font(.system(size: 20, weight: .medium))
                                .foregroundColor(selectedTab == index ? tab.color : .textTertiary)
                                .scaleEffect(selectedTab == index ? 1.1 : 1.0)
                        }
                        
                        Text(tab.title)
                            .font(AppFont.captionSmall)
                            .foregroundColor(selectedTab == index ? tab.color : .textTertiary)
                            .fontWeight(selectedTab == index ? .semibold : .regular)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AppSpacing.sm)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.top, AppSpacing.sm)
        .padding(.bottom, AppSpacing.md)
        .background(
            Rectangle()
                .fill(Color.backgroundCard)
                .shadow(color: .shadowMedium, radius: 8, x: 0, y: -2)
        )
    }
}

struct TabItem {
    let icon: String
    let title: String
    let color: Color
}

#Preview {
    ContentView()
}
