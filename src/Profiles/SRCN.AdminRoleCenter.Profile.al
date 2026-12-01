/// <summary>
/// Profile for "SRCN Admin Role Center", this app's own Role Center. Exists
/// so "SRCN Connector Engine".SwitchToAdminHub can perform a real Profile
/// switch back to it (full shell swap) from any module's role center,
/// instead of only being able to open it as an overlay via Page.Run. Module
/// Connector owns both the page and this profile, so no cross-app lookup is
/// needed to resolve it.
/// </summary>
profile "SRCN Admin Role Center"
{
    Caption = 'Module Connector Admin';
    ProfileDescription = 'Suite admin hub: enable/disable modules, manage login setup, and jump into any registered module''s role center.';
    RoleCenter = "SRCN Admin Role Center";
    Enabled = true;
    Promoted = true;
}
