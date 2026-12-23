/****** Object:  Table [dbo].[handoff_requests] ******/
-- ARCL chatbot. The contact-admin form (name/email/message + consent): one row per submission,
-- linked to the conversation_log row it also writes, so the admin review queue can show who to
-- reply to. consent_text stores the exact wording the visitor agreed to, not just a flag.
--
-- Email delivery columns (api/Services/HandoffNotifier.cs) — so an API restart only delays an
-- admin email, never drops it:
--   admin_emailed_at  set once the email went out; NULL = still owed
--   email_claimed_at  set while a sender is working on it, so two senders don't both send it
--   email_attempts / email_error  give up (and raise an alert) after repeated failures
--
-- Depends on: dbo.conversation_log, dbo.session_state
-- Indexes:    Table/Indexes/handoff_requests.Indexes.sql
-- Re-runnable: creates the table if missing, and adds columns that older databases don't have yet.
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF OBJECT_ID('dbo.handoff_requests', 'U') IS NULL
CREATE TABLE dbo.handoff_requests
(
    request_id        BIGINT IDENTITY(1,1) NOT NULL,
    log_id            BIGINT NOT NULL,
    session_id        UNIQUEIDENTIFIER NOT NULL,
    contact_name      NVARCHAR(200) NULL,
    contact_email     NVARCHAR(320) NOT NULL,
    message           NVARCHAR(2000) NOT NULL,
    consent_text      NVARCHAR(1000) NOT NULL,
    consent_given_at  DATETIME2(3) NOT NULL,
    created_at        DATETIME2(3) NOT NULL CONSTRAINT DF_hr_created DEFAULT SYSUTCDATETIME(),
    admin_emailed_at  DATETIME2(3) NULL,
    email_claimed_at  DATETIME2(3) NULL,
    email_attempts    INT NOT NULL CONSTRAINT DF_hr_email_attempts DEFAULT 0,
    email_error       NVARCHAR(1000) NULL,
    CONSTRAINT PK_handoff_requests PRIMARY KEY (request_id),
    CONSTRAINT FK_hr_log FOREIGN KEY (log_id) REFERENCES dbo.conversation_log (log_id) ON DELETE CASCADE,
    CONSTRAINT FK_hr_session FOREIGN KEY (session_id) REFERENCES dbo.session_state (session_id)
);
GO

-- Upgrade for databases created before email delivery tracking. Rows that already exist are
-- marked as emailed, so adding the columns doesn't re-send old requests.
IF COL_LENGTH('dbo.handoff_requests', 'admin_emailed_at') IS NULL
BEGIN
    ALTER TABLE dbo.handoff_requests ADD
        admin_emailed_at  DATETIME2(3) NULL,
        email_claimed_at  DATETIME2(3) NULL,
        email_attempts    INT NOT NULL CONSTRAINT DF_hr_email_attempts DEFAULT 0,
        email_error       NVARCHAR(1000) NULL;
    EXEC ('UPDATE dbo.handoff_requests SET admin_emailed_at = created_at WHERE admin_emailed_at IS NULL');
END
GO
