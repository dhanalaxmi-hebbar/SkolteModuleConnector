/// <summary>
/// Restricted-by-default login gate for the standard Customer Ledger Entries
/// page -- see "SRCN Chart Of Accounts Ext" for details.
/// </summary>
pageextension 60906 "SRCN Cust Ledger Entries Ext" extends "Customer Ledger Entries"
{
    trigger OnOpenPage()
    var
        LoginMgmt: Codeunit "SRCN Login Mgmt";
    begin
        LoginMgmt.RequireLoginForModuleDefaultOn(Page::"Customer Ledger Entries", 'Customer Ledger Entries', Enum::"SRCN Module Type"::Finance);
    end;
}
