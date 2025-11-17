package com.parentguard.parent.data.repository

import com.parentguard.shared.models.AuthRequest
import com.parentguard.shared.models.GoogleAuthRequest
import com.parentguard.shared.models.User
import com.parentguard.shared.network.ApiService
import com.parentguard.shared.storage.SecureStorage
import com.parentguard.shared.utils.Result
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.flow
import kotlinx.coroutines.flow.map
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class AuthRepository @Inject constructor(
    private val apiService: ApiService,
    private val secureStorage: SecureStorage
) {

    val isAuthenticated: Flow<Boolean> = flow {
        emit(secureStorage.getAccessToken() != null)
    }

    val hasCompletedOnboarding: Flow<Boolean> = flow {
        emit(secureStorage.getFamilyId() != null)
    }

    suspend fun login(request: AuthRequest): Flow<Result<User>> = flow {
        emit(Result.Loading)
        try {
            val response = apiService.login(request)
            if (response.isSuccessful && response.body() != null) {
                val authResponse = response.body()!!
                secureStorage.saveAccessToken(authResponse.accessToken)
                secureStorage.saveRefreshToken(authResponse.refreshToken)
                secureStorage.saveUserId(authResponse.user.id)
                authResponse.user.familyId?.let { secureStorage.saveFamilyId(it) }
                emit(Result.Success(authResponse.user))
            } else {
                emit(Result.Error(Exception("Login failed: ${response.message()}")))
            }
        } catch (e: Exception) {
            emit(Result.Error(e, e.message))
        }
    }

    suspend fun register(request: AuthRequest, name: String): Flow<Result<User>> = flow {
        emit(Result.Loading)
        try {
            val response = apiService.register(request)
            if (response.isSuccessful && response.body() != null) {
                val authResponse = response.body()!!
                secureStorage.saveAccessToken(authResponse.accessToken)
                secureStorage.saveRefreshToken(authResponse.refreshToken)
                secureStorage.saveUserId(authResponse.user.id)
                emit(Result.Success(authResponse.user))
            } else {
                emit(Result.Error(Exception("Registration failed: ${response.message()}")))
            }
        } catch (e: Exception) {
            emit(Result.Error(e, e.message))
        }
    }

    suspend fun googleAuth(request: GoogleAuthRequest): Flow<Result<User>> = flow {
        emit(Result.Loading)
        try {
            val response = apiService.googleAuth(request)
            if (response.isSuccessful && response.body() != null) {
                val authResponse = response.body()!!
                secureStorage.saveAccessToken(authResponse.accessToken)
                secureStorage.saveRefreshToken(authResponse.refreshToken)
                secureStorage.saveUserId(authResponse.user.id)
                authResponse.user.familyId?.let { secureStorage.saveFamilyId(it) }
                emit(Result.Success(authResponse.user))
            } else {
                emit(Result.Error(Exception("Google auth failed: ${response.message()}")))
            }
        } catch (e: Exception) {
            emit(Result.Error(e, e.message))
        }
    }

    suspend fun logout() {
        try {
            apiService.logout()
        } catch (e: Exception) {
            // Log error but continue with local logout
        } finally {
            secureStorage.clearAll()
        }
    }

    fun getCurrentUserId(): String? {
        return secureStorage.getUserId()
    }

    fun getFamilyId(): String? {
        return secureStorage.getFamilyId()
    }
}
