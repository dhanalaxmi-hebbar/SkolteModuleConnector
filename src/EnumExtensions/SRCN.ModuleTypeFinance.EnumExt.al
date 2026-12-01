/// <summary>
/// Adds "Finance" as a module value for the standard BC Finance pages this
/// app gates directly (Chart of Accounts, General Ledger Entries). This is
/// an enum EXTENSION rather than a value on the base "SRCN Module Type" enum
/// itself, consistent with the rule documented there that the base enum
/// stays empty -- even though Finance has no separate module app of its own,
/// the convention is kept so the base enum never carries values directly.
/// </summary>
enumextension 60901 "SRCN Module Type Finance" extends "SRCN Module Type"
{
    value(60900; Finance)
    {
        Caption = 'Finance';
        Implementation = "SRCN IModule Connector" = "SRCN Finance Module Connector";
    }
}
