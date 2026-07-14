from rest_framework import serializers

from . import models


class UserSerializer(serializers.ModelSerializer):
    class Meta:
        model = models.User
        fields = "__all__"


class WorkspaceSerializer(serializers.ModelSerializer):
    class Meta:
        model = models.Workspace
        fields = "__all__"


class ConversationSerializer(serializers.ModelSerializer):
    class Meta:
        model = models.Conversation
        fields = "__all__"


class MessageSerializer(serializers.ModelSerializer):
    class Meta:
        model = models.Message
        fields = "__all__"


class RequestRunSerializer(serializers.ModelSerializer):
    class Meta:
        model = models.RequestRun
        fields = "__all__"


class RoutingDecisionSerializer(serializers.ModelSerializer):
    class Meta:
        model = models.RoutingDecision
        fields = "__all__"


class ModelCallSerializer(serializers.ModelSerializer):
    class Meta:
        model = models.ModelCall
        fields = "__all__"


class ToolCallSerializer(serializers.ModelSerializer):
    class Meta:
        model = models.ToolCall
        fields = "__all__"


class DocumentSerializer(serializers.ModelSerializer):
    class Meta:
        model = models.Document
        fields = "__all__"


class DocumentChunkSerializer(serializers.ModelSerializer):
    class Meta:
        model = models.DocumentChunk
        fields = "__all__"


class CacheEntrySerializer(serializers.ModelSerializer):
    class Meta:
        model = models.CacheEntry
        fields = "__all__"


class CacheEventSerializer(serializers.ModelSerializer):
    class Meta:
        model = models.CacheEvent
        fields = "__all__"


class CostEventSerializer(serializers.ModelSerializer):
    class Meta:
        model = models.CostEvent
        fields = "__all__"


class QualityEventSerializer(serializers.ModelSerializer):
    class Meta:
        model = models.QualityEvent
        fields = "__all__"


class OutboxEventSerializer(serializers.ModelSerializer):
    class Meta:
        model = models.OutboxEvent
        fields = "__all__"


class ModelCatalogSerializer(serializers.ModelSerializer):
    class Meta:
        model = models.ModelCatalog
        fields = "__all__"
