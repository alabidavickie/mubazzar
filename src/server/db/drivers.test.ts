import { describe, expect, it } from "vitest";
import { normaliseParam, serializeJsonParam } from "./drivers";

// Production uses postgres.js, which runs its json/jsonb serializer on every jsonb parameter. Its default
// (JSON.stringify) turned the already-encoded order payload into a JSON string, so create_order on the live site
// saw no "state" and rejected every order. These pin the behaviour the SQL functions rely on.
describe("jsonb parameters on the production driver", () => {
  const order = { state: "Oyo", items: [{ product_id: "p1", packs: 1 }] };

  it("sends JSON text exactly once, as an object, not as a quoted string", () => {
    const wire = serializeJsonParam(normaliseParam(order));
    expect(JSON.parse(wire)).toEqual(order);
    expect(wire.startsWith("{")).toBe(true);
  });

  it("encodes values that are not text yet (arrays, objects) once", () => {
    expect(JSON.parse(serializeJsonParam([1, 2]))).toEqual([1, 2]);
    expect(JSON.parse(serializeJsonParam({ a: 1 }))).toEqual({ a: 1 });
  });

  it("keeps call sites that encode their own JSON working (settings, specs, cart)", () => {
    const pre = JSON.stringify({ emails: ["owner@example.com"] });
    expect(JSON.parse(serializeJsonParam(normaliseParam(pre)))).toEqual({ emails: ["owner@example.com"] });
  });
});
