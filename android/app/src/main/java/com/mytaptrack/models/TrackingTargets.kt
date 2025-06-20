package com.mytaptrack.models

import android.app.Activity
import android.content.Context
import android.os.Build
import android.util.Log
import com.mytaptrack.models.apis.ApiClient
import com.mytaptrack.models.apis.DataSendManager
import com.mytaptrack.models.apis.QLClient
import com.mytaptrack.models.graphql.student.QLStudent
import com.mytaptrack.models.graphql.student.QLStudentSummary
import java.time.LocalDateTime
import java.util.*
import com.mytaptrack.models.types.*
import kotlinx.serialization.encodeToString
import kotlinx.serialization.json.Json
import java.time.ZoneOffset

class TrackingTargets private constructor() {
    companion object {
        private const val OFFLINE_DATA_KEY = "offlineData"
        private const val OFFLINE_USER_DATA_KEY = "offlineUserData"
        private const val TAG = "TrackingTargets"
        private val instanceObj = TrackingTargets()
        fun instance(): TrackingTargets
        {
            return instanceObj
        }
    }

    private var _data: ArrayList<IMttTarget> = arrayListOf()
    private var _attempt: Int = 0
    private var _lastLoad: Long = 0
    private var _forceReload: Boolean = false
    private var _intervalPrompt: Boolean = false
    private var _intervalSound: Boolean = false
    private var _intervalVibrate: Boolean = false
    private var _intervalStartTime: Long? = null
    private var _isOffline: Boolean = false
    private var _selectedId: Int? = null
    private var _groups: ArrayList<TrackingGroup> = arrayListOf()
    private var _pushNotifications: ArrayList<String> = arrayListOf()
    private var _onLoadComplete: (targets: ArrayList<IMttTarget>) -> Unit = {}
    private var _activity: Activity? = null
    private var _qlStudent: QLStudent? = null
    private var _user: MttUser? = null
    private var _appName: String? = null

    var onStudentsLoaded: ArrayList<() -> Unit> = arrayListOf()

    var compact = false
    var context: Context? = null

    val user: MttUser
        get() {
            if(_user == null) {
                _user = MttUser()
                _user!!.load(this.context!!)
            }
            return _user!!
        }

    val appName: String?
        get() { return _appName}

    val pushNotifications: ArrayList<String>
        get() { return _pushNotifications }
    val items: ArrayList<IMttTarget>
        get() { return _data }

    val isOffline: Boolean
        get() { return _isOffline }

    var intervalPrompt : Boolean
        get() {
            return _intervalPrompt
        }
        set(newValue) {
            _intervalPrompt = newValue
            Log.i("TrackingTargets","Setting interval prompt in storage")
            FileUtils.getInstance()!!.writeData("intervalPrompt", newValue)
        }

    var intervalSound: Boolean
        get() { return _intervalSound }
        set(newValue) {
            _intervalSound = newValue
            FileUtils.getInstance()!!.writeData("intervalSound", newValue)
        }

    var intervalVibrate: Boolean
        get() { return _intervalVibrate }
        set(newValue) {
            _intervalVibrate = newValue
            FileUtils.getInstance()!!.writeData("intervalVibrate", newValue)
        }

    var intervalStartTime: Long?
        get() { return _intervalStartTime }
        set(newValue) {
            _intervalStartTime = newValue
            if(newValue != null) {
                FileUtils.getInstance()!!.writeData("intervalStartTime", newValue.toString())
            } else {
                FileUtils.getInstance()!!.writeData("intervalStartTime", "")
            }
        }

    private var _realtimeTracking: Boolean = true
    var realtimeTracking: Boolean
        get() { return _realtimeTracking }
        set(newValue) {
            _realtimeTracking = newValue
            FileUtils.getInstance()!!.writeData("realtimeTracking", if(newValue) "true" else "false")
        }

    private var _intervalDuration: String? = ""
    var intervalDuration: String
        get() { return _intervalDuration!! }
        set(newValue) {
            _intervalDuration = newValue
            FileUtils.getInstance()!!.writeData("intervalDuration", newValue)
        }

    private var _intervalDurationType: String? = ""
    var intervalDurationType: String
        get() { return _intervalDurationType!! }
        set(newValue) {
            _intervalDurationType = newValue
            FileUtils.getInstance()!!.writeData("intervalDurationType", newValue)
        }

    private var _sentEvents: List<SentMessage> = listOf()
    val sentEvents: List<SentMessage>
        get() {
            return _sentEvents
        }

    var selectedId: Int?
        get() { return _selectedId }
        set(newValue) { _selectedId = newValue }

    var selected: IMttTarget?
        get() {
            val index = _data.indexOfFirst {
                it.localId == _selectedId
            }
            if(index == -1) {
                return null
            }
            return _data[index]
        }
        set(newValue) {
            _selectedId = newValue?.localId
        }

    var loaded: Boolean = false

    init {
        val api = DataSendManager.instance
        api.onSentMessages.add {
            cleanUpEvents()
        }
        _lastLoad = Date().time
    }

    fun onLoadComplete(callback: (targets: ArrayList<IMttTarget>) -> Unit) {
        _onLoadComplete = callback
    }
    private fun callOnLoadComplete() {
        try {
            _onLoadComplete(_data)
            notifyOnStudentsLoaded()
        } catch (err: java.lang.Exception) {
            Log.e(TAG, err.message!!)
        }
    }
    fun onSentItemsChanged(callback: () -> Unit) {
        DataSendManager.instance.onSentMessages.add(callback)
    }

    fun getStudent(studentId: String, callback: (student: QLStudent) -> Unit) {
        if(_qlStudent?.studentId == studentId) {
            callback(_qlStudent!!)
            return
        }
        val ql = QLClient.getInstance()

        Thread {
            var hasError: Boolean
            var retryCount = 0
            do {
                hasError = false
                try {
                    val retval = ql.getStudent(studentId)
                    if(retval != null) {
                        _qlStudent = retval
                        _activity?.runOnUiThread {
                            callback(retval)
                        }
                    }
                } catch (err: Exception) {
                    Log.e(TAG, err.message!!)
                    hasError = true
                }
            } while(hasError && retryCount++ < 3)
        }.start()
    }

    fun reload(callback: (targets: ArrayList<IMttTarget>) -> Unit) {
        Log.i("TrackingTargets","Reload")
        _onLoadComplete = callback
        val nowEpoc =
            LocalDateTime.now().toEpochSecond(ZoneOffset.ofHours(0))

        if(_lastLoad < nowEpoc) {
            _lastLoad = nowEpoc
            Log.i("TrackingTargets","Reloading targets")
            if(_activity != null) {
                load(_activity!!)
            }
        } else {
            if(loaded) {
                callback(_data)
            }
        }
    }

    fun getQLData(): Array<QLStudentSummary> {
        if(!user.signedIn) {
            return arrayOf()
        }
        var retval: Array<QLStudentSummary> = arrayOf()
        var hasError: Boolean
        var retries = 0
        val ql = QLClient.getInstance()
        do {
            hasError = false
            try {
                retval = ql.getStudents()
            } catch (err: Exception) {
                Log.e(TAG, "Error getting ql data ${err.message}")
                hasError = true
            }
        } while (hasError && retries++ < 3)

        val userSettings = FileUtils.getInstance()
        if(hasError) {
            val offlineData = userSettings?.string(OFFLINE_USER_DATA_KEY)
            if(offlineData != null && offlineData != "") {
                try {
                    retval = Json.decodeFromString(offlineData)
                } catch (err: Exception) {
                    // Do nothing
                }
            }
        } else {
            val serialData = Json.encodeToString(retval)
            userSettings?.writeData(OFFLINE_USER_DATA_KEY, serialData)
        }

        return retval
    }
    fun getApiData(): Array<TrackedTarget> {
        val api = ApiClient.instance()
        var hasError = false
        var retries = 0
        var retval: Array<TrackedTarget> = arrayOf()
        do {
            hasError = false
            Log.i(TAG, "Getting details from MTT $retries")
            try {
                val result = api.getDefinition(arrayOf())
                retval = result?.targets ?: arrayOf()
                _appName = result?.name
            } catch (err: Exception) {
                Log.e(TAG, "Error retrieving api data ${err.message}")
                hasError = true
                Thread.sleep(500)
            }
        } while (hasError && retries++ < 3)

        val userSettings = FileUtils.getInstance()
        if(hasError) {
            val offlineData = userSettings?.string(OFFLINE_DATA_KEY)
            if(offlineData != null && offlineData != "") {
                try {
                    retval = Json.decodeFromString(offlineData)
                } catch (err: Exception) {
                }
            }
        } else {
            userSettings?.writeData(OFFLINE_DATA_KEY, Json.encodeToString(retval))
        }

        return retval
    }

    fun load(activity: Activity, cleanLoad: Boolean = false) {
        this._activity = activity
        Thread {
            loadSynchronous(cleanLoad)
        }.start()
    }

    private fun loadSynchronous(cleanLoad: Boolean) {
        Log.i("TrackingTargets","Loading targets")
        _lastLoad = LocalDateTime.now().toEpochSecond(ZoneOffset.ofHours(0))
        var newData: ArrayList<IMttTarget> = arrayListOf()
        var newGroups: ArrayList<TrackingGroup> = arrayListOf()

        _data.forEach {
            newData.add(it)
        }

        _groups.forEach {
            newGroups.add(it)
        }

        val itemData: ArrayList<String> = arrayListOf()
        val userSettings = FileUtils.getInstance()

        if(userSettings != null) {
            _intervalPrompt = userSettings.bool("intervalPrompt")
            Log.i("TrackingTargets", "Interval prompt $_intervalPrompt")
            _intervalSound = userSettings.bool("intervalSound")
            _intervalVibrate = userSettings.bool("intervalVibrate")

            val startTime = userSettings.string("intervalStartTime")
            if(startTime == "" || startTime == null) {
                _intervalStartTime = null
            } else {
                _intervalStartTime = startTime.toLong()
            }

            _intervalDuration = userSettings.string("intervalDuration")
            if(_intervalDuration == null) {
                _intervalDuration = ""
            }
            _intervalDurationType = userSettings.string("intervalDurationType")
            if(_intervalDurationType == null) {
                _intervalDurationType = ""
            }

            val rtStr = userSettings.string("realtimeTracking") ?: ""
            _realtimeTracking = rtStr == "true" || rtStr == ""

        } else {
            newData = arrayListOf()
        }

        Log.i(TAG,"Stored Data ${itemData.count()}")
        var resort = false

        val apiResults = this.getApiData()
        for (result in apiResults) {
            val itemIndex = newData.indexOfFirst { d ->
                d.name == result.name
            }
            val item: IMttTarget
            if(itemIndex != -1) {
                item = newData[itemIndex]
                Log.i(TAG,"Setting behaviors")
                item.behaviors = arrayListOf()
                result.behaviors.forEach { behavior ->
                    if(item.behaviors.firstOrNull { b -> b.id == behavior.id} == null) {
                        item.behaviors.add(MttBehavior(behavior, result.token!!, result.name!!, result.abc))
                    }
                }
                item.behaviors.removeAll { ib ->
                    result.behaviors.firstOrNull { rb ->
                        (ib.id == rb.id)
                    } == null
                }
                item.abc = result.abc
                item.groups = result.groups
            } else {
                Log.i(TAG,"Adding new item")
                resort = true
                item = MttTarget(result)
                newData.add(item)
            }
        }

        val qlresult = this.getQLData()

        newData.removeAll {
            it is MttQLTarget && qlresult.firstOrNull { sv ->
                val result = it.token == sv.studentId
                result
            } == null
        }
        for(item in qlresult) {
            val existing = newData.firstOrNull {
                it.token == item.studentId
            }

            if(existing != null) {
                (existing as MttQLTarget).loadUpdates(item)
            } else {
                newData.add(MttQLTarget(item))
            }
        }

        if(newData.isEmpty()) {
            _data = arrayListOf()
            _groups = arrayListOf()
            _isOffline = true
            _onLoadComplete(_data)
            return
        }
        _isOffline = false

        if(cleanLoad) {
            newData = arrayListOf()
            newGroups = arrayListOf()
        }

        Log.i(TAG,"results ${newData.count()}")

        Log.i(TAG,"Creating object model")
        newData.forEach { item ->
            if(item.groups.isEmpty()) {
                item.groups = arrayOf("Default")
            }

            newGroups.forEach { eg ->
                if(item.groups.indexOfFirst { g -> g == eg.name } == -1 && eg.targets.indexOfFirst { t -> t.localId == item.localId } >= 0) {
                    val index = eg.targets.indexOfFirst { t ->
                        t.localId == item.localId
                    }
                    if(index >= 0) {
                        eg.targets.removeAt(index)
                    }
                }
            }

            item.groups.forEach {groupName ->
                val groupIndex = newGroups.indexOfFirst { group -> group.name == groupName }
                val group: TrackingGroup
                if(groupIndex == -1) {
                    group = TrackingGroup(groupName)
                    Log.i(TAG,"Adding group $groupName")
                    newGroups.add(group)
                } else {
                    group = newGroups[groupIndex]
                }
                val groupItemIndex = group.targets.indexOfFirst { target ->
                    target.localId == item.localId
                }
                if(groupItemIndex == -1) {
                    group.add(item)
                }
            }
        }

        if(resort) {
            Log.i(TAG,"Sorting data")
            sortData()
        }

        Log.i(TAG,"Setting selected student")
        if(_selectedId == null && newData.isNotEmpty()) {
            _selectedId = newData[0].localId
        }
        _attempt = 0

        loaded = true
        _activity!!.runOnUiThread {
            _data = newData
            _groups = newGroups
            callOnLoadComplete()
        }
    }

    private fun add(newItem: TrackedTarget) {
        val existingIndex = _data.indexOfFirst { newItem.name == it.name }
        if(existingIndex != -1) {
            Log.i(TAG,"data already exists")
            val existing = _data[existingIndex]
            existing.abc = newItem.abc
            existing.behaviors = arrayListOf()
            newItem.behaviors.forEach { behavior ->
                if(existing.behaviors.firstOrNull { it.id == behavior.id } == null) {
                    existing.behaviors.add(MttBehavior(behavior, newItem.token!!, newItem.name!!, newItem.abc))
                }
            }
            existing.groups = newItem.groups
            Log.i(TAG,"Ignoring adding student already present ${newItem.name}")
            Log.i(TAG,"Groups ${existing.groups.count()}")
            if(existing.groups.isEmpty()) {
                existing.groups = arrayOf("Default")
            }

            _groups.forEach { eg ->
                if(existing.groups.indexOfFirst { it == eg.name } == -1) {
                    eg.remove(existing)

                    if(eg.targets.isEmpty()) {
                        val index = _groups.indexOfFirst {
                            it.name == eg.name
                        }
                        if(index != -1) {
                            _groups.removeAt(index)
                        }
                    }
                }
            }

            existing.groups.forEach { groupName ->
                val groupIndex = _groups.indexOfFirst { it.name == groupName }
                val group: TrackingGroup
                if(groupIndex == -1) {
                    group = TrackingGroup(groupName)
                    Log.i(TAG,"Adding group $groupName")
                    _groups.add(group)
                } else {
                    group = _groups[groupIndex]
                }

                val targetIndex = group.targets.indexOfFirst { it.name == existing.name }
                if(targetIndex == -1) {
                    group.add(existing)
                }
            }
//            notifyListeners();
        }

        _data.add(MttTarget(newItem))

        sortData()

        Log.i("TrackingTargets","Adding new target")
        if(selected == null) {
            val first = _data[0]
            _selectedId = first.localId
        }

        save()
        _forceReload = true
    }

    private fun sortData() {
        _data.sortBy { it.name }
        _groups.sortBy { it.name }
    }

    private fun remove(item: MttTarget, fromApi: Boolean) {
        Log.i("TrackingTargets", "Removing item ${item.token}")

        val removeIndex = _data.indexOfFirst { it.localId == item.localId }
        if(removeIndex != -1) {
            _data.removeAt(removeIndex)
        }
        if(fromApi) {
            val api = ApiClient.instance()
            api.remove(item.token)
        }
        item.groups.forEach { groupName ->
            val groupIndex = _groups.indexOfFirst { it.name == groupName }

            if(groupIndex != -1) {
                _groups.removeAt(groupIndex)
            }
        }

        if(item.localId == _selectedId && _data.isNotEmpty()) {
            _selectedId = _data[0].localId
        }
        save()
    }

    fun addToken(token: String, complete: () -> Unit) {
        Thread {
            try {
                Log.i(TAG, "Getting definition from api")
                val response = ApiClient.instance().getDefinition(arrayOf(token))
                Log.i(TAG, "Processing response")
                response?.targets!!.forEach { responseItem ->
                    if (_data.firstOrNull { it.name == responseItem.name } == null) {
                        add(responseItem)
                    }
                }
                Log.i(TAG, "Sorting data")
                sortData()
                Log.i(TAG, "Saving data")
                save()

                complete()
            } catch (err: java.lang.Exception) {
                Log.e(TAG, err.toString())
            }
        }.start()
    }

    private fun save() {
        val tokens: Array<String> = _data.map { it.token }.toTypedArray()
        FileUtils.getInstance()!!.writeData("tracking-targets", Json.encodeToString(tokens))
        Log.i("TrackingTargets","Tokens saved $tokens")
    }

    fun cleanUpEvents() {
        val api = DataSendManager.instance

        val events: Array<SentMessage?> = api.sentMessages.map { message ->
            val student = items.firstOrNull {
                it.token == message.token
            }
            if(message.behaviorId != null) {
                val behavior = student?.behaviors?.firstOrNull { it.id == message.behaviorId }
                var title = behavior?.title
                if (behavior?.title == null) {
                    title = ""
                }
                val retval = SentMessage(message.date, title!!, message) {
                    val index = _sentEvents.indexOf(it)
                    Log.i(TAG, "Removing item at $index. Array before ${_sentEvents.size}")

                    _sentEvents = _sentEvents.filterNot { se -> se.item == message }
                    Log.i(TAG, "After remove array size ${_sentEvents.size}")
                }

                retval
            } else {
                null
            }
        }.toTypedArray()

        _sentEvents = events.filter { sentMessage ->
                sentMessage != null && !sentMessage.isOutdated
        }.map { it!! }
    }

    fun addNotification(message: String) {
        _pushNotifications.add(message)
    }
    fun removeNotification(message: String) {
        val index = _pushNotifications.indexOfFirst { it == message }
        if(index != -1) {
            _pushNotifications.removeAt(index)
        }
    }

    fun removeStudent(student: IMttTarget, callback: (success: Boolean) -> Unit) {
        Log.i(TAG, "Removing student ${student.name}")
        Thread {
            try {
                ApiClient.instance().remove(student.token)
                _data.remove(student)
                callback(true)
            } catch (err: Exception) {
                callback(false)
            }
        }.start()
    }

    private fun notifyOnStudentsLoaded() {
        onStudentsLoaded.forEach {
            it()
        }
    }
}
