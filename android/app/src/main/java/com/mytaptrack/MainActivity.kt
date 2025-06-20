package com.mytaptrack

import android.Manifest
import android.annotation.SuppressLint
import android.content.pm.ActivityInfo
import android.content.pm.PackageManager
import android.content.res.Configuration
import android.os.Bundle
import android.provider.Settings
import android.util.Log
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
import com.mytaptrack.models.MttUser
import com.mytaptrack.models.apis.QLClient
import com.mytaptrack.models.TrackingTargets
import com.mytaptrack.models.apis.DataSendManager
import kotlin.math.sqrt


class MainActivity : AppCompatActivity() {

    private lateinit var binding: ActivityMainBinding
    private lateinit var navController: NavController

    @SuppressLint("SourceLockedOrientationActivity")
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val userPreferences = getSharedPreferences("UserInfo", 0)
        FileUtils.create(userPreferences)
        val apiClient = ApiClient.instance()
        apiClient.deviceId = Settings.Secure.getString(contentResolver, Settings.Secure.ANDROID_ID)
        apiClient.deviceName = "No Name"

        DataSendManager.instance.activity = this

        val qlClient = QLClient.getInstance()
        qlClient.context = applicationContext

        val targets = TrackingTargets.instance()
        targets.context = applicationContext

        // Initialize user by fetching it
        val user = targets.user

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

        val yInches = metrics.heightPixels / metrics.ydpi
        val xInches = metrics.widthPixels / metrics.xdpi
        val diagonalInches = sqrt((xInches * xInches + yInches * yInches).toDouble())
        if (diagonalInches >= 6.5) {
            // 6.5inch device or bigger
        } else {
//            requestedOrientation = ActivityInfo.SCREEN_ORIENTATION_PORTRAIT
        }
        if(xInches <= 2) {
            TrackingTargets.instance().compact = true
        }

        // Passing each menu ID as a set of Ids because each
        // menu should be considered as top level destinations.
        val appBarConfiguration = AppBarConfiguration(setOf(
            R.id.navigation_home, R.id.navigation_sent, R.id.navigation_settings))
        setupActionBarWithNavController(navController, appBarConfiguration)
        navView.setupWithNavController(navController)

        if (isCameraPermissionGranted()) {
            // startCamera
        } else {
            ActivityCompat.requestPermissions(
                this,
                arrayOf(Manifest.permission.CAMERA),
                PERMISSION_CAMERA_REQUEST
            )
        }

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
                // start camera
            } else {
                Log.e(TAG, "no camera permission")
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