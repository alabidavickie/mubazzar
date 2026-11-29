import { readFileSync } from "node:fs";
import path from "node:path";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import type { Db } from "@/server/db/types-core";
import { freshDb, ids, VACUUM } from "./helpers";

const RESTORE = readFileSync(path.join(process.cwd(), "supabase", "maintenance", "restore-product-images.sql"), "utf8");

let db: Db;
beforeAll(async () => {
  db = await freshDb();
});
afterAll(async () => {
  await db.close();
});

const count = async (sql: string, params: string[] = []) =>
  Number((await db.query<{ n: number }>(sql, params))[0]!.n);

// The live project lost every product photo except 12 to an unfiltered DELETE (20261122000700).
describe("supabase/maintenance/restore-product-images.sql", () => {
  it("puts back the photos of products that have none and leaves the others alone", async () => {
    const all = await count("select count(*)::int as n from public.product_images");
    // Simulate the wipe, keeping one product's photos but changing them so we can see they are untouched.
    await db.exec(`
      delete from public.product_images where product_id <> '${ids.product(VACUUM)}';
      update public.product_images set url = '/images/products/kept.webp' where product_id = '${ids.product(VACUUM)}';
    `);
    const kept = await count("select count(*)::int as n from public.product_images");

    await db.exec(RESTORE);
    await db.exec(RESTORE); // idempotent

    expect(await count("select count(*)::int as n from public.product_images")).toBe(all);
    expect(
      await count("select count(*)::int as n from public.product_images where product_id = $1 and url = '/images/products/kept.webp'", [
        ids.product(VACUUM),
      ]),
    ).toBe(kept);
    expect(
      await count(
        "select count(*)::int as n from public.products p where p.is_active and not exists (select 1 from public.product_images i where i.product_id = p.id)",
      ),
    ).toBe(0);
  });
});
