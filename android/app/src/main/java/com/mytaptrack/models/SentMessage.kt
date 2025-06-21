package com.mytaptrack.models

import android.util.Log
import com.mytaptrack.models.apis.DataSendManager
import com.mytaptrack.models.apis.IMessageQueueItem
import java.text.DateFormat
import java.text.SimpleDateFormat
import java.util.*
import java.util.Calendar

class SentMessage(date: String, behavior: String, item: IMessageQueueItem, private val removed: (message: SentMessage) -> Unit) {
    private var _date: Date
    var date: String
    var time: String
    var behaviorName: String
    var item: IMessageQueueItem

    val isOutdated: Boolean
        get() {
            return this._date.compareTo(Date()) > 12 * 60 * 60 * 1000
        }

    companion object {
        const val TAG = "SentMessage"
    }
    init {
        val tz = TimeZone.getTimeZone("UTC")

        var parsedDate: Date? = null
        try {
            if (date.contains(".")) {
                val dp2: DateFormat = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss.SSSSSS", Locale.US)
                parsedDate = dp2.parse(date)
            } else {
                val dp: DateFormat = SimpleDateFormat("yyyy-MM-dd'T'HH:mm'Z'", Locale.US)
                parsedDate = dp.parse(date)
            }
        } catch (error: Error) {
            println(error.toString())
        }

        if(parsedDate == null) {
            val calendar = Calendar.getInstance()
            calendar.set(Calendar.YEAR, 1970)
            calendar.set(Calendar.MONTH, 1)
            calendar.set(Calendar.DATE, 1)
            this._date = calendar.time
        } else {
            this._date = parsedDate
        }

        val df: DateFormat = SimpleDateFormat("MM/DD/yyyy hh:mm:ss a", Locale.US)
        df.timeZone = tz
        val tf: DateFormat = SimpleDateFormat("HH:mm:ss a", Locale.US)
        df.timeZone = tz

        this.date = df.format(this._date)
        this.time = tf.format(this._date)
        this.behaviorName = behavior
        this.item = item
    }

    fun delete(complete: () -> Unit) {

        Thread {
            val api = DataSendManager.instance
            Log.i(TAG, "Removing tracked item")
            api.removeTrackedItem(this.item)
            Log.i(TAG, "Calling to remove item from array")
            removed(this)
            Log.i(TAG, "Calling callback")
            complete()
        }.start()
    }
}