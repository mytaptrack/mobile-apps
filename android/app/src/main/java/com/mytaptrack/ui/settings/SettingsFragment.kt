package com.mytaptrack.ui.settings

import android.os.Bundle
import android.util.Log
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.*
import androidx.fragment.app.Fragment
import androidx.navigation.NavOptions
import androidx.navigation.fragment.findNavController
import androidx.recyclerview.widget.LinearLayoutManager
import androidx.recyclerview.widget.RecyclerView
import com.amplifyframework.core.Amplify
import com.budiyev.android.codescanner.*
import com.mytaptrack.R
import com.mytaptrack.databinding.FragmentSettingsBinding
import com.mytaptrack.models.TrackingTargets


class SettingsFragment : Fragment() {

    private var _binding: FragmentSettingsBinding? = null
    private var _studentListAdapter: StudentSettingsList? = null

    companion object {
        private const val TAG = "Settings"
    }

    // This property is only valid between onCreateView and
    // onDestroyView.
    private val binding get() = _binding!!

    override fun onCreateView(
            inflater: LayoutInflater,
            container: ViewGroup?,
            savedInstanceState: Bundle?
    ): View {
//        val notificationsViewModel =
//                ViewModelProvider(this).get(SettingsViewModel::class.java)

        _binding = FragmentSettingsBinding.inflate(inflater, container, false)
        val root: View = binding.root
        var navController = findNavController()

        val targets = TrackingTargets.instance()
        this._studentListAdapter = StudentSettingsList(requireActivity(), navController)
        this._studentListAdapter!!.submitList(targets.items)

        targets.reload() { _ ->
            this.requireActivity().runOnUiThread {
                this._studentListAdapter!!.submitList(targets.items)
            }
        }

        val studentListRecyclerView = root.findViewById<RecyclerView>(R.id.studentSettingsList)
        studentListRecyclerView.adapter = this._studentListAdapter
        studentListRecyclerView.layoutManager = LinearLayoutManager(context)

        val scannerView = root.findViewById<CodeScannerView>(R.id.scanner_view)

        val scanQrCodeButton = root.findViewById<Button>(R.id.scanQrCodeButton)
        scanQrCodeButton.setOnClickListener {
            if(false) {
                targets.addToken("U2FsdGVkX1+sV/lB03hF5/VR0Gq6VDYwWoUYWwZSFM1diw7EDg8BDDX0bTefQz7Y9EIg/ZYao9nDixvrJiABZiRJX77UOGJq0ExPCWIESI2VsFprPfxtUMpBefu5AMiTJ8YZCGZXJ4fw/vkP6r84DQ==") {
                    this.requireActivity().runOnUiThread(Runnable {
                        _studentListAdapter!!.submitList(targets.items)
                    })
                }
            } else {
                findNavController().navigate(R.id.action_navigation_settings_to_QRCodeScanner)
            }
        }

        val reloadButton = root.findViewById<Button>(R.id.reloadStudents)
        reloadButton.setOnClickListener {
            val listAdapter = _studentListAdapter!!
            TrackingTargets.instance().reload {
                this.requireActivity().runOnUiThread {
                    listAdapter.submitList(targets.items)
                }
            }
        }

        var trackingToolsButton = root.findViewById<Button>(R.id.settings_trackingtools)
        trackingToolsButton.setOnClickListener {
            navController.navigate(R.id.action_navigation_settings_to_trackingTools)
        }

        var signInButton = root.findViewById<Button>(R.id.settings_sign_in)
        signInButton.setOnClickListener {
            navController.navigate(R.id.action_navigation_settings_to_userLogin)
        }

        var userAppInfoButton = root.findViewById<Button>(R.id.settings_user_details)
        userAppInfoButton.setOnClickListener {
            navController.navigate(R.id.action_navigation_settings_to_userDetails)
        }

        targets.user.onSignedInChange = { signedIn ->
            activity?.runOnUiThread {
                signInButton.visibility = if(signedIn) View.GONE else View.VISIBLE
            }
            targets.reload {
                val listAdapter = _studentListAdapter!!
                try {
                    this.requireActivity().runOnUiThread {
                        listAdapter.submitList(targets.items)
                    }
                } catch(_: Exception) {

                }
            }
        }

        return root
    }

    override fun onDestroyView() {
        super.onDestroyView()
        _binding = null
    }
}