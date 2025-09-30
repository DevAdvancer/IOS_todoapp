//
//  ContentView.swift
//  AgendaTaker
//
//  Created by Abhirup Kumar on 29/09/25.
//

import SwiftUI

struct ContentView: View {
    
    @State private var selection = TaskSection.all
    @State private var allTasks = Task.exmaples()
    @State private var userCreateGroup: [TaskGroup] = TaskGroup.examples()
    
    var body: some View {
        
        NavigationSplitView {
            SideBarView(userCreateGroup: userCreateGroup, selection: $selection)
        } detail: {
            switch selection {
            case .all:
                TaskListView(title: "All", tasks: allTasks)
            case .done:
                TaskListView(title: "Done", tasks: allTasks.filter({ $0.isCompleted }))
            case .upcoming:
                TaskListView(title: "Done", tasks: allTasks.filter({ !$0.isCompleted }))
            case .list(let taskGroup):
                TaskListView(title: taskGroup.title, tasks: taskGroup.tasks)
            }
        }
    }
}

#Preview {
    ContentView()
}
