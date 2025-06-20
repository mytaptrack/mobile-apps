package com.mytaptrack.ui.home.tools.abc

import android.os.Bundle
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.Button
import android.widget.EditText
import androidx.fragment.app.Fragment
import androidx.navigation.fragment.findNavController
import androidx.recyclerview.widget.LinearLayoutManager
import androidx.recyclerview.widget.RecyclerView
import com.mytaptrack.R
import com.mytaptrack.models.IMttBehavior
import com.mytaptrack.models.IMttTarget
import com.mytaptrack.models.MttBehavior
import com.mytaptrack.models.TrackingTargets

class ConsequenceView : Fragment() {
    // TODO: Rename and change types of parameters
    lateinit var consequenceAdapter: ClickableTextListAdapter

    var loaded = false
    var behavior: IMttBehavior? = null
    var student: IMttTarget? = null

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

        if(loaded) {
            consequenceAdapter.submitList(student!!.abc!!.consequences)
        }
    }

    override fun onCreateView(
        inflater: LayoutInflater, container: ViewGroup?,
        savedInstanceState: Bundle?
    ): View? {
        val view = inflater.inflate(R.layout.fragment_abc_consequence_view, container, false)
        val nav = findNavController()

        val other = view.findViewById<EditText>(R.id.consequence_other)
        val trackButton = view.findViewById<Button>(R.id.track)
        trackButton.setOnClickListener {
            if(this.behavior!!.consequence == "" && other.text.toString() == "") {
                // Do Nothing
            } else {
                if(other.text.toString() != "") {
                    this.behavior!!.consequence = other.text.toString()
                }
                this.behavior!!.trackEvent()
                nav.navigateUp()
                nav.navigateUp()
            }
        }
        consequenceAdapter = ClickableTextListAdapter { value ->
            this.behavior!!.consequence = value
            other.setText("")
            other.clearFocus()
        }

        other.setOnFocusChangeListener { v, hasFocus ->
            if(hasFocus) {
                consequenceAdapter.clearSelection()
            }
        }

        // Inflate the layout for this fragment
        val recyclerView = view.rootView.findViewById<RecyclerView>(R.id.consequenceList)
        recyclerView.adapter = consequenceAdapter
        recyclerView.layoutManager = LinearLayoutManager(context)

        loaded = true
        if(student?.abc != null) {
            consequenceAdapter.submitList(student!!.abc!!.consequences)
        }
        return view
    }

    fun setBehavior(behavior: MttBehavior) {
        this.behavior = behavior
        if(this.consequenceAdapter != null) {
            this.consequenceAdapter!!.submitList(behavior.abc!!.consequences!!)
        }
    }

    companion object {
        /**
         * Use this factory method to create a new instance of
         * this fragment using the provided parameters.
         *
         * @return A new instance of fragment AntecedentView.
         */
        // TODO: Rename and change types and number of parameters
        @JvmStatic
        fun newInstance() =
            AntecedentView().apply {

            }
    }
}