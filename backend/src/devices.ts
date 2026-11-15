import type { DeviceRecord, DeviceRegisterBody, WatchlistSyncBody } from "./types";

const DEVICE_INDEX_KEY = "devices:index";

function deviceKey(deviceId: string): string {
  return `device:${deviceId}`;
}

async function readIndex(kv: KVNamespace): Promise<string[]> {
  const raw = await kv.get(DEVICE_INDEX_KEY);
  if (!raw) return [];
  try {
    const list = JSON.parse(raw) as string[];
    return Array.isArray(list) ? list : [];
  } catch {
    return [];
  }
}

async function writeIndex(kv: KVNamespace, ids: string[]): Promise<void> {
  const unique = [...new Set(ids)];
  await kv.put(DEVICE_INDEX_KEY, JSON.stringify(unique));
}

export async function getDevice(kv: KVNamespace, deviceId: string): Promise<DeviceRecord | null> {
  const raw = await kv.get(deviceKey(deviceId));
  if (!raw) return null;
  return JSON.parse(raw) as DeviceRecord;
}

export async function registerDevice(kv: KVNamespace, body: DeviceRegisterBody): Promise<DeviceRecord> {
  const existing = (await getDevice(kv, body.deviceId)) ?? {
    deviceId: body.deviceId,
    pushEnvironment: "sandbox" as const,
    items: [],
    notifiedRecallIds: [],
    updatedAt: new Date().toISOString(),
  };

  const record: DeviceRecord = {
    ...existing,
    deviceId: body.deviceId,
    authUserId: body.authUserId ?? existing.authUserId,
    pushToken: body.pushToken ?? existing.pushToken,
    pushEnvironment: body.pushEnvironment ?? existing.pushEnvironment ?? "sandbox",
    isPro: body.isPro ?? existing.isPro,
    updatedAt: new Date().toISOString(),
  };

  await kv.put(deviceKey(body.deviceId), JSON.stringify(record));
  const index = await readIndex(kv);
  if (!index.includes(body.deviceId)) {
    await writeIndex(kv, [...index, body.deviceId]);
  }
  return record;
}

export async function syncWatchlist(kv: KVNamespace, body: WatchlistSyncBody): Promise<DeviceRecord> {
  const existing = await getDevice(kv, body.deviceId);
  if (!existing) {
    throw new Error("Device not registered");
  }

  const record: DeviceRecord = {
    ...existing,
    items: body.items.map((item) => ({
      id: item.id,
      brand: item.brand,
      productName: item.productName,
    })),
    updatedAt: new Date().toISOString(),
  };

  await kv.put(deviceKey(body.deviceId), JSON.stringify(record));
  return record;
}

export async function listDevices(kv: KVNamespace): Promise<DeviceRecord[]> {
  const ids = await readIndex(kv);
  const devices: DeviceRecord[] = [];
  for (const id of ids) {
    const device = await getDevice(kv, id);
    if (device) devices.push(device);
  }
  return devices;
}

export async function saveDevice(kv: KVNamespace, record: DeviceRecord): Promise<void> {
  record.updatedAt = new Date().toISOString();
  await kv.put(deviceKey(record.deviceId), JSON.stringify(record));
}