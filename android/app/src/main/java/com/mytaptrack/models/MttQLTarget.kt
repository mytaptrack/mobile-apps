package com.mytaptrack.models

import com.mytaptrack.models.apis.DataSendManager
import com.mytaptrack.models.graphql.student.QLStudentSummary
import com.mytaptrack.models.types.AbcCollection

class MttQLTarget(student: QLStudentSummary): IMttTarget {
    private var _raw = student
    private val _localId = IMttTarget.getMttTargetIndex()

    private val _rawBehaviors: List<IMttBehavior> = _raw.behaviors?.map { it ->
        MttQLBehavior(it, _raw) as IMttBehavior
    } ?: listOf()

    private var _abc = if(student.abc != null)
        AbcCollection(
            student.abc!!.name ?: "",
            arrayListOf(*(student.abc?.tags ?: arrayOf())),
            arrayListOf(*(student.abc?.antecedents ?: arrayOf())),
            arrayListOf(*(student.abc?.consequences ?: arrayOf())),
            student.abc?.overwrite ?: false)
        else null
    private var _behaviors: ArrayList<IMttBehavior> = arrayListOf(*_rawBehaviors.toTypedArray())
    override var behaviors: ArrayList<IMttBehavior>
        get() { return _behaviors }
        set(value) {
            _behaviors = value
        }
    override var groups: Array<String> = arrayOf()

    init {
        behaviors.sortBy { it.title }
    }

    override val name: String
        get() {
            if(_raw.details?.nickname == null) {
                return "${_raw.details?.firstName} ${_raw.details?.lastName}"
            }
            return _raw.details?.nickname ?: ""
        }

    override val localId: Int
        get() { return _localId }

    override val token: String
        get() { return _raw.studentId!! }

    override var abc: AbcCollection?
        get() { return _abc }
        set(value) {
            _abc = value
        }
    override val isEditable: Boolean
        get() = true

    override fun sendNotes(notes: String, callback: () -> Unit) {
        val message = DataSendManager.instance.sendNotesWithQL(_raw.studentId!!, "behavior", notes)
        Thread {
            while(!message.sent) {
                Thread.sleep(500)
            }
            callback()
        }.start()
    }

    fun loadUpdates(nv: QLStudentSummary) {
        _raw = nv
        for(nb in nv.behaviors ?: arrayListOf()) {
            var existing = behaviors.firstOrNull {
                it.id == nb.id
            }

            if(existing != null) {
                (existing as MttQLBehavior).loadUpdates(nb)
            }
        }

        behaviors.removeAll { eb ->
            nv.behaviors?.firstOrNull { nb ->
                eb.id == nb.id
            } == null
        }
    }
}