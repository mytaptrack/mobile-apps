package com.mytaptrack.ui.home.tracking.realtime

import android.os.Handler
import android.os.Looper
import android.util.Log
import android.view.View
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.ProgressBar
import android.widget.TextView
import androidx.recyclerview.widget.RecyclerView
import com.mytaptrack.R
import com.mytaptrack.models.IMttBehavior

class RealTimeTrackingBehaviorViewHolder(itemView: View, private val onAbc: (behavior: IMttBehavior) -> Unit) :
    RecyclerView.ViewHolder(itemView) {
    private val behaviorTextView: TextView = itemView.findViewById(R.id.behaviorName)
    private var currentBehavior: IMttBehavior? = null
    private val sendingView = itemView.findViewById<ProgressBar>(R.id.sendingData)
    private val eventAbc = this.itemView.rootView.findViewById<LinearLayout>(R.id.eventAbc)
    private val event = this.itemView.rootView.findViewById<ImageView>(R.id.event)
    private val play = this.itemView.rootView.findViewById<ImageView>(R.id.play)
    private val playAbc = this.itemView.rootView.findViewById<LinearLayout>(R.id.playAbc)
    private val stop = this.itemView.rootView.findViewById<ImageView>(R.id.stop)
    private val intensity = this.itemView.rootView.findViewById<ImageView>(R.id.intensity_icon)

    init {

        itemView.setOnClickListener {
            Log.i("BehaviorList", "Behavior ${currentBehavior?.title} clicked")
            this.setVisible(true)
            Thread {
                if(this.currentBehavior!!.click()) {
                    Handler(Looper.getMainLooper()).post {
                        onAbc(this.currentBehavior!!)
                    }
                }
            }.start()
        }
    }

    private fun setVisible(sending: Boolean) {
        Log.i("BehaviorListItem", "setting visibility")
        sendingView.visibility = View.GONE
        eventAbc.visibility = View.GONE
        event.visibility = View.GONE
        play.visibility = View.GONE
        playAbc.visibility = View.GONE
        stop.visibility = View.GONE
        intensity.visibility = View.GONE

        if(currentBehavior == null) {
            return
        }

        if(sending) {
            Log.i("BehaviorListItem", "Setting spinner to visible")
            sendingView.visibility = View.VISIBLE
        } else {
            Log.i("BehaviorListItem", "Setting lightning to visible")

            if(currentBehavior!!.isDuration) {
                if(currentBehavior!!.durationOn) {
                    stop.visibility = View.VISIBLE
                } else {
                    if(currentBehavior!!.isAbc) {
                        playAbc.visibility = View.VISIBLE
                    } else {
                        play.visibility = View.VISIBLE
                    }
                }
            } else {
                if(currentBehavior!!.isAbc) {
                    eventAbc.visibility = View.VISIBLE
                } else {
                    event.visibility = View.VISIBLE
                }
            }

            if(currentBehavior!!.isIntensity) {
                intensity.visibility = View.VISIBLE
            }
        }
    }
    /* Bind flower name and image. */
    fun bind(behavior: IMttBehavior) {
        currentBehavior = behavior

        this.setVisible(false)

        behaviorTextView.text = behavior.title

        behavior.setOnTrackingComplete {
            Handler(Looper.getMainLooper()).post {
                Thread.sleep(1000)
                this.setVisible(false)
            }
        }
    }
}
