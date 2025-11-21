from django.contrib import admin
from .models import User, Alert

# Register your models here.
# Register CustomUser so it shows in the Admin Panel
admin.site.register(User)
admin.site.register(Alert)