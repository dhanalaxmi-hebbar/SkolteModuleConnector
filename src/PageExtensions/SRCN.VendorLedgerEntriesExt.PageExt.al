/// <summary>
/// Restricted-by-default login gate for the standard Vendor Ledger Entries
/// page -- see "SRCN Chart Of Accounts Ext" for details.
/// </summary>
pageextension 60907 "SRCN Vendor Ledger Entries Ext" extends "Vendor Ledger Entries"
{
    trigger OnOpenPage()
    var
        LoginMgmt: Codeunit "SRCN Login Mgmt";
    begin
        LoginMgmt.RequireLoginForModuleDefaultOn(Page::"Vendor Ledger Entries", 'Vendor Ledger Entries', Enum::"SRCN Module Type"::Finance);
    end;
}
