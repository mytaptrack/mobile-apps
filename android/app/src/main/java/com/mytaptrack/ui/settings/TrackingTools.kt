package com.mytaptrack.ui.settings

import android.app.ActionBar
import android.os.Bundle
import android.util.Log
import android.view.LayoutInflater
import android.view.MenuItem
import android.view.View
import android.view.ViewGroup
import android.widget.LinearLayout
import android.widget.Switch
import androidx.activity.OnBackPressedCallback
import androidx.activity.addCallback
import androidx.appcompat.app.AppCompatActivity
import androidx.fragment.app.Fragment
import androidx.navigation.NavController
import androidx.navigation.fragment.findNavController
import com.google.android.material.switchmaterial.SwitchMaterial
import com.mytaptrack.R
import com.mytaptrack.models.TrackingTargets
import androidx.appcompat.widget.SwitchCompat

// TODO: Rename parameter arguments, choose names that match
// the fragment initialization parameters, e.g. ARG_ITEM_NUMBER

/**
 * A simple [Fragment] subclass.
 * Use the [TrackingTools.newInstance] factory method to
 * create an instance of this fragment.
 */
class TrackingTools() : Fragment() {
    private lateinit var intervalSubOps: LinearLayout

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        var nav = findNavController();
        var activity = requireActivity()
    }

    override fun onCreateView(
        inflater: LayoutInflater, container: ViewGroup?,
        savedInstanceState: Bundle?
    ): View? {
        // Inflate the layout for this fragment

        val targets = TrackingTargets.instance()
        val root = inflater.inflate(R.layout.fragment_tracking_tools, container, false)

        container?.findOnBackInvokedDispatcher()?.registerOnBackInvokedCallback(1) {
            try {
                findNavController().navigateUp()
            } catch (err: Exception) {
                Log.i("NAV", err.toString())
            }
        }

        val intervalPrompt: SwitchCompat = root.findViewById(R.id.interval_prompt_switch)
        intervalPrompt.isChecked = targets.intervalPrompt
        intervalPrompt.setOnCheckedChangeListener { _, isChecked ->
            targets.intervalPrompt = isChecked
            setVisibility()
        }

        intervalSubOps = root.findViewById(R.id.interval_prompt_sub_ops)

        val intervalSound: SwitchCompat = root.findViewById(R.id.interval_sound)
        intervalSound.isChecked = targets.intervalSound
        intervalSound.setOnCheckedChangeListener { _, isChecked ->
            targets.intervalSound = isChecked
        }
        val intervalVibrate: SwitchCompat = root.findViewById(R.id.interval_vibrate)
        intervalVibrate.isChecked = targets.intervalVibrate
        intervalVibrate.setOnCheckedChangeListener { _, isChecked ->
            targets.intervalVibrate = isChecked
        }

        val realTimeTracking: SwitchCompat = root.findViewById(R.id.realtime_tracking)
        realTimeTracking.isChecked = targets.realtimeTracking
        realTimeTracking.setOnCheckedChangeListener { _, isChecked ->
            targets.realtimeTracking = isChecked
        }
        realTimeTracking.visibility = View.GONE

        setVisibility()

        return root
    }

    private fun setVisibility() {
        if (TrackingTargets.instance().intervalPrompt) {
            intervalSubOps.visibility = View.VISIBLE
        } else {
            intervalSubOps.visibility = View.GONE
        }
    }

    companion object {
        @JvmStatic
        fun newInstance() =
            TrackingTools().apply {
                arguments = Bundle().apply {}
            }
    }
}