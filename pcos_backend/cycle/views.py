from django.shortcuts import render

# Create your views here.
from rest_framework.decorators import api_view
from rest_framework.response import Response
from .models import CycleData, DailyLog
from .serializers import CycleDataSerializer, DailyLogSerializer


@api_view(['POST'])
def add_cycle(request):
    serializer = CycleDataSerializer(data=request.data)
    if serializer.is_valid():
        serializer.save()
        return Response(serializer.data)
    return Response(serializer.errors)


@api_view(['POST'])
def add_daily_log(request):
    serializer = DailyLogSerializer(data=request.data)
    if serializer.is_valid():
        serializer.save()
        return Response(serializer.data)
    return Response(serializer.errors)