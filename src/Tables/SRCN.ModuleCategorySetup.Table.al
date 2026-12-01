/// <summary>
/// Per-category fine control, between the module-wide Enabled switch on
/// "SRCN Connector Module Setup" and the per-page switch on "SRCN Module
/// Page Setup". A row here only matters while its module is enabled;
/// disabling the module itself still blocks every one of its pages
/// regardless of what's set here or at the page level (see "SRCN Connector
/// Engine".CheckPageAccessInCategory). A category, in turn, always overrides
/// the individual pages tagged with it -- disabling a category here blocks
/// every page tagged with it regardless of that page's own Enabled switch.
///
/// Rows are self-registering: the first time a gated page tagged with a
/// category is opened, "SRCN Connector Engine" inserts a row here for it
/// (Enabled = true) if one doesn't exist yet, so the admin never has to seed
/// this table by hand.
/// </summary>
table 60152 "SRCN Module Category Setup"
{
    Caption = 'Module Category Setup';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Module"; Enum "SRCN Module Type")
        {
            Caption = 'Module';
            DataClassification = CustomerContent;
        }
        field(2; Category; Text[100])
        {
            Caption = 'Category';
            DataClassification = CustomerContent;
        }
        field(10; Enabled; Boolean)
        {
            Caption = 'Enabled';
            DataClassification = CustomerContent;
            InitValue = true;
        }
    }

    keys
    {
        key(PK; "Module", Category)
        {
            Clustered = true;
        }
    }
}
