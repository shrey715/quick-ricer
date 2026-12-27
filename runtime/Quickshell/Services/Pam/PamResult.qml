import QtQml

QtObject {
    enum Enum { Success, Failed, Error, MaxTries }
    function toString(value) { return ["Success", "Failed", "Error", "MaxTries"][value]; }
}
