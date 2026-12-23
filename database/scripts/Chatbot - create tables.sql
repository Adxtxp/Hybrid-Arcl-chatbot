/****** Script:  ARCL chatbot - create / upgrade all chatbot tables ******/
-- These tables belong in the CHATBOT's own database (e.g. arcl_chatbot), not the website's
-- database. They live in this folder only so all ARCL database scripts are in one place.
--
-- Runs the chatbot's table and index scripts in dependency order (foreign keys need their parent
-- tables first). Every script is re-runnable: on a new database it creates everything, on an
-- existing one it only adds what's missing (new columns, indexes). Needs SQL Server 2025
-- (dbo.rule_chunks uses the VECTOR type).
--
-- How to run (-I = QUOTED_IDENTIFIER ON, needed by the filtered indexes; -b = stop on first error):
--   sqlcmd: run it from inside this database folder, so DbRoot "." below points here:
--     cd <checkout>\database
--     sqlcmd -S <server> -d <chatbot database> -I -b -i "scripts\Chatbot - create tables.sql"
--   SSMS: Query > SQLCMD Mode, and first change DbRoot below to this folder's full path
--     (e.g. D:\ARCL\ARCLCode\database); SSMS doesn't resolve "." to this folder.
-- Notes: the :setvar line wins over sqlcmd -v, so edit the line rather than passing -v; and the
-- path must not contain spaces (sqlcmd only substitutes $(DbRoot) in unquoted :r paths).
--
-- Afterwards, once ingestion has loaded dbo.rule_chunks, seed the decision trees (from this folder):
--   sqlcmd -S <server> -d <chatbot database> -I -b -i "domain data\decision_tree_nodes table data.sql"

:setvar DbRoot .

:r $(DbRoot)\Table\dbo.rule_chunks.Table.sql
:r $(DbRoot)\Table\dbo.rule_chunk_cross_references.Table.sql
:r $(DbRoot)\Table\dbo.decision_tree_nodes.Table.sql
:r $(DbRoot)\Table\dbo.session_state.Table.sql
:r $(DbRoot)\Table\dbo.conversation_log.Table.sql
:r $(DbRoot)\Table\dbo.conversation_log_retrieved_chunks.Table.sql
:r $(DbRoot)\Table\dbo.handoff_requests.Table.sql
:r $(DbRoot)\Table\dbo.alerts.Table.sql
:r $(DbRoot)\Table\dbo.source_pages.Table.sql

:r $(DbRoot)\Table\Indexes\rule_chunks.Indexes.sql
:r $(DbRoot)\Table\Indexes\decision_tree_nodes.Indexes.sql
:r $(DbRoot)\Table\Indexes\conversation_log.Indexes.sql
:r $(DbRoot)\Table\Indexes\handoff_requests.Indexes.sql
:r $(DbRoot)\Table\Indexes\alerts.Indexes.sql
