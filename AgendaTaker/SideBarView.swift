//
//  SideBarView.swift
//  AgendaTaker
//
//  Created by Abhirup Kumar on 29/09/25.
//

import SwiftUI

struct SideBarView: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        List(selection: $appState.selection) {
            Section("Favorites") {
                ForEach(TaskSection.allCases) { section in
                    Label(section.displayName, systemImage: section.iconName)
                        .tag(section)
                        .foregroundStyle(appState.selection == section ? .accent : .primary)
                }
            }
            
            Section("Your Groups") {
                ForEach($appState.userCreateGroup) { $group in
                    HStack {
                        Image(systemName: "folder")
                            .foregroundStyle(.accent)
                        TextField("Group Name", text: $group.title)
                            .textFieldStyle(.plain)
                            .onSubmit {
                                // Update the selection to refresh the view
                                if appState.selection == .list(group) {
                                    appState.selection = .list(group)
                                }
                            }
                    }
                    .tag(TaskSection.list(group))
                    .contextMenu {
                        Button("Rename Group", systemImage: "pencil") {
                            // TextField is already editable
                        }
                        
                        Button("Add Task to Group", systemImage: "plus") {
                            let newTask = Task(title: "New Task")
                            group.tasks.append(newTask)
                            appState.selection = .list(group)
                        }
                        
                        Divider()
                        
                        Button("Delete Group", systemImage: "trash", role: .destructive) {
                            if let index = appState.userCreateGroup.firstIndex(where: { $0.id == group.id }) {
                                appState.userCreateGroup.remove(at: index)
                                appState.selection = .all
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("AgendaTaker")
        .safeAreaInset(edge: .bottom) {
            Button(action: {
                appState.addNewGroup()
            }) {
                Label("Add Group", systemImage: "plus.circle.fill")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.borderless)
            .foregroundStyle(.accent)
            .keyboardShortcut(KeyEquivalent("g"), modifiers: .command)
            .padding()
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
            .padding()
        }
    }
}

#Preview {
    NavigationSplitView {
        SideBarView()
            .environmentObject(AppState())
    } detail: {
        Text("Detail View")
    }
}
