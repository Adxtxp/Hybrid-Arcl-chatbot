/****** Object:  Indexes on [dbo].[alerts] ******/
-- ARCL chatbot. Supports the per-alert-key cooldown lookup (AlertService.cs).
-- Re-runnable: the index is created only if it doesn't exist.

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.alerts') AND name = 'IX_alerts_key_created')
    CREATE INDEX IX_alerts_key_created ON dbo.alerts (alert_key, created_at DESC);
GO
