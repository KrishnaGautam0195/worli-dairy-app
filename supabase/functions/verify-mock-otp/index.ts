import { createClient } from "npm:@supabase/supabase-js@2.49.1";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

function requiredEnv(name: string): string {
  const value = Deno.env.get(name);
  if (!value || value.trim() === "") throw new Error(`${name} is required`);
  return value;
}

const SUPABASE_URL = requiredEnv("SUPABASE_URL");
const SUPABASE_SERVICE_ROLE_KEY = requiredEnv("SUPABASE_SERVICE_ROLE_KEY");
const SUPABASE_ANON_KEY = requiredEnv("SUPABASE_ANON_KEY");
const MOCK_AUTH_PASSWORD = requiredEnv("MOCK_AUTH_PASSWORD");
const allowlistRaw = requiredEnv("DEMO_ALLOWED_PHONES");
const E164 = /^\+[1-9][0-9]{7,14}$/;
const allowedPhones = new Set(allowlistRaw.split(",").map((v) => v.trim()));
if (allowedPhones.size === 0 || [...allowedPhones].some((phone) => !E164.test(phone))) {
  throw new Error("DEMO_ALLOWED_PHONES must be a comma-separated E.164 allowlist");
}

const admin = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, {
  auth: { autoRefreshToken: false, persistSession: false },
});
const authClient = createClient(SUPABASE_URL, SUPABASE_ANON_KEY, {
  auth: { autoRefreshToken: false, persistSession: false },
});

type Profile = { id: string; phone: string | null; role: string; is_active: boolean };

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

async function getProfileByPhone(phone: string): Promise<Profile | null> {
  const { data, error } = await admin.from("profiles")
    .select("id, phone, role, is_active")
    .eq("phone", phone)
    .maybeSingle();
  if (error) throw error;
  return data as Profile | null;
}

async function getProfileById(id: string): Promise<Profile | null> {
  const { data, error } = await admin.from("profiles")
    .select("id, phone, role, is_active")
    .eq("id", id)
    .maybeSingle();
  if (error) throw error;
  return data as Profile | null;
}

async function provisionConsumerProfile(userId: string, phone: string): Promise<void> {
  let profile = await getProfileById(userId);

  if (!profile) {
    const { error } = await admin.from("profiles").insert({
      id: userId,
      phone,
      role: "consumer",
    });
    if (error) {
      // A signup trigger or concurrent request may have inserted the row. Never upsert
      // or overwrite that row; re-read and validate it instead.
      profile = await getProfileById(userId);
      if (!profile) throw error;
    } else {
      profile = await getProfileById(userId);
    }
  }

  if (!profile || profile.role !== "consumer" || profile.is_active !== true) {
    throw new Error("Profile is not an active consumer");
  }
  if (profile.phone !== phone) {
    if (profile.phone !== null) throw new Error("Profile phone mismatch");
    // Only fill an empty phone on this active consumer; never change role/status.
    const { error } = await admin.from("profiles")
      .update({ phone })
      .eq("id", userId)
      .is("phone", null)
      .eq("role", "consumer")
      .eq("is_active", true);
    if (error) throw error;
    profile = await getProfileById(userId);
    if (!profile || profile.phone !== phone || profile.role !== "consumer" || profile.is_active !== true) {
      throw new Error("Profile phone could not be safely assigned");
    }
  }
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ success: false, message: "Method not allowed" }, 405);

  try {
    const payload = await req.json();
    const phone = typeof payload?.phone === "string" ? payload.phone : "";
    const otp = typeof payload?.otp === "string" ? payload.otp : "";

    if (!E164.test(phone) || !allowedPhones.has(phone)) {
      return json({ success: false, message: "Phone is not allowed for the demo" }, 403);
    }
    if (otp !== "123456") {
      return json({ success: false, message: "Invalid OTP" }, 401);
    }

    // Preserve the established synthetic email mapping exactly.
    const digits = phone.replace(/\D/g, "");
    const internalEmail = `phone-${digits}@worli-dairy-demo.com`;

    // Reject a phone already assigned to any non-consumer or inactive profile before
    // attempting authentication. The requested role is deliberately ignored.
    const phoneProfile = await getProfileByPhone(phone);
    if (phoneProfile && (phoneProfile.role !== "consumer" || phoneProfile.is_active !== true)) {
      return json({ success: false, message: "This demo account is unavailable" }, 403);
    }

    let userId: string | null = phoneProfile?.id ?? null;
    const created = await admin.auth.admin.createUser({
      email: internalEmail,
      password: MOCK_AUTH_PASSWORD,
      email_confirm: true,
    });

    if (!created.error && created.data.user) {
      userId = created.data.user.id;
    } else if (created.error && /already\s+(been\s+)?registered|already exists/i.test(created.error.message)) {
      const signedIn = await authClient.auth.signInWithPassword({
        email: internalEmail,
        password: MOCK_AUTH_PASSWORD,
      });
      if (signedIn.error || !signedIn.data.user) {
        return json({ success: false, message: "Unable to verify demo account" }, 401);
      }
      userId = signedIn.data.user.id;
    } else {
      console.error("Demo account provisioning failed", created.error?.status ?? "unknown");
      return json({ success: false, message: "Unable to provision demo account" }, 500);
    }

    if (!userId || (phoneProfile && phoneProfile.id !== userId)) {
      return json({ success: false, message: "This demo account is unavailable" }, 403);
    }

    // Also prevent claiming a phone that belongs to a different profile, including
    // races between the initial lookup and the insert/update below.
    const currentPhoneProfile = await getProfileByPhone(phone);
    if (currentPhoneProfile && currentPhoneProfile.id !== userId) {
      return json({ success: false, message: "This demo account is unavailable" }, 409);
    }

    await provisionConsumerProfile(userId, phone);

    const result = await authClient.auth.signInWithPassword({
      email: internalEmail,
      password: MOCK_AUTH_PASSWORD,
    });
    if (result.error || !result.data.session || !result.data.user || result.data.user.id !== userId) {
      return json({ success: false, message: "Unable to create demo session" }, 401);
    }

    return json({
      success: true,
      message: "OTP verified successfully",
      session: result.data.session,
      user: { id: userId, phone, role: "consumer" },
    });
  } catch (error) {
    // Avoid logging request contents, credentials, tokens, or secret values.
    console.error("Mock OTP verification failed", error instanceof Error ? error.message : "unknown error");
    return json({ success: false, message: "Unable to verify demo OTP" }, 500);
  }
});