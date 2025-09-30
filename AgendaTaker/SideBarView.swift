//
//  SideBarView.swift
//  AgendaTaker
//
//  Created by Abhirup Kumar on 29/09/25.
//

import SwiftUI

struct SideBarView: View {
    let userCreateGroup: [TaskGroup]
    @Binding var selection: TaskSection
    
    var body: some View {
        List {
            Section("Favourites"){
                ForEach(TaskSection.allCases){selection in
                    Label(selection.displayName, systemImage: selection.iconName)
                    
                        .tag(selection)
                }
            }
            Section("Your Groups") {
                ForEach(userCreateGroup) { group in
                    Label(group.title, systemImage: "folder")
                    
                        .tag(TaskSection.list(group))
                }
            }
        }
    }
}

#Preview {
    SideBarView(userCreateGroup: TaskGroup.examples(), selection: .constant(.all))
}
