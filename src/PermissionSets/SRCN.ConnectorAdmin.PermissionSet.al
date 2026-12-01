/// <summary>
/// Grants access to all the Module Connector admin/setup pages, including
/// Login Setup, Action Login Setup, Login Users, and Login User Access --
/// i.e. the pages that control every other module's login gate. This is the
/// real security boundary for them: BC denies opening a page outright if the
/// user holds no permission set granting it, before any AL trigger (e.g. the
/// OnOpenPage login prompts on Finance/Projects pages) even runs. Assign this
/// only to trusted administrators in Business Central's own Users admin
/// screen (Permission Sets tab) -- that assignment step is a live
/// security/account setting and must be done by an admin in BC itself, not by
/// installing this app. Do not fold these permissions into any business
/// permission set (e.g. "SRCN Finance Access"): anyone who can edit this data
/// can turn off or bypass the login gate for every module, so keep it
/// separate and tightly assigned.
/// </summary>
permissionset 60700 "SRCNConnectorAdmin"
{
    Caption = 'Skolte Connector - Admin';
    Assignable = true;

    Permissions =
        tabledata "SRCN Connector Module Setup" = RIMD,
        tabledata "SRCN Module Page Setup" = RIMD,
        tabledata "SRCN Module Category Setup" = RIMD,
        tabledata "SRCN Login User" = RIMD,
        tabledata "SRCN Login User Access" = RIMD,
        tabledata "SRCN Login Setup" = RIMD,
        tabledata "SRCN Action Login Setup" = RIMD,
        tabledata "SRCN Role Center Registry" = RIMD,
        tabledata "SRCN Login Page Alt Module" = R,
        codeunit "SRCN Connector Engine" = X,
        codeunit "SRCN Extension Installed Check" = X,
        codeunit "SRCN Login Mgmt" = X,
        page "SRCN Module Connector Setup" = X,
        page "SRCN Module Page Setup List" = X,
        page "SRCN Module Category List" = X,
        page "SRCN Login Dialog" = X,
        page "SRCN Set Password Dialog" = X,
        page "SRCN Login Users" = X,
        page "SRCN Login User Access List" = X,
        page "SRCN Login Setup List" = X,
        page "SRCN Action Login Setup List" = X,
        page "SRCN Login PageAlt Module List" = X,
        page "SRCN Role Center Hub" = X,
        page "SRCN Module Cue" = X,
        page "SRCN Admin Role Center" = X,
        page "SRCN Connector Super Admin" = X;
}
