/// <summary>
/// Which pages/role centers across the suite actually enforce the login
/// gate. Fail-open and self-registering, same convention as "SRCN Module
/// Page Setup": the first time a gated object calls "SRCN Login
/// Mgmt".RequireLogin, it inserts itself here with Login Required = false,
/// so adding the call never locks anyone out until an admin opts it in.
/// </summary>
table 60161 "SRCN Login Setup"
{
    Caption = 'Login Setup';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Page ID"; Integer)
        {
            Caption = 'Page ID';
            DataClassification = CustomerContent;
        }
        field(10; "Page Caption"; Text[250])
        {
            Caption = 'Page';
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
        key(PK; "Page ID")
        {
            Clustered = true;
        }
    }
}
