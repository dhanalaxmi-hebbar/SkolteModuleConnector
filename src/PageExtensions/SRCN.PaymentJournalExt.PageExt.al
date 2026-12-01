/// <summary>
/// Restricted-by-default login gate for the standard Payment Journal page --
/// see "SRCN Chart Of Accounts Ext" for the open-gate mechanism. Unlike
/// "Job G/L Journal", this one accepts any module registered as an alternate
/// via "SRCN Login Mgmt".RegisterAlternateModuleForPage (e.g. Sales, from
/// SkolteSalesPack's own install codeunit) so that module's users can open
/// the page and key in lines of their own.
///
/// Posting is handled separately and more strictly: the Post/Post-and-Print
/// actions always require genuine Finance module access specifically (see
/// EnsureFinanceForPosting), which an alternate-module registration does NOT
/// satisfy -- "IsLoggedInForModule" is checked with PageId = 0, so it never
/// consults the alternate-module table. This mirrors "SRES Cash Receipt Jnl
/// Ext" in SkolteSalesPack (Sales can initiate a payment line, only Finance
/// can approve and post it), but without that extension's page-wide
/// Editable=false -- here the page stays fully editable for whichever module
/// got past the open gate, since the whole point is letting Sales create
/// entries, not just view them.
/// </summary>
pageextension 60924 "SRCN Payment Journal Ext" extends "Payment Journal"
{
    actions
    {
        modify(Post)
        {
            trigger OnBeforeAction()
            begin
                EnsureFinanceForPosting();
            end;
        }
        modify("Post and &Print")
        {
            trigger OnBeforeAction()
            begin
                EnsureFinanceForPosting();
            end;
        }
    }

    trigger OnOpenPage()
    var
        LoginMgmt: Codeunit "SRCN Login Mgmt";
    begin
        LoginMgmt.RequireLoginForModuleDefaultOn(Page::"Payment Journal", 'Payment Journal', Enum::"SRCN Module Type"::Finance);
    end;

    local procedure EnsureFinanceForPosting()
    var
        LoginMgmt: Codeunit "SRCN Login Mgmt";
    begin
        if LoginMgmt.IsLoggedInForModule(Enum::"SRCN Module Type"::Finance) then
            exit;
        if not LoginMgmt.PromptLoginForModule(Enum::"SRCN Module Type"::Finance) then
            Error('You must log in as Finance to post this journal line.');
    end;
}
