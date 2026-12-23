/****** Object:  Table [dbo].[decision_tree_nodes] ******/
-- ARCL chatbot. Deterministic rule navigation (bad weather, no-show, etc.), each node tied back to
-- the rulebook section it came from.
--
-- Depends on: dbo.rule_chunks
-- Indexes:    Table/Indexes/decision_tree_nodes.Indexes.sql
-- Data:       domain data/decision_tree_nodes table data.sql
-- Re-runnable: creates the table only if it doesn't exist.
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF OBJECT_ID('dbo.decision_tree_nodes', 'U') IS NULL
CREATE TABLE dbo.decision_tree_nodes
(
    node_id          UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_dtn_id DEFAULT NEWID(),
    league           VARCHAR(10)      NOT NULL CONSTRAINT CK_dtn_league CHECK (league IN ('mens', 'womens', 'youth')),
    topic            VARCHAR(50)      NULL,       -- e.g. 'bad_weather', 'no_show' — set ONLY on root nodes;
                                                   -- this is what the intent classifier matches against
    question_text    NVARCHAR(500)    NOT NULL,
    -- options: JSON array, e.g. [{"label":"Yes","next_node_id":"..."},{"label":"No","answer":"..."}]
    options          NVARCHAR(MAX)    NOT NULL CONSTRAINT CK_dtn_options_json CHECK (ISJSON(options) = 1),
    source_chunk_id  UNIQUEIDENTIFIER NULL,      -- flag for review when this chunk changes
    is_root          BIT              NOT NULL CONSTRAINT DF_dtn_is_root DEFAULT 0,
    created_at       DATETIME2(3)     NOT NULL CONSTRAINT DF_dtn_created DEFAULT SYSUTCDATETIME(),
    updated_at       DATETIME2(3)     NOT NULL CONSTRAINT DF_dtn_updated DEFAULT SYSUTCDATETIME(),
    CONSTRAINT PK_decision_tree_nodes PRIMARY KEY (node_id),
    CONSTRAINT FK_dtn_source_chunk FOREIGN KEY (source_chunk_id) REFERENCES dbo.rule_chunks (chunk_id)
);
GO
