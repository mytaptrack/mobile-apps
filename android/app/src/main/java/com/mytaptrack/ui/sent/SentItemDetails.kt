package com.mytaptrack.ui.sent

import android.os.Bundle
import androidx.fragment.app.Fragment
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import androidx.navigation.fragment.findNavController
import com.mytaptrack.R
import com.mytaptrack.models.SentMessage
import com.mytaptrack.models.TrackingTargets

private const val ARG_PARAM1 = "timestamp"
private const val ARG_SHOW_STUDENT_NAME = "showStudentName"

/**
 * A simple [Fragment] subclass.
 * Use the SentItemDetails.newInstance factory method to
 * create an instance of this fragment.
 */
class SentItemDetails : Fragment() {
    private var event: SentMessage? = null
    private var showStudentName: Boolean = true
    private lateinit var studentNameText: TextView
    private lateinit var behaviorNameText: TextView
    private lateinit var timeText: TextView
    private lateinit var durationRow: LinearLayout
    private lateinit var durationText: TextView
    private lateinit var deleteButton: Button

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        var timestamp: String? = null
        arguments?.let {
            timestamp = it.getString(ARG_PARAM1)
            showStudentName = it.getBoolean((ARG_SHOW_STUDENT_NAME))
        }

        val nav = findNavController()
        if(timestamp == null) {
            nav.navigateUp()
            return
        }
        val targets = TrackingTargets.instance()

        event = targets.sentEvents.firstOrNull { sm ->
            sm.item.date == timestamp
        }
    }

    override fun onCreateView(
        inflater: LayoutInflater, container: ViewGroup?,
        savedInstanceState: Bundle?
    ): View? {
        // Inflate the layout for this fragment
        val root = inflater.inflate(R.layout.fragment_sent_item_details, container, false)

        studentNameText = root.findViewById(R.id.studentName)
        behaviorNameText = root.findViewById(R.id.behaviorName)
        timeText = root.findViewById(R.id.time)
        durationRow = root.findViewById(R.id.duration_line)
        durationText = root.findViewById(R.id.duration)
        deleteButton = root.findViewById(R.id.delete_button)

        if(!showStudentName) {
            studentNameText.visibility = View.GONE
        }

        deleteButton.setOnClickListener {
            event?.delete {
                requireActivity().runOnUiThread {
                    findNavController().navigateUp()
                }
            }
        }

        if(event != null) {
            studentNameText.text = event!!.item.metadata?.studentName ?: ""
            behaviorNameText.text = event!!.item.metadata?.behaviorName ?: ""
            timeText.text = event!!.item.date

            if (event!!.item.endTime != null) {
                durationRow.visibility = View.VISIBLE
                durationText.text = event!!.item.endTime
            } else {
                durationRow.visibility = View.GONE
            }
        }

        return root
    }

    companion object {
        @JvmStatic
        fun newInstance(param1: String, showStudentName: Boolean) =
            SentItemDetails().apply {
                arguments = Bundle().apply {
                    putString(ARG_PARAM1, param1)
                    putString(ARG_SHOW_STUDENT_NAME, showStudentName.toString())
                }
            }
    }
}