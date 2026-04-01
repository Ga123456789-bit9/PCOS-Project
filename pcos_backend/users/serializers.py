from rest_framework import serializers
from .models import UserProfile

class SignupSerializer(serializers.ModelSerializer):
    class Meta:
        model = UserProfile
        fields = ['id', 'name', 'email', 'password', 'age']
        extra_kwargs = {
            'password': {'write_only': True}
        }

    def create(self, validated_data):
        return UserProfile.objects.create(**validated_data)