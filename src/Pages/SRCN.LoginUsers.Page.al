/// <summary>
/// On top of the "SRCNConnectorAdmin" permission-set boundary, this page is
/// also gated behind the Super Admin second-factor login (see "SRCN Login
/// Mgmt".RequireSuperAdminLoginOrError), same as "SRCN Login User Access
/// List" and "SRCN Login Setup List". Deliberate accepted risk: this is the
/// one page where "Super Admin Access" itself gets granted to a login user,
/// so gating it the same way is circular -- if the check ever fails for
/// everyone, there is no SUPER bypass and no BC-UI path left to grant/fix
/// the flag; recovery requires a developer to publish a new app version.
/// Kept this way on explicit request rather than left as the safety net.
/// </summary>
page 60262 "SRCN Login Users"
{
    Caption = 'Login Users';
    PageType = List;
    SourceTable = "SRCN Login User";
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
                    ToolTip = 'Specifies the login user ID.';
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies a description for this login user.';
                }
                field(Active; Rec.Active)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether this login user can authenticate.';
                }
                field("Super Admin Access"; Rec."Super Admin Access")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether this login user can also open "SRCN Connector Super Admin". Off by default for every login user -- grant it explicitly only to trusted admins, same spirit as the real "SRCNConnectorAdmin" BC permission set this sits on top of.';
                }
                field("E-Mail"; Rec."E-Mail")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the email address to notify this login user at (e.g. for approval requests raised against this login).';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(SetPassword)
            {
                ApplicationArea = All;
                Caption = 'Set Password';
                ToolTip = 'Sets or changes the password for this login user.';
                Image = Setup;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    LoginMgmt: Codeunit "SRCN Login Mgmt";
                begin
                    LoginMgmt.PromptAndSetPassword(Rec."User ID");
                end;
            }
            action(ModuleAccess)
            {
                ApplicationArea = All;
                Caption = 'Module Access';
                ToolTip = 'View or edit which modules this login user is restricted to. Leave empty to allow this user access to every module.';
                Image = Permission;
                Promoted = true;
                PromotedCategory = Process;
                RunObject = page "SRCN Login User Access List";
                RunPageLink = "User ID" = field("User ID");
            }
        }
    }

    trigger OnOpenPage()
    var
        LoginMgmt: Codeunit "SRCN Login Mgmt";
    begin
        LoginMgmt.RequireSuperAdminLoginOrError(Page::"SRCN Login Users", 'Login Users');
    end;
}
