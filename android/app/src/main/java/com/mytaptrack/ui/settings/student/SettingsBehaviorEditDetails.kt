package com.mytaptrack.ui.settings.student

import android.os.Bundle
import android.util.Log
import androidx.fragment.app.Fragment
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.EditText
import android.widget.LinearLayout
import android.widget.Switch
import androidx.navigation.fragment.findNavController
import com.mytaptrack.R
import com.mytaptrack.models.apis.QLClient
import com.mytaptrack.models.TrackingTargets
import com.mytaptrack.models.graphql.student.QLStudent
import com.mytaptrack.models.graphql.student.QLTrackable

// the fragment initialization parameters, e.g. ARG_ITEM_NUMBER
private const val ARG_STUDENT_ID = "studentId"
private const val ARG_BEHAVIOR_ID = "behaviorId"
private const val TAG = "SettingsBehaviorEditDetails"

/**
 * A simple [Fragment] subclass.
 * Use the [SettingsBehaviorEditDetails.newInstance] factory method to
 * create an instance of this fragment.
 */
class SettingsBehaviorEditDetails : Fragment() {
    private var trackable: QLTrackable? = null
    private var student: QLStudent? = null
    private lateinit var nameEdit: EditText
    private lateinit var descEdit: EditText
    private lateinit var durationEdit: Switch
    private lateinit var daytimeEdit: Switch
    private lateinit var saving: LinearLayout
    private var loaded = false

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        var studentId = ""
        var behaviorId = ""

        arguments?.let {
            studentId = it.getString(ARG_STUDENT_ID) ?: ""
            behaviorId = it.getString(ARG_BEHAVIOR_ID) ?: ""
        }

        val nav = findNavController()
        if(studentId == "" || behaviorId == "") {
            nav.navigateUp()
        }

        TrackingTargets.instance().getStudent(studentId) {
            if(it == null) {
                nav.navigateUp()
            } else {
                this.student = it
                this.trackable = it.behaviors.firstOrNull { b ->
                    b.id == behaviorId
                }

                if(this.trackable == null) {
                    nav.navigateUp()
                } else {
                    if(loaded) {
                        setValues()
                    }
                }
            }
        }

        val tracking = TrackingTargets.instance()
        val student = tracking.selected
    }

    override fun onCreateView(
        inflater: LayoutInflater, container: ViewGroup?,
        savedInstanceState: Bundle?
    ): View? {
        val root = inflater.inflate(R.layout.fragment_settings_behavior_edit_details, container, false)

        nameEdit = root.findViewById(R.id.settings_behavior_details_name)
        nameEdit.setOnFocusChangeListener { _, hasFocus ->
            val nv = nameEdit.text.toString()
            if(!hasFocus && trackable!!.name != nv) {
                trackable!!.name = nv
                save()
            }
        }
        descEdit = root.findViewById(R.id.settings_behavior_details_desc)
        descEdit.setOnFocusChangeListener { _, hasFocus ->
            val nv = descEdit.text.toString()
            if(!hasFocus && trackable!!.desc != nv) {
                trackable!!.desc = nv
                save()
            }
        }
        durationEdit = root.findViewById(R.id.settings_behavior_details_duration)
        durationEdit.setOnCheckedChangeListener { _, isChecked ->
            if(trackable?.isDuration != isChecked) {
                trackable?.isDuration = isChecked
                save()
            }
        }
        daytimeEdit = root.findViewById(R.id.settings_behavior_details_daytime)
        daytimeEdit.setOnCheckedChangeListener { _, isChecked ->
            if(trackable!!.daytime != isChecked) {
                trackable!!.daytime = isChecked
            }
        }

        saving = root.findViewById(R.id.saving)
        saving.visibility = View.GONE

        setValues()
        loaded = true

        return root
    }

    private fun setValues() {
        if(trackable != null) {
            daytimeEdit.isChecked = trackable!!.daytime ?: false
            durationEdit.isChecked = trackable!!.isDuration ?: false
            nameEdit.setText(trackable!!.name)
            descEdit.setText(trackable!!.desc)
        }
    }

    private fun save() {
        val activity = requireActivity()

        saving.visibility = View.VISIBLE
        Thread {
            val api = QLClient.getInstance()
            try {
                val studentInput = student!!.getStudentInput()
                val result = api.updateStudent(studentInput)
                if (trackable!!.id == null) {
                    val nv = result?.behaviors?.firstOrNull { b -> b.name == trackable!!.name }
                    if (nv != null) {
                        trackable!!.id = nv.id
                    }
                }
                activity.runOnUiThread {
                    saving.visibility = View.GONE
                }
            } catch (ex: Exception) {
                Log.e(TAG, "Error saving student ${ex.message}")
                activity.runOnUiThread {
                    saving.visibility = View.GONE
                }
            }
        }.start()
    }

    companion object {
        @JvmStatic
        fun newInstance(studentId: String, behaviorId: String) =
            SettingsBehaviorEditDetails().apply {
                arguments = Bundle().apply {
                    putString(ARG_STUDENT_ID, studentId)
                    putString(ARG_BEHAVIOR_ID, behaviorId)
                }
            }
    }
}