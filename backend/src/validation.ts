import type { DeviceRegisterBody, WatchlistSyncBody } from "./types";
import type { WatchlistItem } from "./matcher";

const MAX_WATCHLIST_ITEMS = 500;
const MAX_STRING_LEN = 256;
const UUID_RE =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;
const PUSH_TOKEN_RE = /^[a-fA-F0-9]{32,}$/;

function trimStr(value: unknown, max = MAX_STRING_LEN): string | null {
  if (typeof value !== "string") return null;
  const t = value.trim();
  if (!t || t.length > max) return null;
  return t;
}

export function validateDeviceId(deviceId: unknown): string | null {
  if (typeof deviceId !== "string") return null;
  const t = deviceId.trim();
  if (!UUID_RE.test(t)) return null;
  return t;
}

export function validateRegisterBody(raw: DeviceRegisterBody): string | null {
  if (!validateDeviceId(raw.deviceId)) return "Invalid deviceId";
  if (raw.authUserId != null && !trimStr(raw.authUserId, 64)) return "Invalid authUserId";
  if (raw.pushToken != null && !PUSH_TOKEN_RE.test(raw.pushToken.trim())) return "Invalid pushToken";
  if (raw.pushEnvironment != null && raw.pushEnvironment !== "sandbox" && raw.pushEnvironment !== "production") {
    return "Invalid pushEnvironment";
  }
  return null;
}

export function validateSyncBody(raw: WatchlistSyncBody): string | null {
  const deviceId = validateDeviceId(raw.deviceId);
  if (!deviceId) return "Invalid deviceId";
  if (!Array.isArray(raw.items)) return "items must be an array";
  if (raw.items.length > MAX_WATCHLIST_ITEMS) return "Too many watchlist items";
  for (const item of raw.items) {
    const err = validateWatchlistItem(item);
    if (err) return err;
  }
  return null;
}

export function validateWatchlistItem(item: unknown): string | null {
  if (!item || typeof item !== "object") return "Invalid watchlist item";
  const row = item as WatchlistItem;
  if (!validateDeviceId(row.id)) return "Invalid item id";
  if (!trimStr(row.brand)) return "Invalid brand";
  if (!trimStr(row.productName)) return "Invalid productName";
  return null;
}

export function validateMatchBody(watchlist: unknown): string | null {
  if (!Array.isArray(watchlist)) return "watchlist must be an array";
  if (watchlist.length > MAX_WATCHLIST_ITEMS) return "Too many watchlist items";
  for (const item of watchlist) {
    const err = validateWatchlistItem(item);
    if (err) return err;
  }
  return null;
}