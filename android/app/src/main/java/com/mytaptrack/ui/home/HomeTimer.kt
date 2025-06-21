package com.mytaptrack.ui.home

import android.content.Context
import android.media.AudioManager
import android.media.ToneGenerator
import android.os.Bundle
import android.os.VibrationEffect
import android.os.VibratorManager
import androidx.fragment.app.Fragment
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.view.inputmethod.EditorInfo
import android.view.inputmethod.InputMethodManager
import android.widget.ArrayAdapter
import android.widget.EditText
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.Spinner
import android.widget.TextView
import com.mytaptrack.R
import com.mytaptrack.models.TrackingTargets
import androidx.core.view.isVisible
import androidx.core.view.isGone

class HomeTimer : Fragment() {
    private lateinit var editText: EditText
    private lateinit var spinner: Spinner
    private lateinit var settingsView: LinearLayout
    private lateinit var counterView: LinearLayout
    private lateinit var countDownText: TextView
    private var threadRunning: Boolean = false
    private var workerThread: Thread? = null

    private var onTargetsLoaded: () -> Unit = {
        this.setConfigurations()
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        arguments?.let {
        }
    }

    override fun onCreateView(
        inflater: LayoutInflater, container: ViewGroup?,
        savedInstanceState: Bundle?
    ): View? {
        val root = inflater.inflate(R.layout.fragment_home_timer, container, false)

        val targets = TrackingTargets.instance()

        counterView = root.findViewById(R.id.timerCounter)
        settingsView = root.findViewById(R.id.timerSettings)

        countDownText = root.findViewById(R.id.timerCountDownText)
        val context = requireContext()

        editText = root.findViewById(R.id.timerEditText)
        editText.setOnEditorActionListener { _, actionId, _ ->
            if (actionId == EditorInfo.IME_ACTION_DONE) {
                editText.clearFocus()
                val imm = context.getSystemService(Context.INPUT_METHOD_SERVICE) as InputMethodManager?
                imm!!.hideSoftInputFromWindow(editText.windowToken, 0)
                targets.intervalDuration = editText.text.toString()
            }
            false
        }

        spinner = root.findViewById(R.id.timerTypeSpinner)
        ArrayAdapter.createFromResource(
            context,
            R.array.timer_options,
            android.R.layout.simple_spinner_item
        ).also { adapter ->
            adapter.setDropDownViewResource(android.R.layout.simple_spinner_dropdown_item)
            // Apply the adapter to the spinner
            spinner.adapter = adapter
        }

        val playImage: ImageView = root.findViewById(R.id.play_interval)
        playImage.setOnClickListener {
            val counterType = spinner.selectedItem.toString()
            val interval = editText.text.toString()
            targets.intervalDuration = interval
            targets.intervalDurationType = counterType
            targets.intervalStartTime = System.currentTimeMillis()
            startTimer()
        }
        val stopImage: ImageView = root.findViewById(R.id.stop_interval)
        stopImage.setOnClickListener {
            settingsView.visibility = View.VISIBLE
            counterView.visibility = View.GONE
            threadRunning = false
            targets.intervalStartTime = null
        }

        if(targets.intervalStartTime != null) {
            startTimer()
        }

        if(targets.loaded) {
            this.setConfigurations()
        } else {
            targets.onStudentsLoaded.add(onTargetsLoaded)
        }

        return root
    }

    private fun setConfigurations() {
        requireActivity().runOnUiThread {
            val targets = TrackingTargets.instance()
            editText.setText(targets.intervalDuration)

            var selectedItemIndex = 0
            if(targets.intervalDurationType == "min") {
                selectedItemIndex = 1
            }
            spinner.setSelection(selectedItemIndex)

            if(targets.intervalStartTime == null) {
                settingsView.visibility = View.VISIBLE
                counterView.visibility = View.GONE
                threadRunning = false
            } else {
                settingsView.visibility = View.GONE
                counterView.visibility = View.VISIBLE
                startTimer()
            }
        }
    }

    override fun onDestroy() {
        if(threadRunning) {
            threadRunning = false
            while(workerThread != null) {
                Thread.sleep(100)
            }
        }
        val targets = TrackingTargets.instance()
        targets.onStudentsLoaded.remove(onTargetsLoaded)

        super.onDestroy()
    }

    private fun startTimer() {
        val targets = TrackingTargets.instance()
        if(workerThread != null || targets.intervalDuration == "") {
            return
        }
        val context = requireContext()
        settingsView.visibility = View.GONE
        counterView.visibility = View.VISIBLE

        val start = targets.intervalStartTime ?: System.currentTimeMillis()
        val counterType = targets.intervalDurationType

        var interval = targets.intervalDuration.toInt()
        if(counterType == "min") {
            interval *= 60
        }
        threadRunning = true
        var blink = 0
        workerThread = Thread {
            while (threadRunning) {
                val diff =
                    interval - (((System.currentTimeMillis() - start) / 1000) % interval) - 1
                val minutes = diff / 60
                val seconds = diff % 60
                requireActivity().runOnUiThread {
                    val countdownText = "$minutes:${"%02d".format(seconds)}"
                    countDownText.text = countdownText

                    if (minutes == 0L && seconds == 0L) {
                        blink = 6
                        if (targets.intervalVibrate) {
                            val vibrator =
                                context.getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as VibratorManager
                            vibrator.defaultVibrator.vibrate(
                                VibrationEffect.createOneShot(
                                    200,
                                    VibrationEffect.DEFAULT_AMPLITUDE
                                )
                            )
                        }
                        if (targets.intervalSound) {
                            val toneGen1 = ToneGenerator(AudioManager.STREAM_MUSIC, 100)
                            toneGen1.startTone(ToneGenerator.TONE_CDMA_PIP, 150)
                        }
                    }
                    if (blink > 0) {
                        if (blink % 2 == 0) {
                            counterView.setBackgroundResource(R.color.blink_on)
                        } else {
                            counterView.setBackgroundResource(R.color.white)
                        }
                        blink--
                    }
                }
                Thread.sleep(500)
            }

            workerThread = null
        }
        workerThread!!.start()
    }

    fun checkVisibility() {
        val targets = TrackingTargets.instance()
        if(!targets.intervalPrompt && settingsView.isVisible) {
            settingsView.visibility = View.GONE
        }
        if(targets.intervalPrompt && settingsView.isGone) {
            settingsView.visibility = View.VISIBLE
        }

        editText.setText(targets.intervalDuration)
        var selectedItemIndex = 0
        if(targets.intervalDurationType == "min") {
            selectedItemIndex = 1
        }
        spinner.setSelection(selectedItemIndex)

    }

    companion object {
        @JvmStatic
        fun newInstance() =
            HomeTimer().apply {
                arguments = Bundle().apply {
                }
            }
    }
}