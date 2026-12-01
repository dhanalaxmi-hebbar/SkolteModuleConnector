/// <summary>
/// Restricted-by-default login gate for the standard Job Ledger Entries page
/// (shown to users as "Project Ledger Entries") -- see
/// "SRCN Chart Of Accounts Ext" for details. Skipped when opened in
/// LookupMode -- see "SRCN Job List Ext" for why.
///
/// Gated to Finance by default, same reasoning and same cluster of pages as
/// "SRCN Job Card Ext"/"SRCN Job List Ext" -- a module app can widen this via
/// "SRCN Login Mgmt".RegisterAlternateModuleForPage(Page::"Job Ledger Entries", ...),
/// kept consistent so Construction users don't hit this gate on one Job-
/// related page but not the others.
/// </summary>
pageextension 60916 "SRCN Job Ledger Entries Ext" extends "Job Ledger Entries"
{
    trigger OnOpenPage()
    var
        LoginMgmt: Codeunit "SRCN Login Mgmt";
    begin
        if CurrPage.LookupMode() then
            exit;
        LoginMgmt.RequireLoginForModuleDefaultOn(Page::"Job Ledger Entries", 'Project Ledger Entries', Enum::"SRCN Module Type"::Finance);
    end;
}
