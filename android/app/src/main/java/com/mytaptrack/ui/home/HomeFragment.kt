package com.mytaptrack.ui.home

import android.content.res.Configuration
import android.os.Bundle
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import androidx.fragment.app.Fragment
import androidx.fragment.app.FragmentContainerView
import com.mytaptrack.R
import com.mytaptrack.models.TrackingTargets

/**
 * A simple [Fragment] subclass.
 * Use the HomeFragment.newInstance factory method to
 * create an instance of this fragment.
 */
class HomeFragment : Fragment() {

    override fun onCreateView(
        inflater: LayoutInflater, container: ViewGroup?,
        savedInstanceState: Bundle?
    ): View? {
        // Inflate the layout for this fragment
        val root = inflater.inflate(R.layout.fragment_home, container, false)
        val currentOrientation = resources.configuration.orientation

        val landscape = root.findViewById<FragmentContainerView>(R.id.landscapeView)
        val portrait = root.findViewById<FragmentContainerView>(R.id.portraitView)
        val noStudents = root.findViewById<FragmentContainerView>(R.id.noStudentsView)

        if(currentOrientation == Configuration.ORIENTATION_LANDSCAPE) {
            landscape.visibility = View.VISIBLE
            portrait.visibility = View.GONE
        } else {
            landscape.visibility = View.GONE
            portrait.visibility = View.VISIBLE
        }

        if (TrackingTargets.instance().items.size == 0) {
            landscape.visibility = View.GONE
            portrait.visibility = View.GONE
            noStudents.visibility = View.VISIBLE
        }

        TrackingTargets.instance().onLoadComplete {
            requireActivity().runOnUiThread {
                if(currentOrientation == Configuration.ORIENTATION_LANDSCAPE) {
                    landscape.visibility = View.VISIBLE
                    portrait.visibility = View.GONE
                } else {
                    landscape.visibility = View.GONE
                    portrait.visibility = View.VISIBLE
                }

                if (TrackingTargets.instance().items.size == 0) {
                    landscape.visibility = View.GONE
                    portrait.visibility = View.GONE
                    noStudents.visibility = View.VISIBLE
                }
            }
        }

        return root
    }
}