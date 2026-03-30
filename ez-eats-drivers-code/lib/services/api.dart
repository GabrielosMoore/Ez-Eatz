import 'dart:core';

import 'package:ezeatsdrivers/model/user.dart';
import 'package:ezeatsdrivers/resource/odoo_api.dart';
import 'package:ezeatsdrivers/resource/odoo_user_response.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

/// The service responsible for networking requests
class Api {
  static const db = 'www.ezeatstt.com';
  static const endpoint = "https://$db";
  static Api apiInstance;
  OdooClient client = OdooClient(endpoint);
  OdooUser user;
  User customUser;

  static get instance {
    if (apiInstance == null) {
      apiInstance = Api();
    }
    return apiInstance;
  }

  void clearSession() {
    user = OdooUser();
    customUser = null;
    client.setSessionId("");
  }

  updateFirebaseToken() async {
    final FirebaseMessaging _fcm = FirebaseMessaging();
    String fcmToken = await _fcm.getToken();
    Map map = {"token": fcmToken};
    await client.callController("/pushnotification/user", map);
  }

  Future<bool> authenticate(String login, String password) async {
    await client.connect();
    final AuthenticateCallback auth =
        await client.authenticate(login, password, db);
    if (auth.isSuccess) {
      user = auth.getUser();
      customUser = User.fromOdooUser(user);
      updateFirebaseToken();
    }
    return auth.isSuccess;
  }

  String getSessionId() {
    var sessionId = "";
    sessionId = user.sessionId;
    return sessionId;
  }

  Future<bool> authenticateSession(String sessionId) async {
    client.debugRPC(true);
    bool retval = false;
    client.setSessionId(sessionId);
    var result = await client.getSessionInfo();
    if (!result.hasError()) {
      user = OdooUser().parse(result, sessionId);
      customUser = User.fromOdooUser(user);
      await getUserDetails(customUser);
      retval = true;
    }
    return retval;
  }

  Future<User> getUserProfile() async {
    if (customUser == null) {
      customUser = User.initial();
    }
    return customUser;
  }

  Future<String> getPartnerImage(int partnerId) async {
    String output = "";
    if (user.uid != false) {
      final domain = [
        ["id", "=", partnerId]
      ];
      final fields = ["id", "image_small"];
      final result = await client.searchRead("res.partner", domain, fields,
          limit: 1, offset: 0, order: "");
      if (!result.hasError()) {
        final data = result.getResult();
        final records = data['records'];
        records.forEach((element) => output = element['image_small'] ?? "");
      } else {
        print(result.getError());
      }
    }
    return output;
  }


  Future<String> getDriverStatus() async {
    String state =  "unavaiable";
    if (user.uid != false) {
      final domain = [
        ["id", "=", user.uid]
      ];
      final fields = ["id", "driver_state", "notification_type"];
      final result = await client.searchRead("res.users", domain, fields,
          limit: 1, offset: 0, order: "");
      if (!result.hasError()) {
        final data = result.getResult();
        final records = data['records'];
        records.forEach((element) => state = element.containsKey('driver_state') ? element['driver_state'] : "unavaiable");
      } else {
        print(result.getError());
      }
    }
    return state;
  }


  Future<void> setDriverStatus(status) async {
    if (user.uid != false) {
      Map map = {"status": status};
      client.callController("/driver/state", map).then((val) => {
            //going with then instead of await to not block the app
          });
    }
  }

  updateDriverLocation(double latitude, double longitude) {
    if (user.uid != false){
      Map map = {
        "latitude": latitude,
        "longitude": longitude
      };
      client.callController("/driver/location", map).then((val)=>{
        //going with then instead of await to not block the app
      });
    }
  }

//  Future<Product> getProductsById({int productId}) async {
//    Product output;
//    List<Product> theList = await getProducts(searchDomain: [
//      ['id', '=', productId]
//    ]);
//    if (theList.length > 0) output = theList[0];
//    return output;
//  }
//
//  Future<List<Product>> getProductProductFromIds(
//      {List searchDomain, int limit = 100, int offset = 0, String orderby = ""}) async {
//    final List<Product> output = [];
//    try {
//      if (user != null) {
//        if (user.uid != false) {
//          if (searchDomain == null) {
//            searchDomain = [];
//          }
//          final domain = searchDomain;
//          final fields = [
//            "id",
//            "name",
//            "seller_ids",
//            "description_sale",
//            "image_small",
//            "list_price"
//          ];
//          final result = await client.searchRead(
//              "product.product", domain, fields,
//              limit: limit, offset: offset, order: orderby);
//          if (!result.hasError()) {
//            final data = result.getResult();
//            final records = data['records'];
//            records.forEach((element) => output.add(Product.fromMap(element)));
//          } else {
//            log(result.getError());
//          }
//        }
//      }
//    } on Exception catch (e) {
//      log(e.toString());
//    }
//    return output;
//  }
//
//  Future<List<Product>> getProducts({List searchDomain,
//    int limit = 10,
//    int offset = 0,
//    String orderby = ""}) async {
//    final List<Product> output = [];
//    try {
//      if (user != null) {
//        if (user.uid != false) {
//          if (searchDomain == null) {
//            searchDomain = [];
//          }
//          final domain = searchDomain;
//          final fields = [
//            "id",
//            "name",
//            "seller_ids",
//            "description_sale",
//            "image_small",
//            "image_medium",
//            "image",
//            "categ_id",
//            "list_price"
//          ];
//          final result = await client.searchRead(
//              "product.template", domain, fields,
//              limit: limit, offset: offset, order: orderby);
//          if (!result.hasError()) {
//            final data = result.getResult();
//            final records = data['records'];
//            records.forEach((element) => output.add(Product.fromMap(element)));
//          } else {
//            log(result.getError());
//          }
//        }
//      }
//    } on Exception catch (e) {
//      log(e.toString());
//    }
//    return output;
//  }
//

//
  Future<List<User>> getUserDetails(User fetchedUser) async {
    List<User> output = [];
    if (user.uid != false) {
      final domain = [
        ["id", "=", user.partnerId]
      ];
      final fields = [
        "id",
        "contact_address",
        "mobile",
        "property_payment_term_id",
        "partner_longitude",
        "partner_latitude",
        "street",
        "street2",
        "city"
      ];
      final result = await client.searchRead("res.partner", domain, fields,
          limit: 1, offset: 0, order: "");
      if (!result.hasError()) {
        final data = result.getResult();
        final records = data['records'];
        records.forEach(
                (element) => output.add(fetchedUser.fromUserDetails(element)));
      }
    }
    return output;
  }
//
//  dynamic getExcludeList(param) async {
//    Map map = {
//      "id": param
//    };
//    var res = await client.callController(
//        "/mobile-product/getExcludedList", map);
//    return res;
//  }
//
  dynamic getSaleOrder(orderId) async {
    final domain = [["state", "=", 'sale'], ['id', '=', orderId]
    ];
    final fields = [
      "id", 'order_line','partner_shipping_id', 'partner_shipping_id.street'];
    final result = await client.searchRead(
        "sale.order", domain, fields, limit: 1, offset: 0, order: "");

    if (!result.hasError()) {
      final data = result.getResult();
      data['records'][0]["address"] = (await client.searchRead('res.partner', [["id","=",data['records'][0]['partner_shipping_id'][0]]], ["street","street2","city"]))
          .getResult()['records'][0];
      return data['records'];
    }
    return null;
  }

  dynamic getSaleOrderLineIdDetails(lineIds) async {
    final domain = [["id", "in", lineIds]];
    final fields = ["id", "name", 'product_uom_qty', 'product_id', 'price_total'];
    final result = await client.searchRead(
        "sale.order.line", domain, fields, limit: 50, offset: 0, order: "");

    if (!result.hasError()) {
      final data = result.getResult();

      return data['records'];
    }
    return null;
  }

  acceptDeliveryReq(int deliveryOrderId) async{
    Map map = {
      "id": deliveryOrderId,
    };
    var res = await client.callController(
        "/driver/accept", map);
    return res.getResult();
  }

  getMyRoute() async {
    var res = await client.callController("/driver/route", {});
    return res.getResult();
  }
  confirmDelivery() async{
    var res = await client.callController(
        "/driver/confirmDelivery",{});
    return res.getResult();
  }
  confirmPickup(ids) async{
    Map map = {
      "ids": ids,
    };
    var res = await client.callController(
        "/driver/confirmPickup", map);
    return res.getResult();
  }

  validateDriver() async {
    if (user.uid != false){
      var res = await client.callController("/driver/login", {});
      return res.getResult();
    }
  }

  rejectOrder(int deliveryOrderId) async {
    if (user.uid != false){
      Map map = {
        "sale_order_id":deliveryOrderId
      };
      var res = await client.callController("/driver/reject", map);
      return res.getResult();
    }
  }

//
//
//  getProductProductFromTemplateAndCombination(prodTmplId, selectionIds) async {
//    Map map = {
//      "id": prodTmplId,
//      "template_ids": selectionIds
//    };
//    var res = await client.callController(
//        "/mobile-product/getProdFromTemp", map);
//    return res.getResult() as int;
//  }
//
//  removeFromCart(lineId, prodId) async {
//    return await client.removeFromCart(lineId, prodId);
//  }
//
//  addToCart(prodId, quantity) async {
//    return await client.addToCart(prodId, quantity);
//  }
//

//
  Future<bool> setUserDetails(User usr) async {
    bool output = false;
    if (user.uid != false) {
      final vals = usr.profileToJson();
      final result = await client.write("res.partner", [user.partnerId], vals);
      if (!result.hasError() && result.getResult()) {
        output = true;
      }
    }
    return output;
  }

  Future<dynamic> getDriverPendingOrders() async {
    final domain = [["state", "=", 'sale'], ['user_id', '=', user.uid]
    ];
    final fields = [
      "id", "name", "user_id", 'order_line','partner_shipping_id', 'partner_shipping_id.street'];
    final result = await client.searchRead(
        "sale.order", domain, fields, limit: 1, offset: 0, order: "");

    if (!result.hasError()) {
      final data = result.getResult();
      data['records'][0]["address"] = (await client.searchRead('res.partner', [["id","=",data['records'][0]['partner_shipping_id'][0]]], ["street","street2","city"]))
        .getResult()['records'][0];
    return data['records'];
  }
    return null;
  }
  Future<dynamic> getDriverDeliveredOrders() async {
    final domain = [["state", "=", 'done'], ['user_id', '=', user.uid]
    ];
    final fields = [
      "id", "name", "confirmation_date", 'order_line','partner_shipping_id', 'amount_total', 'deposit_accepted','delivery_price', 'partner_shipping_id.street'];
    final result = await client.searchRead(
        "sale.order", domain, fields, limit: 20, offset: 0, order: "");

    if (!result.hasError()) {
      final data = result.getResult();
      data['records'][0]["address"] = (await client.searchRead('res.partner', [["id","=",data['records'][0]['partner_shipping_id'][0]]], ["street","street2","city"]))
        .getResult()['records'][0];
    return data['records'];
  }
    return null;
  }

  setSaleOrderProof(List<int> orderIds, String img) async {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['deposit_image'] = img;

    final result = await client.write('sale.order', orderIds, data);

    return result != null && !result.hasError();
  }

  getDriverEarnings()  async {
      final domain = [["state", "=", 'done'], ['user_id', '=', user.uid], ['deposit_accepted', '=', true]];
      final fields = [
        "id", "name", "confirmation_date", 'order_line','partner_shipping_id', 'amount_total', 'deposit_accepted','delivery_price', 'partner_shipping_id.street'];
      final result = await client.searchRead(
          "sale.order", domain, fields, limit: 20, offset: 0, order: "");

      if (!result.hasError()) {
        final data = result.getResult();
        data['records'][0]["address"] = (await client.searchRead('res.partner', [["id","=",data['records'][0]['partner_shipping_id'][0]]], ["street","street2","city"]))
            .getResult()['records'][0];
        return data['records'];
      }
      return null;
  }

//
//
//  Future <List<OrderListItem>> getOrderHistory() async {
//    Map map = {};
//    List<OrderListItem> myOrders = [];
//    var res = await client.callController("/mobile-product/getMyOrders", map);
//    var data = res.getResult();
//    print(data);
//    for (var order in data){
//      List<OrderItem> items = [];
//      for(var orderItem in order['data']){
//        items.add(OrderItem(
//            title: orderItem['name'],
//            subtitle:orderItem['vendor'],
//            image:orderItem['image'].toString().replaceAll("\n", ""),
//            Order:orderItem['quantity'].toString()));
//      }
//      myOrders.add(OrderListItem(items, order['in_progress']));
//
//    }
//    return myOrders;
//
//  }
//
//  Future<List<PaymentTerm>> getPaymentChoices() async {
//    final List<PaymentTerm> output = [];
//    final List<int> paymentIds = [];
//    try {
//      if (user.uid != false) {
//        List domain = [
//          ['value', '=', 'balance'],
//          ['option', '=', 'day_after_invoice_date'],
//          ['days', '=', 0]
//        ];
//        List<String> fields = [
//          "id",
//          "payment_id",
//        ];
//        var result = await client.searchRead(
//            "account.payment.term.line", domain, fields,
//            limit: 1000, offset: 0, order: "");
//        if (!result.hasError()) {
//          final data = result.getResult();
//          final records = data['records'];
//          records
//              .forEach((element) => paymentIds.add(element['payment_id'][0]));
//          domain = [
//            ['id', 'in', paymentIds]
//          ];
//          fields = ["id", "name"];
//          result = await client.searchRead(
//              "account.payment.term", domain, fields,
//              limit: 1000, offset: 0, order: "sequence");
//          if (!result.hasError()) {
//            final data = result.getResult();
//            final records = data['records'];
//            records
//                .forEach((element) => output.add(PaymentTerm.fromMap(element)));
//          } else {
//            log(result.getError());
//          }
//        } else {
//          log(result.getError());
//        }
//      }
//    } on Exception catch (e) {
//      log(e.toString());
//    }
//    return output;
//  }
//
//  Future<bool> setUserPaymentChoice(int paymentChoice) async {
//    bool output = false;
//    if (user.uid != false) {
//      final vals = {'property_payment_term_id': paymentChoice};
//      final result = await client.write("res.partner", [user.partnerId], vals);
//      if (!result.hasError() && result.getResult()) {
//        output = true;
//        log("Success");
//      } else {
//        log(result.getError());
//      }
//    }
//    return output;
//  }
//
//  Future<List<Partner>> getPartnersBy({List searchDomain,
//    int limit = 10,
//    int offset = 0,
//    String orderby = "",
//    Map context}) async {
//    List<Partner> output = [];
//    if (user.uid != false) {
//      if (searchDomain == null) {
//        searchDomain = [];
//      }
//      if (context == null) {
//        context = {};
//      }
//      final domain = searchDomain;
//      final fields = [
//        "id",
//        "name",
//        "contact_address",
//        "mobile",
//        "email",
//        "date",
//        "image_small",
//        "image_medium",
//        "image",
//        "rating",
//        "partner_latitude",
//        "partner_longitude"
//      ];
//      final result = await client.searchRead("res.partner", domain, fields,
//          limit: limit, offset: offset, order: orderby, context: context);
//      if (!result.hasError()) {
//        final data = result.getResult();
//        final records = data['records'];
//        records.forEach((element) => output.add(Partner.fromJson(element)));
//      } else {
//        log(result.getError());
//      }
//    }
//    return output;
//  }
//
//  Future<Partner> getPartnerById(int id) async {
//    Partner output;
//    List<Partner> theList = await getPartnersBy(searchDomain: [
//      ['id', '=', id]
//    ]);
//    if (theList.length > 0) output = theList[0];
//    return output;
//  }
//
//  Future<SupplierInfo> getSupplierById(int id) async {
//    SupplierInfo output;
//    List<SupplierInfo> theList = await getSuppliersInfoBy(searchDomain: [
//      ['id', '=', id]
//    ]);
//    if (theList.length > 0) output = theList[0];
//    return output;
//  }
//
//  Future<List<SupplierInfo>> getSuppliersInfoBy({List searchDomain,
//    int limit = 10,
//    int offset = 0,
//    String orderby = ""}) async {
//    List<SupplierInfo> output = [];
//    try {
//      if (user.uid != false) {
//        if (searchDomain == null) {
//          searchDomain = [];
//        }
//        final domain = searchDomain;
//        final fields = [
//          "id",
//          "name",
//          "price",
//          "min_qty",
//          "product_tmpl_id",
//          "product_id",
//          "date_start",
//          "date_end",
//          "product_variant_count"
//        ];
//        final result = await client.searchRead(
//            "product.supplierinfo", domain, fields,
//            limit: limit, offset: offset, order: orderby);
//        if (!result.hasError()) {
//          final data = result.getResult();
//          final records = data['records'];
//          records
//              .forEach((element) => output.add(SupplierInfo.fromJson(element)));
//        } else {
//          log(result.getError());
//        }
//      }
//    } on Exception catch (e) {
//      log(e.toString());
//    }
//    return output;
//  }
//
//  Future<List<ProductTmplAttributeValue>> getProductTmplAttributes(
//      int productTemplateId) async {
//    final List<ProductTmplAttributeValue> output = [];
//    List domain = [
//      ['product_tmpl_id', '=', productTemplateId]
//    ];
//    try {
//      if (user.uid != false) {
//        final fields = [
//          'id',
//          'name',
//          'display_name',
//          'attribute_id',
//          'product_attribute_value_id',
//          'product_tmpl_id',
//          'exclude_for',
//          'price_extra',
//          "sequence"
//        ];
//        final result = await client.searchRead(
//            "product.template.attribute.value", domain, fields,
//            limit: 0, offset: 0, order: "sequence");
//        if (!result.hasError()) {
//          final data = result.getResult();
//          final records = data['records'];
//          records.forEach((element) =>
//              output.add(ProductTmplAttributeValue.fromMap(element)));
//        } else {
//          log(result.getError());
//        }
//      }
//    } on Exception catch (e) {
//      log(e.toString());
//    }
//    return output;
//  }
//
//  Future<bool> setPartnerRating(int partnerId, int saleOrderId, double rating,
//      {bool isDriver = false}) async {
//    bool output = false;
//    OdooResponse result;
//    Map vals;
//
//    if (user.uid != false) {
//      vals = {'sale_order_id': saleOrderId,
//        'partner_id': partnerId,
//        'rating': (rating / 5) * 100,
//        'is_driver': isDriver,
//        'state': 'draft'
//      };
//      if (isDriver == true) {
//        result = await client.create("rating", vals);
//      } else {
//        List domain = [
//          ['partner_id', '=', partnerId],
//          ['is_driver', '=', isDriver],
//          ['sale_order_id', '=', saleOrderId]
//        ];
//        List fields = [
//          'id',
//          'sale_order_id',
//          'partner_id',
//          'is_driver',
//          'rating',
//          'state',
//        ];
//        result = await client.searchRead(
//            "rating", domain, fields, limit: 0, offset: 0, order: "");
//        if (!result.hasError() && result.getResult()) {
//          final data = result.getResult();
//          final records = data['records'];
//          result =
//          await client.write("rating", records[0]['id'], {'rating': rating});
//        } else {
//          result = await client.create("rating", vals);
//        }
//      }
//
//      if (!result.hasError()) {
//        output = true;
//        log("Success");
//      } else {
//        log(result.getError());
//      }
//    }
//    return output;
//  }
//
//
//
//  dynamic getDeliveryCost(id, lat, long) async {
//    Map map = {
//      "id": id,
//      "lat": lat,
//      "long": long
//    };
//    var res = await client.callController(
//        "/mobile-product/getDeliveryCost", map);
//    return res.getResult();
//  }
//
//  Future<bool> confirmCart(map) async {
//    bool output = false;
//    if (user.uid != false) {
//      var res = await client.callController("/mobile-product/confirmcart", map);
//      return !res.hasError();
//    }
//    return output;
//  }

}
