import { describe, expect, it, vi } from "vitest";

vi.mock("server-only", () => ({}));
vi.mock("./db", () => ({ asService: vi.fn() }));
vi.mock("./adapters/auth", () => ({ readSessionCookie: vi.fn() }));

const { afterLoginPath } = await import("./session");

// A customer signing in on a login page that still remembered /admin (from an earlier staff session) was sent to
// /admin and shown "Your account doesn't have access to that page".
describe("afterLoginPath", () => {
  it("sends customers home instead of to staff areas", () => {
    expect(afterLoginPath("customer", "/admin")).toBe("/account");
    expect(afterLoginPath("customer", "/admin/orders")).toBe("/account");
    expect(afterLoginPath("customer", "/dispatch")).toBe("/account");
  });
  it("keeps pages the role can open", () => {
    expect(afterLoginPath("customer", "/lp/portable-car-vacuum")).toBe("/lp/portable-car-vacuum");
    expect(afterLoginPath("admin", "/admin/orders")).toBe("/admin/orders");
    expect(afterLoginPath("staff", "/admin")).toBe("/admin");
    expect(afterLoginPath("dispatcher", "/dispatch")).toBe("/dispatch");
    expect(afterLoginPath("dispatcher", "/admin")).toBe("/dispatch");
  });
  it("falls back to the role's home when there is no page to return to", () => {
    expect(afterLoginPath("customer", null)).toBe("/account");
    expect(afterLoginPath("admin", undefined)).toBe("/admin");
  });
});
