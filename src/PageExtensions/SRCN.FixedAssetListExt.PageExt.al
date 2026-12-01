/// <summary>
/// Restricted-by-default login gate for the standard Fixed Asset List page --
/// see "SRCN Chart Of Accounts Ext" for details.
/// </summary>
pageextension 60908 "SRCN Fixed Asset List Ext" extends "Fixed Asset List"
{
    trigger OnOpenPage()
    var
        LoginMgmt: Codeunit "SRCN Login Mgmt";
    begin
        LoginMgmt.RequireLoginForModuleDefaultOn(Page::"Fixed Asset List", 'Fixed Asset List', Enum::"SRCN Module Type"::Finance);
    end;
}
