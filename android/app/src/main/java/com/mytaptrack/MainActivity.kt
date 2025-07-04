package com.mytaptrack

import android.Manifest
import android.annotation.SuppressLint
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Bundle
import android.provider.Settings
import android.util.Log
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.navigation.NavController
import androidx.navigation.fragment.NavHostFragment
import androidx.navigation.ui.AppBarConfiguration
import androidx.navigation.ui.setupActionBarWithNavController
import androidx.navigation.ui.setupWithNavController
import com.google.android.material.bottomnavigation.BottomNavigationView
import com.google.firebase.FirebaseApp
import com.google.firebase.messaging.FirebaseMessaging
import com.mytaptrack.databinding.ActivityMainBinding
import com.mytaptrack.models.apis.ApiClient
import com.mytaptrack.models.FileUtils
import com.mytaptrack.models.SystemConfig
import com.mytaptrack.models.TrackingTargets
import com.mytaptrack.models.apis.DataSendManager
import com.mytaptrack.models.apis.QLClient

class MainActivity : AppCompatActivity() {

    private lateinit var binding: ActivityMainBinding
    private lateinit var navController: NavController

    @SuppressLint("SourceLockedOrientationActivity")
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val userPreferences = getSharedPreferences("UserInfo", 0)
        FileUtils.create(userPreferences)
        val config = SystemConfig.instance()
        config.loadConfig(applicationContext)

        val apiClient = ApiClient.instance()
        apiClient.deviceId = Settings.Secure.getString(contentResolver, Settings.Secure.ANDROID_ID)
        apiClient.deviceName = "No Name"

        DataSendManager.instance.activity = this

        val qlClient = QLClient.getInstance()
        qlClient.context = applicationContext

        Log.i(TAG, "DeviceId: ${apiClient.deviceId}")

        FirebaseApp.initializeApp(this)
        FirebaseMessaging.getInstance().token.addOnCompleteListener {
            if (!it.isSuccessful) {
                val targetsInst = TrackingTargets.instance()
                if(!targetsInst.loaded) {
                    targetsInst.load(this)
                }
                return@addOnCompleteListener
            }
            val token = it.result //this is the token retrieved
            apiClient.token = token
            val targetsInst = TrackingTargets.instance()
            if(!targetsInst.loaded) {
                targetsInst.load(this)
            }
        }

        binding = ActivityMainBinding.inflate(layoutInflater)
        setContentView(binding.root)

        val navView: BottomNavigationView = binding.navView

        val navFragment = supportFragmentManager.findFragmentById(R.id.nav_host_fragment_activity_main) as NavHostFragment
        navController = navFragment.navController

        DataSendManager.instance.onSent { remaining ->
            if(remaining > 0) {
                val sentBadge = navView.getOrCreateBadge(R.id.navigation_sent)
                sentBadge.number = remaining
            } else {
                navView.removeBadge(R.id.navigation_sent)
            }
        }

        val metrics = applicationContext.resources.displayMetrics!!

        val xInches = metrics.widthPixels / metrics.xdpi
        if(xInches <= 2) {
            TrackingTargets.instance().compact = true
        }

        // Passing each menu ID as a set of Ids because each
        // menu should be considered as top level destinations.
        val appBarConfiguration = AppBarConfiguration(setOf(
            R.id.navigation_home, R.id.navigation_sent, R.id.navigation_settings))
        setupActionBarWithNavController(navController, appBarConfiguration)
        navView.setupWithNavController(navController)

        if (!isCameraPermissionGranted()) {
            ActivityCompat.requestPermissions(
                this,
                arrayOf(Manifest.permission.CAMERA),
                PERMISSION_CAMERA_REQUEST
            )
        }

        // Handle deep link if present
        handleIntent(intent)

        // Check if configuration exists and camera permission is granted
        if (!SystemConfig.instance().validConfig) {
            // Navigate to QR scanner if no valid configuration
            navController.navigate(R.id.ConfigQRCodeScanner)
        }
    }

//    override fun onNewIntent(intent: Intent?) {
//        super.onNewIntent(intent)
//        handleIntent(intent)
//    }

    private fun handleIntent(intent: Intent?) {
        if (intent?.action == Intent.ACTION_VIEW) {
            val uri = intent.data
            if (uri != null) {
                when (uri.host) {
                    "config" -> handleConfigUrl(uri)
                    "student" -> handleStudentUrl(uri)
                    "settings" -> handleSettingsUrl(uri)
                }
            }
        }
    }

    private fun handleConfigUrl(uri: Uri) {
        try {

            if (SystemConfig.instance().setConfig(uri.toString())) {
                SystemConfig.instance().save()
                // Navigate to home if config is valid
                navController.navigate(R.id.navigation_home)
            } else {
                showError("Failed to set configuration")
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error handling config URL", e)
            showError("Error processing configuration URL")
        }
    }

    private fun handleSettingsUrl(uri: Uri) {
        try {
            if (SystemConfig.instance().setConfig(uri.toString())) {
                SystemConfig.instance().save()
                // Navigate to settings if config is valid
                navController.navigate(R.id.navigation_settings)
            } else {
                showError("Failed to set configuration")
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error handling settings URL", e)
            showError("Error processing settings configuration URL")
        }
    }

    private fun handleStudentUrl(uri: Uri) {
        try {
            val token = uri.getQueryParameter("token")
            if (token.isNullOrEmpty()) {
                showError("Invalid student URL: Missing token parameter")
                return
            }

            // Add token to tracking targets
            TrackingTargets.instance().addToken(token) {
                this.runOnUiThread {
                    navController.navigate(R.id.navigation_home)
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error handling student URL", e)
            showError("Error processing student token")
        }
    }

    private fun showError(message: String) {
        // Show error message to user using Toast
        Toast.makeText(this, message, Toast.LENGTH_LONG).show()
    }

    override fun onSupportNavigateUp(): Boolean {
        return navController.navigateUp() || super.onSupportNavigateUp()
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<String>,
        grantResults: IntArray
    ) {
        if (requestCode == PERMISSION_CAMERA_REQUEST) {
            if (isCameraPermissionGranted()) {
                // Check configuration again and navigate to QR scanner if needed
            } else {
                Log.e(TAG, "no camera permission")
                // TODO: Show error message to user about needing camera permission
            }
        }
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
    }

    private fun isCameraPermissionGranted(): Boolean {
        return ContextCompat.checkSelfPermission(
            baseContext,
            Manifest.permission.CAMERA
        ) == PackageManager.PERMISSION_GRANTED
    }

    companion object {
        private const val TAG = "MainActivity"
        private const val PERMISSION_CAMERA_REQUEST = 1
    }
}