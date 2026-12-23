/****** Object:  Table [dbo].[rule_chunks] ******/
-- ARCL chatbot. One row per rulebook section (chunked by header, not tokens), with its embedding.
--
-- Target: SQL Server 2025 (17.x) — uses the native VECTOR data type and VECTOR_DISTANCE, both GA in
-- SQL Server 2025, so no separate vector database or Azure AI Search is needed.
-- The corpus is small (a few hundred chunks across three leagues), well under the ~50,000-row
-- threshold where Microsoft recommends approximate search, so retrieval uses exact VECTOR_DISTANCE
-- rather than CREATE VECTOR INDEX / VECTOR_SEARCH (still preview).
--
-- Full-text search (the keyword half of hybrid retrieval) is NOT used: it needs the separate
-- "Full-Text and Semantic Extractions for Search" setup component, which isn't installed. Keyword
-- retrieval runs in the API instead (api/Services/Bm25Index.cs).
--
-- Indexes: Table/Indexes/rule_chunks.Indexes.sql
-- Re-runnable: creates the table only if it doesn't exist.
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF OBJECT_ID('dbo.rule_chunks', 'U') IS NULL
CREATE TABLE dbo.rule_chunks
(
    chunk_id         UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_rule_chunks_id DEFAULT NEWID(),
    league           VARCHAR(10)      NOT NULL CONSTRAINT CK_rule_chunks_league CHECK (league IN ('mens', 'womens', 'youth')),
    section_number   VARCHAR(20)      NOT NULL,   -- e.g. '22', 'Appendix A' — stable identifier used for upserts
    section_title    NVARCHAR(300)    NOT NULL,   -- e.g. 'Bad Weather Rules'
    content          NVARCHAR(MAX)    NOT NULL,   -- full section text, uncut
    source_url       NVARCHAR(500)    NOT NULL,
    effective_start  DATE             NOT NULL,   -- when this version of the rule took effect
    effective_end    DATE             NULL,       -- NULL = still in force
    embedding        VECTOR(768)      NULL,       -- must match the embedding model's dimension (api/Services/GeminiClient.cs)
    created_at       DATETIME2(3)     NOT NULL CONSTRAINT DF_rule_chunks_created DEFAULT SYSUTCDATETIME(),
    updated_at       DATETIME2(3)     NOT NULL CONSTRAINT DF_rule_chunks_updated DEFAULT SYSUTCDATETIME(),
    CONSTRAINT PK_rule_chunks PRIMARY KEY (chunk_id)
);
GO

-- Example semantic retrieval query (what api/Services/RetrievalService.cs runs):
-- DECLARE @qv VECTOR(768) = '[...]';           -- the query embedding
-- DECLARE @league VARCHAR(10) = 'mens';
-- DECLARE @asOf DATE = CAST(GETDATE() AS DATE);
--
-- SELECT TOP (5)
--     rc.chunk_id, rc.section_number, rc.section_title,
--     VECTOR_DISTANCE('cosine', @qv, rc.embedding) AS semantic_distance
-- FROM dbo.rule_chunks rc
-- WHERE rc.league = @league
--   AND rc.effective_start <= @asOf
--   AND (rc.effective_end IS NULL OR rc.effective_end > @asOf)
-- ORDER BY semantic_distance ASC;
