from django.shortcuts import render
from rest_framework import generics  #has pre-built templates for POST, GET, PUT, DELETE
from rest_framework.permissions import AllowAny, IsAdminUser   #AllowAny → Lets anyone access this API without logging in. we must allow it so the employee can sign up (unauthenticated requests)
from .models import User, Alert
from .serializers import UserSerializer, AlertSerializer
from rest_framework_simplejwt.views import TokenObtainPairView
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import IsAdminUser
from django.utils import timezone
from django.contrib.auth import authenticate
from rest_framework_simplejwt.tokens import RefreshToken
from .serializers import CustomTokenObtainPairSerializer


#for securing APIs
from rest_framework.views import APIView    #Allows to create APIs using Python classes. Each HTTP method (GET, POST) can become a method in the class
from rest_framework.response import Response  #Returns API responses in JSON format instead of plain text
from rest_framework.permissions import IsAuthenticated  #	A permission class. It checks whether the user has logged in and has a valid JWT token.
from rest_framework import status    # Provides HTTP status codes like 200 (OK), 403 (Forbidden) for readability.
#

# Employee Signup View
# This view accepts POST requests from the Flutter app and creates new employee accounts
class RegisterEmployeeView(generics.CreateAPIView):
  queryset = User.objects.all()   #Tells DRF which table (User) this view works with
  serializer_class = UserSerializer  # Use the serializer to validate input and save data securely
  permission_classes = [AllowAny]      # Allow signup without authentication


# for validating employee/admins login -- looks up the user unfo in db and verify
  #TokenObtainPairView pre-built class from rest_framework_simplejwt - knows how to verify the ids
class LoginView(TokenObtainPairView):
  pass   # This means Don’t add or change anything—just use whatever TokenObtainPairView already does.
  

# Protected API for Employees
class EmployeeDashboardView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request):
        if not request.user.is_employee:
            return Response({"error": "Unauthorized"}, status=status.HTTP_403_FORBIDDEN)

        # Get employee alerts
        alerts = Alert.objects.filter(employee=request.user)

        # Count by status
        pending_count = alerts.filter(status="pending").count()
        resolved_count = alerts.filter(status="resolved").count()

        # Show alerts
        recent_alerts = alerts.order_by('-created_at')
        serializer = AlertSerializer(recent_alerts, many=True)

        data = {
            "employee": {
                "fullName": request.user.fullName,
                "employee_id": request.user.username
            },
            "status_counts": {
                "pending": pending_count,
                "resolved": resolved_count
            },
            "alerts": serializer.data
        }

        return Response(data, status=status.HTTP_200_OK)


# Protected API for Admins
class AdminDashboardView(APIView):
    permission_classes = [IsAuthenticated]  # Require authentication

    def get(self, request):
        # Check if the user is an admin
        if request.user.is_admin:
            return Response({
                "message": f"Welcome {request.user.username}, this is your admin dashboard."
            }, status=status.HTTP_200_OK)
        else:
            return Response({
                "error": "You are not authorized to access this endpoint."
            }, status=status.HTTP_403_FORBIDDEN)
        

class EmployeeAlertView(generics.CreateAPIView):
    serializer_class = AlertSerializer
    permission_classes = [IsAuthenticated]

    def perform_create(self, serializer):
        # Automatically set the employee to the logged-in user
        serializer.save(employee=self.request.user)


class AdminAlertsListView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request):
        if not request.user.is_admin:
            return Response({"error": "Unauthorized"}, status=status.HTTP_403_FORBIDDEN)

        # Show ALL alerts (remove filter by user)
        alerts = Alert.objects.all().order_by('-created_at')
        serializer = AlertSerializer(alerts, many=True)
        return Response({"alerts": serializer.data})
    

@api_view(['PUT'])
@permission_classes([IsAdminUser])
def resolve_alert(request, alert_id):
    try:
        alert = Alert.objects.get(pk=alert_id)
        alert.status = 'resolved'
        alert.resolved_at = timezone.now()
        alert.save()
        return Response({"message": "Alert marked as resolved."}, status=200)
    except Alert.DoesNotExist:
        return Response({"error": "Alert not found."}, status=404)
    


@api_view(['PATCH'])
@permission_classes([IsAuthenticated])
def mark_issue_resolved(request, issue_id):
    try:
        issue = Alert.objects.get(id=issue_id)  # ✅ Correct model
    except Alert.DoesNotExist:
        return Response({'detail': 'Issue not found'}, status=404)

    if not request.user.is_admin:
        return Response({'detail': 'Unauthorized'}, status=403)

    issue.status = 'resolved'
    issue.resolved_at = timezone.now()
    issue.save()

    return Response({'detail': 'Issue marked as resolved'})


class AllSafetyIssuesAPIView(APIView):
    permission_classes = [IsAdminUser]

    def get(self, request):
        alerts = Alert.objects.all().order_by('-created_at')
        serializer = AlertSerializer(alerts, many=True)
        return Response(serializer.data)
    
@api_view(['POST'])
def admin_login(request):
    admin_id = request.data.get('admin_id')
    password = request.data.get('password')

    user = authenticate(username=admin_id, password=password)

    if user is not None and user.is_staff:
        refresh = RefreshToken.for_user(user)

        return Response({
            'message': 'Login successful',
            'admin_id': user.employee_id,
            'admin_name': user.fullName,
            'token': str(refresh.access_token),  # ✅ now you're returning the token!
        })
    else:
        return Response({'error': 'Invalid credentials'}, status=status.HTTP_401_UNAUTHORIZED)
    
@api_view(['GET'])
def issue_summary(request):
    resolved = Alert.objects.filter(status='Resolved').count()
    pending = Alert.objects.filter(status='Pending').count()
    return Response({'resolved': resolved, 'pending': pending})
    

class LoginView(TokenObtainPairView):
    serializer_class = CustomTokenObtainPairSerializer