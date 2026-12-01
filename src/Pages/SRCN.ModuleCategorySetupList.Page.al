/// <summary>
/// Independently searchable (UsageCategory = Administration) -- can be opened
/// on its own via search, showing every registered category across every
/// module. Also reused, filtered to one module, by the "Categories"
/// drill-down action on the Module Connector Setup page.
///
/// Lists every category that has registered itself (self-registered the
/// first time a page tagged with it was opened), with its own Enabled
/// switch. Note: this only has effect while that row's module is enabled --
/// disabling a module from the main setup page still blocks all of its
/// pages regardless of what's set here. A disabled category in turn
/// overrides the individual page switches of every page tagged with it on
/// the Module Pages list.
/// </summary>
page 60252 "SRCN Module Category List"
{
    Caption = 'Module Categories';
    PageType = List;
    SourceTable = "SRCN Module Category Setup";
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
                    ToolTip = 'Specifies which module this category belongs to.';
                    Editable = false;
                }
                field(Category; Rec.Category)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the category.';
                    Editable = false;
                }
                field(Enabled; Rec.Enabled)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether this specific category is turned on. Only takes effect while the module itself is enabled, and in turn overrides the individual page switches of every page tagged with this category.';
                }
            }
        }
    }
}
