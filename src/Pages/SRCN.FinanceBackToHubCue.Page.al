/// <summary>
/// Clickable "Logout" tile for the Finance Role Center. Caption says Logout
/// but this is not a session logout in the login-gate sense -- it switches
/// the signed-in user's Profile back to the Module Connector Admin Role
/// Center (and clears any remembered Finance/module login on the way, via
/// "SRCN Connector Engine".SwitchToAdminHub). A Role Center page itself
/// cannot have triggers (AL0378), including action triggers, but a CardPart
/// is a normal page and can -- so this tile's action calls the engine
/// directly. Mirrors "SRES Back To Hub Cue" in the Sales Pack.
/// </summary>
page 60270 "SRCN Finance Back To Hub Cue"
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
