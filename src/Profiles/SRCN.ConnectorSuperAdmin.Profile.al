/// <summary>
/// Profile for "SRCN Connector Super Admin" (the dedicated Role Center
/// hosting both Login Administration and Module Setup). Deliberately not
/// Promoted, so it never appears in BC's general "choose your role" gallery
/// -- reached only via an explicit Profile ID assignment on the Users page,
/// or the switch action on "SRCN Admin Role Center".
/// </summary>
profile "SRCN Connector Super Admin"
{
    Caption = 'Module Connector Super Admin';
    ProfileDescription = 'Dedicated admin hub for Login Users, Login Setup, Login User Access, and Module Setup (enable/disable modules, page/category registration) -- kept separate from the main Module Connector Admin hub so it is never shown to the general suite-navigation audience.';
    RoleCenter = "SRCN Connector Super Admin";
    Enabled = true;
}
