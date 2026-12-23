/****** Object:  Table [dbo].[source_pages] ******/
-- ARCL chatbot. One row per crawled arcl.org page (per league; the FAQ page is crawled once per
-- league). The nightly re-crawl (api/Services/RecrawlService.cs) records what it found each time;
-- an old last_success_at is what "stale content" means.
--
-- Re-runnable: creates the table only if it doesn't exist.
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF OBJECT_ID('dbo.source_pages', 'U') IS NULL
CREATE TABLE dbo.source_pages
(
    source_id         INT IDENTITY(1,1) NOT NULL,
    league            VARCHAR(10) NOT NULL CONSTRAINT CK_source_pages_league CHECK (league IN ('mens', 'womens', 'youth')),
    url               NVARCHAR(500) NOT NULL,
    last_checked_at   DATETIME2(3) NULL,
    last_success_at   DATETIME2(3) NULL,     -- last time the page was fetched AND chunked cleanly
    last_changed_at   DATETIME2(3) NULL,     -- last time a re-crawl actually updated rule_chunks
    last_status       VARCHAR(20) NULL CONSTRAINT CK_source_pages_status
                          CHECK (last_status IN ('unchanged', 'updated', 'needs_review', 'fetch_failed')),
    last_message      NVARCHAR(2000) NULL,
    sections_matched  INT NULL,
    CONSTRAINT PK_source_pages PRIMARY KEY (source_id),
    CONSTRAINT UX_source_pages UNIQUE (league, url)
);
GO
