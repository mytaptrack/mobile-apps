package com.mytaptrack.ui.settings.student

import android.os.Bundle
import android.util.Log
import androidx.fragment.app.Fragment
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.Button
import android.widget.EditText
import android.widget.LinearLayout
import androidx.core.os.bundleOf
import androidx.navigation.fragment.findNavController
import com.mytaptrack.R
import com.mytaptrack.models.TrackingTargets
import com.mytaptrack.models.graphql.student.QLStudent

// the fragment initialization parameters, e.g. ARG_ITEM_NUMBER
private const val ARG_PARAM1 = "studentId"
private const val TAG = "SettingsStudent"

/**
 * A simple [Fragment] subclass.
 * Use the [SettingsStudent.newInstance] factory method to
 * create an instance of this fragment.
 */
class SettingsStudent : Fragment() {
    private var studentId: String? = null
    private var student: QLStudent? = null
    private var targets: TrackingTargets = TrackingTargets.instance()
    private lateinit var loading: LinearLayout
    private lateinit var details: LinearLayout
    private lateinit var firstName: EditText
    private lateinit var lastName: EditText
    private lateinit var nickname: EditText
    private lateinit var schoolId: EditText
    private var loaded = false

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        arguments?.let {
            studentId = it.getString(ARG_PARAM1)
        }
        Log.i(TAG, "Loading student $studentId")
        if(studentId != null) {
            targets.getStudent(studentId!!) {
                student = it
                loadStudentData()
            }
        } else {
            findNavController().navigateUp()
        }
    }

    override fun onCreateView(
        inflater: LayoutInflater, container: ViewGroup?,
        savedInstanceState: Bundle?
    ): View? {
        val navController = findNavController()

        // Inflate the layout for this fragment
        val root = inflater.inflate(R.layout.fragment_settings_student, container, false)

        loading = root.findViewById(R.id.settings_student_loading_view)
        loading.visibility = View.VISIBLE

        details = root.findViewById(R.id.settings_student_detaiils_view)
        details.visibility = View.GONE

        firstName = root.findViewById(R.id.settings_student_first_name)
        firstName.setOnFocusChangeListener { _, hasFocus ->
            if(!hasFocus) {
                val nv = firstName.text.toString()
                if(nv != student!!.details.firstName) {
                    student!!.details.firstName = nv
                    Log.i(TAG, "Changed last name ${student!!.details.firstName}")
                }
            }
        }
        lastName = root.findViewById(R.id.settings_behavior_details_name)
        lastName.setOnFocusChangeListener { _, hasFocus ->
            if(!hasFocus) {
                val nv = lastName.text.toString()
                if(nv != student!!.details.lastName) {
                    student!!.details.lastName = nv
                    Log.i(TAG, "Changed last name ${student!!.details.lastName}")
                }
            }
        }
        nickname = root.findViewById(R.id.settings_student_nickname)
        nickname.setOnFocusChangeListener { _, hasFocus ->
            if(!hasFocus) {
                val nv = nickname.text.toString()
                if(nv != student!!.details.nickname) {
                    student!!.details.nickname = nv
                    Log.i(TAG, "Changed nickname ${student!!.details.nickname}")
                }
            }
        }
        schoolId = root.findViewById(R.id.settings_student_school_id)
        schoolId.setOnFocusChangeListener { _, hasFocus ->
            if(!hasFocus) {
                val nv = schoolId.text.toString()
                if(nv != student!!.details.schoolId) {
                    student!!.details.schoolId = nv
                    Log.i(TAG, "Changed schoolId ${student!!.details.schoolId}")
                }
            }
        }

        val behaviorsButton = root.findViewById<Button>(R.id.settings_student_behaviors)
        behaviorsButton.setOnClickListener {
            navController.navigate(R.id.action_settingsStudent_to_settingsStudentBehaviors, bundleOf("studentId" to studentId))
        }

        loaded = true
        if(student != null) {
            loadStudentData()
        }

        return root
    }

    override fun onDestroy() {
        super.onDestroy()
        loaded = false
    }

    private fun loadStudentData() {
        if(!loaded) {
            return
        }
        loading.visibility = View.GONE
        details.visibility = View.VISIBLE

        firstName.setText(student!!.details.firstName)
        lastName.setText((student!!.details.lastName))
        nickname.setText((student!!.details.nickname))
        schoolId.setText((student!!.details.schoolId))
    }

    companion object {
        /**
         * Use this factory method to create a new instance of
         * this fragment using the provided parameters.
         *
         * @param studentId The id of the student
         * @return A new instance of fragment settings_student.
         */
        // TODO: Rename and change types and number of parameters
        @JvmStatic
        fun newInstance(studentId: String) =
            SettingsStudent().apply {
                arguments = Bundle().apply {
                    putString(ARG_PARAM1, studentId)
                }
            }
    }
}