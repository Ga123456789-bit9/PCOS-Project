from rest_framework import serializers
from .models import CycleData, DailyLog


class CycleDataSerializer(serializers.ModelSerializer):
    class Meta:
        model = CycleData
        fields = '__all__'


class DailyLogSerializer(serializers.ModelSerializer):
    class Meta:
        model = DailyLog
        fields = '__all__'