package com.mytaptrack.models

import android.util.Log
import com.mytaptrack.models.apis.ApiClient
import com.mytaptrack.models.apis.DataSendManager
import com.mytaptrack.models.types.*

class MttBehavior(behavior: TrackedBehavior, token: String, studentName: String, abc: AbcCollection?): IMttBehavior {
    private var _dsm = DataSendManager.instance
    private var _behavior: TrackedBehavior = behavior
    private var _inflight: InflightData? = null
    private var _token: String? = null
    private var _studentName: String? = null
    private var _antecedent: String = ""
    private var _consequence: String = ""
    private var _durationOn: Boolean = false
    private var _abc: AbcCollection? = null
    private var _onTrackingComplete: () -> Unit = {}

    companion object {
        const val TAG = "MttBehavior"
    }
    init {
        this._token = token
        this._studentName = studentName
        if(behavior.abc == true && abc != null && abc.antecedents.size > 0 && abc.consequences.size > 0) {
            this._abc = abc
        }
        this._durationOn = behavior.durationOn == true
    }

    override val isAbc: Boolean
        get() {
            if(this._behavior.abc != null) {
                return this._behavior.abc!!
            }
            return false
        }
    override val isIntensity: Boolean
        get() {
            if(this._behavior.intensity != null) {
                return true
            }
            return false
        }
    override val maxIntensity: Int
        get() { return this._behavior.intensity ?: 0 }

    override val durationOn: Boolean
        get() {
            return this._durationOn
        }

    override val order: Int
        get() {
            if(this._behavior.order == null) {
                return 0
            }
            return this._behavior.order!!
        }

    override val title: String
        get() {
            return this._behavior.title!!
        }

    override val isDuration: Boolean
        get() {
            return this._behavior.isDuration == true
        }

    override val abc: AbcCollection?
        get() { return this._abc }

    override var intensity: Int?
        get() {
            val infligth = _inflight ?: return null
            return infligth.intensity
        }
        set(newValue) {
            val inFlight = _inflight
            if(inFlight == null) {
                Log.i(TAG,"Intensity inflight not set")
                return
            }
            print("Setting inflight")
            inFlight.intensity = newValue
        }

    override var antecedent: String
        get() {
            if(this._inflight == null) {
                return ""
            }
            return this._antecedent
        }
        set(newValue) {
            if(this._inflight == null) {
                Log.i(TAG,"Antecedent inflight not set")
                return
            }
            print("Setting antecedent")
            this._antecedent = newValue
        }
    override var consequence: String
        get() {
            if(this._inflight == null) {
                return ""
            }
            return this._consequence
        }
        set(newValue) {
            if(this._inflight == null) {
                Log.i(TAG,"Consequence inflight not set")
                return
            }
            Log.i(TAG,"Setting consequence")
            this._consequence = newValue
        }

    override val id: String
        get() {
            return this._behavior.id!!
        }

    override fun trackEvent() {
        Log.i(TAG,"Tracking event")
        var abc: InflightData? = null
        if(this._antecedent != "") {
            abc = InflightData(ApiClient.dateString(), this._antecedent, this._consequence, this.intensity)
        }

        Log.i(TAG,"Calling api")
        _dsm.trackWithApi(this._token!!, this._behavior.id!!, abc, TrackMetadata(
            this._studentName!!,
            this.title
        ))
        if(this._inflight != null) {
            this._inflight = null
        }
        _onTrackingComplete()
    }

    override fun click(): Boolean {
        Log.i(TAG, "click() ${this.title}")
        if(this.isDuration) {
            Log.i(TAG, "Setting duration on/off ${this._durationOn}")
            this._durationOn = !this._durationOn
            Log.i(TAG, "Complete duration on/off ${this._durationOn}")
        }

        Log.i(TAG, "Checking abc ${this._behavior.abc}, and abc data ${this._abc != null}")
        return if(this._behavior.abc == true && this._inflight == null && this._abc != null && (!this.isDuration || this._durationOn)) {
            Log.i(TAG, "Setting in flight data ${this.isDuration} ${this._durationOn}")
            this._inflight = InflightData(ApiClient.dateString(), "", "", null )
            true
        } else {
            Log.i(TAG,"Tracking event")
            this.trackEvent()
            false
        }
    }

    override fun setOnTrackingComplete(handler: () -> Unit) {
        _onTrackingComplete = handler
    }

    override fun setDurationAndAbc(duration: Boolean, abc: AbcCollection?) {
        _behavior.isDuration = duration
        this._abc = abc
    }
}