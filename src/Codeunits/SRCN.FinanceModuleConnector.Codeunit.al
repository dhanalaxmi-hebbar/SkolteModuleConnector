/// <summary>
/// Implements the Module Connector contract for "Finance" -- not a separate
/// installed app like Construction/Distribution/etc., but the standard BC
/// Finance pages (Chart of Accounts, General Ledger Entries) gated directly
/// by this app. Registering it this way lets Finance reuse the same
/// "SRCN Login User Access" module-scoping as every other module for free:
/// an admin can give non-Finance login users access rows for every module
/// except Finance, while Finance users keep zero rows (fail-open = access to
/// everything). Always available and always "connected" since there is
/// nothing to install or uninstall -- these pages ship with Business Central
/// itself.
/// </summary>
codeunit 60212 "SRCN Finance Module Connector" implements "SRCN IModule Connector"
{
    procedure GetModuleAppId(): Guid
    var
        ModuleInfo: ModuleInfo;
    begin
        NavApp.GetCurrentModuleInfo(ModuleInfo);
        exit(ModuleInfo.Id());
    end;

    procedure IsAvailable(): Boolean
    begin
        exit(true);
    end;

    procedure Connect(): Boolean
    begin
        exit(true);
    end;

    procedure Disconnect(): Boolean
    begin
        exit(true);
    end;

    procedure GetStatus(): Text[250]
    begin
        exit('Connected - built-in');
    end;
}
