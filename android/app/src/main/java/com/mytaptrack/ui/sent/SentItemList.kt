package com.mytaptrack.ui.sent

import android.app.Activity
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.LinearLayout
import android.widget.TextView
import androidx.core.os.bundleOf
import androidx.navigation.NavController
import androidx.recyclerview.widget.DiffUtil
import androidx.recyclerview.widget.ListAdapter
import androidx.recyclerview.widget.RecyclerView
import com.mytaptrack.R
import com.mytaptrack.models.SentMessage

class SentItemListAdapter(private val activity: Activity, private val nav: NavController) : ListAdapter<SentMessage, SentItemListAdapter.SentItemViewHolder>(SentItemDiffCallback) {
    var onItemDeleted: () -> Unit = {}
    var showStudentName: Boolean = true
    var navigationAction = R.id.action_navigation_sent_to_sentItemDetails

    /* ViewHolder for Flower, takes in the inflated view and the onClick behavior. */
    class SentItemViewHolder(itemView: View, private val showStudentName: Boolean, private val activity: Activity, private val nav: NavController, private val navAction: Int, private val remove: (item: SentMessage) -> Unit) :
        RecyclerView.ViewHolder(itemView) {
        private val itemSummaryArea: LinearLayout = itemView.findViewById(R.id.itemSummaryArea)
        private val dateSentTextView: TextView = itemView.findViewById(R.id.dateSent)
        private val behaviorNameTextView: TextView = itemView.findViewById(R.id.behaviorName)
        private val studentNameTextView: TextView = itemView.findViewById(R.id.studentName)
        private lateinit var item: SentMessage

        companion object {
            const val TAG = "SentItemViewHolder"
        }
        init {

            itemSummaryArea.setOnClickListener {
                nav.navigate(navAction, bundleOf("timestamp" to item.item.date, "showName" to showStudentName))
            }
        }

        /* Bind flower name and image. */
        fun bind(item: SentMessage) {
            this.item = item
            val metadata = item.item.metadata!!
            dateSentTextView.text = item.time
            behaviorNameTextView.text = metadata.behaviorName
            studentNameTextView.text = metadata.studentName

        }
    }

    override fun onCreateViewHolder(parent: ViewGroup, viewType: Int): SentItemViewHolder {
        val view = LayoutInflater.from(parent.context)
            .inflate(R.layout.fragment_sent_item, parent, false)
        return SentItemViewHolder(view, showStudentName, activity, nav, navigationAction) {
            onItemDeleted()
        }
    }

    override fun onBindViewHolder(holder: SentItemViewHolder, position: Int) {
        val item = getItem(position)
        holder.bind(item)
    }
}


object SentItemDiffCallback : DiffUtil.ItemCallback<SentMessage>() {
    override fun areItemsTheSame(oldItem: SentMessage, newItem: SentMessage): Boolean {
        if(oldItem == null && newItem == null) {
            return true
        }
        if(oldItem == null || newItem == null) {
            return false
        }
        return oldItem.date == newItem.date
    }

    override fun areContentsTheSame(oldItem: SentMessage, newItem: SentMessage): Boolean {
        return oldItem.date == newItem.date
    }
}
