package com.parentguard.parent.ui.navigation

import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.navigation.NavHostController
import androidx.navigation.NavType
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.rememberNavController
import androidx.navigation.navArgument
import com.parentguard.parent.ui.auth.LoginScreen
import com.parentguard.parent.ui.auth.RegisterScreen
import com.parentguard.parent.ui.auth.AuthViewModel
import com.parentguard.parent.ui.onboarding.OnboardingScreen
import com.parentguard.parent.ui.dashboard.DashboardScreen
import com.parentguard.parent.ui.child.ChildDetailScreen
import com.parentguard.parent.ui.requests.RequestsScreen
import com.parentguard.parent.ui.settings.SettingsScreen
import com.parentguard.parent.ui.reports.ReportsScreen
import com.parentguard.parent.ui.location.LocationScreen

sealed class Screen(val route: String) {
    object Login : Screen("login")
    object Register : Screen("register")
    object Onboarding : Screen("onboarding")
    object Dashboard : Screen("dashboard")
    object ChildDetail : Screen("child/{childId}") {
        fun createRoute(childId: String) = "child/$childId"
    }
    object Requests : Screen("requests")
    object Settings : Screen("settings")
    object Reports : Screen("reports/{childId}") {
        fun createRoute(childId: String) = "reports/$childId"
    }
    object Location : Screen("location/{childId}") {
        fun createRoute(childId: String) = "location/$childId"
    }
}

@Composable
fun ParentNavHost(
    navController: NavHostController = rememberNavController(),
    authViewModel: AuthViewModel = hiltViewModel()
) {
    val isAuthenticated by authViewModel.isAuthenticated.collectAsState()
    val hasCompletedOnboarding by authViewModel.hasCompletedOnboarding.collectAsState()

    val startDestination = when {
        !isAuthenticated -> Screen.Login.route
        !hasCompletedOnboarding -> Screen.Onboarding.route
        else -> Screen.Dashboard.route
    }

    NavHost(
        navController = navController,
        startDestination = startDestination
    ) {
        // Authentication
        composable(Screen.Login.route) {
            LoginScreen(
                onLoginSuccess = {
                    navController.navigate(Screen.Dashboard.route) {
                        popUpTo(Screen.Login.route) { inclusive = true }
                    }
                },
                onNavigateToRegister = {
                    navController.navigate(Screen.Register.route)
                }
            )
        }

        composable(Screen.Register.route) {
            RegisterScreen(
                onRegisterSuccess = {
                    navController.navigate(Screen.Onboarding.route) {
                        popUpTo(Screen.Register.route) { inclusive = true }
                    }
                },
                onNavigateToLogin = {
                    navController.popBackStack()
                }
            )
        }

        composable(Screen.Onboarding.route) {
            OnboardingScreen(
                onOnboardingComplete = {
                    navController.navigate(Screen.Dashboard.route) {
                        popUpTo(Screen.Onboarding.route) { inclusive = true }
                    }
                }
            )
        }

        // Main app
        composable(Screen.Dashboard.route) {
            DashboardScreen(
                onNavigateToChild = { childId ->
                    navController.navigate(Screen.ChildDetail.createRoute(childId))
                },
                onNavigateToRequests = {
                    navController.navigate(Screen.Requests.route)
                },
                onNavigateToSettings = {
                    navController.navigate(Screen.Settings.route)
                }
            )
        }

        composable(
            route = Screen.ChildDetail.route,
            arguments = listOf(navArgument("childId") { type = NavType.StringType })
        ) { backStackEntry ->
            val childId = backStackEntry.arguments?.getString("childId") ?: return@composable
            ChildDetailScreen(
                childId = childId,
                onNavigateBack = { navController.popBackStack() },
                onNavigateToReports = {
                    navController.navigate(Screen.Reports.createRoute(childId))
                },
                onNavigateToLocation = {
                    navController.navigate(Screen.Location.createRoute(childId))
                }
            )
        }

        composable(Screen.Requests.route) {
            RequestsScreen(
                onNavigateBack = { navController.popBackStack() }
            )
        }

        composable(Screen.Settings.route) {
            SettingsScreen(
                onNavigateBack = { navController.popBackStack() },
                onLogout = {
                    navController.navigate(Screen.Login.route) {
                        popUpTo(0) { inclusive = true }
                    }
                }
            )
        }

        composable(
            route = Screen.Reports.route,
            arguments = listOf(navArgument("childId") { type = NavType.StringType })
        ) { backStackEntry ->
            val childId = backStackEntry.arguments?.getString("childId") ?: return@composable
            ReportsScreen(
                childId = childId,
                onNavigateBack = { navController.popBackStack() }
            )
        }

        composable(
            route = Screen.Location.route,
            arguments = listOf(navArgument("childId") { type = NavType.StringType })
        ) { backStackEntry ->
            val childId = backStackEntry.arguments?.getString("childId") ?: return@composable
            LocationScreen(
                childId = childId,
                onNavigateBack = { navController.popBackStack() }
            )
        }
    }
}
