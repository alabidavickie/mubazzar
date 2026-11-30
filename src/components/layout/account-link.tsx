"use client";

import Link from "next/link";
import { useSyncExternalStore } from "react";
import { Icon } from "@/components/icons/icon";

const noSubscribe = () => () => undefined;
const readHint = () => /(?:^|;\s*)mbz_signed_in=1(?:;|$)/.test(document.cookie);
const serverHint = () => false;

/**
 * Header account icon. The storefront layout is cached (shared by everyone), so the server can't know who is
 * signed in; the non-secret mbz_signed_in hint cookie tells the browser to point the icon at /account instead of
 * /login. /account still checks the real session.
 */
export function AccountLink() {
  const signedIn = useSyncExternalStore(noSubscribe, readHint, serverHint);
  return (
    <Link
      href={signedIn ? "/account" : "/login"}
      aria-label={signedIn ? "My account" : "Sign in"}
      className="flex size-11 items-center justify-center text-navy"
      data-testid="account-link"
    >
      <Icon name="account_circle" className="text-[1.75rem]" />
    </Link>
  );
}
