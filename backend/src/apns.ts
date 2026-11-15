import { SignJWT, importPKCS8 } from "jose";

type PushPayload = {
  title: string;
  body: string;
  recallId: string;
  confidence: string;
};

export type ApnsEnv = {
  APNS_KEY_ID?: string;
  APNS_TEAM_ID?: string;
  APNS_PRIVATE_KEY?: string;
  APNS_BUNDLE_ID?: string;
};

let cachedJwt: { token: string; exp: number } | null = null;

async function apnsJwt(env: ApnsEnv): Promise<string | null> {
  if (!env.APNS_KEY_ID || !env.APNS_TEAM_ID || !env.APNS_PRIVATE_KEY) {
    return null;
  }

  const now = Math.floor(Date.now() / 1000);
  if (cachedJwt && cachedJwt.exp - 60 > now) {
    return cachedJwt.token;
  }

  const keyPem = env.APNS_PRIVATE_KEY.replace(/\\n/g, "\n");
  const key = await importPKCS8(keyPem, "ES256");
  const token = await new SignJWT({})
    .setProtectedHeader({ alg: "ES256", kid: env.APNS_KEY_ID })
    .setIssuer(env.APNS_TEAM_ID)
    .setIssuedAt(now)
    .setExpirationTime(now + 3600)
    .sign(key);

  cachedJwt = { token, exp: now + 3600 };
  return token;
}

export async function sendApnsPush(
  env: ApnsEnv,
  pushToken: string,
  environment: "sandbox" | "production",
  payload: PushPayload,
): Promise<boolean> {
  const jwt = await apnsJwt(env);
  if (!jwt) {
    console.warn("APNs not configured; skipping push");
    return false;
  }

  const host =
    environment === "production"
      ? "https://api.push.apple.com"
      : "https://api.sandbox.push.apple.com";

  const url = `${host}/3/device/${pushToken}`;
  const body = {
    aps: {
      alert: {
        title: payload.title,
        body: payload.body,
      },
      sound: "default",
      "mutable-content": 1,
    },
    recallId: payload.recallId,
    confidence: payload.confidence,
  };

  const response = await fetch(url, {
    method: "POST",
    headers: {
      authorization: `bearer ${jwt}`,
      "apns-topic": env.APNS_BUNDLE_ID ?? "com.recallwatch.app",
      "apns-push-type": "alert",
      "apns-priority": "10",
      "content-type": "application/json",
    },
    body: JSON.stringify(body),
  });

  if (!response.ok) {
    const text = await response.text();
    console.error("APNs error", response.status, text);
    return false;
  }
  return true;
}