//
//  TaskGroup.swift
//  AgendaTaker
//
//  Created by Abhirup Kumar on 29/09/25.
//

import Foundation

struct TaskGroup: Identifiable, Hashable, Codable {
    var id = UUID()
    var title: String
    let creationDate: Date
    var tasks: [Task]
    var color: String
    var systemImage: String
    
    init(title: String, tasks: [Task] = [], color: String = "blue", systemImage: String = "folder") {
        self.title = title
        self.creationDate = Date()
        self.tasks = tasks
        self.color = color
        self.systemImage = systemImage
    }
    
    var completedTasksCount: Int {
        tasks.filter { $0.isCompleted }.count
    }
    
    var pendingTasksCount: Int {
        tasks.filter { !$0.isCompleted }.count
    }
    
    var overdueTasksCount: Int {
        tasks.filter { $0.isOverdue }.count
    }
    
    var completionPercentage: Double {
        guard !tasks.isEmpty else { return 0 }
        return Double(completedTasksCount) / Double(tasks.count)
    }
    
    static let predefinedGroups: [TaskGroup] = [
        TaskGroup(title: "Work", color: "blue", systemImage: "briefcase"),
        TaskGroup(title: "Personal", color: "purple", systemImage: "person.circle"),
        TaskGroup(title: "Learning", color: "green", systemImage: "book"),
        TaskGroup(title: "Health", color: "red", systemImage: "heart"),
        TaskGroup(title: "Finance", color: "yellow", systemImage: "dollarsign.circle"),
        TaskGroup(title: "Shopping", color: "orange", systemImage: "cart"),
        TaskGroup(title: "Travel", color: "cyan", systemImage: "airplane"),
        TaskGroup(title: "Home", color: "brown", systemImage: "house")
    ]
}

// MARK: - TaskGroup Extensions
extension Array where Element == TaskGroup {
    func sortedByRecentActivity() -> [TaskGroup] {
        self.sorted { lhs, rhs in
            let lhsLatestDate = lhs.tasks.map(\.createdDate).max() ?? lhs.creationDate
            let rhsLatestDate = rhs.tasks.map(\.createdDate).max() ?? rhs.creationDate
            return lhsLatestDate > rhsLatestDate
        }
    }
    
    func sortedByCompletion() -> [TaskGroup] {
        self.sorted { lhs, rhs in
            lhs.completionPercentage < rhs.completionPercentage
        }
    }
}

