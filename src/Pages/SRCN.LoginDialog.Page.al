page 60260 "SRCN Login Dialog"
{
    PageType = StandardDialog;
    Caption = 'Login Required';
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(UserIdField; UserIdValue)
            {
                ApplicationArea = All;
                Caption = 'User ID';
                ToolTip = 'Specifies the login user ID.';
                NotBlank = true;
            }
            field(PasswordField; PasswordValue)
            {
                ApplicationArea = All;
                Caption = 'Password';
                ToolTip = 'Specifies the password. Use the reveal button to check what you typed.';
                MaskType = Concealed;
                NotBlank = true;
            }
        }
    }

    var
        UserIdValue: Code[50];
        PasswordValue: Text[250];

    procedure GetUserId(): Code[50]
    begin
        exit(UserIdValue);
    end;

    procedure GetPassword(): Text
    begin
        exit(PasswordValue);
    end;
}
