//
//  StudentTrackingView.swift
//  IOS
//
//  Created by Nikody Keating on 12/12/22.
//

import SwiftUI

struct RealTimeTrackingView: View {
    @ObservedObject var _target: MttTarget
    var showAbc: (_ b: IMttBehavior) -> Void
    var body: some View {
        ScrollViewReader { proxy in
            List {
                Section(content: {
                    ForEach(self._target.behaviors, id: \.id) { i in
                        RealTimeBehaviorView(behavior: i) { b in
                            showAbc(b)
                        }
                    }
                    .gesture(DragGesture(minimumDistance: 10, coordinateSpace: .local))
                }, header: {
                    if(_target.behaviors.count > 0) {
                        Text("Behaviors")
                    }
                })
                Section(content: {
                    ForEach(self._target.services, id: \.order) { item in
                        ServiceView(service: item, onStarted: { item in
                            proxy.scrollTo(1000 + item.order)
                        }).id(1000 + item.order)
                    }
                }, header: {
                    if(_target.services.count > 0) {
                        Text("Services")
                    }
                })
            }
        }
    }
    
    public init(target: MttTarget, _ showAbc: @escaping (_ behavior: IMttBehavior) -> Void) {
        self._target = target
        self.showAbc = showAbc
    }
}

struct StudentTrackingView_Previews: PreviewProvider {
    static var previews: some View {
        RealTimeTrackingView(target: GetTarget()) { b in }
    }
    
    static func GetTarget() -> MttTarget {
        let targets: TrackingTargets = TrackingTargets.Instance()
        _ = targets.loadDemo()
        return targets.items[0]
    }
}
