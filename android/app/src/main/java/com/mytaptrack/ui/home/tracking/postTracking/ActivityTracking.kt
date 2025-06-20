package com.mytaptrack.ui.home.tracking.postTracking

import android.os.Bundle
import androidx.fragment.app.Fragment
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import androidx.recyclerview.widget.LinearLayoutManager
import androidx.recyclerview.widget.RecyclerView
import com.mytaptrack.R
import com.mytaptrack.models.IMttTarget

// TODO: Rename parameter arguments, choose names that match
// the fragment initialization parameters, e.g. ARG_ITEM_NUMBER
private const val ARG_PARAM1 = "student"

/**
 * A simple [Fragment] subclass.
 * Use the [ActivityTracking.newInstance] factory method to
 * create an instance of this fragment.
 */
class ActivityTracking : Fragment() {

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
        val root = inflater.inflate(R.layout.fragment_activity_tracking, container, false)

        var list = root.findViewById<RecyclerView>(R.id.activity_tracking_list)
        list.adapter = ActivityBehaviorListAdapter(false)
        list.layoutManager = LinearLayoutManager(context)

        return root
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
        fun newInstance(student: IMttTarget) =
            ActivityBehaviorTracked().apply {
                arguments = Bundle().apply {
//                    putSerializable(ARG_PARAM1, student)
                }
            }
    }
}