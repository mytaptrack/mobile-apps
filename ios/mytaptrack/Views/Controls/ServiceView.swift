//
//  ServiceView.swift
//  mytaptrack
//
//  Created by System Admin on 6/14/23.
//  Copyright © 2023 mytaptrack. All rights reserved.
//

import SwiftUI

struct ServiceView: View {
    @ObservedObject var _service: IMttService
    @ObservedObject var tracking = TrackingTargets.Instance()
    var _onStarted: (_ item: IMttService) -> Void
    var body: some View {
        VStack {
            HStack {
                Text(self._service.title)
                    .font(.system(size: tracking.textSize))
                Spacer()
                if(self._service.durationOn) {
                    Image(systemName: "stop.fill")
                        .imageScale(.large)
                } else {
                    Image(systemName: "play.fill")
                        .imageScale(.large)
                }
            }
            .contentShape(Rectangle())
                .onTapGesture {
                withAnimation {
                    _service.durationOn.toggle()
                    if(_service.durationOn) {
                        _onStarted(_service)
                    }
                }
            }
            .id("PlayPause")
            if(_service.durationOn) {
                VStack {
                    VStack {
                        ForEach(_service.trackedItems, id: \.name) { item in
                            HStack {
                                Text(item.name)
                                    .font(.system(size: tracking.textSize - 2))
                                Spacer()
                                IncrementControl(item)
                                
                            }
                            Divider()
                        }
                    }
                    .padding([.top, .leading, .trailing], 15.0)
                    
                    HStack {
                        Text("Modifications:")
                        Spacer()
                    }
                    
                    VStack {
                        ForEach(_service.modifications, id: \.name) { item in
                            ModificationSelectItem(item)
                            Divider()
                        }
                    }
                    .padding(.top, 5.0)
                    .padding(.horizontal, 15.0)
                }.contentShape(Rectangle())
                    .animation(.easeInOut, value: 1)
            }
        }.padding(.horizontal, 5)
            .clipped()
            .alignmentGuide(.top) { dimension in
            0
        }
    }
    
    public init(service: IMttService, onStarted: @escaping (_ item: IMttService) -> Void) {
        self._service = service
        self._onStarted = onStarted
    }
}

struct ServiceView_Previews: PreviewProvider {
    static var b = TrackingTargets.Instance().loadDemo()
    
    static var previews: some View {
        ServiceView(service: TrackingTargets.Instance().items[0].services[0], onStarted: { item in
            
        }).border(Color.black, width: 1)
    }
}
