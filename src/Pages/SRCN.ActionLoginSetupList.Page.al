/// <summary>
/// Admin list for the action-level login gate -- see "SRCN Action Login
/// Setup" for why this exists separately from "SRCN Login Setup List"
/// (that one is keyed by Page ID and can't represent a non-page action like
/// document posting).
/// </summary>
page 60271 "SRCN Action Login Setup List"
{
    Caption = 'Action Login Setup';
    PageType = List;
    SourceTable = "SRCN Action Login Setup";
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
                field("Action Caption"; Rec."Action Caption")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the action this row controls.';
                    Editable = false;
                }
                field("Login Required"; Rec."Login Required")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether this action is restricted to users who have already authenticated for the required module earlier in this session. Does not show a login prompt -- an unauthenticated user is simply blocked with an error.';
                }
            }
        }
    }
}
