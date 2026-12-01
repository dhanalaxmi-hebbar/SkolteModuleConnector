/// <summary>
/// Clickable "Logout" tile for "SRCN Connector Super Admin", matching the
/// same tile every other module Role Center in the suite already has (e.g.
/// "SRCN Finance Back To Hub Cue") -- caption says Logout but this is not a
/// BC session logout, it switches the signed-in user's Profile back to the
/// Module Connector Admin Role Center via "SRCN Connector
/// Engine".SwitchToAdminHub, clearing any remembered module login on the way.
/// A Role Center page itself cannot have triggers (AL0378), including action
/// triggers, but a CardPart is a normal page and can -- so this tile's action
/// calls the engine directly, exactly like every other module's tile.
/// Alongside the existing "Module Connector Admin" action in the Sections
/// area (which points RunObject at the same "SRCN Back To Admin Hub"
/// codeunit), this just gives a second, suite-consistent way back.
/// </summary>
page 60275 "SRCN Super Admin BackToHub Cue"
{
    PageType = CardPart;
    Caption = '';
    UsageCategory = None;
    ApplicationArea = All;
    SourceTable = "SRCN Role Center Registry";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            cuegroup(BackToHubGroup)
            {
                Caption = '';

                actions
                {
                    action(BackToHub)
                    {
                        ApplicationArea = All;
                        Caption = 'Logout';
                        Image = TileInfo;
                        ToolTip = 'Switch back to the Module Connector Admin Role Center.';

                        trigger OnAction()
                        var
                            ConnectorEngine: Codeunit "SRCN Connector Engine";
                        begin
                            ConnectorEngine.SwitchToAdminHub();
                        end;
                    }
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        if not Rec.FindFirst() then begin
            Rec.Init();
            Rec.Insert();
        end;
    end;
}
