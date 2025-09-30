//
//  TaskView.swift
//  AgendaTaker
//
//  Created by Abhirup Kumar on 29/09/25.
//

import SwiftUI

struct StaticTaskListView: View {
    
    let title: String
    let tasks: [Task]
    var body: some View {
        List(tasks) { task in
            HStack {
                Image(systemName: task.isCompleted ? "inset.filled.circle": "circle")
                Text(task.title)
            }
        }
    }
}

#Preview {
    StaticTaskListView(title: "All", tasks: Task.exmaples())
}
