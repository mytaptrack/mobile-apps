package com.mytaptrack.ui.home.tracking.postTracking

import androidx.fragment.app.Fragment
import android.view.View
import android.widget.LinearLayout
import android.widget.TextView
import androidx.recyclerview.widget.RecyclerView
import com.mytaptrack.R
import com.mytaptrack.models.IMttBehavior

// TODO: Rename parameter arguments, choose names that match
// the fragment initialization parameters, e.g. ARG_ITEM_NUMBER
private const val ARG_PARAM1 = "param1"
private const val ARG_PARAM2 = "param2"

/**
 * A simple [Fragment] subclass.
 * Use the [ActivityBehavior.newInstance] factory method to
 * create an instance of this fragment.
 */
class ActivityBehavior(itemView: View) : RecyclerView.ViewHolder(itemView) {
    private val behaviorTextView: TextView = itemView.findViewById(R.id.activity_behavior_name)
    private val behaviorPlusView: TextView = itemView.findViewById(R.id.activity_behavior_plus)
    private val trackedList: LinearLayout = itemView.findViewById(R.id.activity_tracking_list)
    private var behavior: IMttBehavior? = null

    init {

    }

    /* Bind flower name and image. */
    fun bind(behavior: IMttBehavior) {
        this.behavior = behavior

        behaviorTextView.text = behavior.title
        behaviorTextView.setOnClickListener {
            addTrackedItem()
        }

        behaviorPlusView.setOnClickListener {
            addTrackedItem()
        }
    }

    fun addTrackedItem() {
        var state = TrackedState()
        var view = ActivityBehaviorTracked.newInstance(state)
        trackedList.addView(view.view)
    }
}