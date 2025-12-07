//
//  ToDoAppSimple.swift
//  AgendaTaker
//
//  Created by Abhirup Kumar on 29/09/25.
//

import SwiftUI
import Combine

@main
struct AgendaTakerApp: App {
    @StateObject private var appState = AppState()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .focusedSceneValue(\.appState, appState)
        }
        .commands {
            CommandMenu("Task") {
                Button("Add New Task", systemImage: "plus.circle") {
                    appState.addNewTask()
                }
                .keyboardShortcut(KeyEquivalent("t"), modifiers: .command)
                
                Button("Edit Selected Task", systemImage: "pencil") {
                    appState.editSelectedTask()
                }
                .keyboardShortcut(KeyEquivalent("e"), modifiers: .command)
                
                Button("Complete Selected Task", systemImage: "checkmark.circle") {
                    appState.toggleSelectedTask()
                }
                .keyboardShortcut(KeyEquivalent("d"), modifiers: .command)
                
                Divider()
                
                Button("Delete Selected Task", systemImage: "trash") {
                    appState.deleteSelectedTask()
                }
                .keyboardShortcut(.delete, modifiers: [.command, .shift])
            }
            
            CommandGroup(after: .newItem) {
                Button("Add New Group", systemImage: "folder.badge.plus") {
                    appState.addNewGroup()
                }
                .keyboardShortcut(KeyEquivalent("g"), modifiers: .command)
                
                Button("Search Tasks", systemImage: "magnifyingglass") {
                    appState.focusSearch()
                }
                .keyboardShortcut(KeyEquivalent("f"), modifiers: .command)
            }
            
            CommandGroup(replacing: .sidebar) {
                Button("Show All Tasks", systemImage: "list.bullet") {
                    appState.selectSection(.all)
                }
                .keyboardShortcut(KeyEquivalent("1"), modifiers: .command)
                
                Button("Show Completed Tasks", systemImage: "checkmark.circle") {
                    appState.selectSection(.done)
                }
                .keyboardShortcut(KeyEquivalent("2"), modifiers: .command)
                
                Button("Show Upcoming Tasks", systemImage: "calendar") {
                    appState.selectSection(.upcoming)
                }
                .keyboardShortcut(KeyEquivalent("3"), modifiers: .command)
            }
        }
    }
}

// MARK: - App State Management
class AppState: ObservableObject {
    @Published var allTasks: [Task] = []
    @Published var userCreateGroup: [TaskGroup] = TaskGroup.predefinedGroups
    @Published var selection: TaskSection = .all
    @Published var searchTerm: String = ""
    @Published var selectedTask: Task?
    @Published var shouldFocusSearch: Bool = false
    @Published var shouldShowTaskEditor: Bool = false
    @Published var isEditingTask: Bool = false
    
    func addNewTask() {
        let newTask = Task(title: "New Task")
        allTasks.append(newTask)
        selectedTask = newTask
        isEditingTask = true
    }
    
    func editTask(_ task: Task) {
        selectedTask = task
        isEditingTask = true
    }
    
    func stopEditingTask() {
        isEditingTask = false
        selectedTask = nil
    }
    
    func addNewGroup() {
        let newGroup = TaskGroup(title: "New Group")
        userCreateGroup.append(newGroup)
        selection = .list(newGroup)
    }
    
    func editSelectedTask() {
        if let selectedTask = selectedTask {
            editTask(selectedTask)
        }
    }
    
    func toggleSelectedTask() {
        guard let selectedTask = selectedTask,
              let index = allTasks.firstIndex(where: { $0.id == selectedTask.id }) else { return }
        allTasks[index].isCompleted.toggle()
    }
    
    func deleteSelectedTask() {
        guard let selectedTask = selectedTask else { return }
        allTasks.removeAll { $0.id == selectedTask.id }
        self.selectedTask = nil
    }
    
    func selectSection(_ section: TaskSection) {
        selection = section
    }
    
    func focusSearch() {
        shouldFocusSearch = true
    }
}

// MARK: - Focused Values
struct AppStateFocusedValueKey: FocusedValueKey {
    typealias Value = AppState
}

extension FocusedValues {
    var appState: AppState? {
        get { self[AppStateFocusedValueKey.self] }
        set { self[AppStateFocusedValueKey.self] = newValue }
    }
}
