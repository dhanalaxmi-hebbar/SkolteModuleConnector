/// <summary>
/// Shared credential store for the login gate, used by every module app
/// (Construction, Distribution, CRM, Core, ...) via "SRCN Login Mgmt". Lives
/// here rather than in one module so all apps can gate pages and role
/// centers against the same set of users instead of each keeping its own
/// copy. Not BC's own user/password system -- deliberately separate.
///
/// "Super Admin Access" gates "SRCN Connector Super Admin" the same way
/// "SRCN Login User Access" gates Finance/Sales/Construction/etc, except it's
/// a plain flag on this table rather than a row in that module-access table:
/// Super Admin isn't a pluggable "SRCN Module Type" value (and must never
/// become one -- that enum is reserved for separate module apps, see its own
/// doc comment, and Super Admin lives in this base app itself), so it can't
/// be expressed the same way Finance access is. Defaults to false --
/// fail-closed, same as Finance's own hardcoded exception to the normal
/// fail-open module-access rule -- so an ordinary Finance/Sales login user
/// never gets Super Admin access just by existing; it has to be granted
/// explicitly per login user from "SRCN Login Users". See "SRCN Login
/// Mgmt".RequireSuperAdminLogin.
/// </summary>
table 60160 "SRCN Login User"
{
    Caption = 'Login User';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "User ID"; Code[50])
        {
            Caption = 'User ID';
            DataClassification = CustomerContent;
        }
        field(10; Description; Text[100])
        {
            Caption = 'Description';
            DataClassification = CustomerContent;
        }
        field(20; "Password Hash"; Text[250])
        {
            Caption = 'Password Hash';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(30; Active; Boolean)
        {
            Caption = 'Active';
            DataClassification = CustomerContent;
            InitValue = true;
        }
        field(40; "Super Admin Access"; Boolean)
        {
            Caption = 'Super Admin Access';
            DataClassification = CustomerContent;
        }
        field(50; "E-Mail"; Text[250])
        {
            Caption = 'E-Mail';
            DataClassification = CustomerContent;
            ExtendedDatatype = EMail;
        }
    }

    keys
    {
        key(PK; "User ID")
        {
            Clustered = true;
        }
    }
}
