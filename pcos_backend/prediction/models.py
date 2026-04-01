from django.db import models
from users.models import UserProfile

class Prediction(models.Model):
    user = models.ForeignKey(
        UserProfile,
        on_delete=models.CASCADE,
        related_name='predictions'
    )

    prediction_result = models.IntegerField()
    probability = models.FloatField()

    risk_level = models.CharField(max_length=20)   # ✅ ADD THIS
    message = models.TextField(null=True, blank=True)  # optional

    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"{self.user.name} - {self.risk_level} ({self.probability:.2f})"