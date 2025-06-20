package com.mytaptrack.ui.settings.user

import android.os.Bundle
import androidx.fragment.app.Fragment
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.Button
import android.widget.EditText
import android.widget.LinearLayout
import android.widget.TextView
import androidx.navigation.fragment.findNavController
import com.mytaptrack.R
import com.mytaptrack.models.TrackingTargets
import org.w3c.dom.Text

class UserDetails : Fragment() {
    lateinit var userLoginDetails: LinearLayout
    lateinit var email: EditText
    lateinit var displayName: EditText
    lateinit var firstName: EditText
    lateinit var lastName: EditText
    lateinit var login: Button
    lateinit var logout: Button
    lateinit var targets: TrackingTargets
    lateinit var appInfo: LinearLayout
    lateinit var appInfoName: EditText
    lateinit var qrNone: TextView

    private var loaded = false
    private var userDataLoaded = false

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        targets = TrackingTargets.instance()
        if(targets.user.signedIn) {
            targets.user.loadUser {
                userDataLoaded = true
                loadData()
            }
        } else {
            userDataLoaded = true
        }
    }

    override fun onCreateView(
        inflater: LayoutInflater, container: ViewGroup?,
        savedInstanceState: Bundle?
    ): View? {
        // Inflate the layout for this fragment
        val root = inflater.inflate(R.layout.fragment_user_details, container, false)
        val nav = findNavController()

        userLoginDetails = root.findViewById(R.id.user_info)
        email = root.findViewById(R.id.user_email)
        firstName = root.findViewById(R.id.user_first_name)
        lastName = root.findViewById(R.id.user_last_name)
        displayName = root.findViewById(R.id.user_display_name)

        login = root.findViewById<Button>(R.id.user_sign_in)
        logout = root.findViewById<Button>(R.id.user_sign_out)
        logout.setOnClickListener {
            TrackingTargets.instance().user.signout()
            userLoginDetails.visibility = View.GONE
            login.visibility = View.VISIBLE
        }
        login.setOnClickListener {
            nav.navigate(R.id.action_userDetails_to_userLogin)
        }

        appInfo = root.findViewById(R.id.app_details)
        appInfoName = root.findViewById(R.id.app_info_name)

        loaded = true
        loadData()

        return root
    }

    fun loadData() {
        targets = TrackingTargets.instance()
        if(!loaded || !userDataLoaded) {
            return
        }

        if(targets.user.signedIn) {
            userLoginDetails.visibility = View.VISIBLE
            login.visibility = View.GONE

            email.setText(targets.user.email!!)
            displayName.setText(targets.user.name)
            firstName.setText(targets.user.firstName)
            lastName.setText(targets.user.lastName)
        } else {
            userLoginDetails.visibility = View.GONE
            login.visibility = View.VISIBLE
        }

        if(targets.appName != null) {
            appInfo.visibility = View.VISIBLE
            appInfoName.setText(targets.appName)
        } else {
            appInfo.visibility = View.GONE
        }
    }

    companion object {
        /**
         * Use this factory method to create a new instance of
         * this fragment using the provided parameters.
         *
         * @param param1 Parameter 1.
         * @param param2 Parameter 2.
         * @return A new instance of fragment UserDetails.
         */
        // TODO: Rename and change types and number of parameters
        @JvmStatic
        fun newInstance() =
            UserDetails().apply {
                arguments = Bundle().apply {
                }
            }
    }
}