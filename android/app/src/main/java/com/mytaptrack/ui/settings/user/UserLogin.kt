package com.mytaptrack.ui.settings.user

import android.app.AlertDialog
import android.os.Bundle
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.view.inputmethod.EditorInfo
import android.widget.Button
import android.widget.EditText
import androidx.fragment.app.Fragment
import androidx.navigation.fragment.findNavController
import com.amplifyframework.auth.AuthProvider
import com.amplifyframework.auth.options.AuthSignInOptions
import com.amplifyframework.core.Amplify
import com.google.firebase.logger.Logger
import com.mytaptrack.R

/**
 * A simple [Fragment] subclass.
 * Use the [UserLogin.newInstance] factory method to
 * create an instance of this fragment.
 */
class UserLogin : Fragment() {
    private lateinit var emailEdit: EditText
    private lateinit var passwordEdit: EditText
    private var logger = Logger.getLogger("UserLogin")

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
        val root = inflater.inflate(R.layout.fragment_user_login, container, false)

        emailEdit = root.findViewById(R.id.user_login_email)
        passwordEdit = root.findViewById(R.id.user_login_password)

        val signInButton = root.findViewById<Button>(R.id.user_login_sign_in)

        passwordEdit.setOnEditorActionListener { _, actionId, _ ->
            if(actionId == EditorInfo.IME_ACTION_DONE) {
                authenticate()
                true
            }

            false
        }
        signInButton.setOnClickListener {
            authenticate()
        }

        val googleButton = root.findViewById<Button>(R.id.user_login_google)

        googleButton.setOnClickListener {
            Amplify.Auth.signOut {  }
            val navController = findNavController()

            this.activity?.let { it1 ->
                Amplify.Auth.signInWithSocialWebUI(AuthProvider.google(), it1, {
                    this.activity?.runOnUiThread {
                        navController.navigateUp()
                    }
                }, { err ->
                    logger.error(err.message!!)
                })
            }
        }

        return root
    }

    private fun authenticate() {
        val navController = findNavController()

        Amplify.Auth.signOut {  }
        val email = emailEdit.text.toString()
        val pass = passwordEdit.text.toString()
        Amplify.Auth.signIn(email, pass, {
            this.activity?.runOnUiThread {
                navController.navigateUp()
            }
        }, {
            println("Error loading user " + it.message)

            this.activity?.runOnUiThread {
                AlertDialog.Builder(this.context)
                    .setTitle("Error")
                    .setMessage("Error: " + it.message)
                    .setCancelable(false)
                    .setPositiveButton("OK") { dialog, _ ->
                        dialog.dismiss()
                    }
                    .create()
                    .show()
            }
        })
    }

    companion object {
        /**
         * Use this factory method to create a new instance of
         * this fragment using the provided parameters.
         *
         * @return A new instance of fragment UserLogin.
         */
        // TODO: Rename and change types and number of parameters
        @JvmStatic
        fun newInstance() =
            UserLogin().apply {
                arguments = Bundle().apply {
                }
            }
    }
}