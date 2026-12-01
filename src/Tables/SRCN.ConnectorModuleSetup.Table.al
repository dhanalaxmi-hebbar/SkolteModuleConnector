/// <summary>
/// Per-module runtime data for the Connector Engine. "Require Explicit
/// Access" (field 15) is the generic, data-driven counterpart to Finance's
/// hardcoded fail-closed exception in "SRCN Login Mgmt".HasModuleAccess:
/// Finance lives inside this same app, so its fail-closed rule can safely be
/// a compile-time literal here, but a module that ships as a separate app
/// (e.g. Construction) cannot be referenced by name without creating the
/// reverse dependency this framework is built to avoid. Any such module app
/// can instead call "SRCN Connector Engine".SetModuleRequiresExplicitAccess
/// (typically once, from its own install codeunit) to opt itself into the
/// same "zero SRCN Login User Access rows = no access" behavior, without
/// Module Connector ever needing to know that module's enum value exists.
/// Defaults to false (fail-open) like every other field here, so adding this
/// column never changes behavior for a module that doesn't opt in.
/// </summary>
table 60150 "SRCN Connector Module Setup"
{
    Caption = 'Connector Module Setup';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Module"; Enum "SRCN Module Type")
        {
            Caption = 'Module';
            DataClassification = CustomerContent;
        }
        field(10; Enabled; Boolean)
        {
            Caption = 'Enabled';
            DataClassification = CustomerContent;
        }
        field(11; "Extension Installed"; Boolean)
        {
            Caption = 'Extension Installed';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(12; Status; Text[250])
        {
            Caption = 'Status';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(13; "Connected On"; DateTime)
        {
            Caption = 'Connected On';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(14; "Connected By"; Code[50])
        {
            Caption = 'Connected By';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(15; "Require Explicit Access"; Boolean)
        {
            Caption = 'Require Explicit Access';
            DataClassification = CustomerContent;
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Module")
        {
            Clustered = true;
        }
    }
}
