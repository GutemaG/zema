-- Translations of a song's lyrics are a contribution kind of their own (intent 014).
-- Added alone: a new enum value can't be used in the transaction that adds it.
alter type public.contribution_kind add value 'translation';
