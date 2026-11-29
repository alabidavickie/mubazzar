-- Remove fabricated numbers left by the 2026-11-22 sample-catalogue migrations (CLAUDE.md rule 6:
-- stock, ratings, "sold" counts and reviews come from real data only).
--
-- 1. Sample reviews are never verified purchases (000400 inserted six with is_verified_purchase = true).
-- 2. sold_count is recomputed from real delivered orders for every product: exactly what
--    _deduct_stock (+units on delivery) and _return_stock (-units on return) maintain, read back from
--    their inventory_movements rows. 000300 typed in made-up values (127, 89, 64, ...).
-- 3. rating_avg / review_count are recomputed for every product with the same formula as the
--    reviews_refresh_rating trigger. 000300 typed in values that did not match the reviews
--    (e.g. "4.5 from 3 reviews" with one review on file).
--
-- Safe on any database: on a fresh or seeded one every value already equals what is computed here.

UPDATE public.reviews
SET is_verified_purchase = false
WHERE is_sample AND is_verified_purchase;

UPDATE public.products p
SET sold_count = greatest(coalesce((
  SELECT sum(CASE m.reason WHEN 'deduct' THEN -m.delta_on_hand WHEN 'return' THEN -m.delta_on_hand END)
  FROM public.inventory_movements m
  WHERE m.product_id = p.id
    AND m.order_id IS NOT NULL
    AND m.reason IN ('deduct', 'return')
), 0), 0)::int;

UPDATE public.products p
SET rating_avg = coalesce((SELECT round(avg(r.rating)::numeric, 2) FROM public.reviews r
                           WHERE r.product_id = p.id AND r.status = 'approved'), 0),
    review_count = (SELECT count(*) FROM public.reviews r WHERE r.product_id = p.id AND r.status = 'approved');
