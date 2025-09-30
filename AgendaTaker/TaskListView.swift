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
    
    
    var body: some View {
        List($tasks) { $task in
            TaskView(task: $task)
        }
        
        .toolbar {
            Button {
                tasks.append(Task(title: "New Task"))
            } label: {
                Label("Add New Task", systemImage: "plus.circle")
            }

        }
    }
}


#Preview {
    TaskListView(
        title: "All", tasks: .constant(Task.exmaples())
    )
}
