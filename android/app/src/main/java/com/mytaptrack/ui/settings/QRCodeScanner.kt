package com.mytaptrack.ui.settings

import android.os.Bundle
import android.util.Log
import androidx.fragment.app.Fragment
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.Button
import android.widget.LinearLayout
import androidx.navigation.fragment.findNavController
import com.budiyev.android.codescanner.AutoFocusMode
import com.budiyev.android.codescanner.CodeScanner
import com.budiyev.android.codescanner.CodeScannerView
import com.budiyev.android.codescanner.DecodeCallback
import com.budiyev.android.codescanner.ErrorCallback
import com.budiyev.android.codescanner.ScanMode
import com.mytaptrack.R
import com.mytaptrack.models.TrackingTargets

class QRCodeScanner : Fragment() {
    // TODO: Rename and change types of parameters
    private val TAG = "QRCodeScanner"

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
        val root = inflater.inflate(R.layout.fragment_q_r_code_scanner, container, false)
        val scannerView = root.findViewById<CodeScannerView>(R.id.scanner_view)
        val codeScanner = CodeScanner(this.requireContext(), scannerView)
        val targets = TrackingTargets.instance()

        // Parameters (default values)
        codeScanner.camera = CodeScanner.CAMERA_BACK // or CAMERA_FRONT or specific camera id
        codeScanner.formats = CodeScanner.ALL_FORMATS // list of type BarcodeFormat,
        // ex. listOf(BarcodeFormat.QR_CODE)
        codeScanner.autoFocusMode = AutoFocusMode.SAFE // or CONTINUOUS
        codeScanner.scanMode = ScanMode.SINGLE // or CONTINUOUS or PREVIEW
        codeScanner.isAutoFocusEnabled = true // Whether to enable auto focus or not
        codeScanner.isFlashEnabled = false // Whether to enable flash or not

        // Callbacks
        codeScanner.decodeCallback = DecodeCallback {
            this.requireActivity().runOnUiThread {
                Log.e(TAG, "Scan result: ${it.text}")
            }

            val code = it.text
            targets.addToken(code) {
                this.requireActivity().runOnUiThread {
                    codeScanner.stopPreview()
                    findNavController().navigateUp()
                }
            }
        }
        codeScanner.errorCallback = ErrorCallback { // or ErrorCallback.SUPPRESS
            this.requireActivity().runOnUiThread {
                Log.e(TAG, "Camera initialization error: ${it.message}")
            }
        }
        scannerView.setOnClickListener {
        }

        if(false) {
            targets.addToken("U2FsdGVkX1+sV/lB03hF5/VR0Gq6VDYwWoUYWwZSFM1diw7EDg8BDDX0bTefQz7Y9EIg/ZYao9nDixvrJiABZiRJX77UOGJq0ExPCWIESI2VsFprPfxtUMpBefu5AMiTJ8YZCGZXJ4fw/vkP6r84DQ==") {
                this.requireActivity().runOnUiThread(Runnable {
                    findNavController().navigateUp()
                })
            }
        } else {
            codeScanner.startPreview()
        }

        return root
    }

    companion object {
        @JvmStatic
        fun newInstance(param1: String, param2: String) =
            QRCodeScanner().apply {
                arguments = Bundle().apply {
                }
            }
    }
}