/****** Object:  Table [dbo].[rule_chunk_cross_references] ******/
-- ARCL chatbot. Links a rulebook section to others it depends on, so retrieval can pull context a
-- single chunk doesn't carry on its own. Example: Men's "Hit Wicket" depends on "Dead Ball".
--
-- Depends on: dbo.rule_chunks
-- Re-runnable: creates the table only if it doesn't exist.
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF OBJECT_ID('dbo.rule_chunk_cross_references', 'U') IS NULL
CREATE TABLE dbo.rule_chunk_cross_references
(
    chunk_id             UNIQUEIDENTIFIER NOT NULL,
    referenced_chunk_id  UNIQUEIDENTIFIER NOT NULL,
    note                 NVARCHAR(400) NULL,   -- optional: why they're linked
    CONSTRAINT PK_rule_chunk_cross_references PRIMARY KEY (chunk_id, referenced_chunk_id),
    CONSTRAINT FK_rccr_chunk FOREIGN KEY (chunk_id) REFERENCES dbo.rule_chunks (chunk_id) ON DELETE CASCADE,
    CONSTRAINT FK_rccr_referenced FOREIGN KEY (referenced_chunk_id) REFERENCES dbo.rule_chunks (chunk_id),
    CONSTRAINT CK_rccr_not_self CHECK (chunk_id <> referenced_chunk_id)
);
GO
