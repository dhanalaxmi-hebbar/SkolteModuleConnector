/// <summary>
/// Same fix as "SRCN Admin Recovery Upg", on OnInstallAppPerCompany instead
/// of OnUpgradePerCompany. VS Code's "Publish" to a dev/sandbox environment
/// typically uninstalls and reinstalls the app rather than running a true
/// version upgrade, which fires this trigger instead of OnUpgradePerCompany
/// -- so the Upgrade-only version of this fix never actually ran during
/// iterative dev publishing. Kept alongside it (not instead of it) so a real
/// AppSource-style upgrade in production still gets the same fix.
/// </summary>
codeunit 60216 "SRCN Admin Recovery Install"
{
    Subtype = Install;
    Access = Public;

    trigger OnInstallAppPerCompany()
    var
        LoginUser: Record "SRCN Login User";
    begin
        if LoginUser.Get('Admin') then begin
            LoginUser."Super Admin Access" := true;
            LoginUser.Active := true;
            LoginUser.Modify();
        end;
    end;
}
