package com.mytaptrack.ui.home

import android.os.Bundle
import androidx.fragment.app.Fragment
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.Button
import androidx.navigation.fragment.findNavController
import com.mytaptrack.R
import com.mytaptrack.models.TrackingTargets

// TODO: Rename parameter arguments, choose names that match
// the fragment initialization parameters, e.g. ARG_ITEM_NUMBER
private const val ARG_PARAM1 = "param1"
private const val ARG_PARAM2 = "param2"

/**
 * A simple [Fragment] subclass.
 * Use the [HomeNoStudents.newInstance] factory method to
 * create an instance of this fragment.
 */
class HomeNoStudents : Fragment() {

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
        val root = inflater.inflate(R.layout.fragment_home_no_students, container, false)
        
        // Wire up the scan student QR button
        val scanStudentQrButton = root.findViewById<Button>(R.id.scan_student_qr_button)
        scanStudentQrButton.setOnClickListener {
            findNavController().navigate(R.id.action_navigation_home_to_QRCodeScanner)
        }
        
        // Wire up the reload button
        val offlineReloadButton = root.findViewById<Button>(R.id.offline_reload)
        offlineReloadButton.setOnClickListener {
            TrackingTargets.instance().reload { targets ->
                // The callback will be handled by the parent fragment (HomeFragment)
                // which will update the UI visibility based on the loaded targets
            }
        }
        
        return root
    }

    companion object {
        /**
         * Use this factory method to create a new instance of
         * this fragment using the provided parameters.
         *
         * @return A new instance of fragment HomeNoStudents.
         */
        // TODO: Rename and change types and number of parameters
        @JvmStatic
        fun newInstance() =
            HomeNoStudents().apply {
                arguments = Bundle().apply {
                }
            }
    }
}