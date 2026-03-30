class BaseModel {

  String json2Str(value) {
    if (value is bool) {
      return "";
    } else
      return value;
  }
  int json2Int(value) {
    if (value is bool) {
      return 0;
    } else
      return value;
  }
  double json2Double(value) {
    if (value is bool) {
      return 0.0;
    } else
      return value.toDouble();
  }
  DateTime json2DateTime(value) {
    if (value is bool) {
      return null;
    } else
      return value;
  }
  int json2Many2oneKey(value) {
    if (value is bool) {
      return 0;
    } else
      return value[0];
  }
  String json2Many2oneValue(value) {
    if (value is bool) {
      return "";
    } else
      return value[1];
  }
}
