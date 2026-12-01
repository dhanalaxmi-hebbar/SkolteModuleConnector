/// <summary>
/// Restricted-by-default login gate for the standard Chart of Accounts page:
/// self-registers into "SRCN Login Setup" with Login Required ON (see
/// "SRCN Login Mgmt".RequireLoginForModuleDefaultOn), so this page demands a
/// valid "SRCN Login User" id/password -- independent of their own BC
/// sign-in -- scoped to the Finance module (see "SRCN Login User Access")
/// from the moment this app is installed, with no admin opt-in step needed.
/// An admin can still relax this afterwards from the Login Setup list if
/// they choose to.
///
/// Skipped entirely for a non-interactive caller (OData/API -- Power BI,
/// Excel, an integration): there is no screen to show the credential dialog
/// on, and this gate has no non-UI way to authenticate, so leaving it in
/// place would make Chart of Accounts permanently unreachable over OData
/// for everyone, Power BI included. Access from that path instead relies
/// purely on native BC permissions already granted to whichever BC user
/// the caller connects as -- grant that user read access to G/L Account /
/// Chart of Accounts (e.g. a native permission set) for Power BI to work.
/// This carve-out is applied per page, deliberately, not as a blanket rule --
/// see "SRCN G/L Entries Ext" for the other page it's been extended to so
/// far. Any SRCN-gated page without this same `if not GuiAllowed then exit;`
/// line stays unreachable over OData.
/// </summary>
pageextension 60902 "SRCN Chart Of Accounts Ext" extends "Chart of Accounts"
{
    trigger OnOpenPage()
    var
        LoginMgmt: Codeunit "SRCN Login Mgmt";
    begin
        if not GuiAllowed then
            exit;
        LoginMgmt.RequireLoginForModuleDefaultOn(Page::"Chart of Accounts", 'Chart of Accounts', Enum::"SRCN Module Type"::Finance);
    end;
}
