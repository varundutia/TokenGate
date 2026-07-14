from django.utils import timezone
from rest_framework import viewsets
from rest_framework.decorators import api_view
from rest_framework.response import Response

from . import models, serializers


@api_view(["GET"])
def health(request):
    return Response(
        {
            "status": "ok",
            "service": "tokengate-backend",
            "timestamp": timezone.now().isoformat(),
        }
    )


class UserViewSet(viewsets.ModelViewSet):
    queryset = models.User.objects.all().order_by("-created_at")
    serializer_class = serializers.UserSerializer


class WorkspaceViewSet(viewsets.ModelViewSet):
    queryset = models.Workspace.objects.all().order_by("-created_at")
    serializer_class = serializers.WorkspaceSerializer


class ConversationViewSet(viewsets.ModelViewSet):
    queryset = models.Conversation.objects.all().order_by("-updated_at")
    serializer_class = serializers.ConversationSerializer


class MessageViewSet(viewsets.ModelViewSet):
    queryset = models.Message.objects.all().order_by("-created_at")
    serializer_class = serializers.MessageSerializer


class RequestRunViewSet(viewsets.ModelViewSet):
    queryset = models.RequestRun.objects.all().order_by("-started_at")
    serializer_class = serializers.RequestRunSerializer


class RoutingDecisionViewSet(viewsets.ModelViewSet):
    queryset = models.RoutingDecision.objects.all().order_by("-created_at")
    serializer_class = serializers.RoutingDecisionSerializer


class ModelCallViewSet(viewsets.ModelViewSet):
    queryset = models.ModelCall.objects.all().order_by("-started_at")
    serializer_class = serializers.ModelCallSerializer


class ToolCallViewSet(viewsets.ModelViewSet):
    queryset = models.ToolCall.objects.all().order_by("-created_at")
    serializer_class = serializers.ToolCallSerializer


class DocumentViewSet(viewsets.ModelViewSet):
    queryset = models.Document.objects.all().order_by("-created_at")
    serializer_class = serializers.DocumentSerializer


class DocumentChunkViewSet(viewsets.ModelViewSet):
    queryset = models.DocumentChunk.objects.all().order_by("chunk_index")
    serializer_class = serializers.DocumentChunkSerializer


class CacheEntryViewSet(viewsets.ModelViewSet):
    queryset = models.CacheEntry.objects.all().order_by("-created_at")
    serializer_class = serializers.CacheEntrySerializer


class CacheEventViewSet(viewsets.ModelViewSet):
    queryset = models.CacheEvent.objects.all().order_by("-created_at")
    serializer_class = serializers.CacheEventSerializer


class CostEventViewSet(viewsets.ModelViewSet):
    queryset = models.CostEvent.objects.all().order_by("-created_at")
    serializer_class = serializers.CostEventSerializer


class QualityEventViewSet(viewsets.ModelViewSet):
    queryset = models.QualityEvent.objects.all().order_by("-created_at")
    serializer_class = serializers.QualityEventSerializer


class OutboxEventViewSet(viewsets.ModelViewSet):
    queryset = models.OutboxEvent.objects.all().order_by("-created_at")
    serializer_class = serializers.OutboxEventSerializer


class ModelCatalogViewSet(viewsets.ModelViewSet):
    queryset = models.ModelCatalog.objects.all().order_by("-created_at")
    serializer_class = serializers.ModelCatalogSerializer
