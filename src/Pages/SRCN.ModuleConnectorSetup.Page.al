page 60250 "SRCN Module Connector Setup"
{
    Caption = 'Admin Page';
    PageType = List;
    SourceTable = "SRCN Connector Module Setup";
    UsageCategory = Administration;
    ApplicationArea = All;
    Editable = true;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Module; Rec.Module)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the module.';
                    Editable = false;
                }
                field("Extension Installed"; Rec."Extension Installed")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the module''s extension is installed on this environment. If this is off, Enabled won''t work.';
                    Editable = false;
                }
                field(Enabled; Rec.Enabled)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the module is turned on for this company.';

                    trigger OnValidate()
                    var
                        Engine: Codeunit "SRCN Connector Engine";
                    begin
                        if Rec.Enabled then
                            Engine.EnableModule(Rec.Module)
                        else
                            Engine.DisableModule(Rec.Module);
                        Rec.Get(Rec.Module);
                    end;
                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies a short live status for the module.';
                    Editable = false;
                }
                field("Connected On"; Rec."Connected On")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies when the module was last turned on.';
                    Editable = false;
                }
                field("Connected By"; Rec."Connected By")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies who last turned the module on.';
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Pages)
            {
                Caption = 'Pages';
                ApplicationArea = All;
                Image = AllLines;
                ToolTip = 'View and individually enable/disable this module''s pages. Only takes effect while the module itself is enabled -- disabling the module here still blocks all of its pages regardless of this list.';

                trigger OnAction()
                var
                    PageSetup: Record "SRCN Module Page Setup";
                begin
                    PageSetup.SetRange(Module, Rec.Module);
                    Page.RunModal(Page::"SRCN Module Page Setup List", PageSetup);
                end;
            }
            action(Categories)
            {
                Caption = 'Categories';
                ApplicationArea = All;
                Image = AllLines;
                ToolTip = 'View and individually enable/disable this module''s page categories. Only takes effect while the module itself is enabled -- disabling the module here still blocks everything regardless of this list.';

                trigger OnAction()
                var
                    CategorySetup: Record "SRCN Module Category Setup";
                begin
                    CategorySetup.SetRange(Module, Rec.Module);
                    Page.RunModal(Page::"SRCN Module Category List", CategorySetup);
                end;
            }
            action(RefreshStatus)
            {
                Caption = 'Refresh Status';
                ApplicationArea = All;
                Image = Refresh;
                ToolTip = 'Re-checks every module''s installation status and re-reads its live status text. Does not change any Enabled switches.';

                trigger OnAction()
                var
                    Engine: Codeunit "SRCN Connector Engine";
                begin
                    Engine.RefreshAllStatus();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Engine: Codeunit "SRCN Connector Engine";
    begin
        Engine.RefreshAllStatus();
    end;
}
