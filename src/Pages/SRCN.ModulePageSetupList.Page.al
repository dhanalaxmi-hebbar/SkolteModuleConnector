/// <summary>
/// Independently searchable (UsageCategory = Administration) -- can be opened
/// on its own via search, showing every registered page across every module.
/// Also reused, filtered to one module, by the "Pages" drill-down action on
/// the Module Connector Setup page.
///
/// Lists every page that has registered itself (self-registered the first
/// time each page was opened), with its own Enabled switch. Note: this only
/// has effect while that row's module is enabled -- disabling a module from
/// the main setup page still blocks all of its pages regardless of what's
/// set here.
/// </summary>
page 60251 "SRCN Module Page Setup List"
{
    Caption = 'Module Pages';
    PageType = List;
    SourceTable = "SRCN Module Page Setup";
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
                    ToolTip = 'Specifies which module this page belongs to.';
                    Editable = false;
                }
                field("Page Caption"; Rec."Page Caption")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the page.';
                    Editable = false;
                }
                field(Category; Rec.Category)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies which category (if any) this page belongs to. Blank means the page isn''t tagged with a category.';
                    Editable = false;
                }
                field(Enabled; Rec.Enabled)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether this specific page is turned on. Only takes effect while the module itself is enabled.';
                }
            }
        }
    }
}
