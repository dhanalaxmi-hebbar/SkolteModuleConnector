/// <summary>
/// Shared login-gate engine. Any module app calls RequireLogin from a page's
/// OnOpenPage (or an action's OnAction, for things like Role Center pages
/// that can't have triggers of their own) to demand a valid user ID and
/// password before letting the caller proceed. Fail-open and self-
/// registering, same convention as "SRCN Connector Engine": the first call
/// for a given page/action seeds "SRCN Login Setup" with Login Required =
/// false, so wiring this in never locks out an existing installation until
/// an admin explicitly turns the gate on. RequireLoginForModuleDefaultOn is
/// the one deliberate exception -- it seeds Login Required = true instead,
/// for pages sensitive enough to want restricted-by-default rather than
/// admin opt-in (see its own doc comment).
/// </summary>
codeunit 60210 "SRCN Login Mgmt"
{
    procedure RequireLogin(PageId: Integer; PageCaption: Text[250])
    var
        DummyModule: Enum "SRCN Module Type";
    begin
        RequireLoginInternal(PageId, PageCaption, false, DummyModule, false);
    end;

    /// <summary>
    /// Same as RequireLogin, but also scopes the login check to a specific
    /// module: a "SRCN Login User" with at least one "SRCN Login User
    /// Access" row is only accepted if one of those rows matches Module.
    /// Users with zero access rows are unaffected (fail-open) for every
    /// module except Finance, which is fail-closed -- see "SRCN Login User
    /// Access" for why.
    ///
    /// A page gated this way also implicitly accepts any OTHER module
    /// registered against this same PageId via RegisterAlternateModuleForPage
    /// -- see that procedure's doc comment for why this is data-driven rather
    /// than a second Module parameter here (the base app can't reference a
    /// dependent module's enum value by name).
    /// </summary>
    procedure RequireLoginForModule(PageId: Integer; PageCaption: Text[250]; Module: Enum "SRCN Module Type")
    begin
        RequireLoginInternal(PageId, PageCaption, true, Module, false);
    end;

    /// <summary>
    /// Same as RequireLoginForModule, but the *first* time this page/action
    /// registers itself into "SRCN Login Setup" it seeds Login Required =
    /// true instead of the usual fail-open false -- i.e. restricted by
    /// default rather than admin opt-in. Used for pages that are sensitive
    /// enough (e.g. the standard BC Finance pages) that they shouldn't sit
    /// open until someone remembers to flip the switch. An admin can still
    /// relax it afterwards from the Login Setup list like any other page --
    /// this only changes the seeded starting value, not what's editable.
    /// Does nothing to a row that already exists, same insert-if-missing
    /// rule as every other self-registration in this app.
    /// </summary>
    procedure RequireLoginForModuleDefaultOn(PageId: Integer; PageCaption: Text[250]; Module: Enum "SRCN Module Type")
    begin
        RequireLoginInternal(PageId, PageCaption, true, Module, true);
    end;

    /// <summary>
    /// Lets a module app register itself as an ADDITIONAL acceptable module
    /// for a specific gated page's Module check (RequireLoginForModule/
    /// RequireLoginForModuleDefaultOn), without Module Connector ever
    /// referencing that module's enum value by name -- same reverse-
    /// registration idiom as "SRCN Connector Engine".
    /// SetModuleRequiresExplicitAccess, just keyed by Page ID instead of by
    /// Module. Typically called once from the module app's own install
    /// codeunit, e.g. Construction's "SREN Install" registers itself for
    /// "Job Card"/"Job List"/"Job Ledger Entries"/"Vendor Card"/"Vendor List"
    /// so Construction's own day-to-day users can open those core Finance
    /// master-data pages without holding a separate Finance access row.
    /// Finance's own "never free" rule is untouched for every page that
    /// hasn't had an alternate registered against it -- this only widens the
    /// specific pages a module app explicitly opts into. Idempotent: calling
    /// it again for the same Page ID + Module is a no-op.
    /// </summary>
    procedure RegisterAlternateModuleForPage(PageId: Integer; Module: Enum "SRCN Module Type")
    var
        AltModule: Record "SRCN Login Page Alt Module";
    begin
        if AltModule.Get(PageId, Module) then
            exit;
        AltModule.Init();
        AltModule."Page ID" := PageId;
        AltModule.Module := Module;
        AltModule.Insert();
    end;

    /// <summary>
    /// Restricted-by-default HARD block for an action that isn't a page --
    /// e.g. posting a document -- and therefore has no Page ID to key off.
    /// Unlike RequireLoginForModuleDefaultOn (which pops the credential
    /// dialog on the spot), this NEVER shows a login prompt: it only checks
    /// whether the signed-in BC user has
    /// already authenticated as a login user with access to Module earlier
    /// in this session (see SessionAlreadySatisfies). If not, it raises a
    /// flat "only &lt;module&gt; users can ..." error and stops right there --
    /// there is no way to log in from this action itself. A user who's
    /// entitled has to authenticate first via one of the module's gated
    /// pages (e.g. open any Finance page, which does show the dialog), then
    /// come back and retry. Intended for actions where popping a login
    /// dialog mid-flow is the wrong UX -- e.g. clicking Post shouldn't look
    /// like an invitation to log in and try again, it should look like a
    /// hard permissions wall.
    ///
    /// Uses "SRCN Action Login Setup" (keyed by a Code instead of an Integer
    /// Page ID, since there's no page to key off) as its self-registering,
    /// restricted-by-default on/off switch -- same insert-if-missing
    /// convention as every other gate in this codeunit. An admin can still
    /// turn this off for a specific ActionCode from that list.
    /// </summary>
    procedure BlockActionWithoutModuleAccessDefaultOn(ActionCode: Code[50]; ActionCaption: Text[250]; Module: Enum "SRCN Module Type")
    var
        ActionLoginSetup: Record "SRCN Action Login Setup";
    begin
        if not ActionLoginSetup.Get(ActionCode) then begin
            ActionLoginSetup.Init();
            ActionLoginSetup."Action Code" := ActionCode;
            ActionLoginSetup."Action Caption" := ActionCaption;
            ActionLoginSetup."Login Required" := true;
            ActionLoginSetup.Insert();
        end;
        if not ActionLoginSetup."Login Required" then
            exit;
        if SessionAlreadySatisfies(true, Module, 0) then
            exit;
        Error('Only %1 users can post a %2.', Module, ActionCaption);
    end;

    local procedure RequireLoginInternal(PageId: Integer; PageCaption: Text[250]; CheckModule: Boolean; Module: Enum "SRCN Module Type"; DefaultLoginRequired: Boolean)
    var
        LoginSetup: Record "SRCN Login Setup";
    begin
        if not LoginSetup.Get(PageId) then begin
            LoginSetup.Init();
            LoginSetup."Page ID" := PageId;
            LoginSetup."Page Caption" := PageCaption;
            LoginSetup."Login Required" := DefaultLoginRequired;
            LoginSetup.Insert();
        end;
        if not LoginSetup."Login Required" then
            exit;
        if SessionAlreadySatisfies(CheckModule, Module, PageId) then
            exit;

        // PromptLoginInternal can show a modal login dialog (Form.RunModal),
        // which BC refuses while a write transaction is open -- "Form.RunModal
        // is not allowed in write transactions." A pending write transaction
        // can come from the LoginSetup.Insert() above (this page's first-ever
        // call) or from an earlier self-registering Insert() by the caller
        // (e.g. "SRCN Connector Engine".CheckPageAccessInCategory registering
        // a new category/page row in the same OnOpenPage trigger, before
        // calling here). Commit before the prompt so neither leaves a pending
        // write transaction behind -- safe here since every caller is a
        // page's OnOpenPage, never mid-posting business logic.
        Commit();
        if not PromptLoginInternal(CheckModule, Module, PageId) then
            Error('You must enter a valid user ID and password to open %1.', PageCaption);
    end;

    /// <summary>
    /// True if a login user already authenticated earlier in this session
    /// (via any gated page) still qualifies for the current request, so the
    /// user isn't re-prompted for credentials on every gated page they open
    /// -- only once per session, until "SRCN Login Mgmt".Logout is called.
    /// PageId additionally accepts any module registered as an alternate for
    /// this specific page via RegisterAlternateModuleForPage -- pass PageId =
    /// 0 (no real page ever has that ID) from a caller with no page context,
    /// which naturally matches no alternate rows and keeps this a plain
    /// single-Module check.
    /// </summary>
    local procedure SessionAlreadySatisfies(CheckModule: Boolean; Module: Enum "SRCN Module Type"; PageId: Integer): Boolean
    var
        LoginUser: Record "SRCN Login User";
        LoginSession: Codeunit "SRCN Login Session";
        AuthenticatedUserId: Code[50];
    begin
        AuthenticatedUserId := LoginSession.GetAuthenticatedUserId();
        if AuthenticatedUserId = '' then
            exit(false);
        if not LoginUser.Get(AuthenticatedUserId) then
            exit(false);
        if not LoginUser.Active then
            exit(false);
        if not CheckModule then
            exit(true);
        if HasModuleAccess(AuthenticatedUserId, Module) then
            exit(true);
        exit(HasAltModuleAccessForPage(AuthenticatedUserId, PageId));
    end;

    /// <summary>
    /// True if the person currently signed into BC has an active "SRCN Login
    /// User" session remembered (see "SRCN Login Session") with access to
    /// Module. Unlike RequireLoginForModule, this never shows a login prompt
    /// and never blocks anything -- it's for pages that stay open to everyone
    /// but want to conditionally change their own behavior (e.g. go
    /// read-only) depending on whether the person has authenticated as that
    /// module. Returns false if nobody has logged in via the gate at all.
    /// </summary>
    procedure IsLoggedInForModule(Module: Enum "SRCN Module Type"): Boolean
    begin
        exit(SessionAlreadySatisfies(true, Module, 0));
    end;

    /// <summary>
    /// Clears the remembered login for this session, so the next gated page
    /// opened prompts for credentials again. Called from
    /// "SRCN Connector Engine".SwitchToAdminHub, which every "Back to
    /// Hub"/"Logout" tile and ribbon action in the suite ultimately runs.
    /// </summary>
    procedure Logout()
    var
        LoginSession: Codeunit "SRCN Login Session";
    begin
        LoginSession.Clear();
    end;

    procedure PromptLogin(): Boolean
    var
        DummyModule: Enum "SRCN Module Type";
    begin
        exit(PromptLoginInternal(false, DummyModule, 0));
    end;

    procedure PromptLoginForModule(Module: Enum "SRCN Module Type"): Boolean
    begin
        exit(PromptLoginInternal(true, Module, 0));
    end;

    local procedure PromptLoginInternal(CheckModule: Boolean; Module: Enum "SRCN Module Type"; PageId: Integer): Boolean
    var
        LoginDialog: Page "SRCN Login Dialog";
        LoginSession: Codeunit "SRCN Login Session";
        Attempts: Integer;
    begin
        // No interactive session to show a dialog on -- e.g. an OData/API
        // caller (Power BI, Excel, an integration) opening a gated page.
        // Business Central rejects a modal page run as a "client callback"
        // over OData with a raw 400 error, so bail out here instead and let
        // the caller (RequireLoginInternal) raise a clean text error.
        if not GuiAllowed then
            exit(false);
        while Attempts < 3 do begin
            Clear(LoginDialog);
            if LoginDialog.RunModal() <> Action::OK then
                exit(false);
            if ValidateCredentialsInternal(LoginDialog.GetUserId(), LoginDialog.GetPassword(), CheckModule, Module, PageId) then begin
                LoginSession.SetAuthenticatedUserId(LoginDialog.GetUserId());
                exit(true);
            end;
            Attempts += 1;
            if Attempts < 3 then
                Message('Invalid user ID or password. Please try again.');
        end;
        exit(false);
    end;

    procedure ValidateCredentials(UserIdValue: Code[50]; Password: Text): Boolean
    var
        DummyModule: Enum "SRCN Module Type";
    begin
        exit(ValidateCredentialsInternal(UserIdValue, Password, false, DummyModule, 0));
    end;

    /// <summary>
    /// Same as ValidateCredentials, but also requires the user to have
    /// module access to Module -- see "SRCN Login User Access" and
    /// RequireLoginForModule.
    /// </summary>
    procedure ValidateCredentialsForModule(UserIdValue: Code[50]; Password: Text; Module: Enum "SRCN Module Type"): Boolean
    begin
        exit(ValidateCredentialsInternal(UserIdValue, Password, true, Module, 0));
    end;

    local procedure ValidateCredentialsInternal(UserIdValue: Code[50]; Password: Text; CheckModule: Boolean; Module: Enum "SRCN Module Type"; PageId: Integer): Boolean
    var
        LoginUser: Record "SRCN Login User";
        CryptographyMgmt: Codeunit "Cryptography Management";
        HashAlgorithmType: Option MD5,SHA1,SHA256,SHA384,SHA512;
    begin
        if not LoginUser.Get(UserIdValue) then
            exit(false);
        if not LoginUser.Active then
            exit(false);
        if LoginUser."Password Hash" = '' then
            exit(false);
        if LoginUser."Password Hash" <> CryptographyMgmt.GenerateHash(Password, HashAlgorithmType::SHA256) then
            exit(false);
        if not CheckModule then
            exit(true);
        if HasModuleAccess(UserIdValue, Module) then
            exit(true);
        exit(HasAltModuleAccessForPage(UserIdValue, PageId));
    end;

    /// <summary>
    /// True if UserIdValue has module access (see HasModuleAccess) to ANY
    /// module registered as an alternate for PageId via
    /// RegisterAlternateModuleForPage. PageId = 0 (used by every caller with
    /// no real page context) matches no rows and always returns false, which
    /// is the correct no-op for those callers.
    /// </summary>
    local procedure HasAltModuleAccessForPage(UserIdValue: Code[50]; PageId: Integer): Boolean
    var
        AltModule: Record "SRCN Login Page Alt Module";
    begin
        if PageId = 0 then
            exit(false);
        AltModule.SetRange("Page ID", PageId);
        if AltModule.FindSet() then
            repeat
                if HasModuleAccess(UserIdValue, AltModule.Module) then
                    exit(true);
            until AltModule.Next() = 0;
        exit(false);
    end;

    /// <summary>
    /// Fail-open by default: a user with no "SRCN Login User Access" rows at
    /// all has access to every module -- EXCEPT Finance (a hardcoded
    /// exception, since Finance lives inside this same app and always needs
    /// an explicit row for Module = Finance), and except any other module
    /// that has separately opted into the same fail-closed rule via
    /// "SRCN Connector Engine".SetModuleRequiresExplicitAccess (e.g.
    /// Construction, from its own install codeunit -- Module Connector
    /// cannot hardcode a module that lives in a separate app without
    /// creating a reverse dependency, so it reads the opt-in flag instead).
    /// Once a user has at least one row (for any module), they are restricted
    /// to exactly the modules listed for them, same as before.
    /// </summary>
    local procedure HasModuleAccess(UserIdValue: Code[50]; Module: Enum "SRCN Module Type"): Boolean
    var
        LoginUserAccess: Record "SRCN Login User Access";
        ConnectorEngine: Codeunit "SRCN Connector Engine";
    begin
        LoginUserAccess.SetRange("User ID", UserIdValue);
        if LoginUserAccess.IsEmpty() then
            exit((Module <> Enum::"SRCN Module Type"::Finance) and not ConnectorEngine.ModuleRequiresExplicitAccess(Module));
        exit(LoginUserAccess.Get(UserIdValue, Module));
    end;

    /// <summary>
    /// Checks real BC permissions (not the separate "SRCN Login User"
    /// pseudo-login layer) for whether the CURRENT signed-in BC user holds
    /// the "SRCNConnectorAdmin" permission set, directly or via SUPER --
    /// i.e. whether they're one of the trusted admins who was actually
    /// assigned it on the Users page (Permission Sets tab) in BC itself, as
    /// every admin permission set's doc comment instructs. Called from two
    /// CardParts embedded in Role Centers rather than from a Role Center
    /// page directly (PageType = RoleCenter pages can't have triggers at
    /// all, AL0378): "SRCN Open Super Admin Cue" uses it to decide whether to
    /// show the tile that switches into "SRCN Connector Super Admin", and
    /// "SRCN Super Admin Login Gate" uses it to actively bounce anyone who
    /// lands on that Role Center without the permission set back to
    /// "SRCN Admin Role Center". Both are UI/UX convenience on top of the
    /// real protection, which is the permission set itself: a user without it
    /// still can't open those pages even if they found another way to them
    /// (e.g. via search), because BC denies the page outright.
    /// Only checks direct user assignment (table "Access Control"), not
    /// indirect assignment through a User Group -- good enough for a small,
    /// explicitly-managed admin list; extend here if this app starts using
    /// User Groups to assign it instead.
    /// </summary>
    procedure IsConnectorAdmin(): Boolean
    var
        AccessControl: Record "Access Control";
    begin
        AccessControl.SetRange("User Security ID", UserSecurityId());
        AccessControl.SetFilter("Role ID", '%1|%2', 'SRCNConnectorAdmin', 'SUPER');
        exit(not AccessControl.IsEmpty());
    end;

    /// <summary>
    /// Second-factor gate for "SRCN Connector Super Admin", layered on top of
    /// (not instead of) the "SRCNConnectorAdmin" permission set -- reuses the
    /// exact same credential store, dialog, and hash/attempts pattern every
    /// other module (Finance, Sales, ...) already gates its own pages with,
    /// so it looks and behaves identically from a user's point of view. The
    /// one deliberate difference from RequireLoginForModule: there is no
    /// SUPER bypass here, same as Finance's own gate has none -- entering
    /// "SRCN Connector Super Admin" always requires a login user with
    /// "Super Admin Access" set, regardless of the signed-in BC user's real
    /// permissions, which also means this can be fully tested with a single
    /// BC account by creating one extra "SRCN Login User" row and ticking
    /// that flag, no second BC user needed.
    ///
    /// Reuses the same "SRCN Login Setup" self-registering table Finance/
    /// Sales/etc already use (keyed by Page ID, fail-open until an admin
    /// turns "Login Required" on from "SRCN Login Setup List" -- already
    /// independently reachable via search, same safety net every other gate
    /// in this app relies on), rather than adding a new "SRCN Module Type"
    /// value: Super Admin isn't a pluggable module app, so it can't use the
    /// module-scoped half of RequireLoginForModule (see "Super Admin Access"
    /// on "SRCN Login User" for why a plain flag stands in for that instead).
    ///
    /// Returns a Boolean rather than raising an Error like
    /// RequireLoginInternal does, because the caller ("SRCN Super Admin
    /// Login Gate") bounces the user back to "SRCN Admin Role Center"
    /// silently on failure instead of showing a hard error -- same UX as its
    /// existing IsConnectorAdmin re-check.
    /// </summary>
    procedure RequireSuperAdminLogin(PageId: Integer; PageCaption: Text[250]): Boolean
    var
        LoginSetup: Record "SRCN Login Setup";
    begin
        if not LoginSetup.Get(PageId) then begin
            LoginSetup.Init();
            LoginSetup."Page ID" := PageId;
            LoginSetup."Page Caption" := PageCaption;
            LoginSetup."Login Required" := false;
            LoginSetup.Insert();
        end;
        if not LoginSetup."Login Required" then
            exit(true);
        if SessionSatisfiesSuperAdminAccess() then
            exit(true);
        exit(PromptSuperAdminLoginInternal());
    end;

    local procedure SessionSatisfiesSuperAdminAccess(): Boolean
    var
        LoginUser: Record "SRCN Login User";
        LoginSession: Codeunit "SRCN Login Session";
        AuthenticatedUserId: Code[50];
    begin
        AuthenticatedUserId := LoginSession.GetAuthenticatedUserId();
        if AuthenticatedUserId = '' then
            exit(false);
        if not LoginUser.Get(AuthenticatedUserId) then
            exit(false);
        if not LoginUser.Active then
            exit(false);
        exit(LoginUser."Super Admin Access");
    end;

    local procedure PromptSuperAdminLoginInternal(): Boolean
    var
        LoginDialog: Page "SRCN Login Dialog";
        LoginSession: Codeunit "SRCN Login Session";
        Attempts: Integer;
    begin
        // Same OData/API guard as PromptLoginInternal -- see its comment.
        if not GuiAllowed then
            exit(false);
        while Attempts < 3 do begin
            Clear(LoginDialog);
            if LoginDialog.RunModal() <> Action::OK then
                exit(false);
            if ValidateSuperAdminCredentialsInternal(LoginDialog.GetUserId(), LoginDialog.GetPassword()) then begin
                LoginSession.SetAuthenticatedUserId(LoginDialog.GetUserId());
                exit(true);
            end;
            Attempts += 1;
            if Attempts < 3 then
                Message('Invalid user ID or password, or this user does not have Super Admin access. Please try again.');
        end;
        exit(false);
    end;

    local procedure ValidateSuperAdminCredentialsInternal(UserIdValue: Code[50]; Password: Text): Boolean
    var
        LoginUser: Record "SRCN Login User";
        CryptographyMgmt: Codeunit "Cryptography Management";
        HashAlgorithmType: Option MD5,SHA1,SHA256,SHA384,SHA512;
    begin
        if not LoginUser.Get(UserIdValue) then
            exit(false);
        if not LoginUser.Active then
            exit(false);
        if LoginUser."Password Hash" = '' then
            exit(false);
        if LoginUser."Password Hash" <> CryptographyMgmt.GenerateHash(Password, HashAlgorithmType::SHA256) then
            exit(false);
        exit(LoginUser."Super Admin Access");
    end;

    /// <summary>
    /// Same second-factor check as RequireSuperAdminLogin, but for a regular
    /// List/Card page rather than a Role Center: raises a hard Error on
    /// failure instead of returning a Boolean for the caller to bounce on --
    /// same convention RequireLoginInternal already uses for every other
    /// module's gated pages (Chart of Accounts, etc.), so this looks and
    /// behaves identically from a user's point of view. Used on all three
    /// Login Administration pages: "SRCN Login User Access List", "SRCN
    /// Login Setup List", and "SRCN Login Users".
    ///
    /// Accepted risk, on explicit request: Login Setup List is the master
    /// on/off switch for every login gate in this app, including this one,
    /// and Login Users is where the "Super Admin Access" flag itself gets
    /// granted. Gating both means that if the Super Admin Access check ever
    /// fails for everyone (lost password, deactivated login user, flag
    /// unticked), there is no SUPER bypass and no BC-UI recovery path left --
    /// not even to turn the gate back off or to re-grant the flag. Recovery
    /// at that point requires a developer to publish a new app version.
    /// </summary>
    procedure RequireSuperAdminLoginOrError(PageId: Integer; PageCaption: Text[250])
    begin
        if not RequireSuperAdminLogin(PageId, PageCaption) then
            Error('You must enter a valid user ID and password with Super Admin access to open %1.', PageCaption);
    end;

    procedure PromptAndSetPassword(UserIdValue: Code[50])
    var
        SetPasswordDialog: Page "SRCN Set Password Dialog";
    begin
        if SetPasswordDialog.RunModal() <> Action::OK then
            exit;
        if SetPasswordDialog.GetNewPassword() = '' then
            Error('Password cannot be blank.');
        if SetPasswordDialog.GetNewPassword() <> SetPasswordDialog.GetConfirmPassword() then
            Error('The passwords entered do not match.');
        SetPassword(UserIdValue, SetPasswordDialog.GetNewPassword());
    end;

    procedure SetPassword(UserIdValue: Code[50]; NewPassword: Text)
    var
        LoginUser: Record "SRCN Login User";
        CryptographyMgmt: Codeunit "Cryptography Management";
        HashAlgorithmType: Option MD5,SHA1,SHA256,SHA384,SHA512;
    begin
        LoginUser.Get(UserIdValue);
        LoginUser."Password Hash" := CopyStr(CryptographyMgmt.GenerateHash(NewPassword, HashAlgorithmType::SHA256), 1, MaxStrLen(LoginUser."Password Hash"));
        LoginUser.Modify();
    end;
}
