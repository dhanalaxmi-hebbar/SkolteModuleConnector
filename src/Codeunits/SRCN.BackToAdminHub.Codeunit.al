/// <summary>
/// Single-purpose codeunit so a "Back to Hub" action on a Role Center page
/// can invoke "SRCN Connector Engine".SwitchToAdminHub via RunObject.
/// PageType = RoleCenter pages cannot have trigger implementations anywhere
/// in the page -- not OnOpenPage, and not even an action's OnAction (AL0378:
/// "A page of type Role Center cannot have triggers. Remove all trigger
/// implementations from this page."). So instead of a trigger, the action
/// points RunObject at this codeunit, whose OnRun does the actual work.
/// </summary>
codeunit 60211 "SRCN Back To Admin Hub"
{
    trigger OnRun()
    var
        ConnectorEngine: Codeunit "SRCN Connector Engine";
    begin
        ConnectorEngine.SwitchToAdminHub();
    end;
}
