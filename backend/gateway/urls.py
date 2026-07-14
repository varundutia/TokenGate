from django.urls import include, path
from rest_framework.routers import DefaultRouter

from . import views

router = DefaultRouter()
router.register(r"users", views.UserViewSet)
router.register(r"workspaces", views.WorkspaceViewSet)
router.register(r"conversations", views.ConversationViewSet)
router.register(r"messages", views.MessageViewSet)
router.register(r"request-runs", views.RequestRunViewSet)
router.register(r"routing-decisions", views.RoutingDecisionViewSet)
router.register(r"model-calls", views.ModelCallViewSet)
router.register(r"tool-calls", views.ToolCallViewSet)
router.register(r"documents", views.DocumentViewSet)
router.register(r"document-chunks", views.DocumentChunkViewSet)
router.register(r"cache-entries", views.CacheEntryViewSet)
router.register(r"cache-events", views.CacheEventViewSet)
router.register(r"cost-events", views.CostEventViewSet)
router.register(r"quality-events", views.QualityEventViewSet)
router.register(r"outbox-events", views.OutboxEventViewSet)
router.register(r"model-catalog", views.ModelCatalogViewSet)

urlpatterns = [
    path("health", views.health, name="health"),
    path("", include(router.urls)),
]
