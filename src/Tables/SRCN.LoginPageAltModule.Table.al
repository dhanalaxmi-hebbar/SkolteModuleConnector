/// <summary>
/// Data-driven "also accept this module" list for a specific gated page's
/// Module check in "SRCN Login Mgmt" (RequireLoginForModule/
/// RequireLoginForModuleDefaultOn) -- see
/// "SRCN Login Mgmt".RegisterAlternateModuleForPage for why this exists as a
/// table instead of a second Module parameter: a module that ships as a
/// separate app (e.g. Construction) cannot be referenced by name from this
/// app without creating the reverse dependency the whole Module Connector
/// framework is built to avoid. A module app calls
/// RegisterAlternateModuleForPage once (typically from its own install
/// codeunit) to add itself here against whichever standard page(s) it needs
/// its own users to open without a separate access row for the page's
/// "primary" module.
/// </summary>
table 60167 "SRCN Login Page Alt Module"
{
    Caption = 'Login Page Alternate Module';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Page ID"; Integer)
        {
            Caption = 'Page ID';
            DataClassification = CustomerContent;
        }
        field(2; "Module"; Enum "SRCN Module Type")
        {
            Caption = 'Module';
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; "Page ID", "Module")
        {
            Clustered = true;
        }
    }
}
