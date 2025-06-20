package com.mytaptrack.models

import android.util.Log
import com.mytaptrack.models.apis.DataSendManager
import com.mytaptrack.models.types.*

interface IMttTarget {
    companion object {
        private var _MttTargetIndex = 0

        fun getMttTargetIndex(): Int {
            val retval = _MttTargetIndex
            _MttTargetIndex += 1
            return retval
        }
    }

    var behaviors: ArrayList<IMttBehavior>
    val name: String
    val token: String
    val localId: Int
    var groups: Array<String>
    var abc: AbcCollection?
    val isEditable: Boolean

    fun sendNotes(notes: String, callback: () -> Unit)
}

class MttTarget(data: TrackedTarget): IMttTarget {
    private var _behaviors: ArrayList<IMttBehavior> = arrayListOf()
    private var _data: TrackedTarget
    private var _localId: Int = IMttTarget.getMttTargetIndex()
    private var _dsm = DataSendManager.instance

    val rawData: TrackedTarget
        get() { return _data }

    init {
        val behaviors = ArrayList<IMttBehavior>()
        data.behaviors.forEach { raw ->
            if(behaviors.firstOrNull { it.id == raw.id } == null) {
                behaviors.add(MttBehavior(raw, data.token!!, data.name!!, data.abc))
            }
        }
        behaviors.sortBy { it.order }
        this._behaviors = behaviors
        this._data = data
    }

    override var behaviors: ArrayList<IMttBehavior>
        get() {
            return this._behaviors
        }
        set(newValue) {
            Log.i("MttTarget","Processing behaviors")
            this._behaviors.forEach { behavior ->
                val listBehavior = this._behaviors.firstOrNull {
                    it.title == behavior.title
                }
                if(listBehavior != null) {
                    Log.i("MttTarget","Setting behavior ${behavior.title}")
                    behavior.setDurationAndAbc(listBehavior.isDuration, listBehavior.abc)
                }
            }

            Log.i("MttTarget", "Getting non-existent behaviors")
            newValue.forEach {
                val behavior = it
                if(this._behaviors.firstOrNull { b -> b.id == behavior.id } == null) {
                    this._behaviors.add(behavior)
                }
            }

            Log.i("MttTarget", "Removing old behaviors")
            this._behaviors.forEach {
                val behavior = it
                if(behaviors.indexOfFirst { b -> b.title == behavior.title } == -1) {
                    val index = this._behaviors.indexOfFirst { b -> b.title == behavior.title }
                    if(index != -1) {
                        this._behaviors.remove(this._behaviors[index])
                    }
                }
            }

            this._behaviors.sortBy { it.order }
        }

    override val name: String
        get() { return this._data.name!! }

    override val token: String
        get() { return this._data.token!! }

    override var abc: AbcCollection?
        get() { return this._data.abc }
        set(newValue) { this._data.abc = newValue }

    override val localId: Int
        get() { return this._localId }

    override var groups: Array<String>
        get() { return this._data.groups }
        set(newValue) { this._data.groups = newValue }

    override val isEditable: Boolean
        get() = false

    override fun sendNotes(notes: String, callback: () -> Unit) {
        Log.i("MttTarget","Sending notes to selected student ${this.localId}")
        Thread {
            _dsm.sendNotesWithApi(this.token, "behavior", notes)
            callback()
        }.start()
    }
}