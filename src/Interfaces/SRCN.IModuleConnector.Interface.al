/// <summary>
/// The one contract every module must fulfil to be switched on or off through
/// the Module Connector Setup page. The framework never references a specific
/// module's codeunit by name -- it only ever holds a variable typed as this
/// interface, resolved at runtime through the "SRCN Module Type" enum value's
/// Implementation mapping.
/// </summary>
interface "SRCN IModule Connector"
{
    /// <summary>
    /// Returns the App Id of the module app that implements this contract, so
    /// the framework can independently verify the extension is installed on
    /// this environment via NavApp.GetModuleInfo, without needing a separate
    /// hand-maintained module-to-app-id lookup.
    /// </summary>
    procedure GetModuleAppId(): Guid;

    /// <summary>
    /// Whether the module is ready to be connected right now (e.g. licensed,
    /// its own prerequisite setup complete). This is a business-readiness
    /// check owned by the module itself -- separate from whether its
    /// extension is installed, which the framework checks independently.
    /// </summary>
    procedure IsAvailable(): Boolean;

    /// <summary>
    /// Turns the module on for the current company. Must be safe to call
    /// repeatedly (idempotent) since an admin can disable and re-enable a
    /// module any number of times. Returns false to abort the enable with no
    /// state change recorded.
    /// </summary>
    procedure Connect(): Boolean;

    /// <summary>
    /// Turns the module off for the current company without deleting or
    /// altering any of the module's own data. Returns false to abort the
    /// disable with no state change recorded.
    /// </summary>
    procedure Disconnect(): Boolean;

    /// <summary>
    /// A short, human-readable live status line reflecting the module's real
    /// current state (e.g. "Connected - 42 contacts", "Not installed").
    /// </summary>
    procedure GetStatus(): Text[250];
}
