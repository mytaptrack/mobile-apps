package com.mytaptrack.ui.home

import android.content.Context
import android.os.Bundle
import android.util.Log
import androidx.fragment.app.Fragment
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.view.inputmethod.EditorInfo
import android.view.inputmethod.InputMethodManager
import android.widget.EditText
import android.widget.ImageView
import androidx.navigation.fragment.findNavController
import com.mytaptrack.R
import com.mytaptrack.models.TrackingTargets
import com.mytaptrack.ui.home.HomePortrait.Companion.TAG

/**
 * A simple [Fragment] subclass.
 * Use the [HomeNotes.newInstance] factory method to
 * create an instance of this fragment.
 */
class HomeNotes : Fragment() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
    }

    override fun onCreateView(
        inflater: LayoutInflater, container: ViewGroup?,
        savedInstanceState: Bundle?
    ): View? {
        // Inflate the layout for this fragment
        val root = inflater.inflate(R.layout.fragment_home_notes, container, false)

        val targets = TrackingTargets.instance()
        val noteTextView = root.findViewById<EditText>(R.id.noteEditText)
        val noteCancel = root.findViewById<ImageView>(R.id.noteCancel)
        val notesAll = root.findViewById<ImageView>(R.id.notes_all)

        noteCancel.setOnClickListener {
            Log.i(TAG, "Clearing text and removing keyboard")
            noteTextView.text.clear()
            noteTextView.clearFocus()
            val imm = requireContext().getSystemService(Context.INPUT_METHOD_SERVICE) as InputMethodManager?
            imm!!.hideSoftInputFromWindow(noteTextView.windowToken, 0)
        }

        notesAll.setOnClickListener {
            findNavController().navigate(R.id.action_navigation_home_to_messagesFragment)
        }
        notesAll.visibility = View.GONE

        noteTextView.setOnEditorActionListener { textView, actionId, _ ->
            if (actionId == EditorInfo.IME_ACTION_SEND) {

                targets.selected!!.sendNotes(textView.text.toString()) {}
                noteTextView.text.clear()
                noteTextView.clearFocus()
                val imm = requireContext().getSystemService(Context.INPUT_METHOD_SERVICE) as InputMethodManager?
                imm!!.hideSoftInputFromWindow(noteTextView.windowToken, 0)
                true
            } else {
                false
            }
        }
        return root
    }

    companion object {
        @JvmStatic
        fun newInstance() =
            HomeNotes().apply {
                arguments = Bundle().apply {
                }
            }
    }
}