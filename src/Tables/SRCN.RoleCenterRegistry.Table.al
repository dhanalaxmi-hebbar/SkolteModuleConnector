/// <summary>
/// One row per suite role center that wants to appear as a tile on "SRCN
/// Role Center Hub". A role center page can't run its own registration
/// (Role Center pages can't have triggers at all -- AL0378), so each module
/// app registers itself indirectly: an embedded CardPart on the role center
/// calls "SRCN Connector Engine".RegisterRoleCenter the first time the role
/// center opens. Insert-if-missing, so it never overwrites an admin's
/// choices once a row exists.
///
/// "Profile ID"/"Profile App ID" are optional and blank by default -- only
/// populated when the registering app also owns a `profile` object for this
/// role center and chooses to pass it in. When present, "SRCN Module Cue"
/// uses them to perform a real Profile switch (via Codeunit "User Settings",
/// System Application) instead of just opening the page in an overlay.
/// </summary>
table 60162 "SRCN Role Center Registry"
{
    Caption = 'Role Center Registry';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Page ID"; Integer)
        {
            Caption = 'Page ID';
            DataClassification = CustomerContent;
        }
        field(10; "Caption"; Text[100])
        {
            Caption = 'Caption';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(20; "Module"; Enum "SRCN Module Type")
        {
            Caption = 'Module';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(30; "Profile ID"; Code[30])
        {
            Caption = 'Profile ID';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(31; "Profile App ID"; Guid)
        {
            Caption = 'Profile App ID';
            DataClassification = CustomerContent;
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Page ID")
        {
            Clustered = true;
        }
    }
}
