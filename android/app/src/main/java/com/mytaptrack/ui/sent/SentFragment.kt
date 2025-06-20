package com.mytaptrack.ui.sent

import android.os.Bundle
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import androidx.fragment.app.Fragment
import androidx.navigation.fragment.findNavController
import androidx.recyclerview.widget.LinearLayoutManager
import com.mytaptrack.databinding.FragmentSentBinding
import com.mytaptrack.models.TrackingTargets

class SentFragment : Fragment() {

    private var _binding: FragmentSentBinding? = null

    // This property is only valid between onCreateView and
    // onDestroyView.
    private val binding get() = _binding!!

    override fun onCreateView(
            inflater: LayoutInflater,
            container: ViewGroup?,
            savedInstanceState: Bundle?
    ): View {
        _binding = FragmentSentBinding.inflate(inflater, container, false)
        val root: View = binding.root
        val targets = TrackingTargets.instance()

        val sentList = binding.sentItemsList
        sentList.layoutManager = LinearLayoutManager(context)
        val nav = findNavController()
        val sentAdapter = SentItemListAdapter(requireActivity(), nav)
        sentAdapter.onItemDeleted = {
            sentAdapter.submitList(TrackingTargets.instance().sentEvents)
        }

        sentList.adapter = sentAdapter

        targets.cleanUpEvents()

        sentAdapter.submitList(TrackingTargets.instance().sentEvents)
        return root
    }

    override fun onDestroyView() {
        super.onDestroyView()
        _binding = null
    }
}