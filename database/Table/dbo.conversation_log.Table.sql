/****** Object:  Table [dbo].[conversation_log] ******/
-- ARCL chatbot. Every question + answer. Feeds the evaluation pipeline and the admin dashboard.
--
-- Columns added after the first release (the upgrade blocks below add them to older databases):
--   reviewed_at, admin_note        — admin marks a review-queue entry as looked at, with a note
--                                    (GET/POST /api/admin/review-queue, api/Services/AdminService.cs)
--   prompt_tokens, completion_tokens — raw token counts behind token_cost_usd. NULL for routes that
--                                    never call the chat model (decision_tree, human_handoff, team_ranking)
--   best_distance                  — cosine distance of the closest retrieved chunk (NULL if no retrieval);
--                                    the evidence for tuning Arcl:*CosineDistanceThreshold
--   confidence_tier                — which band of the confidence gate the turn landed in (ChatOrchestrator.cs)
--   output_filtered                — 1 when OutputFilter.cs had to strip something from the answer
--
-- Depends on: dbo.session_state
-- Indexes:    Table/Indexes/conversation_log.Indexes.sql
-- Queries:    scripts/Chatbot dashboard queries.sql
-- Re-runnable: creates the table if missing, and adds columns that older databases don't have yet.
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF OBJECT_ID('dbo.conversation_log', 'U') IS NULL
CREATE TABLE dbo.conversation_log
(
    log_id             BIGINT IDENTITY(1,1) NOT NULL,
    session_id         UNIQUEIDENTIFIER NOT NULL,
    query              NVARCHAR(MAX) NOT NULL,
    route_path         VARCHAR(20) NOT NULL CONSTRAINT CK_cl_route CHECK (route_path IN ('faq', 'decision_tree', 'human_handoff')),
    response_text      NVARCHAR(MAX) NULL,
    latency_ms         INT NULL,
    token_cost_usd     DECIMAL(10, 6) NULL,
    user_feedback      TINYINT NULL,   -- 0 = thumbs down, 1 = thumbs up, NULL = no feedback given
    created_at         DATETIME2(3) NOT NULL CONSTRAINT DF_cl_created DEFAULT SYSUTCDATETIME(),
    reviewed_at        DATETIME2(3) NULL,
    admin_note         NVARCHAR(1000) NULL,
    prompt_tokens      INT NULL,
    completion_tokens  INT NULL,
    best_distance      FLOAT NULL,
    confidence_tier    VARCHAR(12) NULL
        CONSTRAINT CK_cl_confidence_tier CHECK (confidence_tier IN ('high', 'medium', 'low', 'out_of_scope')),
    output_filtered    BIT NULL,
    CONSTRAINT PK_conversation_log PRIMARY KEY (log_id),
    CONSTRAINT FK_cl_session FOREIGN KEY (session_id) REFERENCES dbo.session_state (session_id)
);
GO

-- Upgrades for databases created before these columns existed.
IF COL_LENGTH('dbo.conversation_log', 'reviewed_at') IS NULL
    ALTER TABLE dbo.conversation_log ADD
        reviewed_at DATETIME2(3) NULL,
        admin_note  NVARCHAR(1000) NULL;
GO
IF COL_LENGTH('dbo.conversation_log', 'prompt_tokens') IS NULL
    ALTER TABLE dbo.conversation_log ADD
        prompt_tokens     INT NULL,
        completion_tokens INT NULL;
GO
IF COL_LENGTH('dbo.conversation_log', 'best_distance') IS NULL
    ALTER TABLE dbo.conversation_log ADD best_distance FLOAT NULL;
GO
IF COL_LENGTH('dbo.conversation_log', 'confidence_tier') IS NULL
    ALTER TABLE dbo.conversation_log ADD confidence_tier VARCHAR(12) NULL
        CONSTRAINT CK_cl_confidence_tier CHECK (confidence_tier IN ('high', 'medium', 'low', 'out_of_scope'));
GO
IF COL_LENGTH('dbo.conversation_log', 'output_filtered') IS NULL
    ALTER TABLE dbo.conversation_log ADD output_filtered BIT NULL;
GO
