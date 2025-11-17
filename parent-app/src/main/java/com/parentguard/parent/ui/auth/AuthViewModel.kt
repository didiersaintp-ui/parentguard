package com.parentguard.parent.ui.auth

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.parentguard.parent.data.repository.AuthRepository
import com.parentguard.shared.models.AuthRequest
import com.parentguard.shared.models.GoogleAuthRequest
import com.parentguard.shared.utils.Result
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.launch
import javax.inject.Inject

@HiltViewModel
class AuthViewModel @Inject constructor(
    private val authRepository: AuthRepository
) : ViewModel() {

    private val _authState = MutableStateFlow<AuthState>(AuthState.Idle)
    val authState: StateFlow<AuthState> = _authState.asStateFlow()

    val isAuthenticated: StateFlow<Boolean> = authRepository.isAuthenticated
        .stateIn(viewModelScope, SharingStarted.Eagerly, false)

    val hasCompletedOnboarding: StateFlow<Boolean> = authRepository.hasCompletedOnboarding
        .stateIn(viewModelScope, SharingStarted.Eagerly, false)

    fun login(email: String, password: String) {
        viewModelScope.launch {
            _authState.value = AuthState.Loading

            authRepository.login(AuthRequest(email, password)).collect { result ->
                _authState.value = when (result) {
                    is Result.Success -> AuthState.Success
                    is Result.Error -> AuthState.Error(result.exception.message ?: "Login failed")
                    is Result.Loading -> AuthState.Loading
                }
            }
        }
    }

    fun register(email: String, password: String, name: String) {
        viewModelScope.launch {
            _authState.value = AuthState.Loading

            authRepository.register(AuthRequest(email, password), name).collect { result ->
                _authState.value = when (result) {
                    is Result.Success -> AuthState.Success
                    is Result.Error -> AuthState.Error(result.exception.message ?: "Registration failed")
                    is Result.Loading -> AuthState.Loading
                }
            }
        }
    }

    fun googleSignIn(idToken: String) {
        viewModelScope.launch {
            _authState.value = AuthState.Loading

            authRepository.googleAuth(GoogleAuthRequest(idToken)).collect { result ->
                _authState.value = when (result) {
                    is Result.Success -> AuthState.Success
                    is Result.Error -> AuthState.Error(result.exception.message ?: "Google sign-in failed")
                    is Result.Loading -> AuthState.Loading
                }
            }
        }
    }

    fun logout() {
        viewModelScope.launch {
            authRepository.logout()
            _authState.value = AuthState.Idle
        }
    }

    fun resetAuthState() {
        _authState.value = AuthState.Idle
    }
}

sealed class AuthState {
    object Idle : AuthState()
    object Loading : AuthState()
    object Success : AuthState()
    data class Error(val message: String) : AuthState()
}
