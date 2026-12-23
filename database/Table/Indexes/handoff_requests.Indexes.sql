/****** Object:  Indexes on [dbo].[handoff_requests] ******/
-- ARCL chatbot. Re-runnable: each index is created only if it doesn't exist.

-- One contact-form submission per logged question.
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.handoff_requests') AND name = 'UX_handoff_requests_log')
    CREATE UNIQUE INDEX UX_handoff_requests_log ON dbo.handoff_requests (log_id);
GO

-- Requests whose admin email is still owed (HandoffNotifier.cs retries these).
-- Filtered index: ANSI_NULLS / QUOTED_IDENTIFIER must be ON in this batch.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.handoff_requests') AND name = 'IX_handoff_requests_unsent')
    CREATE INDEX IX_handoff_requests_unsent ON dbo.handoff_requests (created_at)
        WHERE admin_emailed_at IS NULL;
GO
