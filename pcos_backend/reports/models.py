from django.db import models
from users.models import UserProfile

class Report(models.Model):
    user = models.ForeignKey(UserProfile, on_delete=models.CASCADE)

    risk_level = models.CharField(max_length=20)
    summary = models.TextField()

    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"Report - {self.user.name}"