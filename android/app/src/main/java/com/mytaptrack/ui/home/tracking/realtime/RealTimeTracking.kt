package com.mytaptrack.ui.home.tracking.realtime

import android.os.Bundle
import androidx.fragment.app.Fragment
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import androidx.core.os.bundleOf
import androidx.navigation.fragment.findNavController
import androidx.recyclerview.widget.LinearLayoutManager
import androidx.recyclerview.widget.RecyclerView
import com.mytaptrack.R
import com.mytaptrack.models.IMttTarget
import com.mytaptrack.models.TrackingTargets

class RealTimeTracking : Fragment() {
    lateinit var behaviorAdapter: RealTimeTrackingBehaviorAdapter
    val targets: TrackingTargets = TrackingTargets.instance()
    var student: IMttTarget? = null
    var loaded = false

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        arguments?.let {
        }
    }

    override fun onCreateView(
        inflater: LayoutInflater, container: ViewGroup?,
        savedInstanceState: Bundle?
    ): View? {
        // Inflate the layout for this fragment
        val root = inflater.inflate(R.layout.fragment_real_time_tracking, container, false)

        this.behaviorAdapter = RealTimeTrackingBehaviorAdapter(targets.compact) { behavior ->
            if(behavior.isIntensity) {
                findNavController().navigate(
                    R.id.action_navigation_home_to_intensityTracking2,
                    bundleOf("studentId" to student?.localId, "behaviorId" to behavior.id)
                )
            } else {
                findNavController().navigate(
                    R.id.action_navigation_home_to_antecedentView2,
                    bundleOf("studentId" to student?.localId, "behaviorId" to behavior.id)
                )
            }
        }
        val recyclerView = root.findViewById<RecyclerView>(R.id.behaviorList)
        recyclerView.layoutManager = LinearLayoutManager(context)
        recyclerView.adapter = this.behaviorAdapter

        loaded = true
        return root
    }

    fun reloadBehaviors() {
        if(!loaded) {
            return
        }
        student = targets.selected
        if(student == null) {
            behaviorAdapter.submitList(arrayListOf())
        } else {
            behaviorAdapter.submitList(student!!.behaviors)
        }
    }

    companion object {
        @JvmStatic
        fun newInstance() =
            RealTimeTracking().apply {
                arguments = Bundle().apply {
                }
            }
    }
}