/// <summary>
/// Restricted-by-default login gate for the standard Customer List page --
/// see "SRCN Chart Of Accounts Ext" for details.
/// </summary>
pageextension 60910 "SRCN Customer List Ext" extends "Customer List"
{
    trigger OnOpenPage()
    var
        LoginMgmt: Codeunit "SRCN Login Mgmt";
    begin
        LoginMgmt.RequireLoginForModuleDefaultOn(Page::"Customer List", 'Customer List', Enum::"SRCN Module Type"::Finance);
    end;
}
