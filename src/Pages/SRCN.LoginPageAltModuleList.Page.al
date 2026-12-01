/// <summary>
/// Read-only view of "SRCN Login Page Alt Module" -- which module(s), besides
/// a page's primary module, have been registered via "SRCN Login Mgmt".
/// RegisterAlternateModuleForPage to open it without a separate login. Added
/// so this can actually be checked from the BC UI instead of guessed at from
/// source code when a module's "I should have access to this page" turns out
/// not to be working -- e.g. to confirm whether a given (page, module) row
/// really exists in a given company, which is the first thing worth checking
/// before assuming the registering app's code is wrong.
///
/// Same Super Admin gate as "SRCN Login Setup List" and "SRCN Login Users" --
/// see "SRCN Login Mgmt".RequireSuperAdminLoginOrError.
/// </summary>
page 60276 "SRCN Login PageAlt Module List"
{
    Caption = 'Login Page Alternate Modules';
    PageType = List;
    SourceTable = "SRCN Login Page Alt Module";
    UsageCategory = Administration;
    ApplicationArea = All;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;
    ModifyAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Page ID"; Rec."Page ID")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the gated page this alternate-module row applies to.';
                }
                field(Module; Rec.Module)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the module that may open this page without a separate login, in addition to the page''s own primary module.';
                }
            }
        }
    }

    trigger OnOpenPage()
    var
        LoginMgmt: Codeunit "SRCN Login Mgmt";
    begin
        LoginMgmt.RequireSuperAdminLoginOrError(Page::"SRCN Login PageAlt Module List", 'Login Page Alternate Modules');
    end;
}
