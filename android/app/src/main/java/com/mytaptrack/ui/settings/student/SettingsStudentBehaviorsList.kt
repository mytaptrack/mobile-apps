package com.mytaptrack.ui.settings.student

import android.app.Activity
import android.util.Log
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.TextView
import androidx.core.os.bundleOf
import androidx.navigation.NavController
import androidx.recyclerview.widget.DiffUtil
import androidx.recyclerview.widget.ListAdapter
import androidx.recyclerview.widget.RecyclerView
import com.mytaptrack.R
import com.mytaptrack.models.graphql.student.QLStudent
import com.mytaptrack.models.graphql.student.QLTrackable

private const val TAG = "BehaviorList"


class SettingsStudentBehaviorsList(private val activity: Activity, private val nav: NavController) : ListAdapter<QLTrackable, SettingsStudentBehaviorsList.BehaviorViewHolder>( StudentSettingsBehaviorListDiffCallback ) {
    var student: QLStudent? = null

    /* ViewHolder for Flower, takes in the inflated view and the onClick behavior. */
    class BehaviorViewHolder(itemView: View, private val activity: Activity, private val nav: NavController, private val student: QLStudent) :
        RecyclerView.ViewHolder(itemView) {
        private val behaviorTextView: TextView = itemView.findViewById(R.id.behavior_item_behavior_name)

        private var currentBehavior: QLTrackable? = null

        init {
            itemView.setOnClickListener {
                Log.i(TAG, "Behavior ${currentBehavior?.name} clicked")
            }
            behaviorTextView.setOnClickListener {
                Log.i(TAG, "Behavior text clicked")
                nav.navigate(R.id.action_settingsStudentBehaviors_to_settingsBehaviorEditDetails, bundleOf("behaviorId" to currentBehavior?.id, "studentId" to student.studentId))
            }
        }

        /* Bind flower name and image. */
        fun bind(behavior: QLTrackable) {
            currentBehavior = behavior

            behaviorTextView.text = behavior.name
        }
    }

    override fun onCreateViewHolder(parent: ViewGroup, viewType: Int): BehaviorViewHolder {
        val view = LayoutInflater.from(parent.context)
            .inflate(R.layout.fragment_behavior_list_item, parent, false)
        return BehaviorViewHolder(view, activity, nav, student!!)
    }

    override fun onBindViewHolder(holder: BehaviorViewHolder, position: Int) {
        val behavior = getItem(position)
        holder.bind(behavior)
    }
}


object StudentSettingsBehaviorListDiffCallback : DiffUtil.ItemCallback<QLTrackable>() {
    override fun areItemsTheSame(oldItem: QLTrackable, newItem: QLTrackable): Boolean {
        return oldItem == newItem
    }

    override fun areContentsTheSame(oldItem: QLTrackable, newItem: QLTrackable): Boolean {
        return oldItem.id == newItem.id
    }
}
