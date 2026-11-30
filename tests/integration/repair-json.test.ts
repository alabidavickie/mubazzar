import { readFileSync } from "node:fs";
import path from "node:path";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import type { Db } from "@/server/db/types-core";
import { freshDb } from "./helpers";

const REPAIR = readFileSync(path.join(process.cwd(), "supabase", "maintenance", "repair-double-encoded-json.sql"), "utf8");

let db: Db;
beforeAll(async () => {
  db = await freshDb();
});
afterAll(async () => {
  await db.close();
});

const setting = async (key: string) =>
  (await db.query<{ t: string; v: unknown }>("select jsonb_typeof(value) as t, value as v from public.settings where key = $1", [key]))[0]!;

// Before b39db43 the live driver stored jsonb parameters as JSON strings (e.g. admin_alerts became "{\"emails\":[...]}").
describe("supabase/maintenance/repair-double-encoded-json.sql", () => {
  it("unwraps JSON saved as text and leaves real text values alone", async () => {
    await db.exec(`
      update public.settings set value = to_jsonb('{"emails":["owner@example.com"]}'::text) where key = 'admin_alerts';
      update public.settings set value = to_jsonb('false'::text) where key = 'show_sample_reviews';
      update public.settings set value = to_jsonb('14:00'::text) where key = 'same_day_cutoff';
    `);
    expect((await setting("admin_alerts")).t).toBe("string");

    await db.exec(REPAIR);
    await db.exec(REPAIR); // idempotent

    expect(await setting("admin_alerts")).toEqual({ t: "object", v: { emails: ["owner@example.com"] } });
    expect(await setting("show_sample_reviews")).toEqual({ t: "boolean", v: false });
    expect(await setting("same_day_cutoff")).toEqual({ t: "string", v: "14:00" });
  });
});
