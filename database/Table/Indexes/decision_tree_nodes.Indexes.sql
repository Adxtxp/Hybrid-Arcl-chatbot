/****** Object:  Indexes on [dbo].[decision_tree_nodes] ******/
-- ARCL chatbot. Re-runnable: each index is created only if it doesn't exist.

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.decision_tree_nodes') AND name = 'IX_decision_tree_nodes_source_chunk')
    CREATE INDEX IX_decision_tree_nodes_source_chunk ON dbo.decision_tree_nodes (source_chunk_id);
GO

-- One root node per (league, topic) — the lookup the classifier's matched topic resolves through.
-- Filtered index: ANSI_NULLS / QUOTED_IDENTIFIER must be ON in this batch.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.decision_tree_nodes') AND name = 'UX_decision_tree_nodes_root_topic')
    CREATE UNIQUE INDEX UX_decision_tree_nodes_root_topic
        ON dbo.decision_tree_nodes (league, topic)
        WHERE is_root = 1;
GO
