package com.mytaptrack.models.apis

import android.app.Activity
import android.util.Log
import com.mytaptrack.models.FileUtils
import com.mytaptrack.models.decrypt
import com.mytaptrack.models.encrypt
import com.mytaptrack.models.graphql.note.QLStudentNote
import com.mytaptrack.models.graphql.note.QLStudentNoteSource
import com.mytaptrack.models.graphql.note.QLStudentNoteSourceType
import com.mytaptrack.models.types.InflightData
import com.mytaptrack.models.types.TrackMetadata
import kotlinx.serialization.Serializable
import kotlinx.serialization.encodeToString
import kotlinx.serialization.json.Json
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.TimeZone
import java.util.UUID

@Serializable
class ProgressItem {
    var name: String = ""
    var value: Int = 0
}

@Serializable
class IMessageQueueItem {
    var token: String = ""
    var date: String = ""
    var metadata: TrackMetadata? = null
    var deviceId: String = ""
    var endTime: String? = null
    var timezone: String = ""
    var serviceId: String? = null
    var modifications: Array<String>? = null
    var progress: Array<ProgressItem>? = null
    var behaviorId: String? = null
    var antecedent: String? = null
    var consequence: String? = null
    var intensity: Int? = null
    var note: QLStudentNote? = null
    var remove: Boolean? = null
    var apiMessage: Boolean = false
    var qlMessage: Boolean = false
    var sent: Boolean = false

    constructor(token: String, date: String, metadata: TrackMetadata? = null, deviceId: String, endTime: String? = null, timezone: String, serviceId: String? = null, modifications: Array<String>? = null, progress: Array<ProgressItem>? = null, behaviorId: String? = null, antecedent: String? = null, consequence: String? = null, intensity: Int?, note: QLStudentNote? = null, remove: Boolean? = null) {
        this.token = token
        apiMessage = true

        setData(date, metadata, deviceId, endTime, timezone, serviceId, modifications, progress, behaviorId, antecedent, consequence, intensity, note, remove)
    }

    private fun setData(date: String, metadata: TrackMetadata? = null, deviceId: String, endTime: String? = null, timezone: String, serviceId: String? = null, modifications: Array<String>? = null, progress: Array<ProgressItem>? = null, behaviorId: String? = null, antecedent: String? = null, consequence: String? = null, intensity: Int? = null, note: QLStudentNote? = null, remove: Boolean? = null) {
        this.date = date
        this.metadata = metadata
        this.deviceId = deviceId
        this.endTime = endTime
        this.timezone = timezone
        this.serviceId = serviceId
        this.modifications = modifications
        this.progress = progress
        this.behaviorId = behaviorId
        this.antecedent = antecedent
        this.consequence = consequence
        this.intensity = intensity
        this.note = note
        this.remove = remove
        sent = false
    }

    companion object {
        fun createQLTrackMessage(studentId: String, behaviorId: String, date: String, deviceId: String, endTime: String? = null, antecedent: String? = null, consequence: String? = null, intensity: Int? = null, remove: Boolean? = null, metadata: TrackMetadata? = null): IMessageQueueItem {
            val retval = IMessageQueueItem(studentId, date, metadata, deviceId, endTime, TimeZone.getDefault().id, null, null, null, behaviorId, antecedent, consequence, intensity, null, remove)
            retval.qlMessage = true
            retval.apiMessage = false
            return retval
        }

        fun createQLNoteMessage(studentId: String, date: String, timezone: String, deviceId: String, note: QLStudentNote): IMessageQueueItem {
            val retval = IMessageQueueItem(studentId, date, null, deviceId, null, timezone, null, null, null, null, null, null, null, note, null)
            retval.qlMessage = true
            retval.apiMessage = false
            return retval
        }
        fun createAPINoteMessage(studentId: String, date: String, timezone: String, deviceId: String, note: QLStudentNote): IMessageQueueItem {
            val retval = IMessageQueueItem(studentId, date, null, deviceId, null, timezone, null, null, null, null, null, null, null, note, null)
            retval.qlMessage = false
            retval.apiMessage = true
            return retval
        }
        fun createAPIServiceMessage(studentId: String, serviceId: String, date: String, deviceId: String, timezone: String, endTime: String? = null, remove: Boolean? = null, modifications: Array<String>, progress: Array<ProgressItem>, metadata: TrackMetadata? = null): IMessageQueueItem {
            val retval = IMessageQueueItem(studentId, date, metadata, deviceId, endTime, timezone, serviceId, modifications, progress, null, null, null, null, null, remove)
            retval.qlMessage = true
            retval.apiMessage = false
            return retval
        }
    }
}

private const val TAG = "DataSendManager"

class DataSendManager {
    val api: ApiClient = ApiClient.instance()
    val graphql = QLClient.getInstance()
    var deviceId: String = ""
    var deviceName: String = ""
    var activity: Activity? = null
    private val _utcDateFormatter = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", Locale.US)

    private var _onSentCallback: (remaining: Int) -> Unit = {}
    private var _queue: ArrayList<IMessageQueueItem> = arrayListOf()
    val pendingCount: Int
        get() {
            return _queue.size
        }

    var onSentMessages: java.util.ArrayList<() -> Unit> = arrayListOf()
    private var _sentItems: ArrayList<IMessageQueueItem> = arrayListOf()

    val sentMessages: ArrayList<IMessageQueueItem>
        get() {
            return _sentItems
        }

    init {
        val userSettings = FileUtils.getInstance()
        val apiEnc = userSettings?.string("api-enc")
        if (apiEnc == "MTTE") {
            val serializedData = userSettings.string("api-pendingEvents")
            if (serializedData != null) {
                val data = serializedData.decrypt()
                var trackedItems: ArrayList<IMessageQueueItem> = arrayListOf()
                if (data != null) {
                    try {
                        trackedItems = Json.decodeFromString(data)
                    } catch (err: Exception) {
                        Log.e(TAG, "Error decoding saved messages: ${err.message}")
                    }
                }

                if (trackedItems.isNotEmpty()) {
                    this._queue = trackedItems
                }
            } else {
                _queue = arrayListOf()
            }
        }
        Thread {
            processData()
        }.start()
    }

    fun onSent(callback: (remaining: Int) -> Unit) {
        _onSentCallback = callback
    }

    private fun processData() {
        while(true) {
            while(_queue.size > 0) {
                if(activity == null) {
                    Thread.sleep(500)
                    continue
                }
                var item: IMessageQueueItem? = null
                var dataSet = false
                activity!!.runOnUiThread {
                    item = _queue.firstOrNull()
                    dataSet = true
                }

                while(!dataSet) {
                    Thread.sleep(500)
                }

                if(item != null) {
                    var success = false
                    try {
                        if (item!!.apiMessage) {
                            success = api.dispatchMessage(item!!)
                        } else if (item!!.qlMessage) {
                            success = graphql.displatchMessage(item!!, _utcDateFormatter)
                        }
                    } catch (err: Exception) {
                        Log.e(TAG, err.message ?: "")
                    }

                    if(success) {
                        item!!.sent = true
                        activity!!.runOnUiThread {
                            _queue.removeAt(0)
                            savePending()
                        }
                    }
                }
            }
            Thread.sleep(2000)
        }
    }

    fun trackWithApi(token: String, behaviorId: String, abcData: InflightData?, metadata: TrackMetadata?) {
        val date: String
        var antecedent: String? = null
        var consequence: String? = null
        var intensity: Int? = null
        if(abcData != null) {
            date = abcData.date!!
            antecedent = abcData.antecedent
            consequence = abcData.consequence
            intensity = abcData.intensity
        } else {
            date = _utcDateFormatter.format(Date())
        }

        val body = IMessageQueueItem(token, date, metadata, deviceId, null, TimeZone.getDefault().id, null, null, null, behaviorId, antecedent, consequence, intensity, null, false)
        print("Making track request")

        _queue.add(body)
        _sentItems.add(body)

        print("trackingPending ${_queue.size}")
        savePending()

        onSentMessages.forEach {
            it()
        }
    }

    fun removeTrackedItem(body: IMessageQueueItem) {
        val requestBody = IMessageQueueItem(
            body.token,
            body.date,
            body.metadata,
            deviceId,
            body.endTime,
            TimeZone.getDefault().id,
            body.serviceId,
            body.modifications,
            body.progress,
            body.behaviorId,
            body.antecedent,
            body.consequence,
            body.intensity,
            body.note,
            true
        )
        requestBody.qlMessage = body.qlMessage
        requestBody.apiMessage = body.apiMessage

        print("Removing track request")

        _queue.add(requestBody)
        print("trackingPending ${_queue.size}")
        savePending()
    }

    fun sendNotesWithApi(token: String, product: String, notes: String): IMessageQueueItem {
        val time = Date().time

        val body = IMessageQueueItem.createAPINoteMessage(
            token,
            _utcDateFormatter.format(Date()),
            TimeZone.getDefault().id,
            deviceId,
            QLStudentNote(token, product, time, "", time, notes, QLStudentNoteSource(deviceId, "", QLStudentNoteSourceType.app), null),
        )

        _queue.add(body)
        print("sendNotes ${_queue.size}")

        savePending()
        return body
    }

    fun trackWithQL(data: IMessageQueueItem) {
        print("Making ql track request")

        _queue.add(data)
        _sentItems.add(data)

        print("trackingPending ${_queue.size}")
        savePending()

        sendOnSentMessages()
    }

    private fun sendOnSentMessages() {
        onSentMessages.forEach { callback ->
            try {
                callback()
            } catch(error: Error) {
                onSentMessages.remove(callback)
            }
        }
    }

    fun sendNotesWithQL(studentId: String, product: String, notes: String): IMessageQueueItem {
        val time = Date().time

        val body = IMessageQueueItem.createQLNoteMessage(
            studentId,
            _utcDateFormatter.format(Date()),
            TimeZone.getDefault().id,
            deviceId,
            QLStudentNote(studentId, product, time + TimeZone.getDefault().rawOffset, UUID.randomUUID().toString(), time, notes, null, null)
        )

        _queue.add(body)
        print("sendNotes ${_queue.size}")

        savePending()
        return body
    }

    fun formatDate(dt: Date): String {
        return _utcDateFormatter.format(dt)
    }

    fun trackServiceWithApi(token: String, serviceId: String, modifications: Array<String>, progress: Array<ProgressItem>, startDate: String?, endTime: String?, metadata: TrackMetadata?): String {
        val date: String = startDate ?: _utcDateFormatter.format(Date())

        val body = IMessageQueueItem.createAPIServiceMessage(
            token,
            serviceId,
            date,
            deviceId,
            TimeZone.getDefault().id,
            endTime,
            null,
            modifications,
            progress,
            metadata
        )

        print("Making track request")

        _queue.add(body)
        _sentItems.add(body)
        print("trackingPending ${_queue.size}")

        savePending()

        return date
    }

    fun getTimeStamp(): String {
        return _utcDateFormatter.format(Date())
    }

    private fun savePending() {
        val encodedObject = Json.encodeToString(_queue)
        val encryptedData = encodedObject.encrypt()
        val userSettings = FileUtils.getInstance()!!
        activity!!.runOnUiThread {
            userSettings.writeData("api-pendingEvents", encryptedData)
            userSettings.writeData("api-enc", "MTTE")
            _onSentCallback(_queue.size)
        }
    }

    fun hasMessage(date: String): Boolean {
        val result = _queue.firstOrNull { m ->
                m.date == date
        }

        return result != null
    }

    companion object {
        private val _instance = DataSendManager()

        val instance: DataSendManager
            get() { return _instance }
    }
}