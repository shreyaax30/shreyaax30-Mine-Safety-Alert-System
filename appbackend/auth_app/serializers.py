from rest_framework import serializers
from .models import User, Alert
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status
from django.contrib.auth import authenticate
from rest_framework_simplejwt.tokens import RefreshToken
from .models import User
from rest_framework.exceptions import ValidationError
from rest_framework_simplejwt.serializers import TokenObtainPairSerializer


class UserSerializer(serializers.ModelSerializer):
    employee_id = serializers.CharField(source='username')

    class Meta:
        model = User
        fields = ['fullName', 'password', 'employee_id']
        extra_kwargs = {'password': {'write_only': True}}

    def create(self, validated_data):
        if User.objects.filter(username=validated_data['employee_id']).exists():
            raise ValidationError({"employee_id": "Employee ID already exists."})
        
        user = User.objects.create_user(
            employee_id=validated_data['employee_id'],
            password=validated_data['password'],
            is_employee=True, # hardcoded
            fullName=validated_data['fullName'],  
            username=validated_data['employee_id'],
        )
        return user

class AlertSerializer(serializers.ModelSerializer):
    fullName = serializers.CharField(source='employee.fullName', read_only=True)
    employee_id = serializers.CharField(source='employee.username', read_only=True)
    created_at = serializers.SerializerMethodField()

    class Meta:
        model = Alert
        fields = ['id', 'fullName', 'employee_id', 'created_at', 'title', 'message', 'status',
                  'resolved_at', 'department', 'issue_type']
        read_only_fields = ['employee_id', 'fullName']

    def get_employee_full_name(self, obj):
        return obj.employee.fullName

    def get_employee_username(self, obj):
        return obj.employee.username

    def get_employee_id(self, obj):
        return obj.employee.employee_id
    
    def get_created_at(self, obj):
        return obj.created_at.strftime('%Y-%m-%d %H:%M:%S') if obj.created_at else "Unknown"
    
    def get_date_submitted(self, obj):
        return obj.created_at.strftime('%Y-%m-%d')

    def get_time_submitted(self, obj):
        return obj.created_at.strftime('%I:%M %p')
    
    def get_fullName(self, obj):
        return obj.employee.full_name if hasattr(obj.employee, 'full_name') else obj.employee.username

    


class EmployeeLoginView(APIView):
    def post(self, request):
        employee_id = request.data.get("employee_id")
        password = request.data.get("password")

        try:
            user = User.objects.get(employee_id=employee_id)
        except User.DoesNotExist:
            return Response({"error": "Invalid credentials"}, status=status.HTTP_400_BAD_REQUEST)

        user = authenticate(username=user.username, password=password)

        if user is not None:
            refresh = RefreshToken.for_user(user)
            return Response({
                'refresh': str(refresh),
                'access': str(refresh.access_token),
            })
        else:
            return Response({"error": "Invalid credentials"}, status=status.HTTP_400_BAD_REQUEST)


class SafetyIssueSerializer(serializers.ModelSerializer):
    employee_id = serializers.CharField(source='employee.employee_id')
    employee_name = serializers.CharField(source='employee.fullName')
    date_submitted = serializers.SerializerMethodField()
    time_submitted = serializers.SerializerMethodField()


    class Meta:
        model = Alert
        fields = ['employee_id', 'title', 'status', 'description', 'date_submitted', 'time_submitted',
                  'department', 'issue_type', 'employee_id', 'employee_name']


class CustomTokenObtainPairSerializer(TokenObtainPairSerializer):
    @classmethod
    def get_token(cls, user):
        token = super().get_token(user)
        # Add custom claims
        token['employee_id'] = user.employee_id
        token['fullName'] = user.fullName
        token['is_admin'] = user.is_admin
        token['is_employee'] = user.is_employee
        return token

    def validate(self, attrs):
        employee_id = attrs.get("employee_id")
        password = attrs.get("password")

        user = authenticate(request=self.context.get('request'), username=employee_id, password=password)

        if not user:
            raise serializers.ValidationError("Invalid employee ID or password")

        refresh = RefreshToken.for_user(user)
        return {
            "refresh": str(refresh),
            "access": str(refresh.access_token),
            "user": {
                "employee_id": user.employee_id,
                "fullName": user.fullName,
                "is_admin": user.is_admin,
                "is_employee": user.is_employee
            }
        }
    


