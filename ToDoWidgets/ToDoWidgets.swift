//
//  ToDoWidgets.swift
//  ToDoWidgets
//
//  Created by Abhirup Kumar on 30/09/25.
//

import WidgetKit
import SwiftUI

struct ToDoWidget: Widget {
    let kind: String = "ToDoWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: ToDoTimelineProvider()) { entry in
            ToDoWidgetEntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("ToDo Tasks")
        .description("View your upcoming tasks at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

struct ToDoWidgetEntryView: View {
    var entry: ToDoTimelineEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.blue)
                Text("ToDo")
                    .font(.headline)
                    .fontWeight(.bold)
                Spacer()
            }
            
            if entry.tasks.isEmpty {
                VStack {
                    Image(systemName: "checkmark.circle")
                        .font(.largeTitle)
                        .foregroundColor(.green)
                    Text("All tasks completed!")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(entry.tasks.prefix(5), id: \.id) { task in
                        HStack(spacing: 6) {
                            Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                                .font(.caption)
                                .foregroundColor(task.isCompleted ? .green : .gray)
                            
                            Text(task.title)
                                .font(.caption)
                                .lineLimit(1)
                                .strikethrough(task.isCompleted)
                                .foregroundColor(task.isCompleted ? .secondary : .primary)
                            
                            Spacer()
                            
                            if task.isOverdue && !task.isCompleted {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .font(.caption2)
                                    .foregroundColor(.red)
                            } else if task.isDueToday && !task.isCompleted {
                                Image(systemName: "calendar")
                                    .font(.caption2)
                                    .foregroundColor(.orange)
                            }
                        }
                    }
                }
                
                if entry.tasks.count > 5 {
                    Text("and \(entry.tasks.count - 5) more...")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
    }
}

struct ToDoTimelineEntry: TimelineEntry {
    let date: Date
    let tasks: [WidgetTask]
}

struct WidgetTask: Identifiable, Codable {
    let id: UUID
    let title: String
    let isCompleted: Bool
    let dueDate: Date
    let priority: TaskPriority
    
    var isOverdue: Bool {
        !isCompleted && dueDate < Date()
    }
    
    var isDueToday: Bool {
        Calendar.current.isDate(dueDate, inSameDayAs: Date())
    }
    
    enum TaskPriority: String, Codable, CaseIterable {
        case low = "Low"
        case normal = "Normal"
        case high = "High"
        case urgent = "Urgent"
    }
}

struct ToDoTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> ToDoTimelineEntry {
        ToDoTimelineEntry(date: Date(), tasks: sampleTasks())
    }

    func getSnapshot(in context: Context, completion: @escaping (ToDoTimelineEntry) -> ()) {
        let entry = ToDoTimelineEntry(date: Date(), tasks: loadTasks())
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ToDoTimelineEntry>) -> ()) {
        let tasks = loadTasks()
        let currentDate = Date()
        let entry = ToDoTimelineEntry(date: currentDate, tasks: tasks)
        
        // Update every hour
        let nextUpdate = Calendar.current.date(byAdding: .hour, value: 1, to: currentDate)!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        
        completion(timeline)
    }
    
    private func loadTasks() -> [WidgetTask] {
        // In a real app, this would load from UserDefaults or a shared container
        // For now, return empty array since we want fresh start
        return []
    }
    
    private func sampleTasks() -> [WidgetTask] {
        return [
            WidgetTask(id: UUID(), title: "Sample Task", isCompleted: false, dueDate: Date(), priority: .normal)
        ]
    }
}

@main
struct ToDoWidgetsBundle: WidgetBundle {
    var body: some Widget {
        ToDoWidget()
    }
}

#Preview(as: .systemSmall) {
    ToDoWidget()
} timeline: {
    ToDoTimelineEntry(date: .now, tasks: [
        WidgetTask(id: UUID(), title: "Complete project", isCompleted: false, dueDate: Date(), priority: .high),
        WidgetTask(id: UUID(), title: "Review code", isCompleted: true, dueDate: Date(), priority: .normal),
        WidgetTask(id: UUID(), title: "Update documentation", isCompleted: false, dueDate: Calendar.current.date(byAdding: .day, value: -1, to: Date())!, priority: .urgent)
    ])
}