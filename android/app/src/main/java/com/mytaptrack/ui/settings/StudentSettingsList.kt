package com.mytaptrack.ui.settings

import android.app.Activity
import android.util.Log
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.ImageView
import android.widget.ProgressBar
import android.widget.TextView
import androidx.core.os.bundleOf
import androidx.navigation.NavController
import androidx.recyclerview.widget.DiffUtil
import androidx.recyclerview.widget.ListAdapter
import androidx.recyclerview.widget.RecyclerView
import com.mytaptrack.R
import com.mytaptrack.models.IMttTarget
import com.mytaptrack.models.TrackingTargets
import androidx.core.view.isVisible

class StudentSettingsList(private val activity: Activity, private val nav: NavController) : ListAdapter<IMttTarget, StudentSettingsList.StudentViewHolder>(StudentSettingsListDiffCallback) {
    companion object {
        private const val TAG = "StudentList"
    }
    /* ViewHolder for Flower, takes in the inflated view and the onClick behavior. */
    class StudentViewHolder(itemView: View, private val activity: Activity, private val nav: NavController) :
        RecyclerView.ViewHolder(itemView) {
        private val studentTextView: TextView = itemView.findViewById(R.id.studentName)
        private val deleteStudent: ImageView = itemView.findViewById(R.id.studentDelete)
        private val deleteInProgress: ProgressBar = itemView.findViewById(R.id.deleteInProgress)
        private val editStudent: ImageView = itemView.findViewById(R.id.studentEdit)
        private var currentStudent: IMttTarget? = null

        init {
            deleteInProgress.visibility = View.GONE
            itemView.setOnClickListener {
                Log.i(TAG, "Behavior ${currentStudent?.name} clicked")
            }
            deleteStudent.setOnClickListener {
                val student = currentStudent
                deleteStudent.visibility = View.GONE
                deleteInProgress.visibility = View.VISIBLE

                TrackingTargets.instance().removeStudent(student!!) {
                    activity.runOnUiThread {
                        deleteStudent.visibility = View.VISIBLE
                        deleteInProgress.visibility = View.GONE
                    }
                }
            }
            studentTextView.setOnClickListener {
                Log.i(TAG, "Student text clicked")
                if(editStudent.isVisible) {
                    Log.i(TAG, "Editing student")
                    nav.navigate(R.id.action_navigation_settings_to_settingsStudent, bundleOf("studentId" to currentStudent?.token))
                }
            }
            editStudent.setOnClickListener {
                Log.i(TAG, "Editing student")
            }
        }

        /* Bind flower name and image. */
        fun bind(student: IMttTarget) {
            currentStudent = student

            studentTextView.text = student.name
            if(student.isEditable) {
                deleteStudent.visibility = View.GONE
                editStudent.visibility = View.VISIBLE
            } else {
                deleteStudent.visibility = View.VISIBLE
                editStudent.visibility = View.GONE
            }
            deleteInProgress.visibility = View.GONE
        }
    }

    override fun onCreateViewHolder(parent: ViewGroup, viewType: Int): StudentViewHolder {
        val view = LayoutInflater.from(parent.context)
            .inflate(R.layout.fragment_student_list_item, parent, false)
        return StudentViewHolder(view, activity, nav)
    }

    override fun onBindViewHolder(holder: StudentViewHolder, position: Int) {
        val behavior = getItem(position)
        holder.bind(behavior)
    }
}


object StudentSettingsListDiffCallback : DiffUtil.ItemCallback<IMttTarget>() {
    override fun areItemsTheSame(oldItem: IMttTarget, newItem: IMttTarget): Boolean {
        return oldItem == newItem
    }

    override fun areContentsTheSame(oldItem: IMttTarget, newItem: IMttTarget): Boolean {
        return oldItem.name == newItem.name
    }
}
