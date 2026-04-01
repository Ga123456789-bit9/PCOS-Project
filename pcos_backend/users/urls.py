from django.urls import path
from .views import signup
from .views import save_baseline

urlpatterns = [
    path('signup/', signup),
    path('baseline/', save_baseline),
]

