-- 17 Dec 2026: test purchases (Play license testers, Cashfree sandbox) moved no money, but were logged as "paid", so
-- Results, Insights and the funnel counted them as sales. From now on they are logged as "paid_test" (play.ts,
-- payments.ts). This renames the old ones: a member's "paid" events become "paid_test" when every purchase they
-- have made was a test. Anyone with a real purchase keeps theirs. Safe to run more than once.
UPDATE events SET name = 'paid_test'
WHERE name = 'paid' AND member_id IS NOT NULL
  AND (member_id IN (SELECT member_id FROM play_purchases WHERE test = 1)
       OR member_id IN (SELECT member_id FROM payments WHERE status IN ('paid', 'refunded') AND mode = 'sandbox'))
  AND member_id NOT IN (SELECT member_id FROM play_purchases WHERE test = 0)
  AND member_id NOT IN (SELECT member_id FROM payments WHERE status IN ('paid', 'refunded') AND mode != 'sandbox');
