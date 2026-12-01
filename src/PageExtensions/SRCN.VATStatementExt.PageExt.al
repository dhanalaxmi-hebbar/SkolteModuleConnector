/// <summary>
/// Restricted-by-default login gate for the standard VAT Statement page --
/// see "SRCN Chart Of Accounts Ext" for details.
/// </summary>
pageextension 60909 "SRCN VAT Statement Ext" extends "VAT Statement"
{
    trigger OnOpenPage()
    var
        LoginMgmt: Codeunit "SRCN Login Mgmt";
    begin
        LoginMgmt.RequireLoginForModuleDefaultOn(Page::"VAT Statement", 'VAT Statement', Enum::"SRCN Module Type"::Finance);
    end;
}
