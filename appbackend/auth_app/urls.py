from django.urls import path
from .views import RegisterEmployeeView, LoginView, EmployeeDashboardView, AdminDashboardView, AdminAlertsListView, EmployeeAlertView, issue_summary, resolve_alert, AllSafetyIssuesAPIView,mark_issue_resolved
from rest_framework_simplejwt.views import TokenObtainPairView, TokenRefreshView
from .views import admin_login


# TokenObtainPairView	Login: Get access + refresh tokens
# TokenRefreshView	Refresh: your access token when it expires

#urlpatters: A list where we map URLs (routes) to their corresponding views for this app
urlpatterns = [
    path('register/', RegisterEmployeeView.as_view(), name='register'),
      #' register/': This is the URL path Flutter will POST to.
      #name='register' → Gives this route an internal name (helpful for Django reverse lookups).

    path('login/', TokenObtainPairView.as_view(), name='token_obtain_pair'),
    path('refresh/', TokenRefreshView.as_view(), name='token_refresh'),
    path('employee/dashboard/', EmployeeDashboardView.as_view(), name='employee-dashboard'),
    path('admin/dashboard/', AdminDashboardView.as_view()),
    path('employee/alerts/create/', EmployeeAlertView.as_view(), name='create-alert'),
    path('admin/alerts/', AdminAlertsListView.as_view(), name='admin_alerts'),
    path('resolve/<int:alert_id>/', resolve_alert, name='resolve_alert'),
    path('admin/issues/', AllSafetyIssuesAPIView.as_view(), name='all-issues'),  # ✅ fixed this line
    path('issues/<int:issue_id>/resolve/', mark_issue_resolved, name='resolve-issue'),
    path('admin/login/', admin_login, name='admin_login'),
    path('api/employee/dashboard/', EmployeeDashboardView.as_view()),
    path('api/issues/summary/', issue_summary, name='issue-summary'),

]