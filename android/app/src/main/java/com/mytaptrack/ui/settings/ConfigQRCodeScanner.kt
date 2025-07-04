package com.mytaptrack.ui.settings

import android.os.Bundle
import android.util.Log
import androidx.fragment.app.Fragment
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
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

    override fun onCreateView(
        inflater: LayoutInflater, container: ViewGroup?,
        savedInstanceState: Bundle?
    ): View? {
        val root = inflater.inflate(R.layout.fragment_q_r_code_scanner, container, false)
        val scannerView = root.findViewById<CodeScannerView>(R.id.scanner_view)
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
                try {
                    val decodedText: String = result.text
                    
                    // Try to parse as JSON first
                    try {
                        if(decodedText.startsWith("mytaptrack://config?")) {
                            val sysConfig = SystemConfig.instance()
                            sysConfig.setConfig(decodedText)

                            if (sysConfig.validConfig) {
                                // This appears to be a configuration QR code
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
                                        }
                                    } catch (e: Exception) {
                                        Log.e(TAG, "Error while connecting to server", e)
                                    }
                                }.start()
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
                            }
                        }
                    } catch (e: Exception) {
                        // Not a JSON configuration, try as token
                        Log.d(TAG, "Not a configuration QR code, trying as token")
                    }
                } catch (e: Exception) {
                    Log.e(TAG, "Error processing QR code: ${e.message}")
                }
            }
        }

        codeScanner.errorCallback = ErrorCallback {
            requireActivity().runOnUiThread {
                Log.e(TAG, "Camera initialization error: ${it.message}")
            }
        }

        scannerView.setOnClickListener {
            codeScanner.startPreview()
        }

        codeScanner.startPreview()

        return root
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