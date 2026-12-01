/// <summary>
/// Suite-wide launchpad listing every registered role center as a row.
/// Deliberately NOT a Role Center page itself (PageType = RoleCenter pages
/// cannot have triggers -- AL0378 -- so they can't run RequireLogin before
/// opening another page). Opening a row here always goes through
/// "SRCN Login Mgmt".RequireLogin first, raising an error (which stops
/// Page.Run from executing) if the login gate rejects the attempt -- a real
/// hard block, unlike a trigger on a child part embedded in a Role Center.
/// </summary>
page 60264 "SRCN Role Center Hub"
{
    Caption = 'Suite Role Center Hub';
    PageType = List;
    SourceTable = "SRCN Role Center Registry";
    UsageCategory = Administration;
    ApplicationArea = All;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Module; Rec.Module)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies which module this role center belongs to.';
                }
                field(Caption; Rec.Caption)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the role center.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Open)
            {
                ApplicationArea = All;
                Caption = 'Open';
                ToolTip = 'Prompts for a user ID and password, then opens this role center.';
                Image = Open;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;

                trigger OnAction()
                var
                    LoginMgmt: Codeunit "SRCN Login Mgmt";
                begin
                    LoginMgmt.RequireLoginForModule(Rec."Page ID", Rec.Caption, Rec.Module);
                    Page.Run(Rec."Page ID");
                end;
            }
        }
    }
}
