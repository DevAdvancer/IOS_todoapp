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
    @State private var searchTerm: String = ""
    
    var body: some View {
        
        NavigationSplitView {
            SideBarView(userCreateGroup: $userCreateGroup, selection: $selection)
                .searchable(text: $searchTerm)
        } detail: {
            
            if searchTerm.isEmpty{
                switch selection {
                case .all:
                    TaskListView(title: "All", tasks: $allTasks)
                case .done:
                    StaticTaskListView(title: "All", tasks: allTasks.filter({ $0.isCompleted }))
                case .upcoming:
                    StaticTaskListView(title: "All", tasks: allTasks.filter({ !$0.isCompleted }))
                case .list(let taskGroup):
                    StaticTaskListView(title: taskGroup.title, tasks: taskGroup.tasks)
                }
            } else {
                StaticTaskListView(title: "All", tasks: allTasks.filter({ $0.title.contains(searchTerm) }))
            }
        }
    }
}

#Preview {
    ContentView()
}
