package com.mytaptrack.ui.settings.student

import android.os.Bundle
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import androidx.fragment.app.Fragment
import com.mytaptrack.R

/**
 * A simple [Fragment] subclass.
 * Use the BehaviorListItem.newInstance factory method to
 * create an instance of this fragment.
 */
class BehaviorListItem : Fragment() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        arguments?.let {
        }
    }

    override fun onCreateView(
        inflater: LayoutInflater, container: ViewGroup?,
        savedInstanceState: Bundle?
    ): View? {
        // Inflate the layout for this fragment
        return inflater.inflate(R.layout.fragment_behavior_list_item, container, false)
    }

    companion object {
        @JvmStatic
        fun newInstance() =
            BehaviorListItem().apply {
                arguments = Bundle().apply {
                }
            }
    }
}