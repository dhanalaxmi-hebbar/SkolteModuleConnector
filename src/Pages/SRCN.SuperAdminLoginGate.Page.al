/// <summary>
/// Active defense-in-depth guard for "SRCN Connector Super Admin": a Role
/// Center page itself cannot have triggers (AL0378), so it can't re-check
/// "SRCN Login Mgmt".IsConnectorAdmin in an OnOpenPage of its own. This tiny
/// CardPart is embedded in its layout instead -- its OnOpenPage fires when
/// the Role Center loads and, if the signed-in user does NOT hold
/// "SRCNConnectorAdmin" (or SUPER), immediately switches them back to the
/// main "SRCN Admin Role Center" instead of letting them land here. Covers
/// the case where this Profile was assigned to someone by mistake, or their
/// permission set was later revoked without updating their Profile. Mirrors
/// "SRCN Finance RC Beacon"'s embedded-side-effect pattern. This is still not
/// the real security boundary -- that's the "SRCNConnectorAdmin" permission
/// set itself, which denies Login Users/Login Setup List/Login User Access
/// List/Module Connector Setup/Module Page Setup List/Module Category List
/// outright regardless of which Role Center a user's Profile points to.
///
/// On top of that permission check, everyone -- including SUPER, deliberately
/// no bypass here -- must also clear "SRCN Login Mgmt".RequireSuperAdminLogin,
/// the same login-user credential gate Finance/Sales/etc already use (see
/// "Super Admin Access" on "SRCN Login User"), so this Role Center behaves
/// exactly like every other module's gated pages from a user's point of
/// view. Fails open until an admin turns "Login Required" on for this page
/// from "SRCN Login Setup List" (same self-registering convention as every
/// other gated page), so wiring this in can never lock out an installation
/// that hasn't opted in.
/// </summary>
page 60274 "SRCN Super Admin Login Gate"
{
    PageType = CardPart;
    Caption = 'Access Control';
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            label(AccessControlLabel)
            {
                ApplicationArea = All;
                Caption = 'Secured workspace';
            }
        }
    }

    trigger OnOpenPage()
    var
        LoginMgmt: Codeunit "SRCN Login Mgmt";
    begin
        if not LoginMgmt.IsConnectorAdmin() then begin
            BounceToAdminHub();
            exit;
        end;

        if not LoginMgmt.RequireSuperAdminLogin(Page::"SRCN Connector Super Admin", 'Module Connector Super Admin') then
            BounceToAdminHub();
    end;

    local procedure BounceToAdminHub()
    var
        ConnectorEngine: Codeunit "SRCN Connector Engine";
        ModuleInfo: ModuleInfo;
    begin
        NavApp.GetCurrentModuleInfo(ModuleInfo);
        if not ConnectorEngine.SwitchUserProfile('SRCN Admin Role Center', ModuleInfo.Id()) then
            Page.Run(Page::"SRCN Admin Role Center");
    end;
}
