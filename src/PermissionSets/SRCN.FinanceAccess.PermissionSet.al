/// <summary>
/// Grants access to standard BC Finance pages, covering the pages linked
/// from "SRCN Finance Role Center": Chart of Accounts, General Journal,
/// General Ledger Entries, Bank Accounts, Customers/Vendors (list + card),
/// Customer/Vendor Ledger Entries, Fixed Assets, VAT Statement, and Projects
/// (Job List/Card + Project Ledger Entries). Assign
/// this to Finance team users in Business Central's own Users admin screen
/// (Permission Sets tab) -- that assignment step is a live security/account
/// setting and must be done by an admin in BC itself, not by installing this
/// app. Users who are NOT assigned this set (and hold no other permission
/// set granting these pages, e.g. SUPER) will not be able to open these
/// pages. Note: this grants page and base read/edit access only -- it does
/// not by itself grant every permission needed to post (e.g. General
/// Journal posting also touches Customer/Vendor/Bank Account ledgers, VAT
/// setup, dimensions, etc.), so pair it with the relevant posting-related
/// permission sets as needed. Posting Sales Invoices / Purchase Invoices /
/// Purchase Orders is additionally gated at the event level by "SRCN Posting
/// Login Gate" regardless of which permission set a user holds.
/// </summary>
permissionset 60701 "SRCN Finance Access"
{
    Caption = 'Skolte Finance Access';
    Assignable = true;

    Permissions =
        page "Chart of Accounts" = X,
        page "General Ledger Entries" = X,
        page "General Journal" = X,
        page "Bank Account List" = X,
        page "Customer List" = X,
        page "Customer Card" = X,
        page "Vendor List" = X,
        page "Vendor Card" = X,
        page "Customer Ledger Entries" = X,
        page "Vendor Ledger Entries" = X,
        page "Fixed Asset List" = X,
        page "VAT Statement" = X,
        page "Job List" = X,
        page "Job Card" = X,
        page "Job Ledger Entries" = X,
        tabledata "G/L Account" = R,
        tabledata "G/L Entry" = R,
        tabledata "Gen. Journal Line" = RIMD,
        tabledata "Bank Account" = R,
        tabledata "Customer" = RIMD,
        tabledata "Vendor" = RIMD,
        tabledata "Cust. Ledger Entry" = R,
        tabledata "Vendor Ledger Entry" = R,
        tabledata "Fixed Asset" = R,
        tabledata "VAT Statement Line" = RIMD,
        tabledata "Job" = R,
        tabledata "Job Ledger Entry" = R;
}
