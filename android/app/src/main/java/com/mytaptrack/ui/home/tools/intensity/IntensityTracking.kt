package com.mytaptrack.ui.home.tools.intensity

import android.os.Bundle
import androidx.fragment.app.Fragment
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.Button
import android.widget.TextView
import androidx.navigation.fragment.findNavController
import com.google.android.material.slider.Slider
import com.mytaptrack.R
import com.mytaptrack.models.IMttBehavior
import com.mytaptrack.models.IMttTarget
import com.mytaptrack.models.TrackingTargets

// TODO: Rename parameter arguments, choose names that match
// the fragment initialization parameters, e.g. ARG_ITEM_NUMBER
private const val ARG_PARAM1 = "param1"
private const val ARG_PARAM2 = "param2"

/**
 * A simple [Fragment] subclass.
 * Use the [IntensityTracking.newInstance] factory method to
 * create an instance of this fragment.
 */
class IntensityTracking : Fragment() {
    var behavior: IMttBehavior? = null
    var student: IMttTarget? = null
    lateinit var slider: Slider
    lateinit var textArea: TextView

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val nav = findNavController()
        var studentId: Int = -1
        var behaviorId: String? = null
        arguments?.let {
            studentId = it.getInt("studentId")
            behaviorId = it.getString("behaviorId")
        }

        if(studentId == -1 || behaviorId == null) {
            nav.navigateUp()
            return
        }

        var targets = TrackingTargets.instance()
        student = targets.items.firstOrNull {
            it.localId == studentId
        }

        if(student?.abc == null) {
            nav.navigateUp()
            return
        }

        behavior = student!!.behaviors.firstOrNull {
            it.id == behaviorId
        }

        if(behavior == null) {
            nav.navigateUp()
            return
        }
    }

    override fun onCreateView(
        inflater: LayoutInflater, container: ViewGroup?,
        savedInstanceState: Bundle?
    ): View? {
        val view = inflater.inflate(R.layout.fragment_intensity_tracking, container, false)
        val nav = findNavController()

        textArea = view.findViewById<TextView>(R.id.intensity_display_value)
        textArea.text = "1"

        slider = view.findViewById<Slider>(R.id.intensity_slider)
        slider.valueTo = behavior!!.maxIntensity.toFloat()
        slider.value = 1F
        slider.addOnChangeListener { _, value, _ ->
            if(behavior != null) {
                behavior!!.intensity = value.toInt()
                textArea.text = behavior!!.intensity.toString()
            }
        }
        behavior!!.intensity = 1

        var next = view.findViewById<Button>(R.id.next)
        next.setOnClickListener {
            nav.navigate(R.id.action_intensityTracking2_to_antecedentView)
        }

        var complete = view.findViewById<Button>(R.id.complete)
        complete.setOnClickListener {
            behavior!!.trackEvent()
            nav.navigateUp()
        }

        var cancel = view.findViewById<Button>(R.id.cancel)
        cancel.setOnClickListener {

        }

        if(behavior!!.isAbc) {
            next.visibility = View.VISIBLE
            complete.visibility = View.GONE
        } else {
            next.visibility = View.GONE
            complete.visibility = View.VISIBLE
        }

        return view
    }

    companion object {
        /**
         * Use this factory method to create a new instance of
         * this fragment using the provided parameters.
         *
         * @param param1 Parameter 1.
         * @param param2 Parameter 2.
         * @return A new instance of fragment IntensityTracking.
         */
        // TODO: Rename and change types and number of parameters
        @JvmStatic
        fun newInstance(param1: String, param2: String) =
            IntensityTracking().apply {
                arguments = Bundle().apply {
                    putString(ARG_PARAM1, param1)
                    putString(ARG_PARAM2, param2)
                }
            }
    }
}