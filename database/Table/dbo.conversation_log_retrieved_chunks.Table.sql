/****** Object:  Table [dbo].[conversation_log_retrieved_chunks] ******/
-- ARCL chatbot. Which rule chunks were retrieved for each logged question (SQL Server has no array
-- type). Also lets the "most retrieved sections" dashboard query use a plain GROUP BY.
--
-- Depends on: dbo.conversation_log, dbo.rule_chunks
-- Re-runnable: creates the table only if it doesn't exist.
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF OBJECT_ID('dbo.conversation_log_retrieved_chunks', 'U') IS NULL
CREATE TABLE dbo.conversation_log_retrieved_chunks
(
    log_id     BIGINT NOT NULL,
    chunk_id   UNIQUEIDENTIFIER NOT NULL,
    CONSTRAINT PK_cl_retrieved_chunks PRIMARY KEY (log_id, chunk_id),
    CONSTRAINT FK_clrc_log FOREIGN KEY (log_id) REFERENCES dbo.conversation_log (log_id) ON DELETE CASCADE,
    CONSTRAINT FK_clrc_chunk FOREIGN KEY (chunk_id) REFERENCES dbo.rule_chunks (chunk_id)
);
GO
