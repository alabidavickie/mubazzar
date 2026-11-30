import "server-only";
import { cache } from "react";
import { redirect } from "next/navigation";
import { asService } from "./db";
import { readSessionCookie } from "./adapters/auth";
import { isMissingColumn, LEGACY_PROFILE_SQL, PROFILE_SQL } from "./schema-compat";

export type AppRole = "customer" | "admin" | "staff" | "dispatcher";

export interface Session {
  userId: string;
  email: string | null;
  role: AppRole;
  fullName: string | null;
  phone: string | null;
}

interface ProfileRow {
  id: string;
  role: AppRole;
  full_name: string | null;
  email: string | null;
  phone: string | null;
  is_active: boolean;
  revoked_at: number | null;
}

/** The signed-in user for this request (role always read from the DB, never from the cookie). */
export const getSession = cache(async (): Promise<Session | null> => {
  const claims = await readSessionCookie();
  if (!claims) return null;
  let rows: ProfileRow[];
  try {
    rows = await asService((q) => q.query<ProfileRow>(PROFILE_SQL, [claims.sub]));
  } catch (e) {
    if (!isMissingColumn(e)) throw e;
    // Keep people signed in during a deploy that is ahead of the database; /api/health reports it.
    // (A failed statement aborts its transaction, so the fallback runs as a separate call.)
    console.error("[session] profiles.sessions_revoked_at is missing: apply migration 20261010000100_security_hardening.sql (sign-out revocation is off until then)");
    rows = await asService((q) => q.query<ProfileRow>(LEGACY_PROFILE_SQL, [claims.sub]));
  }
  const p = rows[0];
  if (!p || !p.is_active) return null;
  // Signing out (or an admin deactivation/reset) revokes every session issued before that moment.
  if (p.revoked_at != null && (claims.iat ?? 0) < p.revoked_at) return null;
  return { userId: p.id, email: p.email ?? claims.email ?? null, role: p.role, fullName: p.full_name, phone: p.phone };
});

export const STAFF_ROLES: AppRole[] = ["admin", "staff"];

/** Server-side guard for pages/actions. Redirects to login when signed out or forbidden. */
export async function requireRole(roles: AppRole[], nextPath = "/"): Promise<Session> {
  const s = await getSession();
  if (!s) redirect(`/login?next=${encodeURIComponent(nextPath)}`);
  if (!roles.includes(s.role)) redirect(`/login?next=${encodeURIComponent(nextPath)}&error=forbidden`);
  return s;
}

/**
 * Where to send someone after sign-in: the page they came from, unless their role can't open it (e.g. a customer
 * signing in on a login page that remembered /admin from an earlier staff session), then their own home.
 */
export function afterLoginPath(role: AppRole, next: string | null | undefined): string {
  const home = homeForRole(role);
  if (!next) return home;
  if (next.startsWith("/admin") && !STAFF_ROLES.includes(role)) return home;
  if (next.startsWith("/dispatch") && role !== "dispatcher") return home;
  return next;
}

export function homeForRole(role: AppRole): string {
  switch (role) {
    case "admin":
    case "staff":
      return "/admin";
    case "dispatcher":
      return "/dispatch";
    default:
      return "/account";
  }
}
