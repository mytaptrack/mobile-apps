package com.mytaptrack.ui.home.tracking.realtime

import android.view.LayoutInflater
import android.view.ViewGroup
import androidx.recyclerview.widget.DiffUtil
import androidx.recyclerview.widget.ListAdapter
import com.mytaptrack.R
import com.mytaptrack.models.IMttBehavior

class RealTimeTrackingBehaviorAdapter(private val compact: Boolean, private val onAbc: (behavior: IMttBehavior) -> Unit) : ListAdapter<IMttBehavior, RealTimeTrackingBehaviorViewHolder>(
    RealTimeTrackingBehaviorDiffCallback
) {
    override fun onCreateViewHolder(parent: ViewGroup, viewType: Int): RealTimeTrackingBehaviorViewHolder {
        var layout = R.layout.fragment_real_time_behavior
        if(compact) {
            layout = R.layout.fragment_behavior_compact
        }
        val view = LayoutInflater.from(parent.context)
            .inflate(layout, parent, false)
        return RealTimeTrackingBehaviorViewHolder(view, onAbc)
    }

    override fun onBindViewHolder(holder: RealTimeTrackingBehaviorViewHolder, position: Int) {
        val behavior = getItem(position)
        holder.bind(behavior)
    }
}


object RealTimeTrackingBehaviorDiffCallback : DiffUtil.ItemCallback<IMttBehavior>() {
    override fun areItemsTheSame(oldItem: IMttBehavior, newItem: IMttBehavior): Boolean {
        return oldItem == newItem
    }

    override fun areContentsTheSame(oldItem: IMttBehavior, newItem: IMttBehavior): Boolean {
        return oldItem.title == newItem.title
    }
}
