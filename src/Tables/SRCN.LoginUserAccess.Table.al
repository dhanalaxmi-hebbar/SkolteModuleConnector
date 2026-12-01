/// <summary>
/// Per-module access scoping for "SRCN Login User". A user with ZERO rows
/// here is treated as having access to every module EXCEPT Finance --
/// fail-open for every other module, same convention as "SRCN Login Setup"
/// and "SRCN Module Page Setup", so adding this table never locks out an
/// existing installation's users for those modules until an admin
/// explicitly scopes someone by inserting rows for them. Finance is a
/// hardcoded fail-CLOSED exception: a login user needs an explicit row with
/// Module = Finance before they can open any of the standard BC accounting
/// pages gated to it -- zero rows means no Finance access, not "access to
/// everything". Any other module can opt into the same fail-closed rule via
/// "SRCN Connector Engine".SetModuleRequiresExplicitAccess (e.g. Construction
/// does this from its own install codeunit, since it ships as a separate app
/// and can't be hardcoded here the way Finance is) -- see "SRCN Login
/// Mgmt".HasModuleAccess for how both checks combine. Once a user has at
/// least one row (for any module), they are restricted to exactly the
/// modules listed here (checked by "SRCN Login Mgmt".RequireLoginForModule /
/// ValidateCredentialsForModule).
/// </summary>
table 60163 "SRCN Login User Access"
{
    Caption = 'Login User Access';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "User ID"; Code[50])
        {
            Caption = 'User ID';
            DataClassification = CustomerContent;
            TableRelation = "SRCN Login User"."User ID";
        }
        field(10; "Module"; Enum "SRCN Module Type")
        {
            Caption = 'Module';
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; "User ID", "Module")
        {
            Clustered = true;
        }
    }
}
