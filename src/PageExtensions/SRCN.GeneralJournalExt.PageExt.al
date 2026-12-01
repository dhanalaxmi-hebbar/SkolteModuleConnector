/// <summary>
/// Restricted-by-default login gate for the standard General Journal page --
/// see "SRCN Chart Of Accounts Ext" for details.
/// </summary>
pageextension 60904 "SRCN General Journal Ext" extends "General Journal"
{
    trigger OnOpenPage()
    var
        LoginMgmt: Codeunit "SRCN Login Mgmt";
    begin
        LoginMgmt.RequireLoginForModuleDefaultOn(Page::"General Journal", 'General Journal', Enum::"SRCN Module Type"::Finance);
    end;
}
