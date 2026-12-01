/// <summary>
/// Restricted-by-default login gate for the standard Customer Card page --
/// see "SRCN Chart Of Accounts Ext" for details. Gated separately from
/// Customer List (not just relying on the list's gate) since a Card can be
/// opened directly -- e.g. via assist-edit from a Sales document -- without
/// ever passing through the list first.
/// </summary>
pageextension 60911 "SRCN Customer Card Ext" extends "Customer Card"
{
    trigger OnOpenPage()
    var
        LoginMgmt: Codeunit "SRCN Login Mgmt";
    begin
        LoginMgmt.RequireLoginForModuleDefaultOn(Page::"Customer Card", 'Customer Card', Enum::"SRCN Module Type"::Finance);
    end;
}
