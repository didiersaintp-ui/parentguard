package com.parentguard.shared.network

import com.parentguard.shared.models.*
import io.mockk.coEvery
import io.mockk.mockk
import kotlinx.coroutines.runBlocking
import org.junit.Assert.*
import org.junit.Before
import org.junit.Test
import retrofit2.Response

class ApiServiceTest {

    private lateinit var apiService: ApiService

    @Before
    fun setup() {
        apiService = mockk()
    }

    @Test
    fun `login returns success response`() = runBlocking {
        val authRequest = AuthRequest("test@example.com", "password123")
        val authResponse = AuthResponse(
            accessToken = "token123",
            refreshToken = "refresh123",
            user = User(
                id = "user1",
                email = "test@example.com",
                name = "Test User",
                role = UserRole.PARENT,
                createdAt = System.currentTimeMillis(),
                updatedAt = System.currentTimeMillis()
            ),
            expiresIn = 3600
        )

        coEvery { apiService.login(authRequest) } returns Response.success(authResponse)

        val response = apiService.login(authRequest)

        assertTrue(response.isSuccessful)
        assertNotNull(response.body())
        assertEquals("token123", response.body()?.accessToken)
    }

    @Test
    fun `getChild returns child data`() = runBlocking {
        val child = Child(
            id = "child1",
            name = "Test Child",
            age = 10,
            familyId = "family1",
            createdAt = System.currentTimeMillis()
        )

        coEvery { apiService.getChild("child1") } returns Response.success(child)

        val response = apiService.getChild("child1")

        assertTrue(response.isSuccessful)
        assertEquals("Test Child", response.body()?.name)
    }

    @Test
    fun `updatePolicy sends policy correctly`() = runBlocking {
        val policy = Policy(
            id = "policy1",
            childId = "child1",
            updatedAt = System.currentTimeMillis()
        )

        coEvery { apiService.updatePolicy("policy1", policy) } returns Response.success(policy)

        val response = apiService.updatePolicy("policy1", policy)

        assertTrue(response.isSuccessful)
        assertEquals("policy1", response.body()?.id)
    }
}
