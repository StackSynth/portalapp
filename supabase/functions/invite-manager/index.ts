
import { withSupabase } from "npm:@supabase/server@1";

const redirectTo = "stayvista-manager://auth-callback";

function isInviteRequest(
  value: unknown,
): value is { managerEmail: string } {
  return (
    typeof value === "object" &&
    value !== null &&
    "managerEmail" in value &&
    typeof value.managerEmail === "string"
  );
}

export default {
  fetch: withSupabase(
    { auth: "user" },
    async (request, ctx) => {
      // Allow POST requests only
      if (request.method !== "POST") {
        return Response.json(
          { error: "Method not allowed." },
          { status: 405 },
        );
      }

      // Verify the signed-in user
      const {
        data: { user },
        error: userError,
      } = await ctx.supabase.auth.getUser();

      if (userError || !user) {
        return Response.json(
          { error: "A valid user session is required." },
          { status: 401 },
        );
      }

      // Only Platform Super Admin can invite users
      if (user.app_metadata?.role !== "super_admin") {
        return Response.json(
          { error: "Platform Super Admin access is required." },
          { status: 403 },
        );
      }

      // Read request body
      let payload: unknown;

      try {
        payload = await request.json();
      } catch {
        return Response.json(
          { error: "Request body must be valid JSON." },
          { status: 400 },
        );
      }

      // Validate email
      if (!isInviteRequest(payload)) {
        return Response.json(
          { error: "managerEmail is required." },
          { status: 400 },
        );
      }

      const managerEmail = payload.managerEmail.trim();

      if (
        managerEmail.length > 254 ||
        !/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(managerEmail)
      ) {
        return Response.json(
          { error: "Enter a valid manager email." },
          { status: 400 },
        );
      }

      // Send invitation
      const { error: inviteError } =
        await ctx.supabaseAdmin.auth.admin.inviteUserByEmail(
          managerEmail,
          { redirectTo },
        );

      if (inviteError) {
        return Response.json(
          { error: inviteError.message },
          { status: 400 },
        );
      }

      return Response.json({
        message: "Invitation sent successfully.",
      });
    },
  ),
};
