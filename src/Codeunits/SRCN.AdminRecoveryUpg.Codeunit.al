using System.Upgrade;

/// <summary>
/// One-time recovery for the "Admin" login user getting locked out of the
/// Login Administration pages ("SRCN Login Setup List", "SRCN Login Users",
/// "SRCN Login User Access List") because "Super Admin Access" was never set
/// on its "SRCN Login User" record -- see "SRCN Login Mgmt".
/// RequireSuperAdminLoginOrError's own doc comment: once that check fails
/// for everyone, there is no BC-UI recovery path left, only a developer
/// publishing a fix. This just flips that one flag on the existing record;
/// it does not touch the password, which already works.
///
/// Safe to leave in after recovery -- idempotent via the upgrade tag, and a
/// no-op on every company that doesn't have an "Admin" login user at all.
/// </summary>
codeunit 60215 "SRCN Admin Recovery Upg"
{
    Subtype = Upgrade;
    Access = Public;

    var
        UpgradeTag: Label 'Skolte-SRCN-AdminRecovery-20261121b', Locked = true;

    trigger OnUpgradePerCompany()
    var
        LoginUser: Record "SRCN Login User";
        UpgradeTagMgt: Codeunit "Upgrade Tag";
    begin
        if UpgradeTagMgt.HasUpgradeTag(UpgradeTag) then
            exit;
        if LoginUser.Get('Admin') then begin
            LoginUser."Super Admin Access" := true;
            LoginUser.Active := true;
            LoginUser.Modify();
        end;
        UpgradeTagMgt.SetUpgradeTag(UpgradeTag);
    end;
}
