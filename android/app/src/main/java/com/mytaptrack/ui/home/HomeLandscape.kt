package com.mytaptrack.ui.home

import android.graphics.Color
import android.os.Bundle
import android.util.Log
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.AdapterView
import android.widget.ArrayAdapter
import android.widget.Button
import android.widget.LinearLayout
import android.widget.ProgressBar
import android.widget.Spinner
import android.widget.TextView
import androidx.cardview.widget.CardView
import androidx.fragment.app.Fragment
import com.mytaptrack.R
import com.mytaptrack.databinding.FragmentHomeLandscapeBinding
import com.mytaptrack.databinding.FragmentHomePortraitBinding
import com.mytaptrack.models.TrackingTargets
import com.mytaptrack.ui.home.tracking.realtime.RealTimeTracking

/**
 * A simple [Fragment] subclass.
 * Use the HomeLandscape.newInstance factory method to
 * create an instance of this fragment.
 */
class HomeLandscape : HomePortrait() {
    private lateinit var _binding: FragmentHomeLandscapeBinding
    private lateinit var intervalText: TextView

    // This property is only valid between onCreateView and
    // onDestroyView.
    private val binding get() = _binding

    companion object {
        const val TAG = "HomeFragment"
    }

    override fun onCreateView(
        inflater: LayoutInflater,
        container: ViewGroup?,
        savedInstanceState: Bundle?
    ): View {
        loaded = false
        super.onCreateView(inflater, container, savedInstanceState)

        _binding = FragmentHomeLandscapeBinding.inflate(inflater, container, false)

        val root: View = binding.root

        behaviorCard = root.findViewById(R.id.behavior_card)
        behaviorCardTitle = root.findViewById(R.id.behavior_card_title)
        behaviorCard.visibility = View.GONE
        behaviorCardTitle.visibility = View.GONE

        val targets = TrackingTargets.instance()
        spinnerValues = targets.items.map { it.name }.toTypedArray()
        Log.i("HomeFragment", "Spinner values ${spinnerValues.count()}")

        spinner = binding.studentSpinner

        val studentAdapter = ArrayAdapter(requireActivity().applicationContext, R.layout.student_dropdown_item, spinnerValues)
        val spinnerIndex = spinnerValues.indexOfFirst { it == targets.selected?.name }
        spinner.setSelection( if(spinnerIndex == -1) 0 else spinnerIndex )
        spinner.adapter = studentAdapter
        spinner.onItemSelectedListener = this

        _offlineBlock = root.findViewById(R.id.offline_block)
        _offlineBlock.visibility = View.GONE
        val offlineReloadButton = root.findViewById<Button>(R.id.offline_reload)
        offlineReloadButton.setOnClickListener {
            targets.reload {
                if(targets.isOffline) {
                    _offlineBlock.visibility = View.VISIBLE
                } else {
                    _offlineBlock.visibility = View.GONE
                }
            }
        }

        interval = root.findViewById(R.id.interval_card)
        intervalText = root.findViewById(R.id.interval_text)
        if(!targets.intervalPrompt) {
            interval.visibility = View.GONE
            intervalText.visibility = View.GONE
        }

        loading = binding.loading
        loading.visibility = if(targets.loaded) { View.GONE } else { View.VISIBLE }
        noStudents = root.findViewById(R.id.no_students_loaded)
        noStudents.visibility = View.GONE

        realtimeTracking = (childFragmentManager.findFragmentById(R.id.behavior_list)) as RealTimeTracking

        loaded = true

        if(targets.selected != null) {
            realtimeTracking.reloadBehaviors()
        } else {
            this.loadStudents()
        }

        return root
    }

    override fun onNothingSelected(parent: AdapterView<*>?) {
        Log.i("HomeFragment", "Nothing selected")
    }
}