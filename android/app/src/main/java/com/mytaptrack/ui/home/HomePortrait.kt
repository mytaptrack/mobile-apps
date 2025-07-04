package com.mytaptrack.ui.home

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
import androidx.navigation.fragment.findNavController
import com.mytaptrack.R
import com.mytaptrack.databinding.FragmentHomePortraitBinding
import com.mytaptrack.models.TrackingTargets
import com.mytaptrack.ui.home.tracking.realtime.RealTimeTracking


open class HomePortrait : Fragment(), AdapterView.OnItemSelectedListener {
    private lateinit var _binding: FragmentHomePortraitBinding

    protected lateinit var _offlineBlock: LinearLayout
    protected lateinit var realtimeTracking: RealTimeTracking
    protected lateinit var behaviorCardTitle: TextView
    protected lateinit var behaviorCard: CardView
    protected lateinit var spinner: Spinner
    protected lateinit var spinnerValues: Array<String>
    protected lateinit var loading: ProgressBar
    protected lateinit var noStudents: LinearLayout
    protected lateinit var interval: View
    protected lateinit var studentAdapter: ArrayAdapter<String>
    protected var loaded = false
    protected var onReload: () -> Unit = {
        if(loaded) {
            requireActivity().runOnUiThread {
                synchronized(this) {
                    this.loadStudents()
                    if(TrackingTargets.instance().items.size > 0) {
                        spinner.visibility = View.VISIBLE
                    } else {
                        spinner.visibility = View.GONE
                    }
                    loading.visibility = View.GONE
                }
            }
        }
    }

    // This property is only valid between onCreateView and
    // onDestroyView.
    private val binding get() = _binding

    companion object {
        const val TAG = "HomeFragment"
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val targets = TrackingTargets.instance()

        targets.onStudentsLoaded.add(this.onReload)
    }

    override fun onDestroy() {
        val targets = TrackingTargets.instance()
        targets.onStudentsLoaded.remove(this.onReload)
        super.onDestroy()
    }

    override fun onCreateView(
            inflater: LayoutInflater,
            container: ViewGroup?,
            savedInstanceState: Bundle?
    ): View {
        loaded = false
        super.onCreateView(inflater, container, savedInstanceState)

        _binding = FragmentHomePortraitBinding.inflate(inflater, container, false)

        val root: View = binding.root

        behaviorCard = binding.behaviorCard
        behaviorCardTitle = binding.behaviorCardTitle
        behaviorCard.visibility = View.GONE
        behaviorCardTitle.visibility = View.GONE

        val targets = TrackingTargets.instance()
        spinnerValues = targets.items.map { it.name }.toTypedArray()
        Log.i("HomeFragment", "Spinner values ${spinnerValues.count()}")

        spinner = binding.studentSpinner

        studentAdapter = ArrayAdapter(requireActivity().applicationContext, R.layout.student_dropdown_item, spinnerValues)
        val targetName = targets.selected?.name
        val spinnerIndex = spinnerValues.indexOfFirst { it == targetName }
        spinner.adapter = studentAdapter
        spinner.setSelection( if(spinnerIndex == -1) 0 else spinnerIndex )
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

        interval = binding.homeTimer

        loading = binding.loading
        loading.visibility = if(targets.loaded) { View.VISIBLE } else { View.GONE }
        noStudents = binding.noStudentsLoaded
        noStudents.visibility = View.GONE

        // Set up the scan student QR button
        val scanStudentQRButton = root.findViewById<Button>(R.id.scan_student_qr_button)
        scanStudentQRButton?.setOnClickListener {
            findNavController().navigate(R.id.action_navigation_home_to_QRCodeScanner)
        }

        loaded = true

        return root
    }

    override fun onViewCreated(view: View, savedInstanceState: Bundle?) {
        super.onViewCreated(view, savedInstanceState)
        
        // Access child fragments after view is created to avoid the IllegalArgumentException
        realtimeTracking = (childFragmentManager.findFragmentById(R.id.behavior_list)) as RealTimeTracking
        
        // Programmatically add the HomeTimer fragment to avoid the class attribute issue
//        val homeTimerFragment = HomeTimer.newInstance()
//        childFragmentManager.beginTransaction()
//            .replace(R.id.interval_tracking, homeTimerFragment)
//            .commitNow()
        
        val targets = TrackingTargets.instance()
        
        if(targets.selected == null) {
            realtimeTracking.reloadBehaviors()
        }

        targets.onStudentsLoaded.add(onReload)
        if(targets.loaded) {
            this.loadStudents()
            realtimeTracking.reloadBehaviors()
        }
    }

    protected fun loadStudents() {
        val targets = TrackingTargets.instance()

        val spinnerValuesMap = targets.items.map { it.name }.toTypedArray()
        val studentAdapterAdp = ArrayAdapter(
            requireActivity().applicationContext,
            R.layout.student_dropdown_item,
            spinnerValuesMap
        )
        spinner.adapter = studentAdapterAdp
        val targetName = targets.selected?.name
        val spinnerIndex = spinnerValues.indexOfFirst { it == targetName }

        val studentIndex =  if(spinnerIndex == -1) 0 else spinnerIndex
        spinner.setSelection(studentIndex)
        this.loadStudent(studentIndex)

        if(targets.loaded) {
            if (targets.items.size == 0) {
                noStudents.visibility = View.VISIBLE
            } else {
                noStudents.visibility = View.GONE
            }
            loading.visibility = View.GONE
        } else {
            loading.visibility = View.VISIBLE
        }
        if(targets.isOffline) {
            _offlineBlock.visibility = View.VISIBLE
        } else {
            _offlineBlock.visibility = View.GONE
        }

        if(targets.intervalPrompt) {
            interval.visibility = View.VISIBLE
        } else {
            interval.visibility = View.GONE
        }

    }

    override fun onItemSelected(parent: AdapterView<*>?, view: View?, position: Int, id: Long) {
        if(!loaded) {
            return
        }
        Log.i("HomeFragment", "Item selected at $position")

        this.loadStudent(position)
    }

    private fun loadStudent(position: Int) {
        val targets = TrackingTargets.instance()
        if(targets.items.count() <= position || position < 0) {
            return
        }

        val student = targets.items[position]
        targets.selectedId = student.localId
        realtimeTracking.reloadBehaviors()

        if(student.behaviors.isNotEmpty()) {
            behaviorCardTitle.visibility = View.VISIBLE
            behaviorCard.visibility = View.VISIBLE
        } else {
            behaviorCardTitle.visibility = View.GONE
            behaviorCard.visibility = View.GONE
        }
    }

    override fun onNothingSelected(parent: AdapterView<*>?) {
        Log.i("HomeFragment", "Nothing selected")
    }
}