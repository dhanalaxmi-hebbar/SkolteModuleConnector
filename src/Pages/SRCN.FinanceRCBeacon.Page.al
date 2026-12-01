/// <summary>
/// "SRCN Finance Role Center" cannot call "SRCN Connector Engine" directly
/// (AL0378: a page of type Role Center cannot have triggers), so this tiny
/// CardPart is embedded as a tile instead -- its OnOpenPage fires when the
/// Role Center loads, self-registering this role center into "SRCN Role
/// Center Registry" so it appears on the Admin Page suite's hub. Mirrors
/// "SRES Sales RC Beacon" in the Sales Pack.
/// </summary>
page 60269 "SRCN Finance RC Beacon"
{
    PageType = CardPart;
    Caption = 'Access Control';
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            label(AccessControlLabel)
            {
                ApplicationArea = All;
                Caption = 'Secured workspace';
            }
        }
    }

    trigger OnOpenPage()
    var
        ConnectorEngine: Codeunit "SRCN Connector Engine";
        ModuleInfo: ModuleInfo;
    begin
        NavApp.GetCurrentModuleInfo(ModuleInfo);
        ConnectorEngine.RegisterRoleCenter(Enum::"SRCN Module Type"::Finance, Page::"SRCN Finance Role Center", 'Finance', 'SRCN_FINANCE', ModuleInfo.Id());
    end;
}
