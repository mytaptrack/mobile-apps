package com.mytaptrack.ui.settings.student

import android.os.Bundle
import androidx.fragment.app.Fragment
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import androidx.navigation.fragment.findNavController
import androidx.recyclerview.widget.LinearLayoutManager
import androidx.recyclerview.widget.RecyclerView
import com.mytaptrack.R
import com.mytaptrack.models.TrackingTargets
import com.mytaptrack.models.graphql.student.QLStudent

// the fragment initialization parameters, e.g. ARG_ITEM_NUMBER
private const val ARG_PARAM1 = "studentId"

/**
 * A simple [Fragment] subclass.
 * Use the [SettingsStudentBehaviors.newInstance] factory method to
 * create an instance of this fragment.
 */
class SettingsStudentBehaviors : Fragment() {
    private var studentId: String? = null
    private var student: QLStudent? = null
    private var tracking = TrackingTargets.instance()
    private var behaviorListAdapter: SettingsStudentBehaviorsList? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        arguments?.let {
            studentId = it.getString(ARG_PARAM1)
        }

        if(studentId != null) {
            tracking.getStudent(studentId!!) {
                student = it
                if(behaviorListAdapter != null) {
                    behaviorListAdapter!!.student = student
                    behaviorListAdapter!!.submitList(student!!.behaviors.toList())
                }
            }
        } else {
            findNavController().navigateUp()
        }
    }

    override fun onCreateView(
        inflater: LayoutInflater, container: ViewGroup?,
        savedInstanceState: Bundle?
    ): View? {
        // Inflate the layout for this fragment
        val root = inflater.inflate(R.layout.fragment_settings_student_behaviors, container, false)

        behaviorListAdapter = SettingsStudentBehaviorsList(requireActivity(), findNavController())
        if(student != null) {
            behaviorListAdapter!!.student = student
            behaviorListAdapter!!.submitList(student!!.behaviors.toList())
        }
        val studentListRecyclerView = root.findViewById<RecyclerView>(R.id.behaviorList)
        studentListRecyclerView.adapter = behaviorListAdapter
        studentListRecyclerView.layoutManager = LinearLayoutManager(context)

        return root
    }

    companion object {
        /**
         * Use this factory method to create a new instance of
         * this fragment using the provided parameters.
         *
         * @param studentId The student's id
         * @return A new instance of fragment SettingsStudentBehaviors.
         */
        // TODO: Rename and change types and number of parameters
        @JvmStatic
        fun newInstance(studentId: String) =
            SettingsStudentBehaviors().apply {
                arguments = Bundle().apply {
                    putString(ARG_PARAM1, studentId)
                }
            }
    }
}