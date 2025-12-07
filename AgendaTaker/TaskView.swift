//
//  TaskView.swift
//  AgendaTaker
//
//  Created by Abhirup Kumar on 30/09/25.
//

import SwiftUI

struct TaskView: View {
    @Binding var task: Task
    let isReadOnly: Bool
    
    init(task: Binding<Task>, isReadOnly: Bool = false) {
        self._task = task
        self.isReadOnly = isReadOnly
    }
    
    var body: some View {
        HStack(spacing: 12) {
            // Completion toggle
            Button(action: {
                if !isReadOnly {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        task.isCompleted.toggle()
                    }
                }
            }) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(task.isCompleted ? .accent : .secondary)
            }
            .buttonStyle(.plain)
            
            VStack(alignment: .leading, spacing: 4) {
                // Task title - editable
                if isReadOnly {
                    Text(task.title)
                        .font(.body)
                        .strikethrough(task.isCompleted)
                        .foregroundStyle(task.isCompleted ? .secondary : .primary)
                } else {
                    TextField("Task title", text: $task.title)
                        .textFieldStyle(.plain)
                        .font(.body)
                        .strikethrough(task.isCompleted)
                        .foregroundStyle(task.isCompleted ? .secondary : .primary)
                }
                
                // Task metadata
                HStack(spacing: 8) {
                    // Priority indicator
                    HStack(spacing: 2) {
                        Image(systemName: task.priority.systemImage)
                            .font(.caption2)
                        Text(task.priority.rawValue)
                            .font(.caption2)
                    }
                    .foregroundStyle(priorityColor(task.priority))
                    
                    // Due date indicator
                    if task.isDueToday {
                        HStack(spacing: 2) {
                            Image(systemName: "calendar.badge.exclamationmark")
                                .font(.caption2)
                            Text("Today")
                                .font(.caption2)
                        }
                        .foregroundStyle(.orange)
                    } else if task.isOverdue {
                        HStack(spacing: 2) {
                            Image(systemName: "exclamationmark.triangle")
                                .font(.caption2)
                            Text("Overdue")
                                .font(.caption2)
                        }
                        .foregroundStyle(.red)
                    } else if task.dueDate > Date() {
                        HStack(spacing: 2) {
                            Image(systemName: "calendar")
                                .font(.caption2)
                            Text(task.dueDate, style: .date)
                                .font(.caption2)
                        }
                        .foregroundStyle(.accent)
                    }
                    
                    // Details indicator
                    if let details = task.details, !details.isEmpty {
                        Image(systemName: "note.text")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 8)
        .background(
            Group {
                if !task.isCompleted {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(.ultraThinMaterial)
                } else {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(.clear)
                }
            }
        )
        .contentShape(Rectangle())
        .contextMenu {
            if !isReadOnly {
                Button("Edit Title", systemImage: "pencil") {
                    // TextField is always editable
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
            }
        }
        .animation(.easeInOut(duration: 0.2), value: task.isCompleted)
    }
    
    private func priorityColor(_ priority: Task.Priority) -> Color {
        return priority.color
    }
}

#Preview {
    VStack {
        TaskView(task: .constant(Task.example()))
        TaskView(task: .constant(Task(title: "Completed task", isCompleted: true)))
        TaskView(task: .constant(Task(title: "Overdue task", dueDate: Calendar.current.date(byAdding: .day, value: -1, to: Date())!)))
        TaskView(task: .constant(Task(title: "Read-only task")), isReadOnly: true)
    }
    .padding()
}
