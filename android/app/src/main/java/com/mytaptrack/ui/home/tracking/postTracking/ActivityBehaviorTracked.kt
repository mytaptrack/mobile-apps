package com.mytaptrack.ui.home.tracking.postTracking

import android.os.Bundle
import androidx.fragment.app.Fragment
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import com.mytaptrack.R
import java.io.Serializable

// TODO: Rename parameter arguments, choose names that match
// the fragment initialization parameters, e.g. ARG_ITEM_NUMBER
private const val ARG_PARAM1 = "trackedItem"

class TrackedState: Serializable {
    var index: Int = 0
}

/**
 * A simple [Fragment] subclass.
 * Use the [ActivityBehaviorTracked.newInstance] factory method to
 * create an instance of this fragment.
 */
class ActivityBehaviorTracked : Fragment() {
    // TODO: Rename and change types of parameters
    private var param1: TrackedState? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        arguments?.let {
            param1 = it.getSerializable(ARG_PARAM1, TrackedState::class.java)
        }
    }

    override fun onCreateView(
        inflater: LayoutInflater, container: ViewGroup?,
        savedInstanceState: Bundle?
    ): View? {
        // Inflate the layout for this fragment
        return inflater.inflate(R.layout.fragment_activity_behavior_tracked, container, false)
    }

    companion object {
        /**
         * Use this factory method to create a new instance of
         * this fragment using the provided parameters.
         *
         * @param state Acivity state.
         * @return A new instance of fragment ActivityBehaviorTracked.
         */
        // TODO: Rename and change types and number of parameters
        @JvmStatic
        fun newInstance(state: TrackedState) =
            ActivityBehaviorTracked().apply {
                arguments = Bundle().apply {
                    putSerializable(ARG_PARAM1, state)
                }
            }
    }
}