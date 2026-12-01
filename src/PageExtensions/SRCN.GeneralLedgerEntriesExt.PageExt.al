/// <summary>
/// Restricted-by-default login gate for the standard General Ledger Entries
/// page (the object behind what's informally called "G/L Entries") -- see
/// "SRCN Chart Of Accounts Ext" for details, including why a non-interactive
/// caller (OData/API -- Power BI, Excel, an integration) skips this gate
/// entirely and instead relies purely on that caller's native BC
/// permissions.
/// </summary>
pageextension 60903 "SRCN G/L Entries Ext" extends "General Ledger Entries"
{
    trigger OnOpenPage()
    var
        LoginMgmt: Codeunit "SRCN Login Mgmt";
    begin
        if not GuiAllowed then
            exit;
        LoginMgmt.RequireLoginForModuleDefaultOn(Page::"General Ledger Entries", 'General Ledger Entries', Enum::"SRCN Module Type"::Finance);
    end;
}
