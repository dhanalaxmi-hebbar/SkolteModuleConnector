codeunit 60201 "SRCN Extension Installed Check"
{
    /// <summary>
    /// Confirms a module's underlying extension is actually installed on
    /// this environment, independent of the Module Type enum/interface --
    /// this is what lets the engine block "Enabled" before ever attempting to
    /// resolve the module's contract codeunit.
    /// </summary>
    procedure IsExtensionInstalled(ModuleAppId: Guid): Boolean
    var
        ModuleInfo: ModuleInfo;
    begin
        exit(NavApp.GetModuleInfo(ModuleAppId, ModuleInfo));
    end;
}
