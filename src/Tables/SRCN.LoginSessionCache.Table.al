/// <summary>
/// Remembers which "SRCN Login User" the currently signed-in BC user last
/// authenticated as through "SRCN Login Mgmt", keyed by their real BC User ID
/// (UserId()) rather than a browser tab/client session. Business Central
/// treats each browser tab as its own session, so an in-memory
/// (SingleInstance codeunit) cache doesn't carry a login across tabs opened
/// by the same person -- this table does, since the lookup key is the
/// person's actual signed-in identity, not a session. Cleared explicitly by
/// "SRCN Login Mgmt".Logout (see "SRCN Connector Engine".SwitchToAdminHub).
/// </summary>
table 60164 "SRCN Login Session Cache"
{
    Caption = 'Login Session Cache';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "BC User ID"; Code[50])
        {
            Caption = 'BC User ID';
            DataClassification = SystemMetadata;
        }
        field(10; "Login User ID"; Code[50])
        {
            Caption = 'Login User ID';
            DataClassification = SystemMetadata;
            TableRelation = "SRCN Login User"."User ID";
        }
    }

    keys
    {
        key(PK; "BC User ID")
        {
            Clustered = true;
        }
    }
}
