//
//  CreateNewStudent.swift
//  mytaptrack
//
//  Created by Nikody Keating on 5/15/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import SwiftUI

struct StudentEditView: View {
    var studentId: String
    var tracking = TrackingTargets.Instance()
    @State var loading: Bool
    @State var student: StudentConfig;
    @State var loadTask: Any? = nil
    @State var newBehavior: StudentConfigTrackable
    @State var showAlert: Bool = false
    @State var saving = false
    @State var errorMessage: String = ""
    @State var errorShow: Bool = false
    @State var showNetworkAlert: Bool = false
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack {
            if(student.id == nil) {
                SizedText("Create a New Student", size: .title)
            } else {
                HStack {
                    Image(systemName: "square.and.pencil")
                    SizedText("Edit Student", size: .title)
                        .navigationBarBackButtonHidden()
                        .toolbar {
                            ToolbarItem(placement: .navigationBarLeading) {
                                Button {
                                    print("Saving student")
                                    saveStudent(dismissView: true)
                                } label: {
                                    HStack {
                                        Image(systemName: "chevron.backward")
                                        Text("Back")
                                    }
                                }
                            }
                        }
                }
            }
            
            if(saving) {
                HStack {
                    Text("Saving")
                    ProgressView()
                }
            }
            
            if(loading) {
                VStack {
                    Text("Loading")
                    ProgressView()
                }.onAppear(perform: {
                    if(loadTask == nil) {
                        var ql: QLStudent? = nil
                        loadTask = Task {
                            ql = await loadStudent()
                            if(ql != nil) {
                                DispatchQueue.main.async {
                                    student = StudentConfig(ql!)
                                    loading = false
                                }
                            }
                        }
                    }
                })
            } else {
                VStack {
                    VStack {
                        HStack {
                            SizedText("General Information", size: .subtitle)
                            Spacer()
                        }
                        Divider()
                        TextInput("First Name", text: self.$student.firstName, editable: student.allowEditInfo)
                        Divider()
                        TextInput("Last Name", text: self.$student.lastName, editable: student.allowEditInfo)
                        Divider()
                        TextInput("Nickname", text: self.$student.nickname, editable: student.allowEditInfo)
                        Divider()
                        TextInput("School Student Id", text: self.$student.schoolId, editable: student.allowEditInfo)
                        Divider()
                    }
                    .padding()
                    
                    VStack {
                        HStack {
                            SizedText("Behaviors", size: .subtitle)
                            Spacer()
                        }.padding()
                        
                        Divider()
                        VStack {
                            if(student.allowEditBehaviors) {
                                NavigationLink(destination: {
                                    BehaviorEditView(newBehavior, editable: true, onDelete: {
                                        
                                    }, onComplete: { eb in
                                        saveBehavior(eb)
                                    })
                                }, label: {
                                    Text("+ Add Behavior").font(.system(size: tracking.textSize))
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                })
                                Divider()
                                
                            }
                            
                            ForEach(student.behaviors, id: \.order) { bitem in
                                if(bitem.isArchived != true) {
                                    NavigationLink(destination: {
                                        BehaviorEditView(bitem, editable: student.allowEditBehaviors, onDelete: {
                                            print("delete")
                                            bitem.isArchived = true
                                            
                                            Task {
                                                saving = true
                                                do {
                                                    try await student.save()
                                                } catch {
                                                    errorMessage = error.localizedDescription
                                                    errorShow = true
                                                }
                                                saving = false
                                            }
                                        }, onComplete: { eb in
                                            saveBehavior(eb)
                                        })
                                    }, label: {
                                        HStack {
                                            if(bitem.name == "") {
                                                SizedText("Un-named Behavior", size: .details)
                                            } else {
                                                SizedText(bitem.name, size: .details)
                                            }
                                            
                                            Spacer()
                                            Image(systemName: "chevron.right")
                                        }
                                    })
                                    Divider()
                                }
                            }
                        }
                    }.padding()
                }
            }
            Spacer()
            if(studentId == "") {
                Button(role: .destructive, action: {
                    showAlert = true
                }, label: {
                    Text("Cancel")
                })
                .alert(isPresented: $showAlert) {
                    Alert(
                        title: Text("Are you sure?"),
                        primaryButton: .destructive(Text("Yes")) {
                            dismiss()
                        },
                        secondaryButton: .cancel()
                    )
                }
                .alert(isPresented: $showNetworkAlert) {
                    Alert(title: Text("No connection"), message: Text("The network connection has been lost, do you wish to continue without saving?"), primaryButton: .default(Text("Retry")) {
                        print("Retrying saving")
                        saveStudent()
                    }, secondaryButton: .destructive(Text("Continue")) {
                        print("Continuing without saving")
                        dismiss()
                    })
                }
            } else {
                
            }
        }
        
        .alert(errorMessage, isPresented: $errorShow, actions: {})
    }
    
    func move(from source: IndexSet, to destination: Int) {
        // move the data here
    }
    
    init(studentData: MttTarget?) {
        tracking = TrackingTargets.Instance()
        student = StudentConfig(QLStudent.NewStudent(license: tracking.studentService.license))
        
        newBehavior = StudentConfigTrackable.Empty(order: -1)
        if(studentData != nil) {
            loading = true
            studentId = studentData!.token
        } else {
            studentId = ""
            loading = false
        }
    }
    
    func saveBehavior(_ eb: StudentConfigTrackable) {
        if(eb.order == -1) {
            eb.order = student.behaviors.count
            
            print("Appending new behavior")
            student.behaviors.append(eb)
            
            newBehavior = StudentConfigTrackable.Empty(order: -1)
        }
        
        saveStudent()
    }
    
    func saveStudent(dismissView: Bool = false) {
        if(!tracking.user.networkConnected) {
            print("Network not connected")
            showNetworkAlert = true
            return
        }
        Task {
            do {
                if(!loading) {
                    try await student.save()
                }
                if(dismissView) {
                    dismiss()
                }
                return true
            } catch {
                errorMessage = error.localizedDescription
                errorShow = true
                return false
            }
        }
    }
    
    func loadStudent() async -> QLStudent? {
        if(studentId.starts(with: "Does not exist")) {
            return QLStudent(details: QLStudentDetails(firstName: "Demo", lastName: "Student", nickname: "Demo Student", schoolId: "123"), behaviors: [QLTrackable(daytime: true, id: "1", name: "Behavior 1", desc: "Test Description", isArchived: false, isDuration: false, targets: [], trackAbc: false, baseline: false, managed: false, requireResponse: false, tags: [])], dashboard: StudentDashboardSettings(), restrictions: UserSummaryRestrictions.ReadOnly(), features: QLLicenseFeatures.Empty(), notifications: [])
        } else {
            do {
                let student = try await self.tracking.studentService.getStudent(id: studentId)
                return student
            } catch {
                errorMessage = error.localizedDescription
                errorShow = true
            }
        }
        return nil
    }
    
}

//#Preview {
//    StudentEditView(studentData: nil)
//}


struct StudentEditView_Previews: PreviewProvider {
    static var b = TrackingTargets.Instance().loadDemo()
    static var previews: some View {
        StudentEditView(studentData: TrackingTargets.Instance().selected)
    }
}
