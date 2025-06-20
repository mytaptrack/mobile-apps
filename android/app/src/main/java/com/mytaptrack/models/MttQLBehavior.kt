package com.mytaptrack.models

import android.util.Log
import com.mytaptrack.models.MttBehavior.Companion.TAG
import com.mytaptrack.models.apis.DataSendManager
import com.mytaptrack.models.apis.IMessageQueueItem
import com.mytaptrack.models.graphql.student.QLStudentSummary
import com.mytaptrack.models.graphql.student.QLTrackable
import com.mytaptrack.models.types.AbcCollection
import com.mytaptrack.models.types.TrackMetadata
import java.util.Date

class MttQLBehavior(behavior: QLTrackable, student: QLStudentSummary): IMttBehavior {
    private var _dsm = DataSendManager.instance
    private var _student: QLStudentSummary = student
    private var _behavior: QLTrackable = behavior
    private var _onTrackingComplete: () -> Unit = {}

    private var _durationOn: Boolean = false
    private var _startTime: Date? = null
    private var data = behavior
    override val isAbc: Boolean
        get() { return data.trackAbc ?: false }
    override val isIntensity: Boolean
        get() { return data.intensity != null }
    override val maxIntensity: Int
        get() { return data.intensity ?: 0 }
    override val durationOn: Boolean
        get() { return _durationOn }
    override val order: Int = 0
    override val title: String
        get() { return data.name }
    override val isDuration: Boolean
        get() { return data.isDuration ?: false }
    override val abc: AbcCollection?
        get() { return null }
    override var antecedent: String = ""
    override var consequence: String = ""
    override var intensity: Int? = null
    override val id: String
        get() { return data.id }

    override fun trackEvent() {
        Log.i(TAG,"Tracking event")
        val eventDate = if(_startTime != null) _startTime!! else Date()
        val endTime = if(_startTime != null) _dsm.formatDate(Date()) else null

        Log.i(TAG,"Calling api")
        _dsm.trackWithQL(IMessageQueueItem.createQLTrackMessage(_student.studentId!!, data.id, _dsm.formatDate(eventDate), _dsm.deviceId, endTime, antecedent, consequence, null,null, TrackMetadata(_student.details!!.nickname!!, title)))
        if(_startTime != null) {
            this._startTime = null
            this.antecedent = ""
            this.consequence = ""
        } else {
            _startTime = eventDate
        }
    }

    override fun click(): Boolean {
        Log.i(TAG, "click() ${this.title}")
        if(isDuration) {
            Log.i(TAG, "Setting duration on/off $_durationOn")
            _durationOn = !_durationOn
            Log.i(TAG, "Complete duration on/off $_durationOn")
        }

        Log.i(TAG, "Checking abc ${_behavior.trackAbc}, and abc data ${_student.abc != null}")
        return if((_behavior.trackAbc == true || _behavior.intensity != null) && _student.abc != null && (!isDuration || this._startTime != null)) {
            Log.i(TAG, "Setting in flight data $isDuration $_startTime")
            trackEvent()
            true
        } else {
            Log.i(TAG,"Tracking event")
            this.trackEvent()
            _onTrackingComplete()
            false
        }
    }

    override fun setOnTrackingComplete(handler: () -> Unit) {
        _onTrackingComplete = handler
    }

    override fun setDurationAndAbc(duration: Boolean, abc: AbcCollection?) {
        _behavior.isDuration = duration
    }

    fun loadUpdates(nb: QLTrackable) {
        data = nb
    }
}