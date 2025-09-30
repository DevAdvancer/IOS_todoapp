//
//  SideBarView.swift
//  AgendaTaker
//
//  Created by Abhirup Kumar on 29/09/25.
//

import SwiftUI

struct SideBarView: View {
    @Binding var userCreateGroup: [TaskGroup]
    @Binding var selection: TaskSection
    
    var body: some View {
        List(selection: $selection) {
            Section("Favourites") {
                ForEach(TaskSection.allCases) { section in
                    Label(section.displayName, systemImage: section.iconName)
                        .tag(section)
                }
            }
            Section("Your Groups") {
                ForEach($userCreateGroup) { $group in
                    
                    HStack {
                        Image(systemName: "folder")
                        TextField("New Group", text: $group.title)
                    }
                    .tag(TaskSection.list(group))
                    .contextMenu {
                        Button("Delete", role: .destructive){
                            if let index = userCreateGroup.firstIndex(where: { $0.id == group.id }) {
                                userCreateGroup.remove(at: index)
                            }
                                
                        }
                    }
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            Button(action: {
                let newGroup = TaskGroup(title: "New Group")
                userCreateGroup.append(newGroup)
            }, label: {
                Label("Add Group", systemImage: "plus.circle")
            })
            .buttonStyle(.borderless)
            .foregroundStyle(.accent)
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .keyboardShortcut(KeyEquivalent("g"), modifiers: .command)
        }
    }
}

#Preview {
    SideBarView(
        userCreateGroup: .constant(TaskGroup.examples()),
        selection: .constant(.all)
    )
}
