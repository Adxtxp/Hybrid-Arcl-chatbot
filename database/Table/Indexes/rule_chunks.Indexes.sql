/****** Object:  Indexes on [dbo].[rule_chunks] ******/
-- ARCL chatbot. Filtered indexes need ANSI_NULLS and QUOTED_IDENTIFIER ON in the same batch as the
-- CREATE INDEX (they don't reliably carry across GO here), so each batch sets them itself.
-- Re-runnable: each index is created only if it doesn't exist.

-- Only one "currently effective" row per (league, section) at a time.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.rule_chunks') AND name = 'UX_rule_chunks_current')
    CREATE UNIQUE INDEX UX_rule_chunks_current
        ON dbo.rule_chunks (league, section_number)
        WHERE effective_end IS NULL;
GO
