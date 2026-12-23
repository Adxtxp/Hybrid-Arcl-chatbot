/****** Object:  Table [dbo].[alerts] ******/
-- ARCL chatbot. Every alert the API raises (error spikes, retrieval drift, budget thresholds,
-- stale content, rulebook changes; api/Services/AlertService.cs). One row per alert, written
-- whether or not the email went out, so the admin page can show it and no alert is lost to a
-- misconfigured mail server. alert_key + created_at drive the per-key cooldown, so one ongoing
-- problem doesn't send an email every 15 minutes.
--
-- Indexes: Table/Indexes/alerts.Indexes.sql
-- Re-runnable: creates the table only if it doesn't exist.
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF OBJECT_ID('dbo.alerts', 'U') IS NULL
CREATE TABLE dbo.alerts
(
    alert_id         BIGINT IDENTITY(1,1) NOT NULL,
    alert_key        VARCHAR(200) NOT NULL,   -- e.g. 'errors', 'drift', 'budget-100-2026-11', 'stale-mens-https://...'
    severity         VARCHAR(10) NOT NULL CONSTRAINT CK_alerts_severity CHECK (severity IN ('info', 'warning', 'critical')),
    subject          NVARCHAR(300) NOT NULL,
    body             NVARCHAR(MAX) NOT NULL,
    emailed          BIT NOT NULL CONSTRAINT DF_alerts_emailed DEFAULT 0,
    email_error      NVARCHAR(1000) NULL,
    acknowledged_at  DATETIME2(3) NULL,
    created_at       DATETIME2(3) NOT NULL CONSTRAINT DF_alerts_created DEFAULT SYSUTCDATETIME(),
    CONSTRAINT PK_alerts PRIMARY KEY (alert_id)
);
GO
