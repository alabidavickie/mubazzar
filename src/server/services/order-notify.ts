import "server-only";
import { asService } from "../db";
import { notify } from "../adapters/notify";
import { statusUpdateMessage } from "@/lib/chat/status-messages";
import { customerOrderReceivedEmail } from "@/lib/email-messages";
import { absoluteUrl } from "@/lib/site";

// The site sends no SMS. Customers hear from us on WhatsApp (staff chat), and by email when the order has an address.

async function orderContact(orderId: string): Promise<{ orderNumber: string; email: string | null; totalKobo: number } | null> {
  const rows = await asService((q) =>
    q.query<{ orderNumber: string; email: string | null; totalKobo: number }>(
      `select order_number as "orderNumber", email, total_kobo::int as "totalKobo" from public.orders where id = $1`,
      [orderId],
    ),
  );
  return rows[0] ?? null;
}

/** Emails the customer that their order arrived (best effort; never blocks placing the order). */
export async function notifyCustomerOfOrder(orderId: string): Promise<void> {
  try {
    const o = await orderContact(orderId);
    if (!o?.email) return;
    await notify({ channel: "email", to: o.email, template: "customer_order_received", ...customerOrderReceivedEmail(o.orderNumber, o.totalKobo), orderId });
  } catch (err) {
    console.error("[notify] order received failed", err);
  }
}

/** Emails the customer when their order reaches a milestone (best effort; never blocks staff actions). */
export async function notifyCustomerOfStatus(orderId: string, status: string, reason?: string | null): Promise<void> {
  try {
    const o = await orderContact(orderId);
    if (!o?.email) return;
    const body = statusUpdateMessage(status, {
      orderNumber: o.orderNumber,
      trackUrl: absoluteUrl(`/track?o=${encodeURIComponent(o.orderNumber)}`),
      reason,
    });
    if (!body) return;
    await notify({ channel: "email", to: o.email, template: `customer_status_${status}`, subject: `Update on your order ${o.orderNumber}`, body, orderId });
  } catch (err) {
    console.error("[notify] status update failed", err);
  }
}
