/** Pseudonymous rate-limit key. The raw address is never stored or logged. */
export async function clientHash(network: string, salt: string): Promise<string> {
  const encoder = new TextEncoder();
  const key = await crypto.subtle.importKey(
    "raw",
    encoder.encode(salt),
    { name: "HMAC", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const digest = await crypto.subtle.sign("HMAC", key, encoder.encode(network));
  return Array.from(new Uint8Array(digest), (byte) => byte.toString(16).padStart(2, "0")).join("");
}

/**
 * One IPv6 subscriber usually controls a whole /64, so limits apply to that
 * prefix. IPv4 addresses are used unchanged.
 */
export function networkOf(address: string, prefix: 48 | 64 = 64): string {
  if (!isIpv6(address)) return address;
  const [head = "", tail] = address.toLowerCase().split("::");
  const headGroups = head === "" ? [] : head.split(":");
  const tailGroups = tail === undefined || tail === "" ? [] : tail.split(":");
  const zeros = Array<string>(Math.max(0, 8 - headGroups.length - tailGroups.length)).fill("0");
  const groups = [...headGroups, ...zeros, ...tailGroups];
  return `${groups
    .slice(0, prefix / 16)
    .map((group) => group.replace(/^0+(?=.)/, ""))
    .join(":")}::/${prefix}`;
}

export function isIpv6(address: string): boolean {
  return address.includes(":") && !address.includes(".");
}
