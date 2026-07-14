import uuid

from django.db import models


class MessageRole(models.TextChoices):
    USER = "USER", "User"
    ASSISTANT = "ASSISTANT", "Assistant"
    SYSTEM = "SYSTEM", "System"
    TOOL = "TOOL", "Tool"


class RunStatus(models.TextChoices):
    PENDING = "PENDING", "Pending"
    COMPLETED = "COMPLETED", "Completed"
    FAILED = "FAILED", "Failed"
    CANCELLED = "CANCELLED", "Cancelled"


class RouteType(models.TextChoices):
    LOCAL = "LOCAL", "Local"
    CLOUD = "CLOUD", "Cloud"
    CACHE = "CACHE", "Cache"
    RAG = "RAG", "RAG"
    TOOL = "TOOL", "Tool"
    HYBRID = "HYBRID", "Hybrid"


class RouterType(models.TextChoices):
    RULES = "RULES", "Rules"
    OLLAMA = "OLLAMA", "Ollama"
    HYBRID = "HYBRID", "Hybrid"
    MANUAL_EVAL = "MANUAL_EVAL", "Manual eval"


class ComplexityLevel(models.TextChoices):
    LOW = "LOW", "Low"
    MEDIUM = "MEDIUM", "Medium"
    HIGH = "HIGH", "High"


class PrivacyRiskLevel(models.TextChoices):
    LOW = "LOW", "Low"
    MEDIUM = "MEDIUM", "Medium"
    HIGH = "HIGH", "High"


class ModelCallType(models.TextChoices):
    ROUTER = "ROUTER", "Router"
    COMPRESSION = "COMPRESSION", "Compression"
    FINAL = "FINAL", "Final"
    FALLBACK = "FALLBACK", "Fallback"
    EVALUATOR = "EVALUATOR", "Evaluator"
    EMBEDDING = "EMBEDDING", "Embedding"


class ProviderType(models.TextChoices):
    OLLAMA = "OLLAMA", "Ollama"
    OPENAI = "OPENAI", "OpenAI"
    ANTHROPIC = "ANTHROPIC", "Anthropic"
    CACHE = "CACHE", "Cache"
    MCP = "MCP", "MCP"
    LOCAL = "LOCAL", "Local"
    OTHER = "OTHER", "Other"


class CallStatus(models.TextChoices):
    PENDING = "PENDING", "Pending"
    COMPLETED = "COMPLETED", "Completed"
    FAILED = "FAILED", "Failed"
    CANCELLED = "CANCELLED", "Cancelled"


class CacheType(models.TextChoices):
    EXACT = "EXACT", "Exact"
    SEMANTIC = "SEMANTIC", "Semantic"
    PROMPT = "PROMPT", "Prompt"
    CONTEXT = "CONTEXT", "Context"


class SourceType(models.TextChoices):
    FILE = "FILE", "File"
    URL = "URL", "URL"
    PASTE = "PASTE", "Paste"
    FOLDER = "FOLDER", "Folder"
    DATABASE = "DATABASE", "Database"


class RatingSource(models.TextChoices):
    USER = "USER", "User"
    EVALUATOR_MODEL = "EVALUATOR_MODEL", "Evaluator model"
    BENCHMARK = "BENCHMARK", "Benchmark"
    MANUAL = "MANUAL", "Manual"


class OutboxStatus(models.TextChoices):
    PENDING = "PENDING", "Pending"
    PROCESSING = "PROCESSING", "Processing"
    SYNCED = "SYNCED", "Synced"
    FAILED = "FAILED", "Failed"


class User(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    email = models.EmailField(unique=True, null=True, blank=True)
    display_name = models.CharField(max_length=255, null=True, blank=True)
    settings_json = models.JSONField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = "users"

    def __str__(self):
        return self.display_name or self.email or str(self.id)


class Workspace(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    user = models.ForeignKey(
        User, on_delete=models.CASCADE, related_name="workspaces"
    )
    name = models.CharField(max_length=255)
    settings_json = models.JSONField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = "workspaces"
        indexes = [models.Index(fields=["user"])]

    def __str__(self):
        return self.name


class Conversation(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    workspace = models.ForeignKey(
        Workspace, on_delete=models.CASCADE, related_name="conversations"
    )
    title = models.CharField(max_length=255)
    summary = models.TextField(null=True, blank=True)
    metadata_json = models.JSONField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    archived_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        db_table = "conversations"
        indexes = [models.Index(fields=["workspace", "updated_at"])]

    def __str__(self):
        return self.title


class Message(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    conversation = models.ForeignKey(
        Conversation, on_delete=models.CASCADE, related_name="messages"
    )
    role = models.CharField(max_length=16, choices=MessageRole.choices)
    content = models.TextField()
    token_count = models.IntegerField(null=True, blank=True)
    metadata_json = models.JSONField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "messages"
        indexes = [models.Index(fields=["conversation", "created_at"])]


class RequestRun(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    conversation = models.ForeignKey(
        Conversation, on_delete=models.CASCADE, related_name="request_runs"
    )
    user_message = models.ForeignKey(
        Message,
        on_delete=models.PROTECT,
        related_name="user_request_runs",
    )
    assistant_message = models.ForeignKey(
        Message,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="assistant_request_runs",
    )
    status = models.CharField(
        max_length=16, choices=RunStatus.choices, default=RunStatus.PENDING
    )
    route_type = models.CharField(
        max_length=16, choices=RouteType.choices, null=True, blank=True
    )
    selected_provider = models.CharField(
        max_length=16, choices=ProviderType.choices, null=True, blank=True
    )
    selected_model = models.CharField(max_length=255, null=True, blank=True)
    original_prompt_hash = models.CharField(max_length=255, null=True, blank=True)
    original_prompt_text = models.TextField(null=True, blank=True)
    compressed_prompt_text = models.TextField(null=True, blank=True)
    response_hash = models.CharField(max_length=255, null=True, blank=True)
    input_tokens_estimated = models.IntegerField(null=True, blank=True)
    output_tokens_estimated = models.IntegerField(null=True, blank=True)
    input_tokens_actual = models.IntegerField(null=True, blank=True)
    output_tokens_actual = models.IntegerField(null=True, blank=True)
    tokens_saved = models.IntegerField(null=True, blank=True)
    estimated_cost = models.DecimalField(
        max_digits=12, decimal_places=6, null=True, blank=True
    )
    actual_cost = models.DecimalField(
        max_digits=12, decimal_places=6, null=True, blank=True
    )
    cost_saved = models.DecimalField(
        max_digits=12, decimal_places=6, null=True, blank=True
    )
    latency_ms = models.IntegerField(null=True, blank=True)
    cache_hit = models.BooleanField(default=False)
    tool_used = models.BooleanField(default=False)
    rag_used = models.BooleanField(default=False)
    compression_used = models.BooleanField(default=False)
    fallback_used = models.BooleanField(default=False)
    metadata_json = models.JSONField(null=True, blank=True)
    error_message = models.TextField(null=True, blank=True)
    started_at = models.DateTimeField(auto_now_add=True)
    completed_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        db_table = "request_runs"
        indexes = [
            models.Index(fields=["conversation", "started_at"]),
            models.Index(fields=["status", "started_at"]),
            models.Index(fields=["selected_provider", "selected_model"]),
        ]


class RoutingDecision(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    request_run = models.ForeignKey(
        RequestRun, on_delete=models.CASCADE, related_name="routing_decisions"
    )
    router_type = models.CharField(max_length=16, choices=RouterType.choices)
    task_type = models.CharField(max_length=255, null=True, blank=True)
    complexity = models.CharField(
        max_length=16, choices=ComplexityLevel.choices, null=True, blank=True
    )
    confidence = models.FloatField(null=True, blank=True)
    recommended_route = models.CharField(
        max_length=16, choices=RouteType.choices, null=True, blank=True
    )
    recommended_provider = models.CharField(
        max_length=16, choices=ProviderType.choices, null=True, blank=True
    )
    recommended_model = models.CharField(max_length=255, null=True, blank=True)
    requires_compression = models.BooleanField(default=False)
    requires_rag = models.BooleanField(default=False)
    requires_tool = models.BooleanField(default=False)
    requires_cloud = models.BooleanField(default=False)
    privacy_risk_level = models.CharField(
        max_length=16, choices=PrivacyRiskLevel.choices, null=True, blank=True
    )
    reasoning_summary = models.TextField(null=True, blank=True)
    raw_decision_json = models.JSONField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "routing_decisions"
        indexes = [
            models.Index(fields=["request_run"]),
            models.Index(fields=["router_type", "created_at"]),
        ]


class ModelCall(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    request_run = models.ForeignKey(
        RequestRun, on_delete=models.CASCADE, related_name="model_calls"
    )
    call_type = models.CharField(max_length=16, choices=ModelCallType.choices)
    provider = models.CharField(max_length=16, choices=ProviderType.choices)
    model = models.CharField(max_length=255)
    status = models.CharField(
        max_length=16, choices=CallStatus.choices, default=CallStatus.PENDING
    )
    input_tokens = models.IntegerField(null=True, blank=True)
    output_tokens = models.IntegerField(null=True, blank=True)
    estimated_cost = models.DecimalField(
        max_digits=12, decimal_places=6, null=True, blank=True
    )
    actual_cost = models.DecimalField(
        max_digits=12, decimal_places=6, null=True, blank=True
    )
    latency_ms = models.IntegerField(null=True, blank=True)
    prompt_hash = models.CharField(max_length=255, null=True, blank=True)
    response_hash = models.CharField(max_length=255, null=True, blank=True)
    error_message = models.TextField(null=True, blank=True)
    metadata_json = models.JSONField(null=True, blank=True)
    started_at = models.DateTimeField(auto_now_add=True)
    completed_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        db_table = "model_calls"
        indexes = [
            models.Index(fields=["request_run"]),
            models.Index(fields=["provider", "model", "started_at"]),
        ]


class ToolCall(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    request_run = models.ForeignKey(
        RequestRun, on_delete=models.CASCADE, related_name="tool_calls"
    )
    tool_server = models.CharField(max_length=255)
    tool_name = models.CharField(max_length=255)
    status = models.CharField(
        max_length=16, choices=CallStatus.choices, default=CallStatus.PENDING
    )
    input_json = models.JSONField(null=True, blank=True)
    output_json = models.JSONField(null=True, blank=True)
    latency_ms = models.IntegerField(null=True, blank=True)
    error_message = models.TextField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "tool_calls"
        indexes = [
            models.Index(fields=["request_run"]),
            models.Index(fields=["tool_server", "tool_name"]),
        ]


class Document(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    workspace = models.ForeignKey(
        Workspace, on_delete=models.CASCADE, related_name="documents"
    )
    source_type = models.CharField(max_length=16, choices=SourceType.choices)
    source_uri = models.CharField(max_length=1024, null=True, blank=True)
    title = models.CharField(max_length=255)
    content_hash = models.CharField(max_length=255)
    token_count = models.IntegerField(null=True, blank=True)
    metadata_json = models.JSONField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = "documents"
        constraints = [
            models.UniqueConstraint(
                fields=["workspace", "content_hash"],
                name="documents_workspace_content_hash_key",
            )
        ]
        indexes = [models.Index(fields=["workspace", "source_type"])]

    def __str__(self):
        return self.title


class DocumentChunk(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    document = models.ForeignKey(
        Document, on_delete=models.CASCADE, related_name="chunks"
    )
    chunk_index = models.IntegerField()
    content = models.TextField(null=True, blank=True)
    content_hash = models.CharField(max_length=255)
    token_count = models.IntegerField(null=True, blank=True)
    embedding_id = models.CharField(max_length=255, null=True, blank=True)
    metadata_json = models.JSONField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "document_chunks"
        constraints = [
            models.UniqueConstraint(
                fields=["document", "chunk_index"],
                name="document_chunks_document_chunk_index_key",
            )
        ]
        indexes = [
            models.Index(fields=["document"]),
            models.Index(fields=["embedding_id"]),
        ]


class CacheEntry(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    workspace = models.ForeignKey(
        Workspace, on_delete=models.CASCADE, related_name="cache_entries"
    )
    cache_type = models.CharField(max_length=16, choices=CacheType.choices)
    prompt_hash = models.CharField(max_length=255)
    normalized_prompt = models.TextField(null=True, blank=True)
    response_text = models.TextField(null=True, blank=True)
    response_hash = models.CharField(max_length=255, null=True, blank=True)
    provider = models.CharField(
        max_length=16, choices=ProviderType.choices, null=True, blank=True
    )
    model = models.CharField(max_length=255, null=True, blank=True)
    token_cost_saved = models.IntegerField(default=0)
    money_cost_saved = models.DecimalField(
        max_digits=12, decimal_places=6, default=0
    )
    hit_count = models.IntegerField(default=0)
    metadata_json = models.JSONField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)
    last_hit_at = models.DateTimeField(null=True, blank=True)
    expires_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        db_table = "cache_entries"
        constraints = [
            models.UniqueConstraint(
                fields=["workspace", "cache_type", "prompt_hash"],
                name="cache_entries_workspace_cache_type_prompt_hash_key",
            )
        ]
        indexes = [models.Index(fields=["workspace", "last_hit_at"])]


class CacheEvent(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    request_run = models.ForeignKey(
        RequestRun, on_delete=models.CASCADE, related_name="cache_events"
    )
    cache_entry = models.ForeignKey(
        CacheEntry,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="cache_events",
    )
    cache_type = models.CharField(max_length=16, choices=CacheType.choices)
    hit = models.BooleanField()
    similarity_score = models.FloatField(null=True, blank=True)
    tokens_saved = models.IntegerField(null=True, blank=True)
    cost_saved = models.DecimalField(
        max_digits=12, decimal_places=6, null=True, blank=True
    )
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "cache_events"
        indexes = [
            models.Index(fields=["request_run"]),
            models.Index(fields=["cache_type", "hit"]),
        ]


class CostEvent(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    request_run = models.ForeignKey(
        RequestRun, on_delete=models.CASCADE, related_name="cost_events"
    )
    model_call = models.ForeignKey(
        ModelCall,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="cost_events",
    )
    provider = models.CharField(max_length=16, choices=ProviderType.choices)
    model = models.CharField(max_length=255)
    input_tokens = models.IntegerField(default=0)
    output_tokens = models.IntegerField(default=0)
    cost = models.DecimalField(max_digits=12, decimal_places=6)
    currency = models.CharField(max_length=8, default="USD")
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "cost_events"
        indexes = [
            models.Index(fields=["request_run"]),
            models.Index(fields=["provider", "model", "created_at"]),
        ]


class QualityEvent(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    request_run = models.ForeignKey(
        RequestRun, on_delete=models.CASCADE, related_name="quality_events"
    )
    rating_source = models.CharField(max_length=16, choices=RatingSource.choices)
    quality_score = models.FloatField(null=True, blank=True)
    success = models.BooleanField(null=True, blank=True)
    hallucination_flag = models.BooleanField(null=True, blank=True)
    notes = models.TextField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = "quality_events"
        indexes = [
            models.Index(fields=["request_run"]),
            models.Index(fields=["rating_source", "created_at"]),
        ]


class OutboxEvent(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    request_run = models.ForeignKey(
        RequestRun,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="outbox_events",
    )
    event_type = models.CharField(max_length=255)
    aggregate_type = models.CharField(max_length=255)
    aggregate_id = models.CharField(max_length=255)
    payload_json = models.JSONField()
    status = models.CharField(
        max_length=16, choices=OutboxStatus.choices, default=OutboxStatus.PENDING
    )
    attempt_count = models.IntegerField(default=0)
    next_retry_at = models.DateTimeField(null=True, blank=True)
    last_error = models.TextField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)
    processed_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        db_table = "outbox_events"
        indexes = [
            models.Index(fields=["status", "next_retry_at"]),
            models.Index(fields=["aggregate_type", "aggregate_id"]),
        ]


class ModelCatalog(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    workspace = models.ForeignKey(
        Workspace,
        on_delete=models.CASCADE,
        null=True,
        blank=True,
        related_name="model_catalog",
    )
    provider = models.CharField(max_length=16, choices=ProviderType.choices)
    model_name = models.CharField(max_length=255)
    is_local = models.BooleanField(default=False)
    context_window = models.IntegerField(null=True, blank=True)
    input_cost_per_1k = models.DecimalField(
        max_digits=12, decimal_places=6, null=True, blank=True
    )
    output_cost_per_1k = models.DecimalField(
        max_digits=12, decimal_places=6, null=True, blank=True
    )
    avg_latency_ms = models.IntegerField(null=True, blank=True)
    quality_tier = models.IntegerField(null=True, blank=True)
    enabled = models.BooleanField(default=True)
    metadata_json = models.JSONField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = "model_catalog"
        constraints = [
            models.UniqueConstraint(
                fields=["workspace", "provider", "model_name"],
                name="model_catalog_workspace_provider_model_name_key",
            )
        ]
        indexes = [models.Index(fields=["provider", "model_name"])]

    def __str__(self):
        return self.model_name
