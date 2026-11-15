import type { RecallRecord, WatchlistItem } from "./matcher";

export type FDACache = {
  fetchedAt: string;
  recalls: RecallRecord[];
};

export type ServerWatchlistItem = WatchlistItem;

export type DeviceRecord = {
  deviceId: string;
  authUserId?: string;
  pushToken?: string;
  pushEnvironment: "sandbox" | "production";
  items: ServerWatchlistItem[];
  notifiedRecallIds: string[];
  updatedAt: string;
  isPro?: boolean;
};

export type DeviceRegisterBody = {
  deviceId: string;
  authUserId?: string;
  pushToken?: string;
  pushEnvironment?: "sandbox" | "production";
  isPro?: boolean;
};

export type WatchlistSyncBody = {
  deviceId: string;
  items: ServerWatchlistItem[];
};