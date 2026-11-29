import { readFileSync } from "node:fs";
import path from "node:path";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import type { Db } from "@/server/db/types-core";
import { as, createOrder, freshDb, ids, VACUUM } from "./helpers";

const MIGRATION = readFileSync(
  path.join(process.cwd(), "supabase", "migrations", "20261122000900_remove_fabricated_sample_stats.sql"),
  "utf8",
);

let db: Db;
beforeAll(async () => {
  db = await freshDb();
});
afterAll(async () => {
  await db.close();
});

const product = async (slug: string) =>
  (
    await db.query<{ sold_count: number; rating_avg: string; review_count: number }>(
      "select sold_count, rating_avg::text, review_count from public.products where id = $1",
      [ids.product(slug)],
    )
  )[0]!;

// The live project got a sample catalogue with typed-in "sold" counts, ratings that did not match its
// reviews and sample reviews marked as verified purchases. 20261122000900 replaces them with real values.
describe("removing fabricated sample stats (20261122000900)", () => {
  it("is a no-op on a freshly built database", async () => {
    const before = await db.query("select id, sold_count, rating_avg, review_count from public.products order by id");
    await db.exec(MIGRATION);
    const after = await db.query("select id, sold_count, rating_avg, review_count from public.products order by id");
    expect(after).toEqual(before);
  });

  it("replaces typed-in numbers with real ones and un-verifies sample reviews", async () => {
    // One real delivered order of the 2x bundle = 2 units sold.
    const o = await createOrder(db);
    const staff = as(db, "staff");
    await staff((q) => q.query("select public.set_order_status($1, 'confirmed')", [o.id]));
    await staff((q) => q.query("select public.assign_dispatcher($1, $2)", [o.id, ids.user("dispatcher")]));
    await as(db, "dispatcher")((q) => q.query("select public.complete_delivery($1, 0, null, null, 'Delivered')", [o.id]));
    const real = await product(VACUUM);
    expect(real.sold_count).toBe(2);

    // Plant what the live sample migrations did.
    await db.exec(`
      update public.products set sold_count = 127, rating_avg = 4.9, review_count = 99 where id = '${ids.product(VACUUM)}';
      update public.reviews set is_verified_purchase = true where is_sample and product_id = '${ids.product(VACUUM)}';
    `);
    // The rating trigger fires on that review update, so re-plant the rating afterwards.
    await db.exec(`update public.products set rating_avg = 4.9, review_count = 99 where id = '${ids.product(VACUUM)}';`);

    await db.exec(MIGRATION);

    const fixed = await product(VACUUM);
    expect(fixed).toEqual(real);
    const verifiedSamples = await db.query("select 1 from public.reviews where is_sample and is_verified_purchase");
    expect(verifiedSamples).toHaveLength(0);
  });
});
