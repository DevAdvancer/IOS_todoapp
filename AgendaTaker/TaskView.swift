//
//  TaskView.swift
//  AgendaTaker
//
//  Created by Abhirup Kumar on 30/09/25.
//

import SwiftUI

struct TaskView: View {
    
    @Binding var task: Task
    
    var body: some View {
        HStack {
            Image(systemName: task.isCompleted ? "inset.filled.circle": "circle")
                .onTapGesture {
                    task.isCompleted.toggle()
                }
            TextField("New Task", text: $task.title)
                .textFieldStyle(.plain)
                .keyboardShortcut(KeyEquivalent("T"), modifiers: .command)
        }
    }
}


#Preview {
    TaskView(task: .constant(Task.example()))
        .padding()
}
