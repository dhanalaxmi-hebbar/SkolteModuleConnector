/// <summary>
/// On top of the "SRCNConnectorAdmin" permission-set boundary, this page is
/// also gated behind the Super Admin second-factor login (see "SRCN Login
/// Mgmt".RequireSuperAdminLoginOrError), same as "SRCN Login User Access
/// List" and "SRCN Login Users". Deliberate accepted risk: this page is the
/// master on/off switch for every login gate in the app, including this one
/// -- if the Super Admin Access check ever failed for everyone (lost
/// password, deactivated login user, flag unticked), there is no SUPER
/// bypass and no BC-UI recovery path; fixing it requires a developer to
/// publish a new app version. Kept this way on explicit request rather than
/// left as the safety net.
/// </summary>
page 60263 "SRCN Login Setup List"
{
    Caption = 'Login Setup';
    PageType = List;
    SourceTable = "SRCN Login Setup";
    UsageCategory = Administration;
    ApplicationArea = All;
    Editable = true;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Page Caption"; Rec."Page Caption")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the page or role center this row controls.';
                    Editable = false;
                }
                field("Login Required"; Rec."Login Required")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether a valid user ID and password are required to open this page.';
                }
            }
        }
    }

    trigger OnOpenPage()
    var
        LoginMgmt: Codeunit "SRCN Login Mgmt";
    begin
        LoginMgmt.RequireSuperAdminLoginOrError(Page::"SRCN Login Setup List", 'Login Setup');
    end;
}
