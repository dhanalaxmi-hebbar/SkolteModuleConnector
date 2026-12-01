/// <summary>
/// Dedicated Role Center holding both Login Administration (Login Users,
/// Login Setup, Login User Access) and Module Setup (Module Connector Setup,
/// Module Page Setup, Module Category Setup), split out of
/// "SRCN Admin Role Center" so the everyday suite-navigation audience (the
/// "Role Centers" hub on the main page) never sees any of this admin/setup
/// surface mixed into their daily home page at all -- a
/// discoverability/UX layer, same idea as the old Visible = IsConnectorAdmin
/// hiding, just one level stronger. This is NOT a replacement for the real
/// security boundary: the underlying pages/tables are still gated by the
/// "SRCNConnectorAdmin" permission set regardless of which Role Center a
/// user's Profile points to, and a permissioned user can still reach these
/// pages directly via search even without this page as their home screen.
/// A page of type Role Center cannot have triggers at all (AL0378: "A page
/// of type Role Center cannot have triggers. Remove all trigger
/// implementations from this page."), so this page can't re-check
/// IsConnectorAdmin itself or run an OnAction on its own actions. The embedded
/// "SRCN Super Admin Login Gate" CardPart does the re-check instead, actively
/// bouncing anyone who lands here without the permission set back to
/// "SRCN Admin Role Center" (e.g. if this Profile was assigned by mistake, or
/// the permission set was revoked afterwards) -- stronger than hiding, since
/// hiding alone isn't possible here without a trigger to drive it. The
/// "Module Connector Admin" action below has no OnAction of its own either;
/// it reuses "SRCN Back To Admin Hub" (the same single-purpose codeunit the
/// Finance Role Center's own "Back to Hub" action already points RunObject
/// at) to perform the Profile switch. The embedded "SRCN Super Admin Back To
/// Hub Cue" tile gives a second, suite-consistent way back, captioned
/// "Logout" to match every other module Role Center's own tile (e.g.
/// "SRCN Finance Back To Hub Cue") -- same Profile-switch, not a BC session
/// logout. Not promoted in its "profile" object
/// (see "SRCN Connector Super Admin" profile), so it doesn't show up in BC's
/// general role-picker gallery -- reached only via explicit Profile ID
/// assignment on the Users page, or the tile on "SRCN Admin Role Center".
/// On top of the permission-set boundary, the embedded Login Gate also
/// enforces a second-factor login (see "SRCN Login Mgmt".
/// RequireSuperAdminLogin) for absolutely everyone, including SUPER --
/// deliberately no bypass, unlike the permission-set check above -- using the
/// exact same credential store, dialog, and hash/attempts behaviour as every
/// other module's own login gate (Finance, Sales, ...), gated by the
/// "Super Admin Access" flag on "SRCN Login User" rather than a module value.
/// "Login Users" above is where that flag is granted per login user, and
/// "Login Setup" is where the gate itself gets turned on (fail-open, same
/// self-registering convention as every other gated page) -- both already
/// independently reachable via search, so recovering from a forgotten
/// password never depends on first getting past the gate it controls.
/// </summary>
page 60272 "SRCN Connector Super Admin"
{
    Caption = 'Module Connector Super Admin';
    PageType = RoleCenter;
    ApplicationArea = All;

    layout
    {
        area(RoleCenter)
        {
            part(LoginGate; "SRCN Super Admin Login Gate")
            {
                ApplicationArea = All;
            }
            part(BackToHubCue; "SRCN Super Admin BackToHub Cue")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Sections)
        {
            group(RoleCenters)
            {
                Caption = 'Role Centers';

                action(BackToAdminHub)
                {
                    ApplicationArea = All;
                    Caption = 'Module Connector Admin';
                    Image = Navigate;
                    RunObject = codeunit "SRCN Back To Admin Hub";
                    ToolTip = 'Switch back to the main Module Connector Admin hub.';
                }
            }

            group(LoginAdmin)
            {
                Caption = 'Login Administration';

                action(OpenLoginUsers)
                {
                    ApplicationArea = All;
                    Caption = 'Login Users';
                    Image = Users;
                    RunObject = page "SRCN Login Users";
                    ToolTip = 'Manage login users and their passwords.';
                }
                action(OpenLoginSetup)
                {
                    ApplicationArea = All;
                    Caption = 'Login Setup';
                    Image = Setup;
                    RunObject = page "SRCN Login Setup List";
                    ToolTip = 'Choose which pages or role centers require login.';
                }
                action(OpenLoginUserAccess)
                {
                    ApplicationArea = All;
                    Caption = 'Login User Access';
                    Image = Permission;
                    RunObject = page "SRCN Login User Access List";
                    ToolTip = 'View or edit per-user module access across every login user. A user with no rows here has access to every module.';
                }
                action(OpenLoginPageAltModule)
                {
                    ApplicationArea = All;
                    Caption = 'Login Page Alternate Modules';
                    Image = PermissionAreas;
                    RunObject = page "SRCN Login PageAlt Module List";
                    ToolTip = 'View which modules, besides a page''s primary module, can open it without a separate login.';
                }
            }

            group(ModuleAdmin)
            {
                Caption = 'Module Setup';

                action(OpenModuleSetup)
                {
                    ApplicationArea = All;
                    Caption = 'Module Connector Setup';
                    Image = Setup;
                    RunObject = page "SRCN Module Connector Setup";
                    ToolTip = 'Enable or disable individual modules.';
                }
                action(OpenPageSetup)
                {
                    ApplicationArea = All;
                    Caption = 'Module Page Setup';
                    Image = SetupList;
                    RunObject = page "SRCN Module Page Setup List";
                    ToolTip = 'View pages registered per module.';
                }
                action(OpenCategorySetup)
                {
                    ApplicationArea = All;
                    Caption = 'Module Category Setup';
                    Image = SetupLines;
                    RunObject = page "SRCN Module Category List";
                    ToolTip = 'View categories registered per module.';
                }
            }
        }
    }
}
