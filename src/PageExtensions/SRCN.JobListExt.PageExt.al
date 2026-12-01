/// <summary>
/// Restricted-by-default login gate for the standard Job List page (shown
/// to users as "Projects") -- see "SRCN Chart Of Accounts Ext" for details.
/// Skipped when the page is opened in LookupMode: "Job List" is the default
/// lookup page for every "Job No." field across the whole system (e.g.
/// Construction module's own "SREN Escalation Application List" opens it
/// modally just to let a non-Finance user pick a Job), so gating lookups
/// too would nest this page's own login-prompt dialog inside that caller's
/// modal and surface as BC's generic "transaction is stopped" error instead
/// of a clean message. Only a full-page open of Projects is gated.
///
/// Gated to Finance by default -- Job is core Finance master data. A module
/// app that ships as a separate app (e.g. Construction) can widen this
/// without a reverse dependency by calling
/// "SRCN Login Mgmt".RegisterAlternateModuleForPage(Page::"Job List", ...)
/// once, typically from its own install codeunit: Construction's own users
/// browse Projects constantly as part of their day-to-day
/// BOQ-to-Purchase-Invoice workflow and shouldn't need a separate Finance
/// access row just to open this page.
/// </summary>
pageextension 60914 "SRCN Job List Ext" extends "Job List"
{
    trigger OnOpenPage()
    var
        LoginMgmt: Codeunit "SRCN Login Mgmt";
    begin
        if CurrPage.LookupMode() then
            exit;
        LoginMgmt.RequireLoginForModuleDefaultOn(Page::"Job List", 'Projects', Enum::"SRCN Module Type"::Finance);
    end;
}
