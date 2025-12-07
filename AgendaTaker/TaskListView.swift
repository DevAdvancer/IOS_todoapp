//
//  TaskListView.swift
//  AgendaTaker
//
//  Created by Abhirup Kumar on 30/09/25.
//

import SwiftUI

struct TaskListView: View {
    let title: String
    @Binding var tasks: [Task]
    @EnvironmentObject var appState: AppState
    @State private var selectedTasks: Set<Task.ID> = []
    @State private var showingDeleteAlert = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Status bar
            if !tasks.isEmpty {
                HStack {
                    Text("\(tasks.filter { !$0.isCompleted }.count) pending")
                        .font(.caption)
                        .foregroundStyle(.orange)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.ultraThinMaterial, in: Capsule())
                    
                    Spacer()
                    
                    Text("\(tasks.filter { $0.isCompleted }.count) completed")
                        .font(.caption)
                        .foregroundStyle(.accent)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.ultraThinMaterial, in: Capsule())
                    
                    Text("\(tasks.count) total")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.ultraThinMaterial, in: Capsule())
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(.regularMaterial)
            }
            
            List($tasks, selection: $selectedTasks) { $task in
                TaskView(task: $task)
                    .tag(task.id)
                    .onTapGesture {
                        appState.selectedTask = task
                    }
                    .contextMenu {
                        Button("Edit Task", systemImage: "pencil") {
                            appState.editTask(task)
                        }
                        
                        Button("Mark as \(task.isCompleted ? "Incomplete" : "Complete")", 
                               systemImage: task.isCompleted ? "circle" : "checkmark.circle") {
                            task.isCompleted.toggle()
                        }
                        
                        Divider()
                        
                        Menu("Set Priority") {
                            ForEach(Task.Priority.allCases, id: \.self) { priority in
                                Button(priority.rawValue) {
                                    task.priority = priority
                                }
                            }
                        }
                        
                        Divider()
                        
                        Button("Delete Task", systemImage: "trash", role: .destructive) {
                            deleteTask(task)
                        }
                    }
            }
            .listStyle(.plain)
        }
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                // Edit selected task
                Button(action: {
                    // Task editing is now handled in the sidebar
                    if let firstId = selectedTasks.first {
                        if let task = tasks.first(where: { $0.id == firstId }) {
                            appState.editTask(task)
                        }
                    }
                }) {
                    Image(systemName: "pencil")
                }
                .disabled(selectedTasks.count != 1)
                .foregroundStyle(.accent)
                .help("Edit Selected Task")
                
                // Mark as complete
                Button(action: {
                    markSelectedAsComplete()
                }) {
                    Image(systemName: "checkmark.circle")
                }
                .disabled(selectedTasks.isEmpty)
                .foregroundStyle(.green)
                .help("Mark Complete (⌘D)")
                
                // Delete selected
                Button(action: {
                    showingDeleteAlert = true
                }) {
                    Image(systemName: "trash")
                }
                .disabled(selectedTasks.isEmpty)
                .foregroundStyle(.red)
                .help("Delete Selected (⌘⇧⌫)")
                
                Divider()
                
                // Add new task
                Button(action: {
                    addNewTask()
                }) {
                    Image(systemName: "plus.circle.fill")
                }
                .foregroundStyle(.accent)
                .help("Add New Task (⌘T)")
            }
        }
        .alert("Delete Tasks", isPresented: $showingDeleteAlert) {
            Button("Delete", role: .destructive) {
                deleteSelectedTasks()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Are you sure you want to delete \(selectedTasks.count) task(s)?")
        }
        .onChange(of: selectedTasks) { _, newSelection in
            if let firstSelected = newSelection.first,
               let selectedTask = tasks.first(where: { $0.id == firstSelected }) {
                appState.selectedTask = selectedTask
            }
        }
    }
    
    private func addNewTask() {
        let newTask = Task(title: "New Task")
        tasks.append(newTask)
        appState.editTask(newTask)
    }
    
    private func markSelectedAsComplete() {
        for taskId in selectedTasks {
            if let index = tasks.firstIndex(where: { $0.id == taskId }) {
                tasks[index].isCompleted = true
            }
        }
        selectedTasks.removeAll()
    }
    
    private func deleteSelectedTasks() {
        tasks.removeAll { selectedTasks.contains($0.id) }
        selectedTasks.removeAll()
        appState.selectedTask = nil
    }
    
    private func deleteTask(_ task: Task) {
        tasks.removeAll { $0.id == task.id }
        selectedTasks.remove(task.id)
        if appState.selectedTask?.id == task.id {
            appState.selectedTask = nil
        }
    }
}

// Helper function to create read-only task list
extension TaskListView {
    static func readOnly(title: String, tasks: [Task]) -> some View {
        TaskListView(title: title, tasks: .constant(tasks))
    }
}

#Preview {
    TaskListView(title: "All Tasks", tasks: .constant([]))
        .environmentObject(AppState())
}
