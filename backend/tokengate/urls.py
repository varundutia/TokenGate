from django.contrib import admin
from django.urls import include, path

from gateway.views import health

urlpatterns = [
    path("admin/", admin.site.urls),
    path("health", health, name="root-health"),
    path("api/", include("gateway.urls")),
]
