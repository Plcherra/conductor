const encoder = new TextEncoder();
const decoder = new TextDecoder();

function bytesToBase64(bytes: Uint8Array): string {
  let binary = "";
  for (const byte of bytes) binary += String.fromCharCode(byte);
  return btoa(binary);
}

function base64ToBytes(value: string): Uint8Array<ArrayBuffer> {
  const binary = atob(value);
  const bytes = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) bytes[i] = binary.charCodeAt(i);
  return bytes;
}

function asBufferSource(bytes: Uint8Array): Uint8Array<ArrayBuffer> {
  const copy = new Uint8Array(bytes.byteLength);
  copy.set(bytes);
  return copy;
}

export async function sha256Hex(value: string): Promise<string> {
  const digest = await crypto.subtle.digest("SHA-256", encoder.encode(value));
  return [...new Uint8Array(digest)]
    .map((byte) => byte.toString(16).padStart(2, "0"))
    .join("");
}

export function randomState(): string {
  const bytes = new Uint8Array(32);
  crypto.getRandomValues(bytes);
  return bytesToBase64(bytes).replaceAll("+", "-").replaceAll("/", "_").replaceAll("=", "");
}

export async function importAesKey(rawKey: string): Promise<CryptoKey> {
  const trimmed = rawKey.trim();
  let bytes: Uint8Array<ArrayBuffer>;
  if (/^[0-9a-fA-F]{64}$/.test(trimmed)) {
    bytes = asBufferSource(
      new Uint8Array(trimmed.match(/.{2}/g)!.map((part) => parseInt(part, 16))),
    );
  } else {
    try {
      bytes = base64ToBytes(trimmed);
    } catch {
      bytes = asBufferSource(encoder.encode(trimmed));
    }
  }
  if (bytes.length !== 32) {
    const hashed = await crypto.subtle.digest("SHA-256", bytes);
    bytes = asBufferSource(new Uint8Array(hashed));
  }
  return crypto.subtle.importKey("raw", bytes, "AES-GCM", false, ["encrypt", "decrypt"]);
}

export async function encryptSecret(plain: string, rawKey: string): Promise<string> {
  const key = await importAesKey(rawKey);
  const iv = new Uint8Array(12);
  crypto.getRandomValues(iv);
  const cipher = await crypto.subtle.encrypt(
    { name: "AES-GCM", iv },
    key,
    asBufferSource(encoder.encode(plain)),
  );
  const packed = new Uint8Array(iv.length + cipher.byteLength);
  packed.set(iv, 0);
  packed.set(new Uint8Array(cipher), iv.length);
  return bytesToBase64(packed);
}

export async function decryptSecret(payload: string, rawKey: string): Promise<string> {
  const key = await importAesKey(rawKey);
  const packed = base64ToBytes(payload);
  if (packed.length < 13) throw new Error("invalid_ciphertext");
  const iv = asBufferSource(packed.slice(0, 12));
  const cipher = asBufferSource(packed.slice(12));
  const plain = await crypto.subtle.decrypt({ name: "AES-GCM", iv }, key, cipher);
  return decoder.decode(plain);
}
