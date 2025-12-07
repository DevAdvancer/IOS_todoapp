//
//  TaskDetailSidebarView.swift
//  AgendaTaker
//
//  Created by Abhirup Kumar on 30/09/25.
//

import SwiftUI

struct TaskDetailSidebarView: View {
    @EnvironmentObject var appState: AppState
    @State private var editedTitle: String = ""
    @State private var editedDetails: String = ""
    @State private var editedDueDate: Date = Date()
    @State private var editedPriority: Task.Priority = .normal
    @State private var editedIsCompleted: Bool = false
    @State private var hasUnsavedChanges: Bool = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            VStack(spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Edit Task")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        if hasUnsavedChanges {
                            Text("Unsaved changes")
                                .font(.caption)
                                .foregroundStyle(.orange)
                        } else {
                            Text("Ready")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    
                    Spacer()
                    
                    // Action buttons
                    HStack(spacing: 8) {
                        if hasUnsavedChanges {
                            Button("Cancel") {
                                loadTaskData()
                                hasUnsavedChanges = false
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                            
                            Button("Save") {
                                saveChanges()
                                hasUnsavedChanges = false
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.small)
                            .disabled(editedTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        }
                        
                        Button("Done") {
                            if hasUnsavedChanges {
                                saveChanges()
                            }
                            appState.stopEditingTask()
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.small)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                
                Divider()
            }
            .background(.regularMaterial)
            
            // Content
            ScrollView {
                VStack(spacing: 24) {
                    // Basic Information
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: "Basic Information", icon: "textformat")
                        
                        VStack(spacing: 12) {
                            CustomField(label: "Title", icon: "textformat") {
                                TextField("Task Title", text: $editedTitle)
                                    .textFieldStyle(.plain)
                                    .padding(8)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 6)
                                            .stroke(Color.gray.opacity(0.5), lineWidth: 1)
                                    )
                                    .onChange(of: editedTitle) { _, _ in
                                        checkForChanges()
                                    }
                            }
                            
                            CustomField(label: "Status", icon: editedIsCompleted ? "checkmark.circle.fill" : "circle") {
                                Toggle("Completed", isOn: $editedIsCompleted)
                                    .toggleStyle(SwitchToggleStyle())
                                    .onChange(of: editedIsCompleted) { _, _ in
                                        checkForChanges()
                                    }
                            }
                        }
                    }
                    
                    // Priority
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: "Priority", icon: "flag.fill")
                        
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                            ForEach(Task.Priority.allCases, id: \.self) { priority in
                                PriorityOptionView(
                                    priority: priority,
                                    isSelected: editedPriority == priority,
                                    action: {
                                        editedPriority = priority
                                        checkForChanges()
                                    }
                                )
                            }
                        }
                    }
                    
                    // Due Date & Time
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: "Due Date & Time", icon: "calendar")
                        
                        VStack(spacing: 12) {
                            DatePicker("Due Date",
                                     selection: $editedDueDate,
                                     displayedComponents: [.date, .hourAndMinute])
                            .datePickerStyle(.graphical)
                            .onChange(of: editedDueDate) { _, _ in
                                checkForChanges()
                            }
                            
                            // Quick date options
                            VStack(spacing: 8) {
                                Text("Quick Options")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                
                                HStack(spacing: 8) {
                                    QuickDateButton(title: "Today") {
                                        editedDueDate = Calendar.current.startOfDay(for: Date())
                                        checkForChanges()
                                    }
                                    
                                    QuickDateButton(title: "Tomorrow") {
                                        if let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Date()) {
                                            editedDueDate = Calendar.current.startOfDay(for: tomorrow)
                                            checkForChanges()
                                        }
                                    }
                                    
                                    QuickDateButton(title: "Next Week") {
                                        if let nextWeek = Calendar.current.date(byAdding: .weekOfYear, value: 1, to: Date()) {
                                            editedDueDate = Calendar.current.startOfDay(for: nextWeek)
                                            checkForChanges()
                                        }
                                    }
                                }
                            }
                        }
                    }
                    
                    // Details
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: "Details", icon: "note.text")
                        
                        TextEditor(text: $editedDetails)
                            .frame(minHeight: 100)
                            .scrollContentBackground(.hidden)
                            .padding(8)
                            .overlay(
                                RoundedRectangle(cornerRadius: 6)
                                    .stroke(Color.gray.opacity(0.5), lineWidth: 1)
                            )
                            .onChange(of: editedDetails) { _, _ in
                                checkForChanges()
                            }
                    }
                    
                    // Task Information
                    if let selectedTask = appState.selectedTask {
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader(title: "Information", icon: "info.circle")
                            
                            VStack(spacing: 8) {
                                InfoRow(label: "Created", value: selectedTask.createdDate.formatted(date: .abbreviated, time: .shortened), icon: "clock")
                                InfoRow(label: "Due", value: editedDueDate.formatted(date: .abbreviated, time: .shortened), icon: "calendar.badge.clock")
                                
                                if editedIsCompleted {
                                    InfoRow(label: "Status", value: "Completed", icon: "checkmark.circle.fill", valueColor: .green)
                                } else if selectedTask.isOverdue {
                                    InfoRow(label: "Status", value: "Overdue", icon: "exclamationmark.triangle.fill", valueColor: .red)
                                } else if selectedTask.isDueToday {
                                    InfoRow(label: "Status", value: "Due Today", icon: "calendar.badge.exclamationmark", valueColor: .orange)
                                } else {
                                    InfoRow(label: "Status", value: "Pending", icon: "clock", valueColor: .accent)
                                }
                            }
                        }
                    }
                }
                .padding(20)
            }
        }
        .onAppear {
            loadTaskData()
        }
        .onChange(of: appState.selectedTask?.id) { _, _ in
            loadTaskData()
            hasUnsavedChanges = false
        }
    }
    
    private func loadTaskData() {
        guard let selectedTask = appState.selectedTask else { return }
        editedTitle = selectedTask.title
        editedDetails = selectedTask.details ?? ""
        editedDueDate = selectedTask.dueDate
        editedPriority = selectedTask.priority
        editedIsCompleted = selectedTask.isCompleted
    }
    
    private func saveChanges() {
        guard let selectedTask = appState.selectedTask else { return }
        
        // Find the task in the main array and update it
        if let index = appState.allTasks.firstIndex(where: { $0.id == selectedTask.id }) {
            appState.allTasks[index].title = editedTitle.trimmingCharacters(in: .whitespacesAndNewlines)
            appState.allTasks[index].details = editedDetails.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : editedDetails.trimmingCharacters(in: .whitespacesAndNewlines)
            appState.allTasks[index].dueDate = editedDueDate
            appState.allTasks[index].priority = editedPriority
            appState.allTasks[index].isCompleted = editedIsCompleted
            
            // Update the selected task reference
            appState.selectedTask = appState.allTasks[index]
        }
    }
    
    private func checkForChanges() {
        guard let selectedTask = appState.selectedTask else { return }
        
        hasUnsavedChanges = editedTitle != selectedTask.title ||
                           editedDetails != (selectedTask.details ?? "") ||
                           editedDueDate != selectedTask.dueDate ||
                           editedPriority != selectedTask.priority ||
                           editedIsCompleted != selectedTask.isCompleted
    }
}

// MARK: - Helper Views

struct SectionHeader: View {
    let title: String
    let icon: String
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundStyle(.accent)
                .frame(width: 16)
            
            Text(title)
                .font(.headline)
                .fontWeight(.medium)
        }
    }
}

struct CustomField<Content: View>: View {
    let label: String
    let icon: String
    @ViewBuilder let content: Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .foregroundStyle(.accent)
                    .frame(width: 14)
                    .font(.caption)
                
                Text(label)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundStyle(.secondary)
            }
            
            content
        }
    }
}

struct PriorityOptionView: View {
    let priority: Task.Priority
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: priority.systemImage)
                    .font(.title2)
                    .foregroundStyle(isSelected ? .white : priority.color)
                
                Text(priority.rawValue)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundStyle(isSelected ? .white : .primary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(isSelected ? priority.color : Color.clear)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(priority.color, lineWidth: isSelected ? 0 : 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

struct InfoRow: View {
    let label: String
    let value: String
    let icon: String
    var valueColor: Color = .primary
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundStyle(.secondary)
                .frame(width: 16)
            
            Text(label)
                .font(.body)
            
            Spacer()
            
            Text(value)
                .font(.body)
                .foregroundStyle(valueColor)
        }
        .padding(.vertical, 2)
    }
}

struct QuickDateButton: View {
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(title) {
            action()
        }
        .buttonStyle(.bordered)
        .controlSize(.small)
        .font(.caption)
    }
}

#Preview {
    TaskDetailSidebarView()
        .environmentObject(AppState())
        .frame(width: 300)
}
