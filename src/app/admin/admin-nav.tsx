"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { cn } from "@/lib/cn";
import { Icon } from "@/components/icons/icon";
import { MORE_HREF, type AdminNavItem } from "./nav";

function isActive(pathname: string, href: string) {
  return href === "/admin" ? pathname === "/admin" : pathname === href || pathname.startsWith(`${href}/`);
}

/** Main menu: the everyday screens, plus "More" for everything else (phones: top tabs; desktop: sidebar). */
export function AdminNav({ items }: { items: AdminNavItem[] }) {
  const pathname = usePathname();
  const primary = items.filter((i) => i.primary);
  const hasMore = items.some((i) => !i.primary);
  const moreActive = pathname === MORE_HREF || items.some((i) => !i.primary && isActive(pathname, i.href));
  const tabs = hasMore ? [...primary, { href: MORE_HREF, label: "More", icon: "menu", roles: [] }] : primary;

  return (
    <>
      <nav aria-label="Admin" className="no-scrollbar sticky top-14 z-20 flex gap-1 overflow-x-auto border-b border-line bg-card px-3 py-2 lg:hidden print:hidden">
        {tabs.map((i) => {
          const active = i.href === MORE_HREF ? moreActive : isActive(pathname, i.href);
          return (
            <Link
              key={i.href}
              href={i.href}
              aria-current={active ? "page" : undefined}
              className={cn(
                "flex min-h-10 shrink-0 items-center gap-1 rounded-full px-3 text-label-md",
                active ? "bg-navy text-on-dark" : "bg-surface-container text-ink",
              )}
            >
              <Icon name={i.icon} className="text-base" />
              {i.label}
            </Link>
          );
        })}
      </nav>
      <nav aria-label="Admin sections" className="hidden w-56 shrink-0 flex-col gap-0.5 border-r border-line bg-card p-3 lg:flex print:hidden">
        {tabs.map((i) => {
          const active = i.href === MORE_HREF ? moreActive : isActive(pathname, i.href);
          return (
            <Link
              key={i.href}
              href={i.href}
              aria-current={active ? "page" : undefined}
              className={cn(
                "flex min-h-11 items-center gap-2 rounded-lg px-3 text-label-lg",
                active ? "bg-navy text-on-dark" : "text-ink hover:bg-surface-container",
              )}
            >
              <Icon name={i.icon} className="text-xl" />
              {i.label}
            </Link>
          );
        })}
      </nav>
    </>
  );
}
