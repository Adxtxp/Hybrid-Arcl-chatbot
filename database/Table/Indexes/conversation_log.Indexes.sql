/****** Object:  Indexes on [dbo].[conversation_log] ******/
-- ARCL chatbot. IX_conversation_log_created also covers the month-to-date spend check
-- (BudgetGovernor.cs) and the monitoring windows, which all filter by created_at.
-- Re-runnable: each index is created only if it doesn't exist.

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.conversation_log') AND name = 'IX_conversation_log_session')
    CREATE INDEX IX_conversation_log_session ON dbo.conversation_log (session_id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.conversation_log') AND name = 'IX_conversation_log_created')
    CREATE INDEX IX_conversation_log_created ON dbo.conversation_log (created_at);
GO

-- Filtered index: ANSI_NULLS / QUOTED_IDENTIFIER must be ON in this batch.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.conversation_log') AND name = 'IX_conversation_log_low_confidence')
    CREATE INDEX IX_conversation_log_low_confidence ON dbo.conversation_log (user_feedback) WHERE user_feedback = 0;
GO
