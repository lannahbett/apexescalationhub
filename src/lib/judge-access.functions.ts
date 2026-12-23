import { createServerFn } from "@tanstack/react-start";
import { z } from "zod";

export const JUDGE_EMAIL = "judge@apex-evaluator.app";

/**
 * Evaluator access: returns a one-time sign-in token for a shared account that only gets a private browser board.
 * The caller must present the access code the owner shares with judges; without a configured code, access stays closed.
 */
export const startJudgeSession = createServerFn({ method: "POST" })
  .inputValidator((d) => z.object({ code: z.string().trim().min(1).max(200) }).parse(d))
  .handler(async ({ data }): Promise<{ token: string | null; reason?: "code" | "closed" }> => {
    const expected = process.env["JUDGE_ACCESS_CODE"]?.trim();
    if (!expected) return { token: null, reason: "closed" };
    if (data.code !== expected) return { token: null, reason: "code" };
    const { supabaseAdmin } = await import("@/integrations/supabase/client.server");
    const opts = { type: "magiclink" as const, email: JUDGE_EMAIL };
    let link = await supabaseAdmin.auth.admin.generateLink(opts);
    if (link.error) {
      await supabaseAdmin.auth.admin.createUser({ email: JUDGE_EMAIL, email_confirm: true, user_metadata: { full_name: "Hackathon judge" } });
      link = await supabaseAdmin.auth.admin.generateLink(opts);
    }
    const token = link.data?.properties?.hashed_token;
    if (link.error || !token) throw new Error("Judge access is unavailable right now.");
    return { token };
  });
