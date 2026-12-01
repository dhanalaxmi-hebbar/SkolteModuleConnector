/// <summary>
/// Restricted-by-default Finance login gates for the standard BC posting
/// setup pages -- General/VAT/Inventory Posting Setup and the
/// Customer/Vendor/Job Posting Group lists. These configure how every
/// module's postings hit the G/L, so they stay Finance-only with no
/// alternate-module exception, same reasoning as "SRCN Chart Of Accounts
/// Ext".
/// </summary>
pageextension 60918 "SRCN General Posting Setup Ext" extends "General Posting Setup"
{
    trigger OnOpenPage()
    var
        LoginMgmt: Codeunit "SRCN Login Mgmt";
    begin
        LoginMgmt.RequireLoginForModuleDefaultOn(Page::"General Posting Setup", 'General Posting Setup', Enum::"SRCN Module Type"::Finance);
    end;
}

pageextension 60919 "SRCN VAT Posting Setup Ext" extends "VAT Posting Setup"
{
    trigger OnOpenPage()
    var
        LoginMgmt: Codeunit "SRCN Login Mgmt";
    begin
        LoginMgmt.RequireLoginForModuleDefaultOn(Page::"VAT Posting Setup", 'VAT Posting Setup', Enum::"SRCN Module Type"::Finance);
    end;
}

pageextension 60920 "SRCN Inv Posting Setup Ext" extends "Inventory Posting Setup"
{
    trigger OnOpenPage()
    var
        LoginMgmt: Codeunit "SRCN Login Mgmt";
    begin
        LoginMgmt.RequireLoginForModuleDefaultOn(Page::"Inventory Posting Setup", 'Inventory Posting Setup', Enum::"SRCN Module Type"::Finance);
    end;
}

pageextension 60921 "SRCN Customer Posting Grp Ext" extends "Customer Posting Groups"
{
    trigger OnOpenPage()
    var
        LoginMgmt: Codeunit "SRCN Login Mgmt";
    begin
        LoginMgmt.RequireLoginForModuleDefaultOn(Page::"Customer Posting Groups", 'Customer Posting Groups', Enum::"SRCN Module Type"::Finance);
    end;
}

pageextension 60922 "SRCN Vendor Posting Grp Ext" extends "Vendor Posting Groups"
{
    trigger OnOpenPage()
    var
        LoginMgmt: Codeunit "SRCN Login Mgmt";
    begin
        LoginMgmt.RequireLoginForModuleDefaultOn(Page::"Vendor Posting Groups", 'Vendor Posting Groups', Enum::"SRCN Module Type"::Finance);
    end;
}

pageextension 60923 "SRCN Job Posting Grp Ext" extends "Job Posting Groups"
{
    trigger OnOpenPage()
    var
        LoginMgmt: Codeunit "SRCN Login Mgmt";
    begin
        LoginMgmt.RequireLoginForModuleDefaultOn(Page::"Job Posting Groups", 'Job Posting Groups', Enum::"SRCN Module Type"::Finance);
    end;
}
