page 60261 "SRCN Set Password Dialog"
{
    PageType = StandardDialog;
    Caption = 'Set Password';
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(NewPasswordField; NewPasswordValue)
            {
                ApplicationArea = All;
                Caption = 'New Password';
                ToolTip = 'Specifies the new password. Use the reveal button to check what you typed.';
                MaskType = Concealed;
                NotBlank = true;
            }
            field(ConfirmPasswordField; ConfirmPasswordValue)
            {
                ApplicationArea = All;
                Caption = 'Confirm Password';
                ToolTip = 'Specifies the new password again for confirmation. Use the reveal button to check what you typed.';
                MaskType = Concealed;
                NotBlank = true;
            }
        }
    }

    var
        NewPasswordValue: Text[250];
        ConfirmPasswordValue: Text[250];

    procedure GetNewPassword(): Text
    begin
        exit(NewPasswordValue);
    end;

    procedure GetConfirmPassword(): Text
    begin
        exit(ConfirmPasswordValue);
    end;
}
