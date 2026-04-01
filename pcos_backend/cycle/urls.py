from django.urls import path
from .views import add_cycle, add_daily_log

urlpatterns = [
    path('cycle/', add_cycle),
    path('daily-log/', add_daily_log),
]