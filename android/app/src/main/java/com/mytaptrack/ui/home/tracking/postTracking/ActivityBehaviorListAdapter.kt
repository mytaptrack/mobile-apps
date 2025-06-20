package com.mytaptrack.ui.home.tracking.postTracking

import android.view.LayoutInflater
import android.view.ViewGroup
import androidx.recyclerview.widget.ListAdapter
import com.mytaptrack.R
import com.mytaptrack.models.IMttBehavior
import com.mytaptrack.ui.home.tracking.realtime.RealTimeTrackingBehaviorDiffCallback

class ActivityBehaviorListAdapter (private val compact: Boolean) : ListAdapter<IMttBehavior, ActivityBehavior>(
    RealTimeTrackingBehaviorDiffCallback
) {
    override fun onCreateViewHolder(parent: ViewGroup, viewType: Int): ActivityBehavior {
        var layout = R.layout.fragment_real_time_behavior
        if(compact) {
            layout = R.layout.fragment_behavior_compact
        }
        val view = LayoutInflater.from(parent.context)
            .inflate(layout, parent, false)
        return ActivityBehavior(view)
    }

    override fun onBindViewHolder(holder: ActivityBehavior, position: Int) {
        val behavior = getItem(position)
        holder.bind(behavior)
    }
}