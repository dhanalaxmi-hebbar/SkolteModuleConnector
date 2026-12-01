/// <summary>
/// Cue tiles for the suite's registered modules, one tile per module. Counts
/// come from "SRCN Role Center Registry" (how many role centers each module
/// has registered there). Matched by the enum value's caption text rather
/// than by enum literal -- this app owns "SRCN Module Type" but ships it
/// empty by design, so it cannot reference specific extension values like
/// Construction/Distribution/Core at compile time without creating a reverse
/// dependency on the apps that add them. Distribution and Core tiles are
/// hidden whenever that module has zero role centers registered in this
/// environment -- i.e. the owning app isn't installed here -- rather than
/// being removed from the page outright, so the tile reappears on its own
/// the moment that module's app is installed, with no further code change
/// needed. CRM is hidden unconditionally (Visible = false) regardless of
/// registration, per explicit request -- its count is still tracked
/// internally (CRMCount/OpenModule('CRM') still work) in case it needs to
/// be shown again later.
/// </summary>
page 60265 "SRCN Module Cue"
{
    Caption = 'Modules';
    PageType = CardPart;
    UsageCategory = None;
    ApplicationArea = All;
    SourceTable = "SRCN Role Center Registry";
    SourceTableTemporary = true;
    RefreshOnActivate = true;

    layout
    {
        area(Content)
        {
            cuegroup(ModulesGroup)
            {
                Caption = 'Modules';
                ShowCaption = true;

                field(ConstructionCountFld; ConstructionCount)
                {
                    ApplicationArea = All;
                    Caption = 'Construction';
                    DrillDown = true;
                    ToolTip = 'Specifies the number of Construction role centers registered on the hub. Click to log in and switch to it.';

                    trigger OnDrillDown()
                    begin
                        OpenModule('Construction');
                    end;
                }
                field(DistributionCountFld; DistributionCount)
                {
                    ApplicationArea = All;
                    Caption = 'Distribution';
                    DrillDown = true;
                    Visible = DistributionVisible;
                    ToolTip = 'Specifies the number of Distribution role centers registered on the hub. Click to log in and switch to it (or pick one on the hub if more than one is registered).';

                    trigger OnDrillDown()
                    begin
                        OpenModule('Distribution');
                    end;
                }
                field(CoreCountFld; CoreCount)
                {
                    ApplicationArea = All;
                    Caption = 'Core';
                    DrillDown = true;
                    Visible = CoreVisible;
                    ToolTip = 'Specifies the number of Core role centers registered on the hub. Click to log in and switch to it (or pick one on the hub if more than one is registered).';

                    trigger OnDrillDown()
                    begin
                        OpenModule('Core');
                    end;
                }
                field(SalesCountFld; SalesCount)
                {
                    ApplicationArea = All;
                    Caption = 'Sales';
                    DrillDown = true;
                    ToolTip = 'Specifies the number of Sales role centers registered on the hub. Click to log in and switch to it (or pick one on the hub if more than one is registered).';

                    trigger OnDrillDown()
                    begin
                        OpenModule('Sales');
                    end;
                }
                field(CRMCountFld; CRMCount)
                {
                    ApplicationArea = All;
                    Caption = 'CRM';
                    DrillDown = true;
                    Visible = false;
                    ToolTip = 'Specifies the number of CRM role centers registered on the hub. Click to log in and switch to it (or pick one on the hub if more than one is registered).';

                    trigger OnDrillDown()
                    begin
                        OpenModule('CRM');
                    end;
                }
                field(FinanceCountFld; FinanceCount)
                {
                    ApplicationArea = All;
                    Caption = 'Finance';
                    DrillDown = true;
                    ToolTip = 'Specifies the number of Finance role centers registered on the hub. Click to log in and switch to it (or pick one on the hub if more than one is registered).';

                    trigger OnDrillDown()
                    begin
                        OpenModule('Finance');
                    end;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        RefreshCounts();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        RefreshCounts();
    end;

    local procedure RefreshCounts()
    var
        Registry: Record "SRCN Role Center Registry";
    begin
        Registry.Reset();
        ConstructionCount := CountByModuleCaption(Registry, 'Construction');
        DistributionCount := CountByModuleCaption(Registry, 'Distribution');
        CoreCount := CountByModuleCaption(Registry, 'Core');
        SalesCount := CountByModuleCaption(Registry, 'Sales');
        CRMCount := CountByModuleCaption(Registry, 'CRM');
        FinanceCount := CountByModuleCaption(Registry, 'Finance');
        DistributionVisible := DistributionCount > 0;
        CoreVisible := CoreCount > 0;
    end;

    local procedure CountByModuleCaption(var Registry: Record "SRCN Role Center Registry"; ModuleCaption: Text): Integer
    var
        Count: Integer;
    begin
        Registry.Reset();
        if Registry.FindSet() then
            repeat
                if Format(Registry.Module) = ModuleCaption then
                    Count += 1;
            until Registry.Next() = 0;
        exit(Count);
    end;

    local procedure OpenModule(ModuleCaption: Text)
    var
        Registry: Record "SRCN Role Center Registry";
        LoginMgmt: Codeunit "SRCN Login Mgmt";
        MatchedPageId: Integer;
        MatchedCaption: Text[100];
        MatchedProfileId: Code[30];
        MatchedProfileAppId: Guid;
        MatchedModule: Enum "SRCN Module Type";
        MatchCount: Integer;
    begin
        Registry.Reset();
        if Registry.FindSet() then
            repeat
                if Format(Registry.Module) = ModuleCaption then begin
                    MatchCount += 1;
                    MatchedPageId := Registry."Page ID";
                    MatchedCaption := Registry.Caption;
                    MatchedProfileId := Registry."Profile ID";
                    MatchedProfileAppId := Registry."Profile App ID";
                    MatchedModule := Registry.Module;
                end;
            until Registry.Next() = 0;

        if MatchCount = 1 then begin
            LoginMgmt.RequireLoginForModule(MatchedPageId, MatchedCaption, MatchedModule);
            if MatchedProfileId <> '' then
                SwitchToProfile(MatchedProfileId, MatchedProfileAppId, MatchedPageId)
            else
                Page.Run(MatchedPageId);
        end else
            Page.Run(Page::"SRCN Role Center Hub");
    end;

    /// <summary>
    /// Thin wrapper around "SRCN Connector Engine".SwitchUserProfile -- see
    /// that procedure for why a real Profile switch is needed instead of a
    /// plain Page.Run. Falls back to the old Page.Run behavior if the
    /// profile can no longer be resolved (e.g. the owning app was
    /// uninstalled after it registered) instead of failing outright.
    /// </summary>
    local procedure SwitchToProfile(ProfileId: Code[30]; ProfileAppId: Guid; FallbackPageId: Integer)
    var
        ConnectorEngine: Codeunit "SRCN Connector Engine";
    begin
        if not ConnectorEngine.SwitchUserProfile(ProfileId, ProfileAppId) then
            Page.Run(FallbackPageId);
    end;

    var
        ConstructionCount: Integer;
        DistributionCount: Integer;
        CoreCount: Integer;
        SalesCount: Integer;
        CRMCount: Integer;
        FinanceCount: Integer;
        DistributionVisible: Boolean;
        CoreVisible: Boolean;
}
