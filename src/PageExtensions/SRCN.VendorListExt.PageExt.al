/// <summary>
/// Restricted-by-default login gate for the standard Vendor List page --
/// see "SRCN Chart Of Accounts Ext" for details.
///
/// Gated to Finance by default, same reasoning as "SRCN Vendor Card Ext" --
/// a module app can widen this via
/// "SRCN Login Mgmt".RegisterAlternateModuleForPage(Page::"Vendor List", ...).
/// </summary>
pageextension 60912 "SRCN Vendor List Ext" extends "Vendor List"
{
    trigger OnOpenPage()
    var
        LoginMgmt: Codeunit "SRCN Login Mgmt";
    begin
        LoginMgmt.RequireLoginForModuleDefaultOn(Page::"Vendor List", 'Vendor List', Enum::"SRCN Module Type"::Finance);
    end;
}
