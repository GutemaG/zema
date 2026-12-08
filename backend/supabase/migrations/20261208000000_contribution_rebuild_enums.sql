-- Rebuilt contributions (intent 014): values the next migrations use. A value
-- added to an enum can't be used in the transaction that adds it, hence its own
-- file.
--
--   undone             a live contribution taken back (FR-10)
--   wrong_translation  a report on one language's translation (FR-6)

alter type public.contribution_status add value 'undone';
alter type public.report_reason add value 'wrong_translation';
