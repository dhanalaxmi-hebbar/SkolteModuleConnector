/// <summary>
/// The only place enable/disable logic runs. Reads and writes the
/// "SRCN Connector Module Setup" table, resolves the right module
/// implementation through the "SRCN Module Type" enum's Implementation
/// mapping, and raises the integration events in "SRCN Connector Triggers".
/// </summary>
codeunit 60202 "SRCN Connector Engine"
{
    procedure EnableModule(Module: Enum "SRCN Module Type")
    var
        Setup: Record "SRCN Connector Module Setup";
        ModuleConnector: Interface "SRCN IModule Connector";
        Triggers: Codeunit "SRCN Connector Triggers";
        InstalledCheck: Codeunit "SRCN Extension Installed Check";
        IsHandled: Boolean;
    begin
        GetOrCreateSetup(Module, Setup);
        ModuleConnector := Module;

        Setup."Extension Installed" := InstalledCheck.IsExtensionInstalled(ModuleConnector.GetModuleAppId());
        if not Setup."Extension Installed" then begin
            Setup.Modify();
            Error('Module %1 cannot be enabled: its extension is not installed for this environment.', Module);
        end;

        if not ModuleConnector.IsAvailable() then
            Error('Module %1 cannot be enabled: it is not yet available (check licensing/setup).', Module);

        IsHandled := false;
        Triggers.OnBeforeConnectModule(Module, IsHandled);
        if not IsHandled then
            if not ModuleConnector.Connect() then
                Error('Module %1 could not be connected.', Module);

        Setup.Enabled := true;
        Setup.Status := ModuleConnector.GetStatus();
        Setup."Connected On" := CurrentDateTime();
        Setup."Connected By" := CopyStr(UserId(), 1, MaxStrLen(Setup."Connected By"));
        Setup.Modify();

        Triggers.OnAfterConnectModule(Module);
        Triggers.OnAnyModuleConnected(Module);
    end;

    procedure DisableModule(Module: Enum "SRCN Module Type")
    var
        Setup: Record "SRCN Connector Module Setup";
        ModuleConnector: Interface "SRCN IModule Connector";
        Triggers: Codeunit "SRCN Connector Triggers";
        IsHandled: Boolean;
    begin
        GetOrCreateSetup(Module, Setup);
        ModuleConnector := Module;

        IsHandled := false;
        Triggers.OnBeforeDisconnectModule(Module, IsHandled);
        if not IsHandled then
            if not ModuleConnector.Disconnect() then
                Error('Module %1 could not be disconnected.', Module);

        Setup.Enabled := false;
        Setup.Status := ModuleConnector.GetStatus();
        Setup.Modify();

        Triggers.OnAfterDisconnectModule(Module);
    end;

    /// <summary>
    /// Re-checks one module's installation status and re-reads its live
    /// status text, without changing its Enabled switch.
    /// </summary>
    procedure RefreshStatus(Module: Enum "SRCN Module Type")
    var
        Setup: Record "SRCN Connector Module Setup";
        ModuleConnector: Interface "SRCN IModule Connector";
        InstalledCheck: Codeunit "SRCN Extension Installed Check";
    begin
        GetOrCreateSetup(Module, Setup);
        ModuleConnector := Module;

        Setup."Extension Installed" := InstalledCheck.IsExtensionInstalled(ModuleConnector.GetModuleAppId());
        if Setup."Extension Installed" then
            Setup.Status := ModuleConnector.GetStatus()
        else begin
            Setup.Status := 'Not installed';
            Setup.Enabled := false;
        end;
        Setup.Modify();
    end;

    /// <summary>
    /// Ensures every module value currently registered in this environment's
    /// "SRCN Module Type" enum has a setup row, then refreshes all of them.
    /// </summary>
    procedure RefreshAllStatus()
    var
        Ordinal: Integer;
    begin
        foreach Ordinal in Enum::"SRCN Module Type".Ordinals() do
            RefreshStatus(Enum::"SRCN Module Type".FromInteger(Ordinal));
    end;

    /// <summary>
    /// The one call module apps use to gate their own pages. Fail-open by
    /// design: if no setup row exists yet for this module (e.g. the admin has
    /// never opened the Module Connector page), it is treated as enabled, so
    /// existing installations are never broken by simply adding this check.
    /// Enforcement only begins once an admin explicitly disables the module
    /// from the Module Connector Setup page.
    /// </summary>
    procedure IsModuleEnabled(Module: Enum "SRCN Module Type"): Boolean
    var
        Setup: Record "SRCN Connector Module Setup";
    begin
        if not Setup.Get(Module) then
            exit(true);
        exit(Setup.Enabled);
    end;

    /// <summary>
    /// The call module apps use to gate an individual page. Combines two
    /// levels of control:
    ///  1. Module-level master switch (IsModuleEnabled) -- if the module
    ///     itself is disabled, this always blocks, regardless of anything
    ///     set at the page level.
    ///  2. Page-level switch ("SRCN Module Page Setup") -- only consulted
    ///     while the module is enabled. Self-registers a row (Enabled =
    ///     true) the first time a given page is checked, so the admin's
    ///     "Pages" list fills in on its own without manual setup.
    /// Raises an error (blocking the page) if either level says no.
    /// </summary>
    procedure CheckPageAccess(Module: Enum "SRCN Module Type"; PageId: Integer; PageCaption: Text[250])
    var
        PageSetup: Record "SRCN Module Page Setup";
    begin
        if not IsModuleEnabled(Module) then
            Error('The %1 module has been disabled for this company. Ask your Business Central administrator to re-enable it on the Admin Page.', Module);

        RegisterPage(Module, PageId, PageCaption);

        PageSetup.Get(Module, PageId);
        if not PageSetup.Enabled then
            Error('The %1 page has been disabled for this company. Ask your Business Central administrator to re-enable it on the Admin Page''s Pages list.', PageSetup."Page Caption");
    end;

    /// <summary>
    /// Insert-if-missing registration of a single page, defaulting to
    /// Enabled = true. Used internally by CheckPageAccess the first time a
    /// page is opened, and also callable directly by a module app that wants
    /// to pre-seed its full page list upfront (e.g. a "Register All Pages"
    /// action) instead of waiting for each page to be opened at least once.
    /// Safe to call repeatedly -- does nothing if the row already exists, so
    /// it never overwrites an admin's existing Enabled choice.
    /// </summary>
    procedure RegisterPage(Module: Enum "SRCN Module Type"; PageId: Integer; PageCaption: Text[250])
    var
        PageSetup: Record "SRCN Module Page Setup";
    begin
        if PageSetup.Get(Module, PageId) then
            exit;

        PageSetup.Init();
        PageSetup.Module := Module;
        PageSetup."Page ID" := PageId;
        PageSetup."Page Caption" := PageCaption;
        PageSetup.Enabled := true;
        PageSetup.Insert();
    end;

    /// <summary>
    /// The call module apps use to find out whether a named category is
    /// turned on for a module. This is the middle tier of the three-level
    /// hierarchy: Module always overrides Category, which always overrides
    /// Page. Fail-open by design, same as IsModuleEnabled: a blank Category
    /// (i.e. the page isn't tagged with one) or a category with no setup row
    /// yet is treated as enabled, so untagged pages are never affected by
    /// this tier at all.
    /// </summary>
    procedure IsCategoryEnabled(Module: Enum "SRCN Module Type"; Category: Text[100]): Boolean
    var
        CategorySetup: Record "SRCN Module Category Setup";
    begin
        if Category = '' then
            exit(true);
        if not CategorySetup.Get(Module, Category) then
            exit(true);
        exit(CategorySetup.Enabled);
    end;

    /// <summary>
    /// Insert-if-missing registration of a single category, defaulting to
    /// Enabled = true. Used internally by CheckPageAccessInCategory the first
    /// time a page tagged with that category is opened. Does nothing for a
    /// blank Category, and does nothing if the row already exists, so it
    /// never overwrites an admin's existing Enabled choice.
    /// </summary>
    procedure RegisterCategory(Module: Enum "SRCN Module Type"; Category: Text[100])
    var
        CategorySetup: Record "SRCN Module Category Setup";
    begin
        if Category = '' then
            exit;
        if CategorySetup.Get(Module, Category) then
            exit;

        CategorySetup.Init();
        CategorySetup.Module := Module;
        CategorySetup.Category := Category;
        CategorySetup.Enabled := true;
        CategorySetup.Insert();
    end;

    /// <summary>
    /// Same insert-if-missing registration as RegisterPage, but also stamps
    /// the page's optional Category tag the first time the row is created.
    /// Safe to call repeatedly -- does nothing if the row already exists, so
    /// it never overwrites an admin's existing Enabled choice or Category.
    /// Deliberately does NOT also call RegisterCategory -- page registration
    /// and category registration are kept as two independent actions, not
    /// bundled, so a module app's "Register All Pages" button doesn't have
    /// the side effect of also seeding the Categories list (use RegisterCategory
    /// / a dedicated "Register All Categories" action for that instead).
    /// </summary>
    procedure RegisterPageInCategory(Module: Enum "SRCN Module Type"; PageId: Integer; PageCaption: Text[250]; Category: Text[100])
    var
        PageSetup: Record "SRCN Module Page Setup";
    begin
        if PageSetup.Get(Module, PageId) then
            exit;

        PageSetup.Init();
        PageSetup.Module := Module;
        PageSetup."Page ID" := PageId;
        PageSetup."Page Caption" := PageCaption;
        PageSetup.Category := Category;
        PageSetup.Enabled := true;
        PageSetup.Insert();
    end;

    /// <summary>
    /// The three-tier counterpart to CheckPageAccess, for module apps that
    /// want to group a page under a named category. Combines three levels of
    /// control, each one gating the next:
    ///  1. Module-level master switch (IsModuleEnabled) -- if the module
    ///     itself is disabled, this always blocks, regardless of anything
    ///     set at the category or page level.
    ///  2. Category-level switch ("SRCN Module Category Setup") -- only
    ///     consulted while the module is enabled, and only when Category is
    ///     not blank. Self-registers a row (Enabled = true) the first time a
    ///     page in that category is checked. A disabled category always
    ///     overrides the individual page's own Enabled switch.
    ///  3. Page-level switch ("SRCN Module Page Setup") -- only consulted
    ///     while both the module and the category (if any) are enabled.
    ///     Self-registers a row (Enabled = true, tagged with Category) the
    ///     first time this page is checked.
    /// A blank Category skips tier 2 entirely, behaving exactly like
    /// CheckPageAccess. Raises an error (blocking the page) if any level
    /// says no.
    /// </summary>
    procedure CheckPageAccessInCategory(Module: Enum "SRCN Module Type"; PageId: Integer; PageCaption: Text[250]; Category: Text[100])
    var
        PageSetup: Record "SRCN Module Page Setup";
    begin
        if not IsModuleEnabled(Module) then
            Error('The %1 module has been disabled for this company. Ask your Business Central administrator to re-enable it on the Admin Page.', Module);

        RegisterCategory(Module, Category);
        if not IsCategoryEnabled(Module, Category) then
            Error('The %1 category has been disabled for this company. Ask your Business Central administrator to re-enable it on the Admin Page''s Categories list.', Category);

        RegisterPageInCategory(Module, PageId, PageCaption, Category);

        PageSetup.Get(Module, PageId);
        if not PageSetup.Enabled then
            Error('The %1 page has been disabled for this company. Ask your Business Central administrator to re-enable it on the Admin Page''s Pages list.', PageSetup."Page Caption");
    end;

    /// <summary>
    /// Insert-if-missing registration of a role center so it appears as a
    /// tile on "SRCN Role Center Hub". A Role Center page can't call this
    /// itself (Role Center pages can't have triggers -- AL0378), so each
    /// module app embeds a small CardPart on its role center whose own
    /// OnOpenPage calls this. Safe to call every time the role center opens
    /// -- does nothing once the row exists. This overload leaves "Profile
    /// ID"/"Profile App ID" blank -- use the other overload for role centers
    /// that also want "SRCN Module Cue" to perform a real Profile switch.
    /// </summary>
    procedure RegisterRoleCenter(Module: Enum "SRCN Module Type"; PageId: Integer; RoleCenterCaption: Text[100])
    var
        BlankProfileAppId: Guid;
    begin
        RegisterRoleCenter(Module, PageId, RoleCenterCaption, '', BlankProfileAppId);
    end;

    /// <summary>
    /// Same insert-if-missing registration as the other overload, but also
    /// stamps the `profile` object this role center belongs to (ProfileId =
    /// the text after `profile "..."`, ProfileAppId = the registering app's
    /// own App ID). Only the app that owns a given role center can supply
    /// these -- Module Connector never references a `profile` object by name
    /// itself, since it can't take a compile-time dependency on module apps.
    /// Get ProfileAppId via `NavApp.GetCurrentModuleInfo(ModuleInfo)` in the
    /// caller's own code (ModuleInfo.Id()) -- not in here, since this
    /// procedure runs as Module Connector's own code and would otherwise
    /// report Module Connector's App ID instead of the caller's.
    ///
    /// Self-heals existing rows: if a row for this Page ID already exists
    /// (e.g. registered before this app started passing a Profile) and its
    /// "Profile ID" is still blank while a non-blank one is supplied now, it
    /// backfills it on the spot. This is not an admin-editable choice like
    /// Enabled switches elsewhere in this codeunit, so there is nothing to
    /// protect by leaving it alone -- and without this, an environment that
    /// registered a role center before this field existed would need its
    /// registry row deleted by hand before the Profile switch would ever
    /// kick in, which is an easy step to miss.
    /// </summary>
    procedure RegisterRoleCenter(Module: Enum "SRCN Module Type"; PageId: Integer; RoleCenterCaption: Text[100]; ProfileId: Code[30]; ProfileAppId: Guid)
    var
        Registry: Record "SRCN Role Center Registry";
    begin
        if Registry.Get(PageId) then begin
            if (Registry."Profile ID" = '') and (ProfileId <> '') then begin
                Registry."Profile ID" := ProfileId;
                Registry."Profile App ID" := ProfileAppId;
                Registry.Modify();
            end;
            exit;
        end;

        Registry.Init();
        Registry."Page ID" := PageId;
        Registry.Caption := RoleCenterCaption;
        Registry.Module := Module;
        Registry."Profile ID" := ProfileId;
        Registry."Profile App ID" := ProfileAppId;
        Registry.Insert();
    end;

    /// <summary>
    /// Performs a real Profile switch for the signed-in user -- not just a
    /// Page.Run -- so the target role center becomes the full navigation
    /// shell (left-nav etc.), not an overlay on top of whatever shell
    /// currently belongs to the user's *assigned* Profile. The shell is tied
    /// to the "User Settings" record for the signed-in user, so that record
    /// has to be updated instead of just opening a page.
    ///
    /// Uses only Codeunit/Record "User Settings" and Record "All Profile",
    /// both owned by Microsoft's System Application -- a platform app every
    /// AL extension can see, not a sibling suite app, so referencing it here
    /// does not create the reverse dependency this app otherwise avoids.
    ///
    /// This changes the user's *default* Role Center going forward (exactly
    /// like them picking a different Role under Settings > My Settings), not
    /// just a one-off view. Reversible at any time, either by reverting this
    /// code or by the user picking a different Role under My Settings
    /// themselves.
    ///
    /// Shared by "SRCN Module Cue" (switching into a module's role center)
    /// and SwitchToAdminHub below (switching back out of one) so both go
    /// through the exact same logic. Returns false if ProfileId/ProfileAppId
    /// no longer resolve to a real profile (e.g. the owning app was
    /// uninstalled after registering) -- callers should fall back to a plain
    /// Page.Run in that case instead of failing outright.
    /// </summary>
    procedure SwitchUserProfile(ProfileId: Code[30]; ProfileAppId: Guid): Boolean
    var
        AllProfile: Record "All Profile";
        OldUserSettings: Record "User Settings";
        NewUserSettings: Record "User Settings";
        UserSettings: Codeunit "User Settings";
    begin
        if not AllProfile.Get(AllProfile.Scope::Tenant, ProfileAppId, ProfileId) then
            exit(false);

        UserSettings.GetUserSettings(UserSecurityId(), OldUserSettings);
        NewUserSettings := OldUserSettings;
        NewUserSettings."Profile ID" := AllProfile."Profile ID";
        NewUserSettings."App ID" := AllProfile."App ID";
        NewUserSettings.Scope := NewUserSettings.Scope::Tenant;
        UserSettings.UpdateUserSettings(NewUserSettings);
        exit(true);
    end;

    /// <summary>
    /// The "Back to Hub"/logout counterpart to switching into a module: a
    /// real Profile switch back to "SRCN Admin Role Center". Unlike module
    /// role centers, this app owns both the page and the `profile` object
    /// for it, so it can resolve its own App ID directly via
    /// NavApp.GetCurrentModuleInfo instead of needing it passed in. Any
    /// module app's role center can call this (they all already depend on
    /// Module Connector) to give the user a one-click way back to the Admin
    /// Role Center as a real shell swap, not an overlay. Falls back to a
    /// plain Page.Run if the profile can't be resolved for some reason.
    /// </summary>
    procedure SwitchToAdminHub()
    var
        LoginMgmt: Codeunit "SRCN Login Mgmt";
        ModuleInfo: ModuleInfo;
    begin
        LoginMgmt.Logout();
        NavApp.GetCurrentModuleInfo(ModuleInfo);
        if not SwitchUserProfile('SRCN Admin Role Center', ModuleInfo.Id()) then
            Page.Run(Page::"SRCN Admin Role Center");
    end;

    /// <summary>
    /// Opts a module into the fail-closed module-access rule otherwise
    /// hardcoded for Finance in "SRCN Login Mgmt".HasModuleAccess: once set,
    /// a login user with zero "SRCN Login User Access" rows is denied this
    /// module instead of the framework's default "no rows = access to
    /// everything". Intended to be called once from a module app's own
    /// install codeunit (e.g. "SREN Install" for Construction) -- safe to
    /// call repeatedly, same insert-if-missing/self-healing convention as
    /// every other setup row here. Module Connector never calls this itself
    /// for anything other than Finance (handled separately, as a compile-time
    /// literal since Finance lives inside this app) -- this exists purely so
    /// a dependent module app can ask for the same behavior without Module
    /// Connector needing to reference that module's enum value at compile
    /// time.
    /// </summary>
    procedure SetModuleRequiresExplicitAccess(Module: Enum "SRCN Module Type"; RequireExplicitAccess: Boolean)
    var
        Setup: Record "SRCN Connector Module Setup";
    begin
        GetOrCreateSetup(Module, Setup);
        Setup."Require Explicit Access" := RequireExplicitAccess;
        Setup.Modify();
    end;

    /// <summary>
    /// True if Module has opted into fail-closed access via
    /// SetModuleRequiresExplicitAccess. Fail-open if no setup row exists yet,
    /// same convention as IsModuleEnabled. Consulted by "SRCN Login Mgmt".
    /// HasModuleAccess alongside (not instead of) the Finance-specific
    /// hardcoded check -- this flag is for every OTHER module that wants the
    /// same treatment, not a replacement for Finance's existing rule.
    /// </summary>
    procedure ModuleRequiresExplicitAccess(Module: Enum "SRCN Module Type"): Boolean
    var
        Setup: Record "SRCN Connector Module Setup";
    begin
        if not Setup.Get(Module) then
            exit(false);
        exit(Setup."Require Explicit Access");
    end;

    local procedure GetOrCreateSetup(Module: Enum "SRCN Module Type"; var Setup: Record "SRCN Connector Module Setup")
    begin
        if not Setup.Get(Module) then begin
            Setup.Init();
            Setup.Module := Module;
            Setup.Insert();
        end;
    end;
}
