package com.parentguard.parent.ui.dashboard

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.parentguard.parent.data.repository.AuthRepository
import com.parentguard.parent.data.repository.ChildRepository
import com.parentguard.parent.data.repository.RequestRepository
import com.parentguard.parent.data.repository.AlertRepository
import com.parentguard.shared.models.*
import com.parentguard.shared.utils.Result
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.launch
import javax.inject.Inject

@HiltViewModel
class DashboardViewModel @Inject constructor(
    private val authRepository: AuthRepository,
    private val childRepository: ChildRepository,
    private val requestRepository: RequestRepository,
    private val alertRepository: AlertRepository
) : ViewModel() {

    private val _uiState = MutableStateFlow<DashboardUiState>(DashboardUiState.Loading)
    val uiState: StateFlow<DashboardUiState> = _uiState.asStateFlow()

    private val _children = MutableStateFlow<List<Child>>(emptyList())
    val children: StateFlow<List<Child>> = _children.asStateFlow()

    private val _pendingRequests = MutableStateFlow<List<ChildRequest>>(emptyList())
    val pendingRequests: StateFlow<List<ChildRequest>> = _pendingRequests.asStateFlow()

    private val _unreadAlerts = MutableStateFlow<List<Alert>>(emptyList())
    val unreadAlerts: StateFlow<List<Alert>> = _unreadAlerts.asStateFlow()

    init {
        loadDashboardData()
    }

    fun loadDashboardData() {
        viewModelScope.launch {
            _uiState.value = DashboardUiState.Loading

            val familyId = authRepository.getFamilyId()
            if (familyId == null) {
                _uiState.value = DashboardUiState.Error("No family found")
                return@launch
            }

            // Load children
            childRepository.getFamilyChildren(familyId).collect { result ->
                when (result) {
                    is Result.Success -> {
                        _children.value = result.data
                        loadPendingRequests(familyId)
                        loadUnreadAlerts(familyId)
                        _uiState.value = DashboardUiState.Success
                    }
                    is Result.Error -> {
                        _uiState.value = DashboardUiState.Error(result.message ?: "Failed to load children")
                    }
                    is Result.Loading -> {
                        _uiState.value = DashboardUiState.Loading
                    }
                }
            }
        }
    }

    private fun loadPendingRequests(familyId: String) {
        viewModelScope.launch {
            requestRepository.getFamilyRequests(familyId).collect { result ->
                if (result is Result.Success) {
                    _pendingRequests.value = result.data.filter { it.status == RequestStatus.PENDING }
                }
            }
        }
    }

    private fun loadUnreadAlerts(familyId: String) {
        viewModelScope.launch {
            alertRepository.getUnreadAlerts(familyId).collect { result ->
                if (result is Result.Success) {
                    _unreadAlerts.value = result.data
                }
            }
        }
    }

    fun refresh() {
        loadDashboardData()
    }
}

sealed class DashboardUiState {
    object Loading : DashboardUiState()
    object Success : DashboardUiState()
    data class Error(val message: String) : DashboardUiState()
}
