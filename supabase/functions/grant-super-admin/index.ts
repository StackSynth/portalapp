import { withSupabase } from "npm:@supabase/server@1";

const targetUserId = "4975aab8-476a-4ff5-ae04-8120676b4879";

export default {
  fetch: withSupabase(
    { auth: "user" },
    async (request, ctx) => {
      if (request.method !== "POST") {
        return Response.json(
          { error: "Method not allowed." },
          { status: 405 },
        );
      }

      const {
        data: { user: caller },
        error: callerError,
      } = await ctx.supabase.auth.getUser();

      if (callerError || !caller) {
        return Response.json(
          { error: "A valid user session is required." },
          { status: 401 },
        );
      }

      if (caller.app_metadata?.role !== "super_admin") {
        return Response.json(
          { error: "Platform Super Admin access is required." },
          { status: 403 },
        );
      }

      const { data: targetResult, error: targetError } = await ctx.supabaseAdmin
        .auth.admin.getUserById(targetUserId);

      if (targetError) {
        return Response.json(
          { error: "Could not retrieve the target user." },
          { status: 500 },
        );
      }

      if (!targetResult.user) {
        return Response.json(
          { error: "The target user does not exist." },
          { status: 404 },
        );
      }

      const { error: updateError } = await ctx.supabaseAdmin.auth.admin
        .updateUserById(targetUserId, {
          app_metadata: {
            ...targetResult.user.app_metadata,
            role: "super_admin",
          },
        });

      if (updateError) {
        return Response.json(
          { error: "Could not update the target user's role." },
          { status: 500 },
        );
      }

      const { data: verification, error: verificationError } = await ctx
        .supabaseAdmin.auth.admin.getUserById(targetUserId);

      if (
        verificationError ||
        verification.user?.app_metadata?.role !== "super_admin"
      ) {
        return Response.json(
          {
            error: "The target user's Super Admin role could not be verified.",
          },
          { status: 500 },
        );
      }

      return Response.json({
        message: "Super Admin role granted successfully.",
        userId: targetUserId,
        role: verification.user.app_metadata.role,
      });
    },
  ),
};
