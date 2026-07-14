from django.contrib import admin

from . import models

admin.site.register(models.User)
admin.site.register(models.Workspace)
admin.site.register(models.Conversation)
admin.site.register(models.Message)
admin.site.register(models.RequestRun)
admin.site.register(models.RoutingDecision)
admin.site.register(models.ModelCall)
admin.site.register(models.ToolCall)
admin.site.register(models.Document)
admin.site.register(models.DocumentChunk)
admin.site.register(models.CacheEntry)
admin.site.register(models.CacheEvent)
admin.site.register(models.CostEvent)
admin.site.register(models.QualityEvent)
admin.site.register(models.OutboxEvent)
admin.site.register(models.ModelCatalog)
