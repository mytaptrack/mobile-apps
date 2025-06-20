package com.mytaptrack.ui.home.tools.history

import android.os.Bundle
import androidx.fragment.app.Fragment
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import androidx.navigation.fragment.findNavController
import androidx.recyclerview.widget.LinearLayoutManager
import androidx.recyclerview.widget.RecyclerView
import com.mytaptrack.R
import com.mytaptrack.models.TrackingTargets
import com.mytaptrack.models.apis.DataSendManager
import com.mytaptrack.models.graphql.student.Tracking
import com.mytaptrack.ui.sent.SentItemListAdapter

/**
 * A simple [Fragment] subclass.
 * Use the [StudentTrackingHistory.newInstance] factory method to
 * create an instance of this fragment.
 */
class StudentTrackingHistory : Fragment() {
    var loaded = false
    lateinit var sentItemsList: RecyclerView
    lateinit var sentAdapter: SentItemListAdapter

    private val onSentMessagesChanged = {
        requireActivity().runOnUiThread {
            this.loadStudentMessages()
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val api = DataSendManager.instance

        api.onSentMessages.add(this.onSentMessagesChanged)
    }

    override fun onDestroy() {
        val api = DataSendManager.instance
        api.onSentMessages.remove(this.onSentMessagesChanged)

        super.onDestroy()
    }

    fun loadStudentMessages() {
        val tracking = TrackingTargets.instance()
        if(!loaded || tracking.selected == null) {
            return
        }
        val filteredEvents = tracking.sentEvents.filter { it.item.token == tracking.selected!!.token }
        sentAdapter.submitList(filteredEvents)
    }

    override fun onCreateView(
        inflater: LayoutInflater, container: ViewGroup?,
        savedInstanceState: Bundle?
    ): View? {
        // Inflate the layout for this fragment
        val root = inflater.inflate(R.layout.fragment_student_tracking_history, container, false)

        sentItemsList = root.findViewById(R.id.sentItemsList)
        sentItemsList.layoutManager = LinearLayoutManager(context)

        val nav = findNavController()
        sentAdapter = SentItemListAdapter(requireActivity(), nav)
        sentAdapter.navigationAction = R.id.action_navigation_home_to_sentItemDetails
        sentAdapter.onItemDeleted = {
            sentAdapter.submitList(TrackingTargets.instance().sentEvents)
        }
        sentAdapter.showStudentName = false
        sentItemsList.adapter = sentAdapter

        loaded = true
        this.loadStudentMessages()

        return root
    }

    companion object {

        @JvmStatic
        fun newInstance() =
            StudentTrackingHistory()
    }
}