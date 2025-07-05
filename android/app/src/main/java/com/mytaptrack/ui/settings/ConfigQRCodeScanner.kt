package com.mytaptrack.ui.settings

import android.os.Bundle
import android.util.Log
import androidx.fragment.app.Fragment
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import androidx.navigation.fragment.findNavController
import com.budiyev.android.codescanner.AutoFocusMode
import com.budiyev.android.codescanner.CodeScanner
import com.budiyev.android.codescanner.CodeScannerView
import com.budiyev.android.codescanner.DecodeCallback
import com.budiyev.android.codescanner.ErrorCallback
import com.budiyev.android.codescanner.ScanMode
import com.mytaptrack.R
import com.mytaptrack.models.SystemConfig
import com.mytaptrack.models.TrackingTargets
import androidx.core.net.toUri
import com.mytaptrack.models.apis.ApiClient

class ConfigQRCodeScanner : Fragment() {

    private lateinit var codeScanner: CodeScanner
    private lateinit var errorLayout: LinearLayout
    private lateinit var errorMessage: TextView
    private lateinit var tryAgainButton: Button

    override fun onCreateView(
        inflater: LayoutInflater, container: ViewGroup?,
        savedInstanceState: Bundle?
    ): View? {
        val root = inflater.inflate(R.layout.fragment_q_r_code_scanner, container, false)
        val scannerView = root.findViewById<CodeScannerView>(R.id.scanner_view)
        errorLayout = root.findViewById(R.id.error_layout)
        errorMessage = root.findViewById(R.id.error_message)
        tryAgainButton = root.findViewById(R.id.try_again_button)
        
        codeScanner = CodeScanner(requireContext(), scannerView)

        // Scanner configuration
        codeScanner.camera = CodeScanner.CAMERA_BACK
        codeScanner.formats = CodeScanner.ALL_FORMATS
        codeScanner.autoFocusMode = AutoFocusMode.SAFE
        codeScanner.scanMode = ScanMode.SINGLE
        codeScanner.isAutoFocusEnabled = true
        codeScanner.isFlashEnabled = false

        codeScanner.decodeCallback = DecodeCallback { result ->
            requireActivity().runOnUiThread {
                processQRCode(result.text)
            }
        }

        codeScanner.errorCallback = ErrorCallback {
            requireActivity().runOnUiThread {
                Log.e(TAG, "Camera initialization error: ${it.message}")
                showError("Camera error: ${it.message}")
            }
        }

        tryAgainButton.setOnClickListener {
            hideError()
            codeScanner.startPreview()
        }

        scannerView.setOnClickListener {
            codeScanner.startPreview()
        }

        codeScanner.startPreview()

        return root
    }

    private fun processQRCode(decodedText: String) {
        try {
            var processed = false
            
            if(decodedText.startsWith("mytaptrack://config?")) {
                val sysConfig = SystemConfig.instance()
                val originalValidConfig = sysConfig.validConfig
                
                if(sysConfig.setConfig(decodedText)) {
                    // This appears to be a valid configuration QR code
                    Thread {
                        try {
                            val serverConfig = ApiClient.instance().getServerConfig()
                            if (serverConfig != null) {
                                sysConfig.configureAmplify(
                                    serverConfig,
                                    requireContext()
                                )
                                sysConfig.save()
                                requireActivity().runOnUiThread {
                                    Log.i(TAG, "Configuration updated successfully")
                                    findNavController().navigate(R.id.navigation_home)
                                }
                                processed = true
                            }
                        } catch (e: Exception) {
                            Log.e(TAG, "Error while connecting to server", e)
                            requireActivity().runOnUiThread {
                                showError("Failed to connect to server. Please check your internet connection and try again.")
                            }
                        }
                    }.start()
                } else {
                    showError("Invalid configuration QR code. Please scan a valid mytaptrack® configuration QR code.")
                }
            } else if(decodedText.startsWith("mytaptrack://student?")) {
                val token = decodedText.toUri().getQueryParameter("token")
                if(token != null) {
                    TrackingTargets.instance().addToken(token) {
                        requireActivity().runOnUiThread {
                            // Navigate back
                            findNavController().navigate(R.id.navigation_home)
                        }
                    }
                    processed = true
                } else {
                    showError("Invalid student QR code. Please scan a valid student QR code.")
                }
            } else {
                showError("Unrecognized QR code format. Please scan a valid mytaptrack® QR code.")
            }
            
            // If not processed, the error message was already shown
        } catch (e: Exception) {
            Log.e(TAG, "Error processing QR code: ${e.message}")
            showError("Error processing QR code. Please try again.")
        }
    }

    private fun showError(message: String) {
        errorMessage.text = message
        errorLayout.visibility = View.VISIBLE
    }

    private fun hideError() {
        errorLayout.visibility = View.GONE
    }

    override fun onResume() {
        super.onResume()
        codeScanner.startPreview()
    }

    override fun onPause() {
        codeScanner.releaseResources()
        super.onPause()
    }

    companion object {
        private const val TAG = "QRCodeScanner"

        @JvmStatic
        fun newInstance() = ConfigQRCodeScanner()
    }
}