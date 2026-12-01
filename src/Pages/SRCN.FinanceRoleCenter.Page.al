/// <summary>
/// Dedicated Role Center for the Finance module, built inside Module
/// Connector itself since Finance has no separate module app of its own (see
/// "SRCN Finance Module Connector"). Surfaces standard, built-in Business
/// Central accounting pages rather than any custom Skolte objects. Reached
/// via "SRCN Module Cue"'s Finance tile / "SRCN Role Center Hub", both of
/// which call "SRCN Login Mgmt".RequireLoginForModule before switching here --
/// the same login gate already used for the Sales/CRM/Construction/
/// Distribution role centers.
/// </summary>
page 60268 "SRCN Finance Role Center"
{
    PageType = RoleCenter;
    Caption = 'Finance';
    ApplicationArea = All;

    layout
    {
        area(rolecenter)
        {
            group(CueGroupLoginGate)
            {
                Caption = '';
                part(RCLoginGate; "SRCN Finance RC Beacon")
                {
                    ApplicationArea = All;
                }
            }
            group(CueGroupBackToHub)
            {
                Caption = '';
                part(BackToHubCue; "SRCN Finance Back To Hub Cue")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    actions
    {
        area(sections)
        {
            group(HubGroup)
            {
                Caption = 'Admin';
                Image = Setup;

                action(BackToHubAction)
                {
                    Caption = 'Back to Hub';
                    ApplicationArea = All;
                    Image = Navigate;
                    Promoted = true;
                    PromotedCategory = Process;
                    PromotedIsBig = true;
                    RunObject = codeunit "SRCN Back To Admin Hub";
                    ToolTip = 'Switch back to the Module Connector Admin Role Center.';
                }
            }
            group(GeneralLedgerGroup)
            {
                Caption = 'General Ledger';
                Image = ChartOfAccounts;

                action(ChartOfAccounts)
                {
                    Caption = 'Chart of Accounts';
                    ApplicationArea = All;
                    Image = ChartOfAccounts;
                    RunObject = page "Chart of Accounts";
                    ToolTip = 'View and manage the chart of accounts.';
                }
                action(GeneralJournal)
                {
                    Caption = 'General Journal';
                    ApplicationArea = All;
                    Image = Journals;
                    RunObject = page "General Journal";
                    ToolTip = 'Enter and post general journal lines.';
                }
                action(GeneralLedgerEntries)
                {
                    Caption = 'General Ledger Entries';
                    ApplicationArea = All;
                    Image = Entries;
                    RunObject = page "General Ledger Entries";
                    ToolTip = 'View all posted general ledger entries.';
                }
            }
            group(BankingGroup)
            {
                Caption = 'Banking';
                Image = BankAccount;

                action(BankAccountList)
                {
                    Caption = 'Bank Accounts';
                    ApplicationArea = All;
                    Image = BankAccount;
                    RunObject = page "Bank Account List";
                    ToolTip = 'View and manage bank accounts.';
                }
            }
            group(ReceivablesGroup)
            {
                Caption = 'Receivables';
                Image = CustomerLedger;

                action(CustomerList)
                {
                    Caption = 'Customers';
                    ApplicationArea = All;
                    Image = CustomerList;
                    RunObject = page "Customer List";
                    ToolTip = 'View and manage customers.';
                }
                action(CustomerCard)
                {
                    Caption = 'Customer Card';
                    ApplicationArea = All;
                    Image = Customer;
                    RunObject = page "Customer Card";
                    ToolTip = 'Open a customer card.';
                }
                action(CustomerLedgerEntries)
                {
                    Caption = 'Customer Ledger Entries';
                    ApplicationArea = All;
                    Image = CustomerLedger;
                    RunObject = page "Customer Ledger Entries";
                    ToolTip = 'View all posted customer ledger entries.';
                }
            }
            group(PayablesGroup)
            {
                Caption = 'Payables';
                Image = VendorLedger;

                action(VendorList)
                {
                    Caption = 'Vendors';
                    ApplicationArea = All;
                    Image = Vendor;
                    RunObject = page "Vendor List";
                    ToolTip = 'View and manage vendors.';
                }
                action(VendorCard)
                {
                    Caption = 'Vendor Card';
                    ApplicationArea = All;
                    Image = Vendor;
                    RunObject = page "Vendor Card";
                    ToolTip = 'Open a vendor card.';
                }
                action(VendorLedgerEntries)
                {
                    Caption = 'Vendor Ledger Entries';
                    ApplicationArea = All;
                    Image = VendorLedger;
                    RunObject = page "Vendor Ledger Entries";
                    ToolTip = 'View all posted vendor ledger entries.';
                }
            }
            group(FixedAssetsGroup)
            {
                Caption = 'Fixed Assets';
                Image = FixedAssets;

                action(FixedAssetList)
                {
                    Caption = 'Fixed Assets';
                    ApplicationArea = All;
                    Image = FixedAssets;
                    RunObject = page "Fixed Asset List";
                    ToolTip = 'View and manage fixed assets.';
                }
            }
            group(VATGroup)
            {
                Caption = 'VAT';
                Image = VATStatement;

                action(VATStatement)
                {
                    Caption = 'VAT Statement';
                    ApplicationArea = All;
                    Image = VATStatement;
                    RunObject = page "VAT Statement";
                    ToolTip = 'Prepare and review the VAT statement.';
                }
            }
            group(ProjectsGroup)
            {
                Caption = 'Projects';
                Image = Project;

                action(JobList)
                {
                    Caption = 'Projects';
                    ApplicationArea = All;
                    Image = Project;
                    RunObject = page "Job List";
                    ToolTip = 'View and manage projects.';
                }
                action(JobCard)
                {
                    Caption = 'Project Card';
                    ApplicationArea = All;
                    Image = Project;
                    RunObject = page "Job Card";
                    ToolTip = 'Open a project card.';
                }
                action(JobLedgerEntries)
                {
                    Caption = 'Project Ledger Entries';
                    ApplicationArea = All;
                    Image = Entries;
                    RunObject = page "Job Ledger Entries";
                    ToolTip = 'View all posted project ledger entries.';
                }
            }
        }
    }
}
