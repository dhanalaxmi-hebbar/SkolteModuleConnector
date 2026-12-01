/// <summary>
/// Restricted-by-default login gate for the standard Bank Account List page --
/// see "SRCN Chart Of Accounts Ext" for details.
/// </summary>
pageextension 60905 "SRCN Bank Account List Ext" extends "Bank Account List"
{
    trigger OnOpenPage()
    var
        LoginMgmt: Codeunit "SRCN Login Mgmt";
    begin
        LoginMgmt.RequireLoginForModuleDefaultOn(Page::"Bank Account List", 'Bank Account List', Enum::"SRCN Module Type"::Finance);
    end;
}
