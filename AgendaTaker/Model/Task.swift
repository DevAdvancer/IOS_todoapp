//
//  Task.swift
//  AgendaTaker
//
//  Created by Abhirup Kumar on 29/09/25.
//

import Foundation
import SwiftUI

struct Task: Identifiable, Hashable, Codable {
    var id = UUID()
    var title: String
    var isCompleted: Bool
    var dueDate: Date
    var details: String?
    var priority: Priority
    var createdDate: Date
    
    enum Priority: String, CaseIterable, Codable {
        case low = "Low"
        case normal = "Normal"
        case high = "High"
        case urgent = "Urgent"
        
        var color: Color {
            switch self {
            case .low: return .green
            case .normal: return .blue
            case .high: return .orange
            case .urgent: return .red
            }
        }
        
        var systemImage: String {
            switch self {
            case .low: return "arrow.down.circle"
            case .normal: return "minus.circle"
            case .high: return "arrow.up.circle"
            case .urgent: return "exclamationmark.circle"
            }
        }
    }
    
    init(title: String, isCompleted: Bool = false, dueDate: Date = Date(), details: String? = nil, priority: Priority = .normal) {
        self.title = title
        self.isCompleted = isCompleted
        self.dueDate = dueDate
        self.details = details
        self.priority = priority
        self.createdDate = Date()
    }
    
    var isOverdue: Bool {
        !isCompleted && dueDate < Date()
    }
    
    var isDueToday: Bool {
        Calendar.current.isDate(dueDate, inSameDayAs: Date())
    }
}

// MARK: - Task Extensions for Filtering and Sorting
extension Array where Element == Task {
    func sortedByPriority() -> [Task] {
        self.sorted { lhs, rhs in
            if lhs.isCompleted != rhs.isCompleted {
                return !lhs.isCompleted // Incomplete tasks first
            }
            
            let priorityOrder: [Task.Priority] = [.urgent, .high, .normal, .low]
            let lhsIndex = priorityOrder.firstIndex(of: lhs.priority) ?? priorityOrder.count
            let rhsIndex = priorityOrder.firstIndex(of: rhs.priority) ?? priorityOrder.count
            
            return lhsIndex < rhsIndex
        }
    }
    
    func sortedByDueDate() -> [Task] {
        self.sorted { lhs, rhs in
            if lhs.isCompleted != rhs.isCompleted {
                return !lhs.isCompleted
            }
            return lhs.dueDate < rhs.dueDate
        }
    }
    
    var overdueTasks: [Task] {
        self.filter { $0.isOverdue }
    }
    
    var todayTasks: [Task] {
        self.filter { $0.isDueToday }
    }
    
    var upcomingTasks: [Task] {
        self.filter { !$0.isCompleted && $0.dueDate > Date() }
    }
    
    var completedTasks: [Task] {
        self.filter { $0.isCompleted }
    }
}

// MARK: - Task Examples (to be removed for fresh start)
extension Task {
    static func example() -> Task {
        Task(title: "Sample Task", priority: .normal)
    }
    
    static func exmaples() -> [Task] {
        []
    }
}
