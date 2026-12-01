/// <summary>
/// Thin wrapper around "SRCN Login Session Cache" so "SRCN Login Mgmt" never
/// has to deal with the table directly. Backed by a table keyed on the real
/// signed-in BC user (UserId()) rather than an in-memory session, so a login
/// carries over across every browser tab that person has open -- a
/// SingleInstance codeunit would only cover the one tab/session it was set
/// in, since BC treats each browser tab as its own session.
/// </summary>
codeunit 60213 "SRCN Login Session"
{
    procedure GetAuthenticatedUserId(): Code[50]
    var
        SessionCache: Record "SRCN Login Session Cache";
    begin
        if not SessionCache.Get(UserId()) then
            exit('');
        exit(SessionCache."Login User ID");
    end;

    procedure SetAuthenticatedUserId(LoginUserIdValue: Code[50])
    var
        SessionCache: Record "SRCN Login Session Cache";
    begin
        if SessionCache.Get(UserId()) then begin
            SessionCache."Login User ID" := LoginUserIdValue;
            SessionCache.Modify();
        end else begin
            SessionCache.Init();
            SessionCache."BC User ID" := UserId();
            SessionCache."Login User ID" := LoginUserIdValue;
            SessionCache.Insert();
        end;
    end;

    procedure Clear()
    var
        SessionCache: Record "SRCN Login Session Cache";
    begin
        if SessionCache.Get(UserId()) then
            SessionCache.Delete();
    end;
}
