//
//  StudentListView.swift
//  IOS
//
//  Created by Nikody Keating on 12/12/22.
//

import SwiftUI

struct StudentListView: View {
    @ObservedObject var _tracking: TrackingTargets;
    @State var scrollable: Bool = false
    @State var showAlert: Bool = false
    var onDetailsTap: (_ studentData: MttTarget) -> Void
    @State var errorMessage: String = ""
    @State var errorShow: Bool = false
    
    var body: some View {
        VStack {
            List($_tracking.items, id: \.localId) { item in
                if(item.userStudent.wrappedValue == true) {
                    NavigationLink(item.wrappedValue.name, value: item.wrappedValue)
                } else {
                    HStack {
                        Text(item.name.wrappedValue)
                        Spacer()
                        Image(systemName: "minus.circle.fill")
                            .alert(isPresented: $showAlert) {
                                Alert(
                                    title: Text("Are you sure?"),
                                    primaryButton: .destructive(Text("Yes")) {
                                        item.wrappedValue.delete()
                                    },
                                    secondaryButton: .cancel()
                                )
                            }
                            .onTapGesture {
                                showAlert = true
                            }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .refreshable {
                do {
                    try await self._tracking.reload()
                } catch {
                    errorMessage = error.localizedDescription
                    errorShow = true
                }
            }
            if(self._tracking.user.loggingIn) {
                NavigationLink {
                    StudentEditView(studentData: nil)
                } label: {
                    SizedText("+ Add Student", size: .details)
                }.padding()
            }
        }
        .alert(errorMessage, isPresented: $errorShow, actions: {})
        
    }
    
    init(_ onDetailsTap: @escaping (_ studentData: MttTarget) -> Void) {
        self._tracking = TrackingTargets.Instance();
        self.onDetailsTap = onDetailsTap
    }
}

struct StudentListView_Previews: PreviewProvider {
    static var b = TrackingTargets.Instance().loadDemo()
    static var previews: some View {
        
        StudentListView { studentData in
            
        }
    }
}
