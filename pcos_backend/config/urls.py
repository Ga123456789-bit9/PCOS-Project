from django.contrib import admin
from django.urls import path, include

urlpatterns = [
    path('admin/', admin.site.urls),

    path('api/users/', include('users.urls')),
    path('api/cycle/', include('cycle.urls')),
    path('api/prediction/', include('prediction.urls')),
]
