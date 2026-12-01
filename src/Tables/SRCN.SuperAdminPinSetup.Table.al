/// <summary>
/// Tombstone only -- this table is NOT part of the design anymore. The
/// standalone PIN gate for "SRCN Connector Super Admin" was replaced by the
/// shared Login-User credential system (see "Super Admin Access" on
/// "SRCN Login User" and "SRCN Login Mgmt".RequireSuperAdminLogin), and this
/// object's .al file was deleted outright. That failed to publish: BC's
/// Synchronize schema mode refuses to drop an already-published table with
/// live data ("Removing tables is not allowed unless they are temporary or
/// are being moved by migration to another app"), and this base app can't be
/// uninstalled/unpublished to force it either, since other apps in the same
/// tenant (SkolteProjectMgmt, SkolteDistribution5, SkolteSalesPack) depend on
/// it. ObsoleteState = Removed below is the sanctioned way to let schema sync
/// drop this table's data safely during a normal publish, without touching
/// any dependent app. Once a publish with this file succeeds, delete this
/// file for real in the next version -- the table will already be gone from
/// the tenant by then, so that follow-up publish is a plain upgrade with
/// nothing left to reconcile.
/// </summary>
table 60166 "SRCN Super Admin Pin Setup"
{
    Caption = 'Super Admin PIN Setup';
    DataClassification = CustomerContent;
    ObsoleteState = Removed;
    ObsoleteReason = 'Replaced by "Super Admin Access" field on "SRCN Login User" -- see "SRCN Login Mgmt".RequireSuperAdminLogin.';

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
            DataClassification = CustomerContent;
        }
        field(10; "Pin Hash"; Text[250])
        {
            Caption = 'Pin Hash';
            DataClassification = CustomerContent;
        }
        field(20; "Failed Attempts"; Integer)
        {
            Caption = 'Failed Attempts';
            DataClassification = CustomerContent;
        }
        field(30; "Locked Until"; DateTime)
        {
            Caption = 'Locked Until';
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }
}
