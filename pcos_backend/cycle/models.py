from django.db import models
from users.models import UserProfile


class CycleData(models.Model):
    user = models.ForeignKey(UserProfile, on_delete=models.CASCADE, related_name='cycles')

    cycle_length = models.IntegerField()
    period_duration = models.IntegerField()
    period_regularity = models.CharField(max_length=20)
    last_period_date = models.DateField()

    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"{self.user.name} - Cycle"


# 👇 ADD IT HERE (same file)
class DailyLog(models.Model):
    user = models.ForeignKey(UserProfile, on_delete=models.CASCADE, related_name='daily_logs')

    date = models.DateField()

    weight_gain = models.BooleanField(default=False)
    hair_growth = models.BooleanField(default=False)
    skin_darkening = models.BooleanField(default=False)
    hair_loss = models.BooleanField(default=False)
    acne = models.BooleanField(default=False)

    notes = models.TextField(blank=True, null=True)
    
    class Meta:
        unique_together = ('user', 'date')

    def __str__(self):
        return f"{self.user.name} - {self.date}"