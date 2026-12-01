enum 60100 "SRCN Module Type" implements "SRCN IModule Connector"
{
    Caption = 'Module Type';
    Extensible = true;

    // Ships empty by design -- each module app adds exactly one value via its
    // own enum extension, naming the codeunit that implements
    // "SRCN IModule Connector" for that value. This app must never add module
    // values itself; doing so would reintroduce the dependency this framework
    // is designed to avoid.
}
