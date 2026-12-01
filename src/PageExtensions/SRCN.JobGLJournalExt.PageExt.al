/// <summary>
/// Restricted-by-default login gate for the standard Job G/L Journal page
/// (shown to users as "Project G/L Journal" per BC's Jobs-to-Projects UI
/// relabeling) -- see "SRCN Chart Of Accounts Ext" for details. No alternate
/// module exception: unlike "General Journal"/"Payment Journal", every
/// Construction-side journal entry already flows through Construction's own
/// BOQ/RA Bill/Purchase workflow, so this stays Finance-only with no
/// RegisterAlternateModuleForPage registration.
/// </summary>
pageextension 60917 "SRCN Job G/L Journal Ext" extends "Job G/L Journal"
{
    trigger OnOpenPage()
    var
        LoginMgmt: Codeunit "SRCN Login Mgmt";
    begin
        LoginMgmt.RequireLoginForModuleDefaultOn(Page::"Job G/L Journal", 'Project G/L Journal', Enum::"SRCN Module Type"::Finance);
    end;
}
