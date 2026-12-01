/// <summary>
/// Which non-page actions across the suite enforce an access gate -- the
/// action-level counterpart to "SRCN Login Setup" (which is keyed by Page
/// ID and can therefore only cover pages). Posting a document isn't a page,
/// it's an event raised mid-way through a base-app codeunit (e.g.
/// "Sales-Post".OnBeforePostSalesDoc), so there is no Page ID to key off --
/// this table is keyed by a short Code identifying the action instead (see
/// "SRCN Posting Login Gate" for the first consumer: blocking posting on
/// Sales Invoice / Purchase Invoice / Purchase Order).
///
/// "Login Required" = true here does NOT mean the action pops a credential
/// dialog -- see "SRCN Login Mgmt".BlockActionWithoutModuleAccessDefaultOn,
/// which is a hard block: it checks whether the user already authenticated
/// via some other gated page earlier in the session and, if not, raises a
/// flat "only X users can ..." error with no way to log in from there. This
/// field is purely the admin on/off switch for whether that check runs at
/// all for a given ActionCode. Self-registering, same convention as "SRCN
/// Login Setup": the first time a gated action is checked, it inserts
/// itself here seeded with Login Required = true (restricted by default,
/// same as the standard BC Finance pages) -- an admin can still relax it
/// afterwards from this list like any other gated object.
/// </summary>
table 60165 "SRCN Action Login Setup"
{
    Caption = 'Action Login Setup';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Action Code"; Code[50])
        {
            Caption = 'Action Code';
            DataClassification = CustomerContent;
        }
        field(10; "Action Caption"; Text[250])
        {
            Caption = 'Action';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(20; "Login Required"; Boolean)
        {
            Caption = 'Login Required';
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; "Action Code")
        {
            Clustered = true;
        }
    }
}
