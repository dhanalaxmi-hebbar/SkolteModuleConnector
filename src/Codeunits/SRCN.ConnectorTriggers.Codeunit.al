/// <summary>
/// Every integration event tied to the Module Connector contract, in one
/// place. Cross-module reactions (e.g. a CRM module wanting to know when
/// Distribution connects) subscribe to these events instead of referencing
/// another module app directly -- so a subscriber compiles and runs whether
/// or not the other module is even installed.
/// </summary>
codeunit 60200 "SRCN Connector Triggers"
{
    [IntegrationEvent(false, false)]
    procedure OnBeforeConnectModule(Module: Enum "SRCN Module Type"; var IsHandled: Boolean)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnAfterConnectModule(Module: Enum "SRCN Module Type")
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnBeforeDisconnectModule(Module: Enum "SRCN Module Type"; var IsHandled: Boolean)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnAfterDisconnectModule(Module: Enum "SRCN Module Type")
    begin
    end;

    /// <summary>
    /// Raised after any module connects, regardless of which one -- for
    /// subscribers that react to "some module became available" without
    /// caring which specific module it was.
    /// </summary>
    [IntegrationEvent(false, false)]
    procedure OnAnyModuleConnected(Module: Enum "SRCN Module Type")
    begin
    end;
}
