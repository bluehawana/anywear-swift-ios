//
//  MainTabView.swift
//  anywear
//

import SwiftUI
import struct anywear.VacationPlannerView
import class anywear.PhotoViewModel

struct MainTabView: View {
    @State private var selectedTab = 0

    // Shared view models
    @StateObject private var photoViewModel = PhotoViewModel()

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)

            TemplateGalleryView()
                .tabItem {
                    Label("Templates", systemImage: "rectangle.3.group.fill")
                }
                .tag(1)

            PromptListView()
                .tabItem {
                    Label("Prompts", systemImage: "text.alignleft")
                }
                .tag(2)

            CommunityHubView()
                .tabItem {
                    Label("Community", systemImage: "person.2.fill")
                }
                .tag(3)

            VacationPlannerView(photoViewModel: photoViewModel)
                .tabItem {
                    Label("Vacation", systemImage: "airplane")
                }
                .tag(4)

            HistoryView()
                .tabItem {
                    Label("History", systemImage: "clock.fill")
                }
                .tag(5)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(6)
        }
        .tint(Color("AccentColor"))
    }
}

#Preview {
    MainTabView()
}