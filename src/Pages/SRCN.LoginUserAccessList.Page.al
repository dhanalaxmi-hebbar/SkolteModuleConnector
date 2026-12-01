/// <summary>
/// Admin page for scoping a login user to specific modules. See "SRCN
/// Login User Access" for the fail-open rule: a user with no rows here has
/// access to every module EXCEPT Finance (and except any other module that
/// has separately opted into the same fail-closed rule, e.g. Construction);
/// once a row exists, that user is restricted to exactly the modules listed
/// for them. Finance -- and any such opted-in module -- never comes for free:
/// give a user an explicit row for it if they need it, regardless of whether
/// they have other rows.
///
/// On top of the "SRCNConnectorAdmin" permission-set boundary that gates
/// every Login Administration page, this one additionally requires the same
/// second-factor login as "SRCN Connector Super Admin" (see "SRCN Login
/// Mgmt".RequireSuperAdminLoginOrError) -- a login user with "Super Admin
/// Access" ticked, same credential store/dialog/session every other gated
/// page in the suite already uses, so logging in once anywhere in Login
/// Administration (this page, Login Setup List, Login Users, or the Super
/// Admin Role Center) carries over to the rest for the remainder of the
/// session. See RequireSuperAdminLoginOrError's own doc comment for the
/// accepted lockout risk of gating all three this way.
/// </summary>
page 60267 "SRCN Login User Access List"
{
    Caption = 'Login User Access';
    PageType = List;
    SourceTable = "SRCN Login User Access";
    UsageCategory = Administration;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("User ID"; Rec."User ID")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the login user this access row applies to.';
                }
                field(Module; Rec.Module)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the module this login user is allowed to access. Give a user no rows at all to leave them with access to every module except Finance (and any other module set up to require explicit access) -- those always need their own explicit row.';
                }
            }
        }
    }

    trigger OnOpenPage()
    var
        LoginMgmt: Codeunit "SRCN Login Mgmt";
    begin
        LoginMgmt.RequireSuperAdminLoginOrError(Page::"SRCN Login User Access List", 'Login User Access');
    end;
}
