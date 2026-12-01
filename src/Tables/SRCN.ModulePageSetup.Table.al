/// <summary>
/// Per-page fine control, one level below the module-wide Enabled switch on
/// "SRCN Connector Module Setup". A row here only matters while its module is
/// enabled; disabling the module itself still blocks every one of its pages
/// regardless of what's set here (see "SRCN Connector Engine".CheckPageAccess).
///
/// Rows are self-registering: the first time a gated page is opened, "SRCN
/// Connector Engine" inserts a row here for it (Enabled = true) if one
/// doesn't exist yet, so the admin never has to seed this table by hand.
/// </summary>
table 60151 "SRCN Module Page Setup"
{
    Caption = 'Module Page Setup';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Module"; Enum "SRCN Module Type")
        {
            Caption = 'Module';
            DataClassification = CustomerContent;
        }
        field(2; "Page ID"; Integer)
        {
            Caption = 'Page ID';
            DataClassification = CustomerContent;
        }
        field(10; "Page Caption"; Text[250])
        {
            Caption = 'Page';
            DataClassification = CustomerContent;
        }
        field(11; Enabled; Boolean)
        {
            Caption = 'Enabled';
            DataClassification = CustomerContent;
            InitValue = true;
        }
        field(12; Category; Text[100])
        {
            Caption = 'Category';
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; "Module", "Page ID")
        {
            Clustered = true;
        }
    }
}
