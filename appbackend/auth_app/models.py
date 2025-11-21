from django.db import models
from django.contrib.auth.models import AbstractUser
from django.utils import timezone
from django.conf import settings

# Create your models here.
class User(AbstractUser):
  is_employee = models.BooleanField(default=False)
  is_admin = models.BooleanField(default=False)
  employee_id = models.CharField(max_length=10, unique=True)
  fullName = models.CharField(max_length=100)


  def __str__(self):
        return self.username  

#creating a new database model called Alert
class Alert(models.Model):
    STATUS_CHOICES = [
        ('pending', 'Pending'),
        ('resolved', 'Resolved'),
    ]

    DEPARTMENT_CHOICES = [
        ('Mining', 'Mining'),
        ('Mechanical', 'Mechanical'),
        ('Electrical', 'Electrical'),
        ('Other', 'Other'),
    ]

    ISSUE_TYPE_CHOICES = [
        ('Width of the Haul Road (Gradient and Visibility)', 'Width of the Haul Road (Gradient and Visibility)'),
        ('Embankment and Bund issue', 'Embankment and Bund issue'),
        ('OB and Coal formation issue', 'OB and Coal formation issue'),
        ('PPE Kit issue', 'PPE Kit issue'),
        ('Breakdown of Excavators, Trippers, Dozers, Graders and Surface Miners', 'Breakdown of Excavators, Trippers, Dozers, Graders and Surface Miners'),
        ('Workshop Maintenance issue', 'Workshop Maintenance issue'),
        ('Fore insulation and fighting equipment issue', 'Fore insulation and fighting equipment issue'),
        ('Issue in water pumps', 'Issue in water pumps'),
        ('Issue in 33 KV wires', 'Issue in 33 KV wires'),
        ('Issue in High tension and Low tension cable lines', 'Issue in High tension and Low tension cable lines'),
        ('Other', 'Other'),
    ]

    # Link to the employee who created this alert
    employee = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE)
    title = models.CharField(max_length=100)
    message = models.TextField()
    created_at = models.DateTimeField(default=timezone.now)
    status = models.CharField(max_length=10, choices=STATUS_CHOICES, default='pending')
    resolved_at = models.DateTimeField(null=True, blank=True)
    department = models.CharField(max_length=100, choices=DEPARTMENT_CHOICES, default='Other')
    issue_type = models.CharField(max_length=200, choices=ISSUE_TYPE_CHOICES, default='Other')

    def __str__(self):
        return f"{self.employee.username} - {self.status} - {self.created_at.strftime('%Y-%m-%d %H:%M:%S')}"

    



