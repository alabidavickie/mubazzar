import { afterAll, beforeAll, describe, expect, it } from "vitest";
import type { Db } from "@/server/db/types-core";
import { createOrder } from "./helpers";

// Customer notices are email-only (the site sends no SMS) and go through the notify adapter (mock → notifications_outbox without keys).
process.env.PGLITE_DATA_DIR = "memory";
delete process.env.DATABASE_URL;

let db: Db;
let svc: typeof import("@/server/services/order-notify");

beforeAll(async () => {
  db = await (await import("@/server/db")).getDb();
  svc = await import("@/server/services/order-notify");
});
afterAll(async () => {
  await db.close();
});

const outbox = (orderId: string) =>
  db.query<{ channel: string; template: string; recipient: string; body: string; status: string }>(
    "select channel, template, recipient, body, status from public.notifications_outbox where order_id = $1 order by created_at",
    [orderId],
  );

describe("customer order notices", () => {
  it("emails the customer on order and on milestones, and stays silent otherwise", async () => {
    const order = await createOrder(db, { extra: { email: "buyer@example.com" } });
    await svc.notifyCustomerOfOrder(order.id);
    await svc.notifyCustomerOfStatus(order.id, "confirmed");
    await svc.notifyCustomerOfStatus(order.id, "in_chat");
    await svc.notifyCustomerOfStatus(order.id, "failed_delivery", "Customer not reachable");
    const rows = await outbox(order.id);
    expect(rows.map((r) => r.template)).toEqual(["customer_order_received", "customer_status_confirmed", "customer_status_failed_delivery"]);
    expect(rows.every((r) => r.channel === "email" && r.recipient === "buyer@example.com" && r.status === "mocked")).toBe(true);
    expect(rows[1]!.body).toContain(order.order_number);
    expect(rows[2]!.body).toContain("Customer not reachable");
  });

  it("sends nothing (and never an SMS) when the order has no email", async () => {
    const order = await createOrder(db);
    await svc.notifyCustomerOfOrder(order.id);
    await svc.notifyCustomerOfStatus(order.id, "confirmed");
    expect(await outbox(order.id)).toHaveLength(0);
  });

  it("never throws for unknown orders", async () => {
    await expect(svc.notifyCustomerOfStatus("00000000-0000-4000-8000-000000000000", "confirmed")).resolves.toBeUndefined();
  });
});
