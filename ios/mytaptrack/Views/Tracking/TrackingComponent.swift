//
//  Tracking.swift
//  mytaptrack
//
//  Created by Nikody Keating on 10/30/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import SwiftUI

struct TrackingComponent: View {
    @ObservedObject var _tracking: TrackingTargets;
    @ObservedObject var _api: ApiClient;
    @State var _selectedId: Int = 0;
    @State var _notes: String = "";
    @State var _intervalPrompt: Bool = false;
    @State var _workflowBehavior: IMttBehavior?;
    @State var _isSelecting: Bool = false;
    @FocusState private var textIsFocused: Bool
    @State var _multiSelect: Bool = false;
    @ObservedObject var _multiSelectTarget: MttMultiTarget
    @State var fullNoteActive = false
    @State var showWorkflow = false

    var body: some View {
        Image("Logo")
            .resizable()
            .scaledToFit()
            .frame(width: 200)
        if(self._tracking.pushNotifications.count > 0) {
            Text("Alerts (1 of \(self._tracking.pushNotifications.count)):")
            HStack {
                Text(self._tracking.pushNotifications[0])
                Spacer()
                Image(systemName: "x.circle.fill")
            }
            .onTapGesture {
                self._tracking.removeNotification(self._tracking.pushNotifications[0]);
            }
            .padding()
            .contentShape(Rectangle())
        }
    
        VStack {
            if(self._tracking.items.count == 0) {
                Spacer()
                Text("No students have been loaded. Please go to the settings tab in the navigation bar and scan a QR Code generated from mytaptrack.com")
                    .padding(20)
                Spacer()
            } else if(self._tracking.selected != nil) {
                if(_tracking.realTimeTracking) {
                    if(!_multiSelect) {
                        RealTimeTrackingView(target: self._tracking.selected!) { b in
                            _workflowBehavior = b
                            showWorkflow = true
                        }
                    } else {
                        RealTimeTrackingView(target: self._multiSelectTarget) { b in
                            _workflowBehavior = b
                            showWorkflow = true
                        }
                    }
                } else {
                    if(!_multiSelect) {
                        ActivityTracking(target: self._tracking.selected!)
                    } else {
                        ActivityTracking(target: self._multiSelectTarget)
                    }
                }
            }
            
            if(self._tracking.intervalPrompt && (UIDevice.current.userInterfaceIdiom != .pad || UIDevice.current.orientation.isPortrait)) {
                IntervalPromptView()
            }
            Divider()
            
            NoteShortView(self._tracking.selected) {
                fullNoteActive = true
            }
            
            .navigationDestination(isPresented: $fullNoteActive, destination: {
                NoteFullView()
            })
            
            Divider()
            if(!_isSelecting && ((self._tracking.selected?.name) != nil)) {
                HStack {
                    Spacer()
                    if(_multiSelect) {
                        Text("Multiple Students")
                            .font(.system(size: 24))
                            .padding(5)
                            .foregroundColor(.blue)
                    } else {
                        Text(self._tracking.selected!.name)
                            .font(.system(size: 24))
                            .padding(5)
                            .foregroundColor(.blue)
                    }
                    Spacer()
                }.onTapGesture {
                    _isSelecting = true
                }
            } else {
                HStack {
                    if(!_multiSelect) {
                        Picker("Student Picker", selection: self.$_selectedId) {
                            ForEach(self._tracking.items, id: \.localId) { item in
                                Text(item.name)
                            }
                        }
                        .frame(height: 150)
                        .pickerStyle(.wheel)
                        .onChange(of: _selectedId) {
                            if(self._tracking.items.count == 0) {
                                return
                            }
                            let item = self._tracking.items.first { item in
                                item.localId == _selectedId
                            }
                            print("Setting new student id to \(_selectedId)")
                            self._tracking.selected = item;
                        }
                    } else {
                        VStack(spacing: 15) {
                            List {
                                ForEach(self._multiSelectTarget.selectableItems, id: \.localId) { item in
                                    MultiSelectItem(item: item) { item in
                                        
                                    }
                                }
                            }.listStyle(.plain)
                        }.frame(height:150)
                    }
                }
            }
            if(_isSelecting) {
                HStack {
                    HStack {
                        Spacer()
                        if(!_multiSelect) {
                            Text("Multi-Select")
                                .foregroundColor(.blue)
                        } else {
                            Text("Single-Select")
                                .foregroundColor(.blue)
                        }
                        Spacer()
                    }.onTapGesture {
                        _multiSelect = !_multiSelect
                        if(_multiSelect) {
                            _multiSelectTarget.loadTargets()
                        }
                    }
                    HStack {
                        Spacer()
                        Text("Select")
                            .foregroundColor(.blue)
                        Spacer()
                    }.onTapGesture {
                        _isSelecting = false;
                    }
                }
            }
            Divider()
        }
        .transition(.move(edge: .leading))
        .navigationDestination(isPresented: $showWorkflow, destination: {
            if(self._workflowBehavior != nil) {
                PostTrackWorkflow(behavior: self._workflowBehavior!)
            } else {
                EmptyView()
            }
        })
    }
    
    init() {
        let tracking = TrackingTargets.Instance();
        self._tracking = tracking;
        self._selectedId = tracking.selectedId ?? 0;
        self._api = ApiClient.Instance();
        self._multiSelectTarget = MttMultiTarget(trackingTargets: tracking)
        self._tracking.addListener { data in
//            print("Setting students \(data)");
        }
    }
}

#Preview {
    TrackingComponent()
}
