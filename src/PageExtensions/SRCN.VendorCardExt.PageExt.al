/// <summary>
/// Restricted-by-default login gate for the standard Vendor Card page --
/// see "SRCN Chart Of Accounts Ext" for details. Gated separately from
/// Vendor List (not just relying on the list's gate) since a Card can be
/// opened directly -- e.g. via assist-edit from a Purchase document --
/// without ever passing through the list first.
///
/// Gated to Finance by default -- Vendor is core Finance master data. A
/// module app that ships as a separate app (e.g. Construction) can widen
/// this without a reverse dependency by calling
/// "SRCN Login Mgmt".RegisterAlternateModuleForPage(Page::"Vendor Card", ...)
/// once, typically from its own install codeunit: Construction creates and
/// maintains its own vendors/subcontractors as part of its day-to-day
/// workflow and shouldn't need a separate Finance access row just to open
/// this page.
/// </summary>
pageextension 60913 "SRCN Vendor Card Ext" extends "Vendor Card"
{
    trigger OnOpenPage()
    var
        LoginMgmt: Codeunit "SRCN Login Mgmt";
    begin
        LoginMgmt.RequireLoginForModuleDefaultOn(Page::"Vendor Card", 'Vendor Card', Enum::"SRCN Module Type"::Finance);
    end;
}
