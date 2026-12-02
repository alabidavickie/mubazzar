import type { Metadata } from "next";
import Link from "next/link";
import { requireRole, STAFF_ROLES } from "@/server/session";
import { Icon } from "@/components/icons/icon";
import { navFor } from "../nav";

export const metadata: Metadata = { title: "More" };

/** Everything that isn't an everyday screen, in one plain list. */
export default async function MorePage() {
  const session = await requireRole(STAFF_ROLES, "/admin/more");
  const items = navFor(session.role).filter((i) => !i.primary);
  return (
    <div className="flex max-w-2xl flex-col gap-4">
      <div>
        <h1 className="text-headline-md font-bold text-navy">More</h1>
        <p className="text-body-sm text-ink-muted">Settings and extra tools. You won&apos;t need most of these every day.</p>
      </div>
      <ul className="flex flex-col divide-y divide-line-soft overflow-hidden rounded-xl bg-card shadow-card">
        {items.map((i) => (
          <li key={i.href}>
            <Link href={i.href} className="flex min-h-16 items-center gap-3 px-4 py-3 hover:bg-surface-container">
              <Icon name={i.icon} className="shrink-0 text-2xl text-navy" />
              <span className="min-w-0 flex-1">
                <span className="block text-label-lg font-bold text-ink">{i.label}</span>
                {i.description ? <span className="block text-body-sm text-ink-muted">{i.description}</span> : null}
              </span>
              <Icon name="chevron_right" className="shrink-0 text-ink-subtle" />
            </Link>
          </li>
        ))}
      </ul>
    </div>
  );
}
