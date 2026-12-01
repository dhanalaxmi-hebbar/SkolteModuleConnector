/// <summary>
/// Restricted-by-default login gate for the standard Job Card page (shown
/// to users as "Project Card") -- see "SRCN Chart Of Accounts Ext" for
/// details. Skipped when opened in LookupMode -- see "SRCN Job List Ext"
/// for why.
///
/// Gated to Finance by default -- Job is core Finance master data. A module
/// app that ships as a separate app (e.g. Construction) can widen this
/// without a reverse dependency by calling
/// "SRCN Login Mgmt".RegisterAlternateModuleForPage(Page::"Job Card", ...)
/// once, typically from its own install codeunit: Construction's own users
/// select Projects constantly as part of their day-to-day
/// BOQ-to-Purchase-Invoice workflow and shouldn't need a separate Finance
/// access row just to open this page.
/// </summary>
pageextension 60915 "SRCN Job Card Ext" extends "Job Card"
{
    trigger OnOpenPage()
    var
        LoginMgmt: Codeunit "SRCN Login Mgmt";
    begin
        if CurrPage.LookupMode() then
            exit;
        LoginMgmt.RequireLoginForModuleDefaultOn(Page::"Job Card", 'Project Card', Enum::"SRCN Module Type"::Finance);
    end;
}
