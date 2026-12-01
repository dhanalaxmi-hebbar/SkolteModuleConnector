/// <summary>
/// Profile for "SRCN Finance Role Center" so "SRCN Module Cue"/"SRCN Role
/// Center Hub" can perform a real Profile switch (full shell swap) into it,
/// the same way Sales/CRM/Construction/Distribution switch into theirs. This
/// app owns both the page and this profile since Finance has no separate
/// module app of its own.
/// </summary>
profile "SRCN_FINANCE"
{
    Caption = 'Skolte Finance';
    ProfileDescription = 'Role center for standard Business Central accounting pages: Chart of Accounts, General Journal, Bank Accounts, Customer/Vendor Ledger Entries, Fixed Assets and VAT Statement.';
    RoleCenter = "SRCN Finance Role Center";
    Enabled = true;
}
