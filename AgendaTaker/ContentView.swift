//
//  ContentView.swift
//  AgendaTaker
//
//  Created by Abhirup Kumar on 29/09/25.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @FocusState private var isSearchFocused: Bool
    
    var body: some View {
        if appState.isEditingTask {
            // Three-column layout when editing
            NavigationSplitView {
                SideBarView()
                    .searchable(text: $appState.searchTerm, prompt: "Search tasks...")
                    .focused($isSearchFocused)
                    .onChange(of: appState.shouldFocusSearch) { _, shouldFocus in
                        if shouldFocus {
                            isSearchFocused = true
                            appState.shouldFocusSearch = false
                        }
                    }
            } content: {
                mainContentView()
            } detail: {
                TaskDetailSidebarView()
                    .background(.ultraThinMaterial)
            }
            .accentColor(.blue)
        } else {
            // Two-column layout when not editing
            NavigationSplitView {
                SideBarView()
                    .searchable(text: $appState.searchTerm, prompt: "Search tasks...")
                    .focused($isSearchFocused)
                    .onChange(of: appState.shouldFocusSearch) { _, shouldFocus in
                        if shouldFocus {
                            isSearchFocused = true
                            appState.shouldFocusSearch = false
                        }
                    }
            } detail: {
                mainContentView()
            }
            .accentColor(.blue)
        }
    }
    
    @ViewBuilder
    private func mainContentView() -> some View {
        Group {
            if appState.searchTerm.isEmpty {
                switch appState.selection {
                case .all:
                    TaskListView(title: "All", tasks: $appState.allTasks)
                case .done:
                    TaskListView.readOnly(title: "Completed", tasks: appState.allTasks.filter { $0.isCompleted })
                case .upcoming:
                    TaskListView.readOnly(title: "Upcoming", tasks: appState.allTasks.filter { !$0.isCompleted })
                case .list(let taskGroup):
                    if let groupIndex = appState.userCreateGroup.firstIndex(where: { $0.id == taskGroup.id }) {
                        TaskListView(title: taskGroup.title, tasks: $appState.userCreateGroup[groupIndex].tasks)
                    } else {
                        TaskListView.readOnly(title: taskGroup.title, tasks: taskGroup.tasks)
                    }
                }
            } else {
                TaskListView.readOnly(title: "Search Results", tasks: appState.allTasks.filter { $0.title.localizedCaseInsensitiveContains(appState.searchTerm) })
            }
        }
        .navigationTitle(appState.selection.displayName)
        .background(.ultraThinMaterial)
    }
}

#Preview {
    ContentView()
        .environmentObject(AppState())
}