/// <summary>
/// Both Login Administration (Login Users, Login Setup, Login User Access)
/// and Module Setup (Module Connector Setup, Module Page Setup, Module
/// Category Setup) now live on their own dedicated Role Center,
/// "SRCN Connector Super Admin", so the everyday suite-navigation audience
/// landing here never sees any admin/setup surface mixed in at all -- see
/// that page's doc comment. The "Role Centers" action group (the "Suite Role
/// Center Hub" launchpad link) has been removed too, per explicit request --
/// this page is now just the Module Cue tiles plus the admin-only switch
/// tile, with no action bar at all. A page of type Role Center cannot have
/// triggers at all (AL0378), so neither the admin check nor the
/// click-to-switch action can live directly on this page; both are delegated
/// to the embedded "SRCN Open Super Admin Cue" CardPart below, which shows
/// its own tile only to users who hold the "SRCNConnectorAdmin" permission
/// set (or SUPER) -- see "SRCN Login Mgmt".IsConnectorAdmin. That Visible
/// check is a UI convenience, not the real security boundary: a user without
/// that permission set still can't open the underlying pages directly (e.g.
/// via search) even with the tile visible, because BC denies the underlying
/// pages/tables outright, and "SRCN Connector Super Admin" re-checks and
/// bounces non-admins on open anyway (see "SRCN Super Admin Login Gate").
/// </summary>
page 60266 "SRCN Admin Role Center"
{
    Caption = 'Module Connector Admin';
    PageType = RoleCenter;
    ApplicationArea = All;

    layout
    {
        area(RoleCenter)
        {
            part(ModuleCue; "SRCN Module Cue")
            {
                ApplicationArea = All;
            }
            part(SuperAdminCue; "SRCN Open Super Admin Cue")
            {
                ApplicationArea = All;
            }
        }
    }
}
