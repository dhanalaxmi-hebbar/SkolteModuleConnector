/// <summary>
/// Hard-blocks posting on Sales Invoice, Purchase Invoice and Purchase Order
/// for anyone who isn't already authenticated as a Finance login user this
/// session -- per "extend via events and extensions, never modify base
/// objects", this is done entirely through published integration events on
/// "Sales Header"/"Purchase Header", not by touching those tables, the
/// posting codeunits, or the document pages.
///
/// Subscribes to "OnBeforeSendToPosting" on the two header tables rather
/// than "OnBeforePostSalesDoc"/"OnBeforePostPurchaseDoc" on "Sales-Post"/
/// "Purch.-Post" (the first approach tried). Those codeunit-level events
/// fire *inside* "Sales Header"/"Purchase Header".SendToPosting, AFTER it
/// has already called "Error Message Management".Activate -- so any Error()
/// raised there gets silently captured and only surfaces afterwards on the
/// "Error Messages" page, not as an immediate dialog (confirmed against
/// both SendToPosting procedures in the extracted base app source: Activate
/// runs right before "CODEUNIT.Run(PostingCodeunitID, Rec)", which is what
/// eventually raises OnBeforePostSalesDoc/OnBeforePostPurchaseDoc).
/// OnBeforeSendToPosting fires right at the top of SendToPosting, before
/// Commit() and before Activate() -- so Error() here propagates as a normal,
/// immediate blocking dialog instead, matching the Cash Receipt Journal /
/// General Journal posting UX.
///
/// Deliberately does NOT show the credential dialog here (unlike the
/// standard BC Finance pages, e.g. "SRCN Chart Of Accounts Ext") -- clicking
/// Post either goes through silently (already logged in as Finance earlier
/// in this session) or hard-stops with "Only Finance users can post a ...".
/// Someone who needs through has to open a Finance page first to
/// authenticate, then come back and post. See "SRCN Login
/// Mgmt".BlockActionWithoutModuleAccessDefaultOn for the shared mechanism.
///
/// Scoped deliberately narrow: only Sales "Document Type" = Invoice, and
/// only Purchase "Document Type" = Invoice or Order -- Credit Memos, Return
/// Orders, Blanket Orders and Quotes are untouched, matching exactly what
/// was asked for (Sales Invoice, Purchase Invoice, Purchase Order) rather
/// than gating every sales/purchase document type.
/// </summary>
codeunit 60214 "SRCN Posting Login Gate"
{
    [EventSubscriber(ObjectType::Table, Database::"Sales Header", 'OnBeforeSendToPosting', '', false, false)]
    local procedure OnBeforeSendToPostingSales(var SalesHeader: Record "Sales Header"; var IsSuccess: Boolean; var IsHandled: Boolean; PostingCodeunitID: Integer)
    var
        LoginMgmt: Codeunit "SRCN Login Mgmt";
    begin
        if SalesHeader."Document Type" <> SalesHeader."Document Type"::Invoice then
            exit;

        LoginMgmt.BlockActionWithoutModuleAccessDefaultOn('SALES-INV-POST', 'Sales Invoice', Enum::"SRCN Module Type"::Finance);
    end;

    [EventSubscriber(ObjectType::Table, Database::"Purchase Header", 'OnBeforeSendToPosting', '', false, false)]
    local procedure OnBeforeSendToPostingPurchase(var PurchaseHeader: Record "Purchase Header"; var IsSuccess: Boolean; var IsHandled: Boolean; PostingCodeunitID: Integer)
    var
        LoginMgmt: Codeunit "SRCN Login Mgmt";
    begin
        case PurchaseHeader."Document Type" of
            PurchaseHeader."Document Type"::Invoice:
                LoginMgmt.BlockActionWithoutModuleAccessDefaultOn('PURCH-INV-POST', 'Purchase Invoice', Enum::"SRCN Module Type"::Finance);
            PurchaseHeader."Document Type"::Order:
                LoginMgmt.BlockActionWithoutModuleAccessDefaultOn('PURCH-ORD-POST', 'Purchase Order', Enum::"SRCN Module Type"::Finance);
        end;
    end;
}
