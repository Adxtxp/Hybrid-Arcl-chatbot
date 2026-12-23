/****** Object:  Table [dbo].[session_state] ******/
-- ARCL chatbot. One row per chat session.
--
-- pending_team_ranking: "we're waiting for a team name" flag. Team names are free text with no
-- fixed pattern (e.g. "1", "8", "A Few Good Men"), so instead of parsing a name out of the first
-- message the bot asks which team and treats the visitor's next message, verbatim, as the name.
-- This flag makes that next message skip intent classification (api/Services/TeamRankingService.cs).
--
-- Depends on: dbo.decision_tree_nodes
-- Re-runnable: creates the table if missing, and adds columns that older databases don't have yet.
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

IF OBJECT_ID('dbo.session_state', 'U') IS NULL
CREATE TABLE dbo.session_state
(
    session_id                    UNIQUEIDENTIFIER NOT NULL,
    selected_league                VARCHAR(10)      NULL CONSTRAINT CK_session_league CHECK (selected_league IN ('mens', 'womens', 'youth')),
    current_decision_tree_node     UNIQUEIDENTIFIER NULL,
    created_at                     DATETIME2(3)     NOT NULL CONSTRAINT DF_session_created DEFAULT SYSUTCDATETIME(),
    updated_at                     DATETIME2(3)     NOT NULL CONSTRAINT DF_session_updated DEFAULT SYSUTCDATETIME(),
    pending_team_ranking           BIT              NOT NULL CONSTRAINT DF_session_pending_ranking DEFAULT 0,
    CONSTRAINT PK_session_state PRIMARY KEY (session_id),
    CONSTRAINT FK_session_node FOREIGN KEY (current_decision_tree_node) REFERENCES dbo.decision_tree_nodes (node_id)
);
GO

-- Upgrade for databases created before the team-ranking flow.
IF COL_LENGTH('dbo.session_state', 'pending_team_ranking') IS NULL
    ALTER TABLE dbo.session_state ADD
        pending_team_ranking BIT NOT NULL CONSTRAINT DF_session_pending_ranking DEFAULT 0;
GO
