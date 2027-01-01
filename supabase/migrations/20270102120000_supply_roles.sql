-- Two office roles of the supply flow. On their own in this file: a new enum
-- value can't be used in the transaction that adds it.
alter type public.user_role add value if not exists 'supplier';
alter type public.user_role add value if not exists 'accountant';
