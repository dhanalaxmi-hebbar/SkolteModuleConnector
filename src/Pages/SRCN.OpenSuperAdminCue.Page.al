/// <summary>
/// Clickable "Module Connector Super Admin" tile for the main
/// "SRCN Admin Role Center". A Role Center page itself cannot have triggers
/// at all (AL0378: "A page of type Role Center cannot have triggers. Remove
/// all trigger implementations from this page."), so the main hub can't run
/// "SRCN Login Mgmt".IsConnectorAdmin in an OnInit to decide whether to show
/// this, nor can it have an OnAction on its own action list. A CardPart is a
/// normal page and supports both, so the admin check and the Profile-switch
/// click both live here instead -- mirrors "SRCN Finance Back To Hub Cue".
/// This Visible check is only a UI convenience, same as everywhere else in
/// this app: "SRCN Connector Super Admin" itself still checks admin status
/// again on open (see "SRCN Super Admin Login Gate") and bounces anyone who
/// gets there without it, and every underlying page is denied outright by
/// the "SRCNConnectorAdmin" permission set regardless of this tile.
/// </summary>
page 60273 "SRCN Open Super Admin Cue"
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
            cuegroup(SuperAdminGroup)
            {
                Caption = '';

                actions
                {
                    action(OpenSuperAdmin)
                    {
                        ApplicationArea = All;
                        Caption = 'Module Connector Super Admin';
                        Image = TileInfo;
                        Visible = IsConnectorAdmin;
                        ToolTip = 'Switch to the dedicated admin hub: Login Users, Login Setup, Login User Access, and Module Setup.';

                        trigger OnAction()
                        var
                            ConnectorEngine: Codeunit "SRCN Connector Engine";
                            ModuleInfo: ModuleInfo;
                        begin
                            NavApp.GetCurrentModuleInfo(ModuleInfo);
                            if not ConnectorEngine.SwitchUserProfile('SRCN Connector Super Admin', ModuleInfo.Id()) then
                                Page.Run(Page::"SRCN Connector Super Admin");
                        end;
                    }
                }
            }
        }
    }

    trigger OnOpenPage()
    var
        LoginMgmt: Codeunit "SRCN Login Mgmt";
    begin
        IsConnectorAdmin := LoginMgmt.IsConnectorAdmin();
        if not Rec.FindFirst() then begin
            Rec.Init();
            Rec.Insert();
        end;
    end;

    var
        IsConnectorAdmin: Boolean;
}
