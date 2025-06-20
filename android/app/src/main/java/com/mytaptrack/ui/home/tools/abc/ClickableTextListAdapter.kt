package com.mytaptrack.ui.home.tools.abc

import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.ImageView
import android.widget.TextView
import androidx.recyclerview.widget.DiffUtil
import androidx.recyclerview.widget.ListAdapter
import androidx.recyclerview.widget.RecyclerView
import com.mytaptrack.R
import com.mytaptrack.models.TrackingTargets

class ClickableTextListAdapter(private val onSelection: (value: String) -> Unit) : ListAdapter<String, ClickableTextListAdapter.ClickableTextViewHolder>(
    ClickableTextDiffCallback
) {
    /* ViewHolder for Flower, takes in the inflated view and the onClick behavior. */
    class ClickableTextViewHolder(itemView: View, private val onSelection: (value: String) -> Unit) :
        RecyclerView.ViewHolder(itemView) {
        val clickableText: TextView = itemView.findViewById(R.id.clickableTextView)
        val icon: ImageView = itemView.findViewById(R.id.selected_icon)

        init {
            icon.visibility = View.GONE
            itemView.setOnClickListener {
                onSelection(this.clickableText.text.toString())
            }
        }

        /* Bind flower name and image. */
        fun bind(text: String) {
            clickableText.text = text
        }

        fun setSelectedValue(value: String) {
            if(value == clickableText.text.toString()) {
                icon.visibility = View.VISIBLE
            } else {
                icon.visibility = View.GONE
            }
        }
    }

    private var _views: ArrayList<ClickableTextViewHolder> = arrayListOf()

    override fun onCreateViewHolder(parent: ViewGroup, viewType: Int): ClickableTextViewHolder {
        val layout = if (TrackingTargets.instance().compact) {
            R.layout.fragment_clickable_text_compact
        } else {
            R.layout.fragment_clickable_text
        }
        val view = LayoutInflater.from(parent.context)
            .inflate(layout, parent, false)
        val retval = ClickableTextViewHolder(view) {
            _views.forEach { v ->
                v.setSelectedValue(it)
            }
            onSelection(it)
        }

        _views.add(retval)

        return retval
    }

    override fun onBindViewHolder(holder: ClickableTextViewHolder, position: Int) {
        if(itemCount <= position) {
            return
        }
        val item = getItem(position)
        holder.bind(item)
    }


    fun clearSelection() {
        _views.forEach { v ->
            v.setSelectedValue("")
        }
    }
}


object ClickableTextDiffCallback : DiffUtil.ItemCallback<String>() {
    override fun areItemsTheSame(oldItem: String, newItem: String): Boolean {
        return oldItem == newItem
    }

    override fun areContentsTheSame(oldItem: String, newItem: String): Boolean {
        return oldItem == newItem
    }
}
