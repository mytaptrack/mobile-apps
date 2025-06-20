package com.mytaptrack.ui.home.tools.abc

import android.os.Bundle
import androidx.fragment.app.Fragment
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.Button
import android.widget.EditText
import androidx.core.os.bundleOf
import androidx.navigation.fragment.findNavController
import androidx.recyclerview.widget.LinearLayoutManager
import androidx.recyclerview.widget.RecyclerView
import com.mytaptrack.R
import com.mytaptrack.models.IMttBehavior
import com.mytaptrack.models.IMttTarget
import com.mytaptrack.models.TrackingTargets

class AntecedentView : Fragment() {
    lateinit var antecedentAdapter: ClickableTextListAdapter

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
            antecedentAdapter.submitList(student!!.abc!!.antecedents)
        }
    }

    override fun onCreateView(
        inflater: LayoutInflater, container: ViewGroup?,
        savedInstanceState: Bundle?
    ): View? {
        // Inflate the layout for this fragment
        val view = inflater.inflate(R.layout.fragment_abc_antecedent_view, container, false)
        val nav = findNavController()

        val other = view.findViewById<EditText>(R.id.antecedent_other)

        antecedentAdapter = ClickableTextListAdapter { value ->
            this.behavior!!.antecedent = value
            other.setText("")
            other.clearFocus()
        }

        other.setOnFocusChangeListener { v, hasFocus ->
            if(hasFocus) {
                antecedentAdapter.clearSelection()
            }
        }

        val nextButton = view.findViewById<Button>(R.id.next)
        nextButton.setOnClickListener {
            if(this.behavior!!.antecedent == "" && other.text.toString() == "") {
                // DO NOTHING
            } else {
                if(other.text.toString() != "") {
                    this.behavior!!.antecedent = other.text.toString()
                }
                nav.navigate(R.id.action_antecedentView_to_consequenceView2, bundleOf("studentId" to student!!.localId, "behaviorId" to behavior!!.id))
            }
        }

        val recyclerView = view.findViewById<RecyclerView>(R.id.antecedentsList)
        recyclerView.adapter = antecedentAdapter
        recyclerView.layoutManager = LinearLayoutManager(context)

        if(student?.abc == null) {
            this.antecedentAdapter.submitList(arrayListOf())
        } else {
            this.antecedentAdapter.submitList(student!!.abc!!.antecedents)
        }

        loaded = true
        return view
    }
}