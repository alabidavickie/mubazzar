import type { AppRole } from "@/server/session";

export interface AdminNavItem {
  href: string;
  label: string;
  icon: string;
  roles: AppRole[];
  /** Shown in the main menu. Everything else lives on the "More" page. */
  primary?: boolean;
  /** One plain sentence for the "More" page. */
  description?: string;
}

const STAFF: AppRole[] = ["admin", "staff"];
const ADMIN: AppRole[] = ["admin"];

/** Single source of truth for admin navigation. Kept short on purpose: 4 everyday screens + "More". */
export const ADMIN_NAV: AdminNavItem[] = [
  { href: "/admin", label: "Home", icon: "dashboard", roles: STAFF, primary: true },
  { href: "/admin/orders", label: "Orders", icon: "receipt_long", roles: STAFF, primary: true },
  { href: "/admin/products", label: "Products", icon: "inventory_2", roles: ADMIN, primary: true },
  { href: "/admin/inventory", label: "Stock", icon: "inventory", roles: ADMIN, primary: true },

  { href: "/admin/chat-payments", label: "WhatsApp, bank & alerts", icon: "forum", roles: ADMIN, description: "Your WhatsApp number, bank details, message templates and who gets new-order emails." },
  { href: "/admin/homepage", label: "Homepage & store info", icon: "storefront", roles: ADMIN, description: "Banner text, store address, support contacts and social links." },
  { href: "/admin/delivery", label: "Delivery", icon: "local_shipping", roles: ADMIN, description: "Delivery fees and times for each state." },
  { href: "/admin/team", label: "Staff & riders", icon: "group", roles: ADMIN, description: "Add people who help you handle orders or deliver them." },
  { href: "/admin/categories", label: "Categories", icon: "category", roles: ADMIN, description: "The groups products are shown in on the shop." },
  { href: "/admin/flash-deals", label: "Flash deals", icon: "bolt", roles: ADMIN, description: "Time-limited prices. Only use real end dates." },
  { href: "/admin/reviews", label: "Reviews", icon: "rate_review", roles: ADMIN, description: "Approve or hide customer reviews." },
  { href: "/admin/analytics", label: "Analytics", icon: "analytics", roles: ADMIN, description: "Visits, orders and where they came from." },
  { href: "/admin/landing-pages", label: "Ad landing pages", icon: "campaign", roles: ADMIN, description: "Custom pages for Facebook and Instagram ads (each product already has one)." },
  { href: "/admin/audit", label: "Activity log", icon: "history", roles: ADMIN, description: "Who changed what, and when." },
];

export function navFor(role: AppRole): AdminNavItem[] {
  return ADMIN_NAV.filter((i) => i.roles.includes(role));
}

export const MORE_HREF = "/admin/more";
